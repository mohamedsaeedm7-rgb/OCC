import {
  Injectable,
  NotFoundException,
  BadRequestException,
  Logger,
} from '@nestjs/common';
import { EventEmitter2 } from '@nestjs/event-emitter';
import { PrismaService } from '../../common/prisma/prisma.service';
import { GetFlightsDto, FlightActionDto, UpdateFlightStatusDto } from './dto';

@Injectable()
export class FlightsService {
  private readonly logger = new Logger(FlightsService.name);

  constructor(
    private prisma: PrismaService,
    private eventEmitter: EventEmitter2,
  ) {}

  /**
   * Find all flights with filtering
   */
  async findAll(query: GetFlightsDto) {
    const {
      from,
      to,
      base,
      status,
      flightNo,
      date,
      limit = 100,
      offset = 0,
    } = query;

    const where: any = {};

    if (from) where.origin = { iata_code: from };
    if (to) where.destination = { iata_code: to };
    if (status) where.status = status;
    if (flightNo) where.flight_no = { contains: flightNo, mode: 'insensitive' };
    if (date) where.operating_date = new Date(date);

    // Default to today if no date filter
    if (!date) {
      where.operating_date = new Date().toISOString().split('T')[0];
    }

    const [flights, total] = await Promise.all([
      this.prisma.flights.findMany({
        where,
        include: {
          origin: {
            select: {
              iata_code: true,
              icao_code: true,
              name: true,
              timezone: true,
            },
          },
          destination: {
            select: {
              iata_code: true,
              icao_code: true,
              name: true,
              timezone: true,
            },
          },
          aircraft: {
            select: {
              registration: true,
              aircraft_type: true,
              base_airport_id: true,
            },
          },
        },
        orderBy: { scheduled_departure_utc: 'asc' },
        take: limit,
        skip: offset,
      }),
      this.prisma.flights.count({ where }),
    ]);

    return {
      flights,
      total,
      limit,
      offset,
    };
  }

  /**
   * Find one flight by ID
   */
  async findOne(id: string) {
    const flight = await this.prisma.flights.findUnique({
      where: { id },
      include: {
        origin: true,
        destination: true,
        aircraft: true,
        // TODO: Uncomment when tables exist in Prisma schema
        // incidents: {
        //   where: { status: { in: ['OPEN', 'IN_PROGRESS'] } },
        //   orderBy: { created_at: 'desc' },
        // },
        // flight_tracking: {
        //   orderBy: { timestamp: 'desc' },
        //   take: 50,
        // },
      },
    });

    if (!flight) {
      throw new NotFoundException(`Flight ${id} not found`);
    }

    return flight;
  }

  /**
   * Get flight timeline (all events)
   */
  async getTimeline(id: string) {
    const flight = await this.findOne(id);

    // Combine multiple event sources into timeline
    const timeline = [];

    // TODO: Uncomment when audit_logs table exists in Prisma schema
    // Status changes from audit logs
    // const auditLogs = await this.prisma.audit_logs.findMany({
    //   where: {
    //     resource_type: 'flight',
    //     resource_id: id,
    //   },
    //   orderBy: { created_at: 'asc' },
    // });

    // timeline.push(
    //   ...auditLogs.map((log) => ({
    //     type: 'STATUS_CHANGE',
    //     timestamp: log.created_at,
    //     action: log.action,
    //     changes: log.changes,
    //     user: log.user_email,
    //   })),
    // );

    // TODO: Uncomment when incidents table exists in Prisma schema
    // Incidents
    // if (flight.incidents) {
    //   timeline.push(
    //     ...flight.incidents.map((incident) => ({
    //       type: 'INCIDENT',
    //       timestamp: incident.created_at,
    //       severity: incident.severity,
    //       title: incident.title,
    //       status: incident.status,
    //     })),
    //   );
    // }

    // Sort by timestamp
    timeline.sort((a, b) => a.timestamp.getTime() - b.timestamp.getTime());

    return {
      flight_id: id,
      flight_no: flight.flight_no,
      timeline,
    };
  }

  /**
   * Get tracking data (real-time position)
   * TODO: Implement when flight_tracking table exists in Prisma schema
   */
  async getTrackingData(id: string) {
    // TODO: Uncomment when flight_tracking table exists
    // const tracking = await this.prisma.flight_tracking.findMany({
    //   where: { flight_id: id },
    //   orderBy: { timestamp: 'desc' },
    //   take: 100,
    // });

    const tracking = []; // Stub for now

    return {
      flight_id: id,
      tracking,
      last_update: null, // tracking[0]?.timestamp,
    };
  }

  /**
   * Apply operational action to flight
   */
  async applyAction(id: string, actionDto: FlightActionDto) {
    const flight = await this.findOne(id);

    this.logger.log(
      `Applying action ${actionDto.action} to flight ${flight.flight_no}`,
    );

    let result: any;

    switch (actionDto.action) {
      case 'DELAY':
        result = await this.delayFlight(
          id,
          actionDto.delayMinutes,
          actionDto.delayReason,
          actionDto.notes,
        );
        break;

      case 'CANCEL':
        result = await this.cancelFlight(id, actionDto.reason, actionDto.notes);
        break;

      case 'REASSIGN_AIRCRAFT':
        result = await this.reassignAircraft(
          id,
          actionDto.newAircraftId,
          actionDto.notes,
        );
        break;

      case 'REROUTE':
        result = await this.rerouteFlight(
          id,
          actionDto.newDestinationId,
          actionDto.notes,
        );
        break;

      default:
        throw new BadRequestException(`Unknown action: ${actionDto.action}`);
    }

    // Emit event for real-time updates
    this.eventEmitter.emit('flight.action.applied', {
      flight_id: id,
      flight_no: flight.flight_no,
      action: actionDto.action,
      result,
      timestamp: new Date(),
    });

    return result;
  }

  /**
   * Delay flight
   */
  private async delayFlight(
    id: string,
    delayMinutes: number,
    reason: string,
    notes?: string,
  ) {
    const flight = await this.prisma.flights.update({
      where: { id },
      data: {
        status: 'DELAYED',
        delay_minutes: delayMinutes,
        delay_reason: reason,
        delay_notes: notes,
        estimated_departure_utc: {
          increment: delayMinutes * 60 * 1000,
        },
        estimated_arrival_utc: {
          increment: delayMinutes * 60 * 1000,
        },
      },
    });

    // TODO: Uncomment when incidents table exists in Prisma schema
    // Create incident if delay > 30 minutes
    // if (delayMinutes > 30) {
    //   await this.prisma.incidents.create({
    //     data: {
    //       incident_ref: `INC-${Date.now()}`,
    //       flight_id: id,
    //       type: 'DELAY',
    //       severity: delayMinutes > 120 ? 'HIGH' : 'MEDIUM',
    //       title: `Flight ${flight.flight_no} delayed ${delayMinutes} minutes`,
    //       description: notes,
    //       status: 'OPEN',
    //     },
    //   });
    // }

    this.logger.log(
      `Flight ${flight.flight_no} delayed ${delayMinutes} minutes`,
    );

    return { success: true, flight };
  }

  /**
   * Cancel flight
   */
  private async cancelFlight(id: string, reason: string, notes?: string) {
    const flight = await this.prisma.flights.update({
      where: { id },
      data: {
        status: 'CANCELLED',
        delay_notes: notes,
      },
    });

    // TODO: Uncomment when incidents table exists in Prisma schema
    // Create critical incident
    // await this.prisma.incidents.create({
    //   data: {
    //     incident_ref: `INC-${Date.now()}`,
    //     flight_id: id,
    //     type: 'CANCELLATION',
    //     severity: 'CRITICAL',
    //     title: `Flight ${flight.flight_no} cancelled`,
    //     description: `${reason}. ${notes || ''}`,
    //     status: 'OPEN',
    //   },
    // });

    this.logger.warn(`Flight ${flight.flight_no} CANCELLED`);

    return { success: true, flight };
  }

  /**
   * Reassign aircraft
   */
  private async reassignAircraft(
    id: string,
    newAircraftId: number,
    notes?: string,
  ) {
    const flight = await this.prisma.flights.update({
      where: { id },
      data: {
        aircraft_id: newAircraftId,
      },
      include: {
        aircraft: true,
      },
    });

    this.logger.log(
      `Flight ${flight.flight_no} reassigned to aircraft ${flight.aircraft.registration}`,
    );

    return { success: true, flight };
  }

  /**
   * Reroute flight
   */
  private async rerouteFlight(
    id: string,
    newDestinationId: number,
    notes?: string,
  ) {
    const flight = await this.prisma.flights.update({
      where: { id },
      data: {
        destination_id: newDestinationId,
        status: 'DIVERTED',
      },
      include: {
        destination: true,
      },
    });

    // Create incident
    await this.prisma.incidents.create({
      data: {
        incident_ref: `INC-${Date.now()}`,
        flight_id: id,
        type: 'DIVERSION',
        severity: 'HIGH',
        title: `Flight ${flight.flight_no} diverted to ${flight.destination.iata_code}`,
        description: notes,
        status: 'OPEN',
      },
    });

    this.logger.warn(
      `Flight ${flight.flight_no} DIVERTED to ${flight.destination.iata_code}`,
    );

    return { success: true, flight };
  }

  /**
   * Update flight status
   */
  async updateStatus(id: string, updateDto: UpdateFlightStatusDto) {
    const flight = await this.prisma.flights.update({
      where: { id },
      data: {
        status: updateDto.status,
        ...(updateDto.actualDepartureUtc && {
          actual_departure_utc: updateDto.actualDepartureUtc,
        }),
        ...(updateDto.actualArrivalUtc && {
          actual_arrival_utc: updateDto.actualArrivalUtc,
        }),
      },
    });

    // Emit event
    this.eventEmitter.emit('flight.status.updated', {
      flight_id: id,
      flight_no: flight.flight_no,
      status: updateDto.status,
      timestamp: new Date(),
    });

    return flight;
  }

  /**
   * Acknowledge alert
   */
  async acknowledgeAlert(
    flightId: string,
    alertId: string,
    notes?: string,
  ) {
    // Implementation would update alert status
    this.logger.log(`Alert ${alertId} acknowledged for flight ${flightId}`);

    return { success: true, alert_id: alertId, acknowledged_at: new Date() };
  }

  /**
   * Get flight statistics
   */
  async getStats(date?: string) {
    const targetDate = date
      ? new Date(date).toISOString().split('T')[0]
      : new Date().toISOString().split('T')[0];

    const stats = await this.prisma.flights.groupBy({
      by: ['status'],
      where: {
        operating_date: targetDate,
      },
      _count: {
        status: true,
      },
    });

    const delays = await this.prisma.flights.aggregate({
      where: {
        operating_date: targetDate,
        status: 'DELAYED',
      },
      _avg: {
        delay_minutes: true,
      },
      _max: {
        delay_minutes: true,
      },
    });

    return {
      date: targetDate,
      by_status: stats,
      delays: {
        average_delay: Math.round(delays._avg.delay_minutes || 0),
        max_delay: delays._max.delay_minutes || 0,
      },
    };
  }
}

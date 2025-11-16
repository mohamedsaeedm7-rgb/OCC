import { Test, TestingModule } from '@nestjs/testing';
import { FlightsService } from './flights.service';
import { PrismaService } from '../../common/prisma/prisma.service';
import { EventEmitter2 } from '@nestjs/event-emitter';
import { NotFoundException, BadRequestException } from '@nestjs/common';

describe('FlightsService', () => {
  let service: FlightsService;
  let prisma: PrismaService;
  let eventEmitter: EventEmitter2;

  const mockPrismaService = {
    flights: {
      findMany: jest.fn(),
      findUnique: jest.fn(),
      count: jest.fn(),
      update: jest.fn(),
      groupBy: jest.fn(),
      aggregate: jest.fn(),
    },
    audit_logs: {
      findMany: jest.fn(),
    },
    flight_tracking: {
      findMany: jest.fn(),
    },
    incidents: {
      create: jest.fn(),
    },
  };

  const mockEventEmitter = {
    emit: jest.fn(),
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        FlightsService,
        {
          provide: PrismaService,
          useValue: mockPrismaService,
        },
        {
          provide: EventEmitter2,
          useValue: mockEventEmitter,
        },
      ],
    }).compile();

    service = module.get<FlightsService>(FlightsService);
    prisma = module.get<PrismaService>(PrismaService);
    eventEmitter = module.get<EventEmitter2>(EventEmitter2);
  });

  afterEach(() => {
    jest.clearAllMocks();
  });

  describe('findAll', () => {
    it('should return list of flights', async () => {
      const mockFlights = [
        {
          id: '1',
          flight_no: 'RC1001',
          status: 'SCHEDULED',
          origin: { iata_code: 'LAX' },
          destination: { iata_code: 'SFO' },
        },
      ];

      mockPrismaService.flights.findMany.mockResolvedValue(mockFlights);
      mockPrismaService.flights.count.mockResolvedValue(1);

      const result = await service.findAll({});

      expect(result.flights).toEqual(mockFlights);
      expect(result.total).toBe(1);
      expect(prisma.flights.findMany).toHaveBeenCalled();
    });

    it('should apply filters correctly', async () => {
      const query = {
        from: 'LAX',
        to: 'SFO',
        status: 'DELAYED',
        date: '2025-11-16',
      };

      mockPrismaService.flights.findMany.mockResolvedValue([]);
      mockPrismaService.flights.count.mockResolvedValue(0);

      await service.findAll(query);

      expect(prisma.flights.findMany).toHaveBeenCalledWith(
        expect.objectContaining({
          where: expect.objectContaining({
            status: 'DELAYED',
            operating_date: new Date('2025-11-16'),
          }),
        }),
      );
    });
  });

  describe('findOne', () => {
    it('should return flight by ID', async () => {
      const mockFlight = {
        id: '1',
        flight_no: 'RC1001',
        status: 'SCHEDULED',
        origin: { iata_code: 'LAX' },
        destination: { iata_code: 'SFO' },
        aircraft: { registration: 'N320LA' },
        incidents: [],
        flight_tracking: [],
      };

      mockPrismaService.flights.findUnique.mockResolvedValue(mockFlight);

      const result = await service.findOne('1');

      expect(result).toEqual(mockFlight);
      expect(prisma.flights.findUnique).toHaveBeenCalledWith({
        where: { id: '1' },
        include: expect.any(Object),
      });
    });

    it('should throw NotFoundException if flight not found', async () => {
      mockPrismaService.flights.findUnique.mockResolvedValue(null);

      await expect(service.findOne('999')).rejects.toThrow(NotFoundException);
    });
  });

  describe('applyAction - DELAY', () => {
    it('should delay flight successfully', async () => {
      const mockFlight = {
        id: '1',
        flight_no: 'RC1001',
        status: 'SCHEDULED',
      };

      mockPrismaService.flights.findUnique.mockResolvedValue(mockFlight);
      mockPrismaService.flights.update.mockResolvedValue({
        ...mockFlight,
        status: 'DELAYED',
        delay_minutes: 45,
      });
      mockPrismaService.incidents.create.mockResolvedValue({});

      const result = await service.applyAction('1', {
        action: 'DELAY',
        delayMinutes: 45,
        delayReason: 'TECHNICAL',
        notes: 'Hydraulic check',
      });

      expect(result.success).toBe(true);
      expect(result.flight.status).toBe('DELAYED');
      expect(prisma.flights.update).toHaveBeenCalledWith(
        expect.objectContaining({
          where: { id: '1' },
          data: expect.objectContaining({
            status: 'DELAYED',
            delay_minutes: 45,
            delay_reason: 'TECHNICAL',
          }),
        }),
      );

      // Should create incident for delay > 30 minutes
      expect(prisma.incidents.create).toHaveBeenCalled();

      // Should emit event
      expect(eventEmitter.emit).toHaveBeenCalledWith(
        'flight.action.applied',
        expect.any(Object),
      );
    });

    it('should not create incident for short delays', async () => {
      const mockFlight = {
        id: '1',
        flight_no: 'RC1001',
        status: 'SCHEDULED',
      };

      mockPrismaService.flights.findUnique.mockResolvedValue(mockFlight);
      mockPrismaService.flights.update.mockResolvedValue({
        ...mockFlight,
        status: 'DELAYED',
        delay_minutes: 15,
      });

      await service.applyAction('1', {
        action: 'DELAY',
        delayMinutes: 15,
        delayReason: 'OPERATIONAL',
      });

      // Should not create incident for delay < 30 minutes
      expect(prisma.incidents.create).not.toHaveBeenCalled();
    });
  });

  describe('applyAction - CANCEL', () => {
    it('should cancel flight and create critical incident', async () => {
      const mockFlight = {
        id: '1',
        flight_no: 'RC1001',
        status: 'SCHEDULED',
      };

      mockPrismaService.flights.findUnique.mockResolvedValue(mockFlight);
      mockPrismaService.flights.update.mockResolvedValue({
        ...mockFlight,
        status: 'CANCELLED',
      });
      mockPrismaService.incidents.create.mockResolvedValue({});

      const result = await service.applyAction('1', {
        action: 'CANCEL',
        reason: 'Aircraft maintenance',
        notes: 'Unscheduled maintenance required',
      });

      expect(result.success).toBe(true);
      expect(result.flight.status).toBe('CANCELLED');

      // Should create critical incident
      expect(prisma.incidents.create).toHaveBeenCalledWith(
        expect.objectContaining({
          data: expect.objectContaining({
            type: 'CANCELLATION',
            severity: 'CRITICAL',
          }),
        }),
      );
    });
  });

  describe('applyAction - REASSIGN_AIRCRAFT', () => {
    it('should reassign aircraft', async () => {
      const mockFlight = {
        id: '1',
        flight_no: 'RC1001',
        status: 'SCHEDULED',
        aircraft_id: 1,
      };

      mockPrismaService.flights.findUnique.mockResolvedValue(mockFlight);
      mockPrismaService.flights.update.mockResolvedValue({
        ...mockFlight,
        aircraft_id: 2,
        aircraft: { registration: 'N321LA' },
      });

      const result = await service.applyAction('1', {
        action: 'REASSIGN_AIRCRAFT',
        newAircraftId: 2,
      });

      expect(result.success).toBe(true);
      expect(result.flight.aircraft_id).toBe(2);
    });
  });

  describe('applyAction - Invalid Action', () => {
    it('should throw BadRequestException for unknown action', async () => {
      const mockFlight = {
        id: '1',
        flight_no: 'RC1001',
        status: 'SCHEDULED',
      };

      mockPrismaService.flights.findUnique.mockResolvedValue(mockFlight);

      await expect(
        service.applyAction('1', {
          action: 'INVALID_ACTION' as any,
        }),
      ).rejects.toThrow(BadRequestException);
    });
  });

  describe('getStats', () => {
    it('should return flight statistics', async () => {
      mockPrismaService.flights.groupBy.mockResolvedValue([
        { status: 'SCHEDULED', _count: { status: 50 } },
        { status: 'DELAYED', _count: { status: 10 } },
      ]);

      mockPrismaService.flights.aggregate.mockResolvedValue({
        _avg: { delay_minutes: 45 },
        _max: { delay_minutes: 120 },
      });

      const result = await service.getStats('2025-11-16');

      expect(result.date).toBe('2025-11-16');
      expect(result.by_status).toHaveLength(2);
      expect(result.delays.average_delay).toBe(45);
      expect(result.delays.max_delay).toBe(120);
    });
  });
});

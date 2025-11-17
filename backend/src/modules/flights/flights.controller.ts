import {
  Controller,
  Get,
  Post,
  Put,
  Param,
  Query,
  Body,
  UseGuards,
  HttpStatus,
  HttpCode,
} from '@nestjs/common';
import {
  ApiTags,
  ApiOperation,
  ApiResponse,
  ApiBearerAuth,
  ApiQuery,
} from '@nestjs/swagger';
import { FlightsService } from './flights.service';
// import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
// import { RolesGuard } from '../auth/guards/roles.guard';
// import { Roles } from '../auth/decorators/roles.decorator';
// import { UserRole } from '../auth/enums/user-role.enum';
import {
  GetFlightsDto,
  FlightActionDto,
  UpdateFlightStatusDto,
} from './dto';

@ApiTags('flights')
// @ApiBearerAuth()
@Controller({ path: 'flights', version: '1' })
// @UseGuards(JwtAuthGuard, RolesGuard)
export class FlightsController {
  constructor(private readonly flightsService: FlightsService) {}

  @Get()
  @ApiOperation({
    summary: 'Get flights list',
    description:
      'Retrieve flights with filtering by date, status, origin, destination, base, etc.',
  })
  @ApiQuery({ name: 'from', required: false, type: String })
  @ApiQuery({ name: 'to', required: false, type: String })
  @ApiQuery({ name: 'base', required: false, type: String })
  @ApiQuery({ name: 'status', required: false, type: String })
  @ApiQuery({ name: 'flightNo', required: false, type: String })
  @ApiQuery({ name: 'date', required: false, type: String })
  @ApiResponse({
    status: 200,
    description: 'Returns list of flights',
  })
  async getFlights(@Query() query: GetFlightsDto) {
    return this.flightsService.findAll(query);
  }

  @Get(':id')
  @ApiOperation({
    summary: 'Get flight by ID',
    description: 'Retrieve detailed flight information including crew, aircraft, and tracking data',
  })
  @ApiResponse({
    status: 200,
    description: 'Returns flight details',
  })
  @ApiResponse({
    status: 404,
    description: 'Flight not found',
  })
  async getFlight(@Param('id') id: string) {
    return this.flightsService.findOne(id);
  }

  @Get(':id/timeline')
  @ApiOperation({
    summary: 'Get flight timeline',
    description: 'Retrieve complete timeline of flight events and status changes',
  })
  @ApiResponse({
    status: 200,
    description: 'Returns flight timeline',
  })
  async getFlightTimeline(@Param('id') id: string) {
    return this.flightsService.getTimeline(id);
  }

  @Get(':id/tracking')
  @ApiOperation({
    summary: 'Get flight tracking data',
    description: 'Real-time position updates from ACARS/ADS-B',
  })
  @ApiResponse({
    status: 200,
    description: 'Returns tracking data',
  })
  async getFlightTracking(@Param('id') id: string) {
    return this.flightsService.getTrackingData(id);
  }

  @Post(':id/action')
  // @Roles(UserRole.OCC_CONTROLLER, UserRole.MANAGER)
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Apply action to flight',
    description:
      'Execute operational action: DELAY, CANCEL, REROUTE, REASSIGN_AIRCRAFT, etc.',
  })
  @ApiResponse({
    status: 200,
    description: 'Action applied successfully',
  })
  @ApiResponse({
    status: 400,
    description: 'Invalid action or constraints violated',
  })
  @ApiResponse({
    status: 403,
    description: 'Insufficient permissions',
  })
  async applyFlightAction(
    @Param('id') id: string,
    @Body() actionDto: FlightActionDto,
  ) {
    return this.flightsService.applyAction(id, actionDto);
  }

  @Put(':id/status')
  // @Roles(UserRole.OCC_CONTROLLER)
  @ApiOperation({
    summary: 'Update flight status',
    description: 'Manually update flight status (typically automated via AODB)',
  })
  @ApiResponse({
    status: 200,
    description: 'Status updated successfully',
  })
  async updateFlightStatus(
    @Param('id') id: string,
    @Body() updateDto: UpdateFlightStatusDto,
  ) {
    return this.flightsService.updateStatus(id, updateDto);
  }

  @Post(':id/alerts/acknowledge')
  // @Roles(UserRole.OCC_CONTROLLER)
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Acknowledge flight alert',
    description: 'Mark alert as acknowledged by OCC controller',
  })
  @ApiResponse({
    status: 200,
    description: 'Alert acknowledged',
  })
  async acknowledgeAlert(
    @Param('id') id: string,
    @Body() body: { alertId: string; notes?: string },
  ) {
    return this.flightsService.acknowledgeAlert(id, body.alertId, body.notes);
  }

  @Get('stats/summary')
  @ApiOperation({
    summary: 'Get flights summary statistics',
    description: 'Aggregate stats for dashboard: on-time %, delays, cancellations, etc.',
  })
  @ApiResponse({
    status: 200,
    description: 'Returns summary statistics',
  })
  async getFlightStats(@Query('date') date?: string) {
    return this.flightsService.getStats(date);
  }
}

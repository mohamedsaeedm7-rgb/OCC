import { Module } from '@nestjs/common';
import { FlightsController } from './flights.controller';
import { FlightsService } from './flights.service';
// import { FlightTrackingService } from './flight-tracking.service';
// import { FlightEventsGateway } from './flight-events.gateway';

@Module({
  controllers: [FlightsController],
  providers: [FlightsService], // FlightTrackingService, FlightEventsGateway
  exports: [FlightsService], // FlightTrackingService
})
export class FlightsModule {}

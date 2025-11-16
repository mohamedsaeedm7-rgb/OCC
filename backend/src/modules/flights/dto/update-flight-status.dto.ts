import { ApiProperty } from '@nestjs/swagger';
import { IsEnum, IsOptional, IsDateString } from 'class-validator';
import { FlightStatus } from './get-flights.dto';

export class UpdateFlightStatusDto {
  @ApiProperty({
    description: 'New flight status',
    enum: FlightStatus,
    example: 'DEPARTED',
  })
  @IsEnum(FlightStatus)
  status: FlightStatus;

  @ApiProperty({
    description: 'Actual departure time (UTC)',
    example: '2025-11-16T14:30:00Z',
    required: false,
  })
  @IsOptional()
  @IsDateString()
  actualDepartureUtc?: string;

  @ApiProperty({
    description: 'Actual arrival time (UTC)',
    example: '2025-11-16T16:00:00Z',
    required: false,
  })
  @IsOptional()
  @IsDateString()
  actualArrivalUtc?: string;
}

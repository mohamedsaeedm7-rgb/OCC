import { ApiProperty } from '@nestjs/swagger';
import { IsEnum, IsInt, IsOptional, IsString, Min } from 'class-validator';

export enum FlightAction {
  DELAY = 'DELAY',
  CANCEL = 'CANCEL',
  REASSIGN_AIRCRAFT = 'REASSIGN_AIRCRAFT',
  REROUTE = 'REROUTE',
}

export enum DelayReason {
  WEATHER = 'WEATHER',
  TECHNICAL = 'TECHNICAL',
  CREW = 'CREW',
  ATC = 'ATC',
  AIRPORT = 'AIRPORT',
  PASSENGER = 'PASSENGER',
  OPERATIONAL = 'OPERATIONAL',
  SECURITY = 'SECURITY',
  UNKNOWN = 'UNKNOWN',
}

export class FlightActionDto {
  @ApiProperty({
    description: 'Action to apply',
    enum: FlightAction,
    example: 'DELAY',
  })
  @IsEnum(FlightAction)
  action: FlightAction;

  @ApiProperty({
    description: 'Delay duration in minutes (required for DELAY action)',
    example: 45,
    required: false,
  })
  @IsOptional()
  @IsInt()
  @Min(1)
  delayMinutes?: number;

  @ApiProperty({
    description: 'Delay reason (required for DELAY action)',
    enum: DelayReason,
    required: false,
  })
  @IsOptional()
  @IsEnum(DelayReason)
  delayReason?: DelayReason;

  @ApiProperty({
    description: 'New aircraft ID (required for REASSIGN_AIRCRAFT)',
    example: 5,
    required: false,
  })
  @IsOptional()
  @IsInt()
  newAircraftId?: number;

  @ApiProperty({
    description: 'New destination airport ID (required for REROUTE)',
    example: 3,
    required: false,
  })
  @IsOptional()
  @IsInt()
  newDestinationId?: number;

  @ApiProperty({
    description: 'Reason for action (required for CANCEL)',
    example: 'Aircraft maintenance issue',
    required: false,
  })
  @IsOptional()
  @IsString()
  reason?: string;

  @ApiProperty({
    description: 'Additional notes',
    example: 'Notified crew and ground ops',
    required: false,
  })
  @IsOptional()
  @IsString()
  notes?: string;
}

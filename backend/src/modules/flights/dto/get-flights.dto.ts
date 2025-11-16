import { ApiProperty } from '@nestjs/swagger';
import { IsOptional, IsString, IsEnum, IsInt, Min, Max } from 'class-validator';
import { Type } from 'class-transformer';

export enum FlightStatus {
  SCHEDULED = 'SCHEDULED',
  BOARDING = 'BOARDING',
  DEPARTED = 'DEPARTED',
  AIRBORNE = 'AIRBORNE',
  LANDED = 'LANDED',
  ARRIVED = 'ARRIVED',
  DELAYED = 'DELAYED',
  CANCELLED = 'CANCELLED',
  DIVERTED = 'DIVERTED',
  RETURNED = 'RETURNED',
}

export class GetFlightsDto {
  @ApiProperty({
    description: 'Origin airport IATA code',
    example: 'LAX',
    required: false,
  })
  @IsOptional()
  @IsString()
  from?: string;

  @ApiProperty({
    description: 'Destination airport IATA code',
    example: 'SFO',
    required: false,
  })
  @IsOptional()
  @IsString()
  to?: string;

  @ApiProperty({
    description: 'Base airport filter',
    example: 'LAX',
    required: false,
  })
  @IsOptional()
  @IsString()
  base?: string;

  @ApiProperty({
    description: 'Flight status filter',
    enum: FlightStatus,
    required: false,
  })
  @IsOptional()
  @IsEnum(FlightStatus)
  status?: FlightStatus;

  @ApiProperty({
    description: 'Flight number search (partial match)',
    example: '1001',
    required: false,
  })
  @IsOptional()
  @IsString()
  flightNo?: string;

  @ApiProperty({
    description: 'Operating date (ISO 8601)',
    example: '2025-11-16',
    required: false,
  })
  @IsOptional()
  @IsString()
  date?: string;

  @ApiProperty({
    description: 'Result limit',
    example: 100,
    default: 100,
    required: false,
  })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(1000)
  limit?: number = 100;

  @ApiProperty({
    description: 'Result offset for pagination',
    example: 0,
    default: 0,
    required: false,
  })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  offset?: number = 0;
}

import {
  WebSocketGateway,
  WebSocketServer,
  OnGatewayConnection,
  OnGatewayDisconnect,
} from '@nestjs/websockets';
import { Server, Socket } from 'socket.io';
import { Logger } from '@nestjs/common';
import { OnEvent } from '@nestjs/event-emitter';

/**
 * WebSocket Gateway for Flight Events
 * Broadcasts real-time flight updates to connected clients
 */
@WebSocketGateway({
  namespace: 'events',
  cors: {
    origin: '*', // TODO: Configure CORS properly for production
  },
})
export class FlightEventsGateway
  implements OnGatewayConnection, OnGatewayDisconnect
{
  @WebSocketServer()
  server: Server;

  private readonly logger = new Logger(FlightEventsGateway.name);

  handleConnection(client: Socket) {
    this.logger.log(`Client connected: ${client.id}`);
  }

  handleDisconnect(client: Socket) {
    this.logger.log(`Client disconnected: ${client.id}`);
  }

  /**
   * Broadcast flight update to all connected clients
   */
  @OnEvent('flight.action.applied')
  handleFlightActionApplied(payload: any) {
    this.logger.log(`Broadcasting flight action: ${payload.flight_id}`);
    this.server.emit('flight.updated', payload);
  }

  /**
   * Broadcast flight status change
   */
  @OnEvent('flight.status.updated')
  handleFlightStatusUpdated(payload: any) {
    this.logger.log(`Broadcasting flight status: ${payload.flight_id}`);
    this.server.emit('flight.status.changed', payload);
  }
}

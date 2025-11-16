# Backend Modules Scaffold Reference

This document provides implementation guidance for all backend modules. Full implementations follow the pattern established in the Flights and Legality modules.

## Module Structure Template

Each module follows this structure:
```
src/modules/{module-name}/
├── {module-name}.module.ts       # NestJS module definition
├── {module-name}.controller.ts   # REST API endpoints
├── {module-name}.service.ts      # Business logic
├── {module-name}.gateway.ts      # WebSocket gateway (if real-time)
├── dto/                          # Data Transfer Objects
│   ├── create-{entity}.dto.ts
│   ├── update-{entity}.dto.ts
│   └── query-{entity}.dto.ts
├── entities/                     # GraphQL entities (if using GraphQL)
└── {module-name}.service.spec.ts # Unit tests
```

---

## 1. Crew Module (`/api/crew`)

### Endpoints

```typescript
GET    /api/crew                  // List crew with filtering
GET    /api/crew/:id              // Get crew details
POST   /api/crew                  // Create crew member
PUT    /api/crew/:id              // Update crew member
DELETE /api/crew/:id              // Soft delete crew member
GET    /api/crew/:id/qualifications  // Get qualifications
POST   /api/crew/:id/qualifications  // Add qualification
GET    /api/crew/:id/history      // Get duty history
GET    /api/crew/:id/availability // Check availability
```

### Key Service Methods

```typescript
class CrewService {
  async findAll(query: GetCrewDto): Promise<CrewListResponse>
  async findOne(id: string): Promise<Crew>
  async create(data: CreateCrewDto): Promise<Crew>
  async update(id: string, data: UpdateCrewDto): Promise<Crew>
  async getQualifications(id: string): Promise<Qualification[]>
  async checkAvailability(id: string, start: Date, end: Date): Promise<boolean>
  async getDutyHistory(id: string, from: Date, to: Date): Promise<DutyLog[]>
}
```

### DTOs

```typescript
class GetCrewDto {
  base?: string;
  rank?: CrewRank;
  qualification?: string;
  status?: CrewStatus;
  search?: string;
}

class CreateCrewDto {
  employee_id: string;
  first_name: string;
  last_name: string;
  rank: CrewRank;
  base_airport_id: number;
  qualifications?: object;
  license_number?: string;
  // ... other fields
}
```

---

## 2. Pairings Module (`/api/pairings`)

### Endpoints

```typescript
GET    /api/pairings              // List pairings
GET    /api/pairings/:id          // Get pairing details
POST   /api/pairings/generate     // Generate pairings (algorithm)
POST   /api/pairings              // Create manual pairing
PUT    /api/pairings/:id          // Update pairing
DELETE /api/pairings/:id          // Delete pairing
POST   /api/pairings/:id/publish  // Publish pairing
POST   /api/pairings/:id/optimize // Run optimization
GET    /api/pairings/:id/cost     // Calculate cost
```

### Key Service Methods

```typescript
class PairingsService {
  async generate(params: GeneratePairingsDto): Promise<Pairing[]>
  async findAll(query: GetPairingsDto): Promise<PairingListResponse>
  async findOne(id: string): Promise<Pairing>
  async create(data: CreatePairingDto): Promise<Pairing>
  async publish(id: string): Promise<Pairing>
  async optimize(id: string): Promise<OptimizationResult>
  async calculateCost(id: string): Promise<CostEstimate>

  // Pairing generation algorithm
  private async buildPairingCandidates(flights: Flight[], constraints: Constraints): Promise<Pairing[]>
  private applyConstraints(pairings: Pairing[], constraints: Constraints): Pairing[]
  private optimizePairings(pairings: Pairing[]): Pairing[]
}
```

### Pairing Generation Algorithm (Simplified)

```typescript
async generatePairings(params: GeneratePairingsDto) {
  // 1. Get available flights for period
  const flights = await this.getFlightsForPeriod(params.start, params.end);

  // 2. Build pairing candidates using greedy algorithm
  const candidates = [];

  for (const baseAirport of params.bases) {
    // Find flight chains starting from base
    const chains = this.buildFlightChains(flights, baseAirport, {
      maxDutyHours: 14,
      maxFlightHours: 10,
      minRestHours: 12,
    });

    candidates.push(...chains);
  }

  // 3. Apply legality constraints
  const legal = await this.filterLegalPairings(candidates);

  // 4. Optimize for cost/efficiency
  const optimized = this.optimizeForCost(legal);

  return optimized;
}
```

---

## 3. Roster Module (`/api/roster`)

### Endpoints

```typescript
POST   /api/roster/assign         // Assign pairing to crew
POST   /api/roster/swap           // Request crew swap
GET    /api/roster/swaps          // List swap requests
PUT    /api/roster/swaps/:id      // Approve/reject swap
GET    /api/roster/assignments    // List assignments
DELETE /api/roster/assignments/:id // Remove assignment
POST   /api/roster/bulk-assign    // Bulk assignment
GET    /api/roster/conflicts      // Check conflicts
```

### Key Service Methods

```typescript
class RosterService {
  async assignPairing(pairingId: string, crewId: string): Promise<Assignment>
  async requestSwap(data: SwapRequestDto): Promise<SwapRequest>
  async approveSwap(swapId: string, approverId: string): Promise<SwapRequest>
  async rejectSwap(swapId: string, reason: string): Promise<SwapRequest>
  async bulkAssign(assignments: BulkAssignDto): Promise<Assignment[]>
  async checkConflicts(crewId: string, pairingId: string): Promise<Conflict[]>
  async getCrewRoster(crewId: string, month: string): Promise<RosterView>
}
```

---

## 4. Disruptions Module (`/api/disruptions`)

### Endpoints

```typescript
POST   /api/incidents             // Create incident
GET    /api/incidents             // List incidents
GET    /api/incidents/:id         // Get incident details
PUT    /api/incidents/:id         // Update incident
POST   /api/recovery/plan         // Generate recovery plan
POST   /api/recovery/execute      // Execute recovery plan
GET    /api/recovery/suggestions  // Get AI suggestions
POST   /api/recovery/simulate     // Simulate recovery impact
```

### Key Service Methods

```typescript
class DisruptionsService {
  async createIncident(data: CreateIncidentDto): Promise<Incident>
  async generateRecoveryPlan(incidentId: string): Promise<RecoveryPlan[]>
  async executeRecoveryPlan(planId: string): Promise<ExecutionResult>
  async suggestRecoveryActions(incidentId: string): Promise<Suggestion[]>
  async simulateImpact(planId: string): Promise<ImpactAnalysis>

  // Recovery planning algorithm
  private async buildRecoveryOptions(incident: Incident): Promise<RecoveryOption[]> {
    const options = [];

    // Option 1: Delay subsequent flights
    options.push(await this.delayDownstreamFlights(incident));

    // Option 2: Swap crew from reserve
    options.push(await this.assignReserveCrew(incident));

    // Option 3: Cancel and reroute passengers
    options.push(await this.cancelAndReroute(incident));

    // Rank by cost and feasibility
    return this.rankByImpact(options);
  }
}
```

---

## 5. Notifications Module (`/api/notifications`)

### Endpoints

```typescript
POST   /api/notifications/send    // Send notification
GET    /api/notifications         // List notifications
PUT    /api/notifications/:id/read // Mark as read
POST   /api/notifications/bulk    // Send bulk notifications
GET    /api/notifications/templates // List templates
```

### Key Service Methods

```typescript
class NotificationsService {
  async send(data: SendNotificationDto): Promise<Notification>
  async sendBulk(data: BulkNotificationDto): Promise<Notification[]>
  async sendEmail(to: string, subject: string, body: string): Promise<void>
  async sendSMS(to: string, message: string): Promise<void>
  async sendPush(userId: string, title: string, body: string): Promise<void>
  async renderTemplate(templateId: string, vars: object): Promise<string>
}
```

---

## 6. Integrations Module (`/api/integrations`)

### AODB Integration

```typescript
class AodbService {
  async syncFlights(): Promise<SyncResult>
  async fetchFlightUpdates(since: Date): Promise<FlightUpdate[]>
  async pushFlightStatus(flightId: string, status: string): Promise<void>
}
```

### ACARS/ADS-B Integration

```typescript
class AcarsService {
  async connectToFeed(): Promise<void>
  async processPositionUpdate(data: PositionUpdate): Promise<void>
  async subscribeToFlight(flightId: string): Promise<void>
}
```

### DCS Integration

```typescript
class DcsService {
  async getPassengerCount(flightId: string): Promise<PassengerCount>
  async getBoardingStatus(flightId: string): Promise<BoardingStatus>
}
```

### BRS Integration

```typescript
class BrsService {
  async getBaggageStatus(flightId: string): Promise<BaggageStatus>
}
```

---

## 7. Analytics Module (`/api/analytics`)

### Endpoints

```typescript
GET    /api/metrics               // KPI dashboard metrics
GET    /api/reports/otp           // On-time performance report
GET    /api/reports/crew-utilization  // Crew utilization report
GET    /api/reports/cost          // Cost analysis
GET    /api/reports/delays        // Delay analysis
POST   /api/reports/export        // Export report (CSV/PDF)
GET    /api/analytics/historical  // Historical playback
```

### Key Service Methods

```typescript
class AnalyticsService {
  async getKPIs(date: string): Promise<KPISnapshot>
  async getOTPReport(from: Date, to: Date): Promise<OTPReport>
  async getCrewUtilization(month: string): Promise<UtilizationReport>
  async getCostAnalysis(period: string): Promise<CostReport>
  async exportReport(type: string, format: string): Promise<Buffer>
}
```

---

## 8. Auth Module (`/api/auth`)

### Endpoints

```typescript
POST   /api/auth/login            // Login
POST   /api/auth/logout           // Logout
POST   /api/auth/refresh          // Refresh token
POST   /api/auth/register         // Register user
POST   /api/auth/forgot-password  // Password reset request
POST   /api/auth/reset-password   // Reset password
GET    /api/auth/me               // Get current user
POST   /api/auth/2fa/enable       // Enable 2FA
POST   /api/auth/2fa/verify       // Verify 2FA code
```

### Key Service Methods

```typescript
class AuthService {
  async login(email: string, password: string): Promise<TokenPair>
  async validateUser(email: string, password: string): Promise<User>
  async generateTokens(user: User): Promise<TokenPair>
  async refreshToken(refreshToken: string): Promise<TokenPair>
  async enable2FA(userId: string): Promise<TwoFactorSecret>
  async verify2FA(userId: string, code: string): Promise<boolean>
}
```

### Guards

```typescript
@Injectable()
class JwtAuthGuard extends AuthGuard('jwt') {
  canActivate(context: ExecutionContext): boolean | Promise<boolean>
}

@Injectable()
class RolesGuard implements CanActivate {
  canActivate(context: ExecutionContext): boolean
}
```

---

## 9. WebSocket Module (Real-time Updates)

### Gateway

```typescript
@WebSocketGateway({
  cors: { origin: '*' },
  namespace: '/events',
})
class EventsGateway {
  @WebSocketServer()
  server: Server;

  // Emit flight status update
  emitFlightUpdate(flightId: string, data: any) {
    this.server.to(`flight:${flightId}`).emit('flight.updated', data);
  }

  // Emit crew roster update
  emitCrewRosterUpdate(crewId: string, data: any) {
    this.server.to(`crew:${crewId}`).emit('roster.updated', data);
  }

  // Join flight room
  @SubscribeMessage('join-flight')
  handleJoinFlight(client: Socket, flightId: string) {
    client.join(`flight:${flightId}`);
  }
}
```

---

## Testing Examples

### Unit Test Template

```typescript
describe('FlightsService', () => {
  let service: FlightsService;
  let prisma: PrismaService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        FlightsService,
        {
          provide: PrismaService,
          useValue: mockPrismaService,
        },
      ],
    }).compile();

    service = module.get<FlightsService>(FlightsService);
    prisma = module.get<PrismaService>(PrismaService);
  });

  it('should find all flights', async () => {
    const result = await service.findAll({});
    expect(result.flights).toBeDefined();
    expect(result.total).toBeGreaterThan(0);
  });

  it('should apply delay action', async () => {
    const result = await service.applyAction('flight-id', {
      action: 'DELAY',
      delayMinutes: 45,
      delayReason: 'TECHNICAL',
    });

    expect(result.success).toBe(true);
    expect(result.flight.status).toBe('DELAYED');
  });
});
```

---

## Environment Variables Required

```env
# Database
DATABASE_URL=postgresql://user:password@localhost:5432/occ_cms

# Redis
REDIS_URL=redis://localhost:6379

# JWT
JWT_SECRET=your-secret-key-minimum-32-characters
JWT_EXPIRY=24h

# External APIs
AODB_API_URL=https://aodb.example.com/api
AODB_API_KEY=your-api-key
ACARS_FEED_URL=wss://acars.example.com/feed
DCS_API_URL=https://dcs.example.com/api
BRS_API_URL=https://brs.example.com/api

# Notifications
SMTP_HOST=smtp.example.com
SMTP_PORT=587
SMTP_USER=notifications@airline.com
SMTP_PASSWORD=password
TWILIO_ACCOUNT_SID=your-sid
TWILIO_AUTH_TOKEN=your-token

# Monitoring
SENTRY_DSN=https://your-sentry-dsn
```

---

## Next Steps for Implementation

1. **Copy flights module pattern** - Use FlightsModule as reference for structure
2. **Implement services** - Business logic first, then controllers
3. **Add validation** - Use class-validator decorators in DTOs
4. **Write tests** - Unit tests for services, E2E for critical flows
5. **Add WebSocket events** - Real-time updates for UI
6. **Document APIs** - Swagger/OpenAPI annotations

Each module follows this flow:
```
Controller → Service → Prisma → Database
     ↓          ↓
  Validation  Business Logic
     ↓          ↓
   DTO      EventEmitter (for real-time)
```

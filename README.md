# OCC-CMS Platform
## Operations Control Center & Crew Management System

**World-class aviation operations platform for regional carriers (100-300 aircraft)**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![TypeScript](https://img.shields.io/badge/TypeScript-5.3-blue)](https://www.typescriptlang.org/)
[![Node.js](https://img.shields.io/badge/Node.js-20+-green)](https://nodejs.org/)

---

## 🎯 Overview

Enterprise-grade Operations Control Center (OCC) and Crew Management System (CMS) designed for large regional carriers operating 100-300 aircraft across multiple bases with international operations.

### Key Capabilities

- **Real-time Flight Operations Control** - Monitor, manage, and optimize day-of-operations
- **Crew Rostering & Legality** - Automated pairing generation with FAR/EASA compliance
- **Disruption & Recovery** - AI-assisted recovery planning with cost optimization
- **Fatigue Risk Management** - FRMS-compliant duty time tracking
- **Mobile Crew Portal** - Offline-capable PWA for crew roster management
- **Full Integration Suite** - AODB, ACARS, PSS, DCS, BRS, ATC feeds

---

## 📦 Project Structure

```
occ-cms-platform/
├── backend/                    # NestJS backend API
│   ├── src/
│   │   ├── modules/
│   │   │   ├── flights/       # Flight operations
│   │   │   ├── crew/          # Crew management
│   │   │   ├── pairings/      # Pairing generation & rostering
│   │   │   ├── legality/      # Legal rule engine
│   │   │   ├── disruptions/   # Recovery planning
│   │   │   ├── notifications/ # Multi-channel notifications
│   │   │   └── integrations/  # External system adapters
│   │   ├── common/
│   │   └── main.ts
│   ├── prisma/                # Database schema & migrations
│   └── test/
├── frontend/                   # Next.js OCC web application
│   ├── src/
│   │   ├── app/               # App router pages
│   │   ├── components/
│   │   │   ├── occ/           # OCC dashboard components
│   │   │   ├── crew/          # Crew management UI
│   │   │   ├── timeline/      # Gantt/timeline views
│   │   │   └── shared/        # Shared components
│   │   ├── lib/               # Utilities & API clients
│   │   └── styles/
│   └── public/
├── mobile/                     # React PWA for crew
│   ├── src/
│   │   ├── pages/
│   │   ├── components/
│   │   └── offline/           # Service worker & caching
│   └── public/
├── database/                   # Database utilities
│   ├── migrations/
│   ├── seeds/
│   └── schema.sql
├── docs/                       # Documentation
│   ├── api/                   # OpenAPI specs
│   ├── architecture/
│   ├── deployment/
│   └── user-guides/
├── design/                     # Figma files & assets
├── tests/                      # E2E tests
└── scripts/                    # Deployment & utility scripts
```

---

## 🚀 Quick Start

### Prerequisites

- **Node.js** 20+ and npm 10+
- **PostgreSQL** 15+
- **Redis** 7+ (for real-time & caching)
- **Docker** (optional, for containerized deployment)

### Installation

```bash
# Clone repository
git clone <repository-url>
cd OCC

# Install dependencies for all packages
npm install

# Set up environment variables
cp .env.example .env
# Edit .env with your configuration

# Set up database
npm run db:setup
npm run db:migrate
npm run db:seed

# Start development servers
npm run dev
```

This will start:
- Backend API: `http://localhost:3001`
- Frontend OCC: `http://localhost:3000`
- Mobile PWA: `http://localhost:3002`

---

## 🔧 Environment Variables

Create `.env` file in root:

```env
# Database
DATABASE_URL=postgresql://user:password@localhost:5432/occ_cms
DATABASE_POOL_MIN=2
DATABASE_POOL_MAX=10

# Redis
REDIS_URL=redis://localhost:6379

# JWT Authentication
JWT_SECRET=your-256-bit-secret-key-change-in-production
JWT_EXPIRY=24h

# API Configuration
BACKEND_PORT=3001
FRONTEND_PORT=3000
MOBILE_PORT=3002
API_BASE_URL=http://localhost:3001

# Integration APIs
AODB_API_URL=https://aodb.example.com/api
ACARS_FEED_URL=wss://acars.example.com/feed
FLIGHTAWARE_API_KEY=your-api-key
DCS_API_URL=https://dcs.example.com/api
BRS_API_URL=https://brs.example.com/api

# Notifications
SMTP_HOST=smtp.example.com
SMTP_PORT=587
SMTP_USER=noreply@airline.com
SMTP_PASSWORD=your-smtp-password
SMS_PROVIDER_KEY=your-sms-api-key
PUSH_NOTIFICATION_KEY=your-push-key

# Monitoring
SENTRY_DSN=https://your-sentry-dsn
LOG_LEVEL=info

# Feature Flags
ENABLE_FRMS=true
ENABLE_AUTO_RECOVERY=true
ENABLE_PAIRING_OPTIMIZATION=true
```

---

## 📊 Database Setup

### Manual Setup

```bash
# Create database
createdb occ_cms

# Run migrations
npm run db:migrate

# Seed sample data (100 flights, 500 crew, 200 pairings)
npm run db:seed

# OR seed production-scale data
npm run db:seed:production
```

### Using Docker

```bash
docker-compose up -d postgres redis
npm run db:migrate
npm run db:seed
```

---

## 🏗️ Architecture

### Technology Stack

**Backend**
- **NestJS** - Enterprise Node.js framework
- **TypeScript** - Type-safe development
- **Prisma ORM** - Type-safe database access
- **GraphQL** (Apollo) - Flexible API queries
- **REST API** - Traditional endpoints
- **WebSocket** - Real-time updates
- **Redis** - Caching & pub/sub
- **Bull** - Job queues for async processing

**Frontend**
- **Next.js 14** - React framework with App Router
- **TypeScript** - Type safety
- **Tailwind CSS** - Utility-first styling
- **React Query** - Server state management
- **Recharts/Visx** - Data visualization
- **Radix UI** - Accessible components
- **Framer Motion** - Animations

**Mobile**
- **PWA** - Progressive Web App
- **Workbox** - Service worker & offline caching
- **React** - Component library
- **IndexedDB** - Local data storage

**Infrastructure**
- **PostgreSQL** - Primary database
- **Redis** - Caching & real-time
- **Kafka** (optional) - Event streaming
- **Docker** - Containerization
- **GitHub Actions** - CI/CD

### System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                      Client Layer                            │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │ OCC Desktop  │  │  Crew Mobile │  │ Admin Portal │      │
│  │  (Next.js)   │  │    (PWA)     │  │  (Next.js)   │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└───────────────────────────┬─────────────────────────────────┘
                            │
┌───────────────────────────┴─────────────────────────────────┐
│                    API Gateway / Load Balancer               │
└───────────────────────────┬─────────────────────────────────┘
                            │
┌───────────────────────────┴─────────────────────────────────┐
│                   Application Layer (NestJS)                 │
│  ┌─────────────┐ ┌─────────────┐ ┌──────────────┐          │
│  │  Flight Ops │ │ Crew & CMS  │ │  Legality    │          │
│  │   Module    │ │   Module    │ │   Engine     │          │
│  └─────────────┘ └─────────────┘ └──────────────┘          │
│  ┌─────────────┐ ┌─────────────┐ ┌──────────────┐          │
│  │ Disruption  │ │ Integration │ │ Notification │          │
│  │  Recovery   │ │   Adapters  │ │   Service    │          │
│  └─────────────┘ └─────────────┘ └──────────────┘          │
└───────────────────────────┬─────────────────────────────────┘
                            │
┌───────────────────────────┴─────────────────────────────────┐
│                     Data Layer                               │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │  PostgreSQL  │  │    Redis     │  │   Kafka      │      │
│  │  (Primary)   │  │ (Cache/RT)   │  │  (Events)    │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└───────────────────────────┬─────────────────────────────────┘
                            │
┌───────────────────────────┴─────────────────────────────────┐
│                External Integrations                         │
│  AODB │ ACARS │ DCS │ BRS │ Weather │ ATC │ Crew Tracking  │
└─────────────────────────────────────────────────────────────┘
```

---

## 🎨 Design System

### Figma Prototype

Access the complete design system and interactive prototypes:

**Figma File:** [View Prototype](./design/OCC-CMS-Figma-Prototype.md)

**Included:**
- Complete component library
- Desktop OCC dashboard (1920×1080, 1440×900)
- Tablet views (1024×768)
- Mobile crew app (375×812, 390×844)
- Interactive flows:
  - Recovery workflow
  - Crew swap approval
  - Pairing assignment
  - Alert escalation
- Motion specifications (80-160ms transitions)
- Dark mode variants
- Accessibility annotations

### Design Principles

1. **Dense but Calm** - Maximize information density while maintaining visual hierarchy
2. **Operational Clarity** - Critical information always visible, color-coded by severity
3. **Keyboard-First** - All actions accessible via keyboard shortcuts
4. **Responsive Motion** - Subtle 80-160ms transitions, respects prefers-reduced-motion
5. **Accessible by Default** - WCAG AA compliance, screen reader optimized

### Color System

```css
/* Light Mode */
--background: 0 0% 100%;
--foreground: 222.2 84% 4.9%;
--primary: 221.2 83.2% 53.3%;
--primary-foreground: 210 40% 98%;

/* Operational Status */
--status-on-time: 142 76% 36%;
--status-delayed: 38 92% 50%;
--status-critical: 0 84% 60%;
--status-cancelled: 0 0% 45%;

/* Dark Mode */
--background-dark: 222.2 84% 4.9%;
--foreground-dark: 210 40% 98%;
```

---

## 📱 Core Modules

### 1. OCC - Flight Operations Control

**Features:**
- Real-time flight monitoring (WebSocket updates)
- Interactive Gantt timeline with drag-drop
- Multi-base, multi-fleet filtering
- Automated delay alerts & escalation
- Fuel, load, and turn-time warnings
- Audit trail for all actions

**Key Components:**
- `FlightTimeline` - Gantt chart with zoom levels
- `OperationsBoard` - Graphical flight board
- `FlightDetail` - Context pane with full flight info
- `AlertsPanel` - Prioritized alerts with acknowledge
- `ActionModal` - Delay, cancel, reroute actions

**API Endpoints:**
```
GET    /api/flights
POST   /api/flights/:id/action
GET    /api/flights/:id/timeline
POST   /api/flights/:id/alerts/acknowledge
```

### 2. Crew Management System (CMS)

**Features:**
- Complete crew database with qualifications
- Automated pairing generation with constraints
- Roster assignment with legality checks
- Crew swap & trade workflows
- Reserve & standby management
- Training matrix with expiry tracking

**Key Components:**
- `CrewRoster` - Grid with inline editing
- `PairingGenerator` - Constraint-based algorithm
- `LegalityChecker` - Real-time rule validation
- `SwapModal` - Request, approve, notify flow
- `QualificationsMatrix` - Training tracker

**API Endpoints:**
```
GET    /api/crew
POST   /api/crew
GET    /api/crew/:id/qualifications
POST   /api/pairings/generate
POST   /api/roster/assign
POST   /api/roster/swap
GET    /api/legal/check
```

### 3. Disruption & Recovery

**Features:**
- Incident case management
- Multi-step recovery planning
- Automated crew re-rostering
- Cost impact analysis
- Cross-system coordination (DCS, BRS)

**Key Components:**
- `RecoveryPlanner` - Suggest and execute recovery plans
- `ImpactAnalysis` - Cost, PAX, crew impact matrix
- `IncidentTimeline` - Event history

**API Endpoints:**
```
POST   /api/incidents
GET    /api/incidents/:id
POST   /api/recovery/plan
POST   /api/recovery/execute
```

### 4. Mobile Crew App

**Features:**
- Offline-first roster viewing
- Push notifications
- Roster acceptance/decline
- Document downloads (licenses, manuals)
- Duty log submission
- E-signature for acknowledgments

**Key Pages:**
- `/roster` - Monthly/weekly calendar
- `/pairing/:id` - Detailed pairing view
- `/notifications` - Alert center
- `/documents` - Download hub
- `/profile` - Crew info & settings

---

## 🔐 Security & Compliance

### Authentication & Authorization

- **JWT-based authentication** with refresh tokens
- **Role-Based Access Control (RBAC)**
  - `OCC_CONTROLLER` - Full ops control
  - `CREW_SCHEDULER` - Roster management
  - `CREW_MEMBER` - Read roster, submit logs
  - `SAFETY_OFFICER` - Compliance monitoring
  - `MANAGER` - Reports & analytics
  - `AUDITOR` - Read-only audit access
- **2FA** for privileged users (TOTP)
- **Session management** with Redis

### Data Protection

- **Encryption at rest** (AES-256)
- **TLS 1.3** for all communications
- **PII masking** in logs
- **GDPR compliance** - data export, right to deletion
- **Audit logging** - All actions logged with user/timestamp

### Security Checklist

- [ ] Environment variables secured (no commits)
- [ ] Database connections use SSL
- [ ] API rate limiting enabled
- [ ] CORS configured for production domains
- [ ] Content Security Policy headers
- [ ] SQL injection protection (Prisma ORM)
- [ ] XSS protection (CSP + sanitization)
- [ ] CSRF tokens for state-changing operations
- [ ] Dependency vulnerability scanning (npm audit)
- [ ] Regular security updates
- [ ] Penetration testing completed
- [ ] Incident response plan documented

---

## 🧪 Testing

### Run Tests

```bash
# Backend unit tests
npm run test:backend

# Frontend component tests
npm run test:frontend

# E2E tests
npm run test:e2e

# Coverage report
npm run test:coverage
```

### Test Coverage Targets

- **Backend Services:** ≥60% coverage
- **Frontend Components:** Core flows tested
- **API Integration:** All endpoints
- **Legality Engine:** 100% rule coverage

### Manual QA Checklist

See [QA_CHECKLIST.md](./docs/QA_CHECKLIST.md) for 30 detailed test cases covering:
- Flight operations
- Crew rostering
- Legality checks
- Recovery workflows
- Notifications
- Mobile app offline mode

---

## 📈 Performance Targets

| Metric | Target | Measurement |
|--------|--------|-------------|
| OCC Initial Load (LCP) | ≤1.5s | Lighthouse |
| Real-time Update Latency | ≤2s | WebSocket ping |
| API Response Time (P95) | ≤200ms | APM |
| Database Query Time | ≤50ms | Slow query log |
| Concurrent Users | 1000+ | Load testing |
| Mobile Offline Load | ≤800ms | Lighthouse (PWA) |

---

## 🚢 Deployment

### Vercel + Railway (Recommended)

**Frontend & Mobile (Vercel):**
```bash
# Install Vercel CLI
npm i -g vercel

# Deploy frontend
cd frontend
vercel --prod

# Deploy mobile
cd mobile
vercel --prod
```

**Backend (Railway):**
```bash
# Install Railway CLI
npm i -g @railway/cli

# Deploy backend
cd backend
railway up
```

### Docker Deployment

```bash
# Build images
docker-compose build

# Start all services
docker-compose up -d

# View logs
docker-compose logs -f
```

### Kubernetes (Production)

See [deployment/kubernetes/](./deployment/kubernetes/) for:
- Deployment manifests
- Service definitions
- Ingress configuration
- HPA (Horizontal Pod Autoscaling)
- ConfigMaps & Secrets

---

## 📊 Monitoring & Observability

### Sentry Integration

```typescript
// Backend
Sentry.init({
  dsn: process.env.SENTRY_DSN,
  environment: process.env.NODE_ENV,
  tracesSampleRate: 0.1,
});

// Frontend
Sentry.init({
  dsn: process.env.NEXT_PUBLIC_SENTRY_DSN,
  integrations: [new BrowserTracing()],
  tracesSampleRate: 0.1,
});
```

### Prometheus Metrics

Exposed at `/metrics`:
- Request duration
- Error rates
- Database connection pool
- Cache hit rates
- WebSocket connections

### Logging

Structured JSON logging with correlation IDs:
```json
{
  "timestamp": "2025-11-16T10:30:00Z",
  "level": "info",
  "correlationId": "abc123",
  "userId": "crew-456",
  "action": "roster.assign",
  "pairingId": "P-789",
  "duration": 145
}
```

---

## 🔄 Integration Guides

### AODB Integration

```typescript
// backend/src/modules/integrations/aodb/aodb.service.ts
async syncFlights() {
  const flights = await this.aodbClient.getFlights({
    from: new Date(),
    to: addDays(new Date(), 1),
  });

  for (const flight of flights) {
    await this.flightsService.upsert({
      flightNo: flight.flightNumber,
      origin: flight.departure.airport,
      dest: flight.arrival.airport,
      scheduledDep: flight.departure.scheduled,
      scheduledArr: flight.arrival.scheduled,
      status: this.mapStatus(flight.status),
    });
  }
}
```

### ACARS Feed

```typescript
// WebSocket connection to ACARS feed
const acarsClient = new AcarsClient(process.env.ACARS_FEED_URL);

acarsClient.on('position', (data) => {
  flightTrackingService.updatePosition({
    flightId: data.flightId,
    latitude: data.lat,
    longitude: data.lon,
    altitude: data.altitude,
    timestamp: data.timestamp,
  });
});
```

### DCS Integration

```typescript
// Fetch passenger counts for weight calculations
const passengers = await dcsClient.getPassengerCount(flightId);
await flightsService.update(flightId, {
  paxCount: passengers.total,
  paxBoarded: passengers.boarded,
});
```

---

## 📖 API Documentation

### OpenAPI Specification

Full API documentation: [docs/api/openapi.yaml](./docs/api/openapi.yaml)

Interactive Swagger UI: `http://localhost:3001/api/docs`

### Sample API Calls

**Get Flight List:**
```bash
curl -X GET 'http://localhost:3001/api/flights?base=LAX&status=DELAYED' \
  -H 'Authorization: Bearer YOUR_JWT_TOKEN'
```

**Assign Pairing:**
```bash
curl -X POST 'http://localhost:3001/api/roster/assign' \
  -H 'Authorization: Bearer YOUR_JWT_TOKEN' \
  -H 'Content-Type: application/json' \
  -d '{
    "pairingId": "P-12345",
    "crewId": "C-67890",
    "checkLegality": true
  }'
```

**Request Crew Swap:**
```bash
curl -X POST 'http://localhost:3001/api/roster/swap' \
  -H 'Authorization: Bearer YOUR_JWT_TOKEN' \
  -H 'Content-Type: application/json' \
  -d '{
    "fromCrewId": "C-111",
    "toCrewId": "C-222",
    "pairingId": "P-333",
    "reason": "Personal request",
    "requiresApproval": true
  }'
```

---

## 🎓 Demo Walkthrough

### Scenario: Flight Delay Recovery

This walkthrough demonstrates the complete recovery flow when a flight is delayed.

**1. Generate Pairing**
```bash
npm run demo:pairing-generation
```
Creates 3-day pairing for crew member with LAX-SFO-SEA-LAX rotation.

**2. Assign to Crew**
```bash
npm run demo:assign-pairing
```
Assigns pairing to Captain John Smith, runs legality checks (FDP, rest).

**3. Simulate Flight Delay**
```bash
npm run demo:delay-flight
```
Flight LAX-SFO delayed 3 hours due to maintenance. System:
- Updates flight status
- Triggers alert to OCC
- Checks downstream impacts (crew legality, connections)

**4. Run Recovery Planner**
```bash
npm run demo:recovery-plan
```
System suggests 3 recovery options:
1. Delay all subsequent flights (crew still legal)
2. Swap crew with reserve (cost: $800)
3. Cancel positioning flight (cost: $2400)

**5. Execute Recovery**
```bash
npm run demo:execute-recovery
```
OCC selects Option 1, system:
- Updates all affected flights
- Re-validates crew legality
- Notifies crew via push notification
- Logs audit trail

**6. Crew Notification**
```bash
npm run demo:crew-notification
```
Crew receives push notification with updated roster, acknowledges on mobile app.

**View Demo:**
```bash
npm run demo:full
```

---

## 🌍 Internationalization

### Supported Languages

- **English** (en) - Primary
- **Arabic** (ar) - Modern Standard Arabic

### Adding Translations

Edit locale files:
```
frontend/locales/en.json
frontend/locales/ar.json
mobile/locales/en.json
mobile/locales/ar.json
```

Example:
```json
{
  "occ.flights.delayed": "Delayed",
  "occ.flights.onTime": "On Time",
  "crew.roster.accept": "Accept Pairing",
  "crew.roster.decline": "Decline Pairing"
}
```

### Timezone Handling

All times stored in UTC, displayed in base timezone:
```typescript
const displayTime = utcToZonedTime(flight.scheduledDep, base.timezone);
```

---

## 🤝 Contributing

### Development Workflow

1. Create feature branch: `git checkout -b feature/new-capability`
2. Make changes with tests
3. Run linter: `npm run lint`
4. Run tests: `npm test`
5. Commit with conventional commits: `feat: add crew swap approval`
6. Push and create PR

### Code Standards

- **TypeScript** strict mode
- **ESLint** + **Prettier** enforced
- **Conventional Commits**
- **100% test coverage** for critical paths (legality engine)

---

## 📞 Support & Documentation

### Documentation

- [Architecture Guide](./docs/architecture/README.md)
- [API Reference](./docs/api/README.md)
- [Deployment Guide](./docs/deployment/README.md)
- [User Guides](./docs/user-guides/README.md)
- [Legality Rules](./docs/legality-rules/README.md)

### Getting Help

- **GitHub Issues:** Report bugs and feature requests
- **Discussions:** Q&A and community support
- **Wiki:** Additional guides and tutorials

---

## 📄 License

MIT License - see [LICENSE](./LICENSE)

---

## 🙏 Acknowledgments

- Design inspired by Linear, Stripe, and Apple HIG
- Aviation domain knowledge from IATA, FAA, EASA standards
- Built with world-class open-source tools

---

## 🗺️ Roadmap

**Phase 1 (Current)** - Core OCC & CMS
- [x] Flight operations control
- [x] Crew rostering
- [x] Basic legality engine
- [x] Mobile crew app

**Phase 2 (Q2 2025)** - Advanced Features
- [ ] ML-based delay prediction
- [ ] Advanced pairing optimization (genetic algorithm)
- [ ] FRMS integration
- [ ] Historical playback & analytics

**Phase 3 (Q3 2025)** - Scale & AI
- [ ] Multi-airline support
- [ ] AI-powered recovery suggestions
- [ ] Predictive crew fatigue modeling
- [ ] Advanced cost optimization

---

**Built for aviation professionals, by aviation technology experts.**

For questions or enterprise support, contact: [occ-support@example.com](mailto:occ-support@example.com)

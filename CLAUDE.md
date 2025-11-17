# OCC-CMS Platform - Comprehensive Codebase Guide for AI Assistants

**Document Version:** 1.0  
**Last Updated:** November 17, 2025  
**Repository:** OCC-CMS (Operations Control Center & Crew Management System)

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [Technology Stack](#technology-stack)
3. [Directory Structure](#directory-structure)
4. [Backend Architecture (NestJS)](#backend-architecture-nestjs)
5. [Frontend Architecture (Next.js)](#frontend-architecture-nextjs)
6. [Database Schema](#database-schema)
7. [Key Modules & Components](#key-modules--components)
8. [Configuration Files](#configuration-files)
9. [Development Workflow](#development-workflow)
10. [API Patterns & Conventions](#api-patterns--conventions)

---

## Project Overview

OCC-CMS is an **enterprise-grade Operations Control Center & Crew Management System** designed for regional carriers operating 100-300 aircraft across multiple bases with international operations.

### Core Capabilities

- **Real-time Flight Operations Control** - Monitor, manage, and optimize day-of-operations
- **Crew Rostering & Legality** - Automated pairing generation with FAR/EASA compliance
- **Disruption & Recovery** - AI-assisted recovery planning with cost optimization
- **Fatigue Risk Management** - FRMS-compliant duty time tracking
- **Mobile Crew Portal** - Offline-capable PWA for crew roster management
- **Full Integration Suite** - AODB, ACARS, PSS, DCS, BRS, ATC feeds

### Project Stats

- **Backend:** NestJS with Prisma ORM
- **Frontend:** Next.js 14 with App Router, React Query, Tailwind CSS
- **Database:** PostgreSQL 15+ with advanced querying
- **Real-time:** WebSocket (Socket.io), Redis pub/sub
- **Testing:** Jest with unit tests and E2E capabilities

---

## Technology Stack

### Backend Stack

```
NestJS 10.2.10         - Enterprise Node.js framework
TypeScript 5.3         - Type-safe development
Prisma 5.7             - Type-safe database ORM
PostgreSQL 15+         - Primary database
Redis 7+               - Caching & real-time updates
Socket.io 4.6          - WebSocket communication
GraphQL (Apollo)       - Flexible API queries
Swagger/OpenAPI        - API documentation
Jest 29.7              - Testing framework
Passport 0.7           - Authentication
```

### Frontend Stack

```
Next.js 14.0.4         - React meta-framework with App Router
TypeScript 5.3         - Type safety
React 18.2             - UI library
Tailwind CSS 3.3.6     - Utility-first styling
React Query 5.14       - Server state management
Zod 3.22               - Schema validation
Zustand 4.4.7          - Client state management
Framer Motion 10.16    - Animations
Recharts 2.10.3        - Data visualization
Radix UI               - Accessible component primitives
```

### Infrastructure

```
Docker Compose         - Containerization
PostgreSQL 15          - Database (primary)
Redis 7                - Cache & message broker
Sentry 7.87            - Error tracking & monitoring
Node.js 20+            - Runtime
npm 10+                - Package manager
```

---

## Directory Structure

```
OCC/
├── backend/                           # NestJS Backend API
│   ├── src/
│   │   ├── main.ts                   # Application bootstrap
│   │   ├── app.module.ts             # Root module with all imports
│   │   ├── config/
│   │   │   ├── configuration.ts      # Environment config loader
│   │   │   └── validation.schema.ts  # Joi validation schema
│   │   ├── common/
│   │   │   ├── interceptors/
│   │   │   │   ├── logging.interceptor.ts      # Request/response logging
│   │   │   │   └── transform.interceptor.ts    # Response wrapping
│   │   │   └── prisma/
│   │   │       ├── prisma.module.ts            # Prisma module export
│   │   │       └── prisma.service.ts           # Prisma client wrapper
│   │   └── modules/                  # Feature modules
│   │       ├── flights/
│   │       │   ├── flights.module.ts            # Module definition
│   │       │   ├── flights.controller.ts        # REST endpoints
│   │       │   ├── flights.service.ts           # Business logic
│   │       │   ├── flight-tracking.service.ts  # Position tracking
│   │       │   ├── flight-events.gateway.ts    # WebSocket gateway
│   │       │   ├── flights.service.spec.ts     # Unit tests
│   │       │   └── dto/
│   │       │       ├── get-flights.dto.ts      # Query DTO
│   │       │       ├── flight-action.dto.ts    # Action DTO
│   │       │       └── update-flight-status.dto.ts
│   │       └── legality/
│   │           └── legality.service.ts         # Legality engine
│   ├── MODULES_SCAFFOLD.md           # Complete module reference
│   └── package.json
│
├── frontend/                          # Next.js Frontend
│   ├── src/
│   │   ├── app/                      # Next.js App Router
│   │   │   ├── layout.tsx            # Root layout
│   │   │   ├── page.tsx              # Home (redirects to /occ)
│   │   │   ├── providers.tsx         # React Query & Theme providers
│   │   │   ├── globals.css           # Global styles with Tailwind
│   │   │   └── occ/                  # OCC Dashboard routes
│   │   │       ├── page.tsx          # Main dashboard
│   │   │       ├── flights/page.tsx  # Flight list
│   │   │       ├── crew/page.tsx     # Crew management
│   │   │       ├── pairings/page.tsx # Pairing management
│   │   │       └── analytics/page.tsx # Analytics dashboard
│   │   ├── components/               # React components
│   │   │   ├── ui/                   # Base UI components (Radix + Tailwind)
│   │   │   │   ├── button.tsx
│   │   │   │   ├── dialog.tsx
│   │   │   │   ├── dropdown.tsx
│   │   │   │   ├── input.tsx
│   │   │   │   ├── select.tsx
│   │   │   │   ├── table.tsx
│   │   │   │   ├── toast.tsx
│   │   │   │   └── toaster.tsx
│   │   │   ├── occ/                  # OCC-specific components
│   │   │   │   ├── FlightTimeline.tsx       # Gantt timeline visualization
│   │   │   │   ├── FlightBoard.tsx          # Operations board
│   │   │   │   ├── FlightDetail.tsx         # Flight detail panel
│   │   │   │   ├── AlertsPanel.tsx          # Active alerts display
│   │   │   │   ├── ActionModal.tsx          # Flight action forms
│   │   │   │   └── LiveMap.tsx              # Flight tracking map
│   │   │   │   └── __tests__/
│   │   │   │       └── FlightTimeline.test.tsx
│   │   │   ├── crew/                 # Crew components
│   │   │   │   ├── CrewRosterGrid.tsx       # Roster grid view
│   │   │   │   ├── CrewProfile.tsx          # Crew profile card
│   │   │   │   ├── QualificationsMatrix.tsx # Training matrix
│   │   │   │   ├── SwapModal.tsx            # Swap request modal
│   │   │   │   └── AvailabilityCalendar.tsx # Availability view
│   │   │   ├── pairings/             # Pairing components
│   │   │   │   ├── PairingCard.tsx          # Pairing summary
│   │   │   │   ├── PairingGenerator.tsx     # Generation form
│   │   │   │   ├── LegalityChecker.tsx      # Legality display
│   │   │   │   └── CostEstimator.tsx        # Cost breakdown
│   │   │   ├── disruptions/          # Disruption components
│   │   │   │   ├── IncidentCard.tsx         # Incident summary
│   │   │   │   ├── RecoveryPlanner.tsx      # Recovery options
│   │   │   │   ├── ImpactAnalysis.tsx       # Impact matrix
│   │   │   │   └── TimelineView.tsx         # Event timeline
│   │   │   └── shared/               # Shared components
│   │   │       ├── Layout/
│   │   │       │   ├── Sidebar.tsx          # Main navigation
│   │   │       │   ├── Header.tsx           # Top bar
│   │   │       │   └── Footer.tsx
│   │   │       ├── DataTable.tsx            # Generic data table
│   │   │       ├── StatCard.tsx             # KPI card
│   │   │       ├── Chart.tsx                # Recharts wrapper
│   │   │       └── EmptyState.tsx           # Empty state UI
│   │   ├── lib/                      # Utilities & API
│   │   │   ├── api/                  # API client layer
│   │   │   │   ├── client.ts         # Axios instance with interceptors
│   │   │   │   ├── flights.ts        # Flights API methods
│   │   │   │   ├── crew.ts           # Crew API methods
│   │   │   │   ├── pairings.ts       # Pairings API methods
│   │   │   │   ├── roster.ts         # Roster API methods
│   │   │   │   ├── legality.ts       # Legality API methods
│   │   │   │   ├── disruptions.ts    # Disruptions API methods
│   │   │   │   └── auth.ts           # Auth API methods
│   │   │   ├── hooks/                # Custom React hooks
│   │   │   │   ├── useFlights.ts     # Flight queries
│   │   │   │   ├── useCrew.ts        # Crew queries
│   │   │   │   ├── usePairings.ts    # Pairing queries
│   │   │   │   ├── useRealtime.ts    # WebSocket connection hook
│   │   │   │   └── useAuth.ts        # Auth state hook
│   │   │   ├── utils/                # Utility functions
│   │   │   │   ├── cn.ts             # Tailwind class merger (clsx)
│   │   │   │   ├── date.ts           # Date formatting utilities
│   │   │   │   ├── format.ts         # Data formatting
│   │   │   │   └── validation.ts     # Form validation helpers
│   │   │   └── store/                # Zustand state stores
│   │   │       ├── authStore.ts      # Authentication state
│   │   │       ├── uiStore.ts        # UI state (modals, sidebars)
│   │   │       └── filterStore.ts    # Filter state
│   │   └── styles/
│   │       └── globals.css           # Tailwind directives & custom CSS
│   ├── public/                       # Static assets
│   │   ├── icons/
│   │   ├── images/
│   │   └── fonts/
│   ├── FRONTEND_ARCHITECTURE.md      # Detailed frontend docs
│   └── package.json
│
├── mobile/                            # React Native PWA (Crew App)
│   ├── src/
│   │   ├── pages/
│   │   ├── components/
│   │   └── offline/                  # Service worker & caching
│   └── package.json
│
├── database/                          # Database utilities & migrations
│   ├── schema.sql                    # PostgreSQL DDL (enums, tables, indexes)
│   ├── seeds/
│   │   ├── 01_seed_base_data.sql    # Airports, users, base data
│   │   ├── 02_seed_crew.sql          # Crew members & qualifications
│   │   └── 03_seed_flights_and_rules.sql # Flights, pairings, rules
│   └── package.json
│
├── docs/                             # Project documentation
│   ├── api/
│   │   ├── openapi.yaml             # OpenAPI specification
│   │   └── openapi.json
│   ├── architecture/                 # Architecture docs
│   ├── deployment/                   # Deployment guides
│   └── user-guides/                  # User documentation
│
├── design/                           # Figma prototypes & design assets
├── scripts/                          # Utility scripts
├── docker-compose.yml                # Docker Compose configuration
├── .env.example                      # Environment variables template
├── package.json                      # Root package.json
└── README.md                         # Project README
```

---

## Backend Architecture (NestJS)

### Application Entry Point

**File:** `/home/user/OCC/backend/src/main.ts`

Initializes the NestJS application with:
- Security middleware (Helmet, CORS)
- Global pipes for validation
- Global interceptors for logging & response transformation
- API versioning (v1)
- Swagger/OpenAPI documentation
- Sentry error tracking
- Request compression

**Key Configurations:**
- API prefix: `/api`
- Default version: `1` (URI versioning: `/api/v1/...`)
- Validation pipe with whitelist & transform
- Global interceptors for request logging and response wrapping

### Root Module

**File:** `/home/user/OCC/backend/src/app.module.ts`

Imports all feature modules:

```
ConfigModule          - Global environment configuration
CacheModule           - Redis caching (global)
EventEmitterModule    - Event-driven architecture
ScheduleModule        - Scheduled tasks
GraphQLModule         - Apollo GraphQL server
PrismaModule          - Database access layer
AuthModule            - Authentication & authorization
FlightsModule         - Flight operations
CrewModule            - Crew management
PairingsModule        - Pairing generation & rostering
RosterModule          - Roster assignments & swaps
LegalityModule        - Legal rule engine
DisruptionsModule     - Disruption & recovery planning
NotificationsModule   - Multi-channel notifications
IntegrationsModule    - External system adapters
AnalyticsModule       - KPIs & reporting
WebsocketModule       - Real-time updates
```

### Configuration Management

**File:** `/home/user/OCC/backend/src/config/configuration.ts`

Centralized configuration loader using NestJS `ConfigModule`:

```typescript
// Environment-based configuration structure
{
  node_env,           // development | production | test
  port,              // Backend port (default: 3001)
  database,          // PostgreSQL connection
  redis,             // Redis cache connection
  jwt,               // JWT secrets and expiry
  cors,              // CORS origins
  integrations,      // External APIs (AODB, ACARS, DCS, BRS)
  smtp,              // Email configuration
  sms,               // SMS/Twilio configuration
  push,              // Push notification configuration
  sentry,            // Error tracking
  features           // Feature flags (FRMS, auto-recovery, optimization)
}
```

**File:** `/home/user/OCC/backend/src/config/validation.schema.ts`

Joi validation schema ensuring all required environment variables are set.

### Common / Shared Infrastructure

#### Prisma Service

**File:** `/home/user/OCC/backend/src/common/prisma/prisma.service.ts`

Manages database connection and lifecycle:
- Extends PrismaClient
- Implements OnModuleInit & OnModuleDestroy
- Logs slow queries (>1000ms)
- Provides soft delete helper
- Error handling wrapper

**Usage Pattern:**
```typescript
constructor(private prisma: PrismaService) {}

async getFlights() {
  return this.prisma.flights.findMany({
    include: { origin: true, destination: true }
  });
}
```

#### Prisma Module

**File:** `/home/user/OCC/backend/src/common/prisma/prisma.module.ts`

Exports PrismaService as a global injectable.

#### Logging Interceptor

**File:** `/home/user/OCC/backend/src/common/interceptors/logging.interceptor.ts`

Logs all HTTP requests with:
- Method, path, query parameters
- Request/response timing
- Status codes
- User information (if authenticated)

#### Transform Interceptor

**File:** `/home/user/OCC/backend/src/common/interceptors/transform.interceptor.ts`

Wraps all API responses in a standard envelope:

```typescript
{
  data: <actual_response>,
  meta: {
    timestamp: ISO8601,
    correlationId?: string
  }
}
```

This provides consistent response format across all endpoints.

### Module Structure Pattern

All modules follow the same structure (exemplified by FlightsModule):

```
module/
├── {module}.module.ts      # NestJS module definition
├── {module}.controller.ts   # REST API endpoints
├── {module}.service.ts      # Business logic & database queries
├── {module}.gateway.ts      # WebSocket gateway (if real-time)
├── {module}.service.spec.ts # Unit tests
└── dto/
    ├── get-{entity}.dto.ts
    ├── create-{entity}.dto.ts
    ├── update-{entity}.dto.ts
    └── index.ts
```

### Flights Module (Reference Implementation)

**File:** `/home/user/OCC/backend/src/modules/flights/`

#### FlightsModule (`flights.module.ts`)
- Provides: FlightsService, FlightTrackingService
- Controllers: FlightsController
- Providers: FlightEventsGateway (WebSocket)

#### FlightsController (`flights.controller.ts`)

REST API endpoints (v1):

| Method | Endpoint | Purpose |
|--------|----------|---------|
| GET | `/flights` | List flights with filters (date, base, status) |
| GET | `/flights/:id` | Get flight details |
| GET | `/flights/:id/timeline` | Flight event timeline |
| GET | `/flights/:id/tracking` | Real-time position tracking |
| POST | `/flights/:id/action` | Apply action (delay, cancel, reroute) |
| PUT | `/flights/:id/status` | Update flight status |
| POST | `/flights/:id/alerts/acknowledge` | Acknowledge alerts |
| GET | `/flights/stats/summary` | Flight statistics |

**Key Features:**
- JWT authentication guard on all routes
- Role-based access control (RolesGuard)
- Swagger/OpenAPI documentation
- Comprehensive error responses

#### FlightsService (`flights.service.ts`)

Business logic and database operations:

**Key Methods:**
- `findAll(query)` - Query flights with pagination
- `findOne(id)` - Get single flight with relations
- `getTimeline(id)` - Compile flight event history
- `getTrackingData(id)` - Recent position updates
- `applyAction(id, action)` - Execute operational actions
- `delayFlight(id, minutes, reason)` - Delay logic
- `cancelFlight(id, reason)` - Cancellation logic
- `reassignAircraft(id, newAircraftId)` - Aircraft swap
- `rerouteFlight(id, newDestinationId)` - Flight diversion
- `updateStatus(id, status)` - Manual status update
- `getStats(date)` - Aggregate flight statistics

**Database Interactions:**
Uses Prisma for type-safe queries with includes:
- `flights` table (main entity)
- `airports` (origin/destination relations)
- `aircraft` (aircraft assignment)
- `incidents` (related disruptions)
- `flight_tracking` (position history)
- `audit_logs` (change tracking)

**Event Emitter Integration:**
Emits events for real-time updates:
- `flight.action.applied`
- `flight.status.updated`

These are consumed by:
- WebSocket gateway (real-time frontend updates)
- Notification service (crew/OCC alerts)
- Analytics aggregation

#### DTOs (Data Transfer Objects)

**GetFlightsDto** - Query parameters:
```typescript
from?: string         // Origin airport code
to?: string          // Destination airport code
status?: string      // Flight status filter
flightNo?: string    // Flight number search
date?: string        // Operating date (YYYY-MM-DD)
base?: string        // Base airport filter
limit?: number       // Default: 100
offset?: number      // Default: 0
```

**FlightActionDto** - Action payload:
```typescript
action: 'DELAY' | 'CANCEL' | 'REROUTE' | 'REASSIGN_AIRCRAFT'
delayMinutes?: number
delayReason?: string
reason?: string
notes?: string
newAircraftId?: number
newDestinationId?: number
```

#### FlightTrackingService

Manages real-time position updates from ACARS/ADS-B:
- Stores tracking points (lat, lon, altitude, heading)
- Queries recent updates
- Integrates with flight map visualization

#### FlightEventsGateway

WebSocket gateway using Socket.io:
- Namespace: `/events`
- Events: `flight.updated`, `flight.status.changed`
- Room-based subscriptions: `flight:{flightId}`

### Legality Module (Business Logic)

**File:** `/home/user/OCC/backend/src/modules/legality/legality.service.ts`

Implements aviation regulatory compliance checking:

**Key Responsibility:** Validate crew duty assignments against:
- FAA Flight Duty Period (FDP) limits
- EASA/ICAO rest requirements
- Duty time accumulation
- Flight time limits
- Consecutive duty day restrictions

Used by PairingsModule and RosterModule for pairing generation and assignment.

### Additional Planned Modules

Per `/home/user/OCC/backend/MODULES_SCAFFOLD.md`, these modules exist in app.module but need implementation:

1. **AuthModule** - JWT authentication, 2FA
2. **CrewModule** - Crew member CRUD, qualifications
3. **PairingsModule** - Pairing generation algorithm
4. **RosterModule** - Roster assignments & swaps
5. **DisruptionsModule** - Incident management & recovery planning
6. **NotificationsModule** - Email, SMS, push notifications
7. **IntegrationsModule** - AODB, ACARS, DCS, BRS adapters
8. **AnalyticsModule** - KPI dashboards & reporting
9. **WebsocketModule** - Real-time update gateway

Each module follows the same pattern as FlightsModule.

---

## Frontend Architecture (Next.js)

### Application Structure

**Framework:** Next.js 14 with App Router (not Pages Router)

### Root Layout

**File:** `/home/user/OCC/frontend/src/app/layout.tsx`

Defines HTML structure:
- Metadata (title, description, theme colors)
- Providers wrapper (React Query, Theme)
- Global Toaster component
- Font loading (Inter from Google Fonts)

### Home Page

**File:** `/home/user/OCC/frontend/src/app/page.tsx`

Simple redirect component that navigates to `/occ` (main dashboard) on mount.

### Providers Configuration

**File:** `/home/user/OCC/frontend/src/app/providers.tsx`

Sets up global providers:

```typescript
<QueryClientProvider>        // React Query for server state
  <ThemeProvider>           // Dark/light mode support
    {children}
    <ReactQueryDevtools />  // Dev tools (removed in production)
  </ThemeProvider>
</QueryClientProvider>
```

**React Query Config:**
- Stale time: 60 seconds
- No refetch on window focus
- Devtools enabled in dev

### Global Styles

**File:** `/home/user/OCC/frontend/src/app/globals.css`

- Tailwind directives
- Custom CSS variables for design system
- Dark mode support
- Animation utilities
- Accessibility helpers

### Component Architecture

#### UI Components (`/components/ui/`)

Base UI primitives using Radix UI + Tailwind:
- `button.tsx` - Button component with variants
- `dialog.tsx` - Modal dialog
- `dropdown.tsx` - Dropdown menu
- `input.tsx` - Form input
- `select.tsx` - Select dropdown
- `table.tsx` - Data table
- `toast.tsx` - Toast notification
- `toaster.tsx` - Toast container

Pattern: Combination of Radix UI (accessibility, behavior) + Tailwind CSS (styling)

#### OCC Components (`/components/occ/`)

**FlightTimeline.tsx** - Gantt chart visualization
- Groups flights by aircraft
- Drag-scroll timeline with zoom
- Color-coded by status (scheduled, delayed, departed, cancelled)
- Click to select flight for detail pane
- Real-time position indicator

**FlightBoard.tsx** - Operations board
- Grid view of all flights
- Sortable columns
- Inline status updates
- Alert indicators

**FlightDetail.tsx** - Context pane
- Flight info (route, aircraft, times)
- Crew assignments
- Action buttons (delay, cancel, reroute)
- Alert history
- Tracking map

**AlertsPanel.tsx** - Active alerts
- Prioritized by severity
- Acknowledge button per alert
- Auto-dismiss on resolution
- Sound/visual indicators for critical alerts

**ActionModal.tsx** - Action execution
- Forms for delay (minutes, reason)
- Cancellation (reason)
- Reroute (new destination)
- Aircraft reassignment

**LiveMap.tsx** - Flight tracking map
- Uses third-party map library (Mapbox or Leaflet)
- Real-time position updates via WebSocket
- Altitude, heading, speed indicators
- ETA countdown

#### Crew Components (`/components/crew/`)

**CrewRosterGrid.tsx** - High-performance grid
- React Table (TanStack Table) for columns/rows
- Nested pairing cells with status indicators
- 31 columns per month (crew ID + name + 31 days)
- Inline editing capabilities
- Legality status color coding

**CrewProfile.tsx** - Profile card
- Personal info
- Qualifications & expiry tracking
- Current pairing
- Contact information
- Photo/avatar

**QualificationsMatrix.tsx** - Training tracking
- Aircraft types qualified
- Route qualifications
- Special qualifications (international, specific airports)
- Expiry dates & recurrent due dates
- Recurrent training scheduler

**SwapModal.tsx** - Crew swap workflow
- From crew & to crew selection
- Pairing assignment
- Reason text field
- Legality pre-check
- Approval flow

**AvailabilityCalendar.tsx** - Crew availability view
- Monthly calendar
- Color-coded availability (available, assigned, on leave, sick)
- Filter by base, rank
- Legality indicators

#### Pairing Components (`/components/pairings/`)

**PairingCard.tsx** - Pairing summary card
- Pairing reference
- Base, rank, dates
- Number of legs
- Legality status indicator
- Cost estimate

**PairingGenerator.tsx** - Generation form
- Date range inputs
- Base selection
- Rank filter
- Algorithm parameters
- Generate button

**LegalityChecker.tsx** - Rule compliance display
- FDP hours vs limit
- Flight hours vs limit
- Rest hours vs requirement
- Violation list (if any)
- Status badge (LEGAL, WARNING, ILLEGAL)

**CostEstimator.tsx** - Cost breakdown
- Per-diem calculation
- Crew hourly rate
- Mileage/positioning costs
- Total cost estimate
- Currency selector

#### Shared Components (`/components/shared/`)

**Layout/Sidebar.tsx** - Main navigation sidebar
- Logo
- Navigation links (OCC, Crew, Pairings, Analytics)
- User menu (profile, settings, logout)
- Collapsible on mobile
- Active route highlight

**Layout/Header.tsx** - Top bar
- Date/time display
- Filter controls
- User info
- Notifications bell
- Settings

**DataTable.tsx** - Reusable generic data table
- Sortable columns
- Pagination
- Filtering
- Row selection
- Empty states

**StatCard.tsx** - KPI metric card
- Title, value, unit
- Trend indicator (↑/↓ with percentage)
- Optional icon
- Color variants (success, warning, error)

**Chart.tsx** - Recharts wrapper
- Line charts (OTP over time)
- Bar charts (delays by reason)
- Pie charts (crew utilization)
- Responsive sizing
- Tooltip with formatting

**EmptyState.tsx** - Empty state UI
- Icon
- Heading
- Description
- Optional action button

### API Client Layer

**File:** `/home/user/OCC/frontend/src/lib/api/client.ts`

Axios instance with interceptors:

```typescript
const client = axios.create({
  baseURL: process.env.NEXT_PUBLIC_API_URL,
  timeout: 30000
});

// Request: Add JWT token from localStorage
client.interceptors.request.use((config) => {
  const token = localStorage.getItem('access_token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

// Response: Handle 401 redirects
client.interceptors.response.use(
  (response) => response.data,
  (error) => {
    if (error.response?.status === 401) {
      window.location.href = '/auth/login';
    }
    return Promise.reject(error);
  }
);
```

#### API Modules

**`api/flights.ts`** - Flight API methods
```typescript
getFlights(params: GetFlightsParams)
getFlight(id: string)
applyAction(id: string, action: FlightActionDto)
updateStatus(id: string, status: string)
getTimeline(id: string)
getTracking(id: string)
```

**`api/crew.ts`** - Crew API methods
```typescript
getCrew(params)
getCrewMember(id: string)
createCrewMember(data)
updateCrewMember(id: string, data)
getQualifications(crewId: string)
```

**`api/pairings.ts`** - Pairing API methods
```typescript
getPairings(params)
generatePairings(params)
createPairing(data)
checkLegality(pairingId: string)
```

**`api/roster.ts`** - Roster API methods
```typescript
assign(pairingId: string, crewId: string)
requestSwap(data)
approveSaw(swapId: string)
getAssignments(params)
```

**`api/auth.ts`** - Auth API methods
```typescript
login(email: string, password: string)
logout()
refreshToken()
getCurrentUser()
```

### Custom Hooks

**`hooks/useFlights.ts`**
```typescript
useFlights(params)     // GET /flights - React Query
useFlightAction()      // POST /flights/:id/action - Mutation
useFlightUpdates(id)   // WebSocket subscription
```

Pattern: React Query useQuery/useMutation with automatic cache management.

**`hooks/useCrew.ts`**
```typescript
useCrew(params)        // GET /crew
useCrewMember(id)      // GET /crew/:id
useCrewUpdate(id)      // PUT /crew/:id - Mutation
```

**`hooks/useRealtime.ts`**
```typescript
useRealtime(event, callback)      // Subscribe to WebSocket event
useFlightUpdates(flightId)        // Specialized hook for flight updates
```

Example:
```typescript
const socket = useRealtime('flight.updated', (data) => {
  queryClient.invalidateQueries(['flights']);
});

useEffect(() => {
  socket?.emit('join-flight', flightId);
}, [flightId]);
```

**`hooks/useAuth.ts`**
```typescript
useAuth()              // Get current user & auth status
useLogin()             // Login mutation
useLogout()            // Logout mutation
```

### State Management

#### React Query (Server State)

Managed via React Query (TanStack Query):
- Caches API responses
- Automatic refetching
- Optimistic updates
- Background sync

**Usage:**
```typescript
const { data: flights, isLoading } = useQuery({
  queryKey: ['flights', params],
  queryFn: () => flightsApi.getFlights(params)
});
```

#### Zustand Stores (Client State)

**`store/authStore.ts`**
```typescript
useAuthStore()
  .user           // Current user object
  .login(email, password)
  .logout()
  .setUser(user)
```

**`store/uiStore.ts`**
```typescript
useUIStore()
  .modals         // Modal open/close state
  .sidebars       // Sidebar visibility
  .toggleModal(id)
  .openSidebar(name)
```

**`store/filterStore.ts`**
```typescript
useFilterStore()
  .filters        // Active filters
  .setFilter(key, value)
  .clearFilters()
```

### Utilities

**`lib/utils/cn.ts`** - Class name utility
```typescript
import { clsx } from 'clsx'
import { twMerge } from 'tailwind-merge'

export function cn(...inputs) {
  return twMerge(clsx(inputs))
}
```

**`lib/utils/date.ts`** - Date formatting
```typescript
formatDateTime(date)
formatDate(date)
formatTime(date)
getTimezoneLabel(tz)
toLocalTime(utcDate, timezone)
```

**`lib/utils/format.ts`** - Data formatting
```typescript
formatFlightStatus(status)
formatDuration(minutes)
formatCurrency(amount, currency)
formatFlightNumber(flightNo)
```

**`lib/utils/validation.ts`** - Form validation
```typescript
validateEmail(email)
validateFlightNumber(flightNo)
validateCrewMember(data)
```

### Testing

**File:** `/home/user/OCC/frontend/src/components/occ/__tests__/FlightTimeline.test.tsx`

Example test using React Testing Library + Jest:

```typescript
import { render, screen, fireEvent } from '@testing-library/react';
import { FlightTimeline } from '../FlightTimeline';

describe('FlightTimeline', () => {
  it('renders flight bars', () => {
    render(<FlightTimeline flights={mockFlights} />);
    expect(screen.getByText('RC1001')).toBeInTheDocument();
  });

  it('calls onSelectFlight when clicked', () => {
    const onSelect = jest.fn();
    render(<FlightTimeline flights={mockFlights} onSelectFlight={onSelect} />);
    fireEvent.click(screen.getByText('RC1001'));
    expect(onSelect).toHaveBeenCalledWith(mockFlights[0]);
  });
});
```

### Deployment Configuration

Environment variables in `.env.local`:
```env
NEXT_PUBLIC_API_URL=http://localhost:3001/api/v1
NEXT_PUBLIC_WS_URL=ws://localhost:3001
NEXT_PUBLIC_SENTRY_DSN=...
```

Build process:
```bash
npm run build      # Creates .next directory
npm start          # Starts production server on port 3000
```

---

## Database Schema

### Overview

PostgreSQL 15+ with advanced types and JSON support.

**File:** `/home/user/OCC/database/schema.sql`

### Enums (PostgreSQL Types)

```sql
flight_status         -- SCHEDULED, BOARDING, DEPARTED, AIRBORNE, LANDED, 
                      --ARRIVED, DELAYED, CANCELLED, DIVERTED, RETURNED

delay_reason          -- WEATHER, TECHNICAL, CREW, ATC, AIRPORT, 
                      -- PASSENGER, OPERATIONAL, SECURITY, UNKNOWN

crew_rank             -- CAPTAIN, FIRST_OFFICER, SECOND_OFFICER, 
                      -- PURSER, FLIGHT_ATTENDANT, RELIEF_PILOT

crew_status           -- ACTIVE, ON_LEAVE, SICK, TRAINING, SUSPENDED, INACTIVE

pairing_status        -- DRAFT, PUBLISHED, ASSIGNED, CONFIRMED, 
                      -- IN_PROGRESS, COMPLETED, CANCELLED

legality_status       -- LEGAL, ILLEGAL, WARNING, NEEDS_APPROVAL

duty_event_type       -- REPORT, BRIEF, DEPARTURE, ARRIVAL, 
                      -- DEBRIEF, RELEASE, REST_START, REST_END

incident_severity     -- LOW, MEDIUM, HIGH, CRITICAL

incident_status       -- OPEN, IN_PROGRESS, RESOLVED, CLOSED

notification_channel  -- EMAIL, SMS, PUSH, IN_APP

notification_status   -- PENDING, SENT, DELIVERED, READ, FAILED

user_role             -- OCC_CONTROLLER, CREW_SCHEDULER, CREW_MEMBER, 
                      -- SAFETY_OFFICER, MANAGER, AUDITOR, ADMIN
```

### Core Tables

#### Users Table
```sql
id (UUID, PK)
email (VARCHAR, UNIQUE)
password_hash (VARCHAR)
role (user_role enum)
first_name, last_name
phone
is_active (BOOLEAN)
two_factor_enabled (BOOLEAN)
two_factor_secret (VARCHAR)
last_login_at (TIMESTAMPTZ)
created_at, updated_at (TIMESTAMPTZ)
```

#### Airports Table
```sql
id (SERIAL, PK)
iata_code (VARCHAR, UNIQUE) -- LAX, SFO, JFK
icao_code (VARCHAR, UNIQUE) -- KLAX, KSFO, KJFK
name (VARCHAR)
city, country
timezone (VARCHAR)
latitude, longitude (DECIMAL)
elevation_ft (INTEGER)
is_international (BOOLEAN)
created_at, updated_at (TIMESTAMPTZ)

Indexes: iata_code, icao_code
```

#### Aircraft Table
```sql
id (SERIAL, PK)
registration (VARCHAR, UNIQUE) -- N12345 (FAA), D-ABCD (EASA)
aircraft_type (VARCHAR) -- A320, B737-800
manufacturer, model
seats_total, seats_business, seats_economy
max_range_nm (INTEGER)
base_airport_id (FK → airports)
status (VARCHAR) -- ACTIVE, MAINTENANCE, GROUNDED
last_maintenance, next_maintenance (TIMESTAMPTZ)
created_at, updated_at (TIMESTAMPTZ)

Indexes: base_airport_id, status
```

#### Flights Table
```sql
id (UUID, PK)
flight_no (VARCHAR) -- RC1001, RC1002
carrier_code (VARCHAR) -- RCC (Ravn Code)
suffix (VARCHAR)
aircraft_id (FK → aircraft)
origin_id (FK → airports, NOT NULL)
destination_id (FK → airports, NOT NULL)

-- Scheduled times (UTC)
scheduled_departure_utc (TIMESTAMPTZ, NOT NULL)
scheduled_arrival_utc (TIMESTAMPTZ, NOT NULL)
scheduled_departure_local (TIMESTAMPTZ)
scheduled_arrival_local (TIMESTAMPTZ)

-- Actual times
estimated_departure_utc (TIMESTAMPTZ)
estimated_arrival_utc (TIMESTAMPTZ)
actual_departure_utc (TIMESTAMPTZ)
actual_arrival_utc (TIMESTAMPTZ)

-- Operational data
status (flight_status enum)
delay_minutes (INTEGER)
delay_reason (delay_reason enum)
delay_notes (TEXT)

-- Flight data
block_time_minutes (INTEGER) -- scheduled
flight_time_minutes (INTEGER) -- actual
gate, terminal (VARCHAR)

-- Passenger & cargo
pax_capacity (INTEGER)
pax_booked (INTEGER)
pax_boarded (INTEGER)
cargo_kg (DECIMAL)

-- Fuel
fuel_planned_kg (DECIMAL)
fuel_actual_kg (DECIMAL)

-- Metadata
is_international (BOOLEAN)
operating_date (DATE, NOT NULL)
created_at, updated_at (TIMESTAMPTZ)

Constraints: UNIQUE (flight_no, operating_date)
Indexes: status, operating_date, departure, origin, destination
```

#### Flight Tracking Table
```sql
id (SERIAL, PK)
flight_id (UUID, FK → flights, ON DELETE CASCADE)
timestamp (TIMESTAMPTZ, NOT NULL)
latitude, longitude (DECIMAL) -- WGS84
altitude_ft (INTEGER)
ground_speed_kts (INTEGER)
heading (DECIMAL) -- degrees 0-360
vertical_speed_fpm (INTEGER)
source (VARCHAR) -- ACARS, ADSB, ASDI
created_at (TIMESTAMPTZ)

Indexes: (flight_id, timestamp DESC) for latest position queries
```

#### Crews Table
```sql
id (UUID, PK)
employee_id (VARCHAR, UNIQUE) -- EMP12345
user_id (FK → users)

-- Personal
first_name, last_name
date_of_birth (DATE)
nationality (VARCHAR)

-- Contact
email, phone_primary, phone_secondary
address (TEXT)

-- Employment
hire_date (DATE)
base_airport_id (FK → airports, NOT NULL)
rank (crew_rank enum, NOT NULL)
status (crew_status enum)
seniority_number (INTEGER)

-- Qualifications (JSON for flexibility)
qualifications (JSONB)
-- Example: {"aircraft": ["A320", "A321"], "international": true}

-- Licenses
license_number, license_country
license_expiry, medical_expiry, passport_expiry (DATE)

-- Financials
hourly_rate (DECIMAL)
currency (VARCHAR)
bank_account (VARCHAR)

created_at, updated_at (TIMESTAMPTZ)

Indexes: base_airport_id, rank, status, qualifications (GIN)
```

#### Crew Qualifications Table
```sql
id (SERIAL, PK)
crew_id (UUID, FK → crews, ON DELETE CASCADE)
qualification_type (VARCHAR) -- AIRCRAFT_TYPE, AIRPORT, ROUTE, SPECIAL
qualification_code (VARCHAR) -- A320, LHR, ETOPS
qualified_date, expiry_date, next_recurrent_date (DATE)
recurrent_required (BOOLEAN)
notes (TEXT)
created_at, updated_at (TIMESTAMPTZ)

Indexes: crew_id, expiry_date
```

#### Pairings Table
```sql
id (UUID, PK)
pairing_ref (VARCHAR, UNIQUE) -- LAX-301-A
base_airport_id (FK → airports, NOT NULL)
rank (crew_rank, NOT NULL)

-- Timing
duty_start_utc, duty_end_utc (TIMESTAMPTZ, NOT NULL)
report_time_utc, release_time_utc (TIMESTAMPTZ, NOT NULL)

-- Legs (JSON array of flights)
legs (JSONB, NOT NULL)
-- Example: [{"flight_id": "...", "duty_start": "...", "duty_end": "..."}, ...]

-- Legality
legality_status (legality_status enum)
fdp_hours, flight_hours, duty_hours, rest_hours (DECIMAL)
violations (JSONB) -- Array of violation codes

-- Costing
cost_estimate (DECIMAL)
currency (VARCHAR)

-- Status
status (pairing_status enum)
published_at (TIMESTAMPTZ)

created_at, updated_at (TIMESTAMPTZ)

Indexes: base_airport_id, rank, status, duty_start_utc
```

#### Roster Assignments Table
```sql
id (UUID, PK)
pairing_id (UUID, FK → pairings, ON DELETE CASCADE)
crew_id (UUID, FK → crews, ON DELETE CASCADE)

-- Assignment
assigned_at (TIMESTAMPTZ)
assigned_by (UUID, FK → users)

-- Acceptance
status (VARCHAR) -- PENDING, ACCEPTED, DECLINED, FORCED
accepted_at, declined_at (TIMESTAMPTZ)
decline_reason (TEXT)

-- Legality check result
legality_check_result (JSONB)

created_at, updated_at (TIMESTAMPTZ)

Constraints: UNIQUE (pairing_id, crew_id)
Indexes: pairing_id, crew_id, status
```

#### Duty Logs Table
```sql
id (UUID, PK)
pairing_id (UUID, FK → pairings)
crew_id (UUID, FK → crews, NOT NULL)
flight_id (UUID, FK → flights)

event_type (duty_event_type enum, NOT NULL)
timestamp (TIMESTAMPTZ, NOT NULL)
timezone (VARCHAR)

-- Location
airport_id (FK → airports)
latitude, longitude (DECIMAL)

-- Additional
notes (TEXT)
signature (TEXT) -- Base64 encoded
metadata (JSONB)

created_at (TIMESTAMPTZ)

Indexes: (crew_id, timestamp DESC), pairing_id, flight_id
```

#### Legal Rules Table
```sql
id (SERIAL, PK)
rule_code (VARCHAR, UNIQUE) -- FAA_FDP_LIMIT, EASA_REST_MINIMUM
rule_category (VARCHAR) -- FDP, FLIGHT_TIME, DUTY_TIME, REST
description (TEXT)

-- Parameters (JSON)
parameters (JSONB)
-- Example: {"max_fdp_hours": 14, "min_rest_hours": 12}

-- Applicability
applicable_ranks (crew_rank[]) -- CAPTAIN, FIRST_OFFICER
applicable_bases (INTEGER[]) -- Airport IDs
is_international (BOOLEAN)

-- Regulatory
regulatory_body (VARCHAR) -- FAA, EASA, ICAO
regulation_reference (VARCHAR)

is_active (BOOLEAN)
effective_date, expiry_date (DATE)
created_at, updated_at (TIMESTAMPTZ)
```

#### Incidents Table
```sql
id (UUID, PK)
incident_ref (VARCHAR, UNIQUE) -- INC-20251116-001
flight_id (UUID, FK → flights)
type (VARCHAR) -- DELAY, CANCELLATION, DIVERSION, MECHANICAL, etc.
severity (incident_severity enum)
title (VARCHAR)
description (TEXT)
status (incident_status enum)
created_at, updated_at (TIMESTAMPTZ)

Indexes: flight_id, status, severity
```

#### Notifications Table
```sql
id (UUID, PK)
user_id (UUID, FK → users)
title, body (VARCHAR, TEXT)
channel (notification_channel enum)
status (notification_status enum)
sent_at, delivered_at, read_at (TIMESTAMPTZ)
created_at (TIMESTAMPTZ)

Indexes: user_id, status
```

#### Audit Logs Table
```sql
id (UUID, PK)
user_id (UUID, FK → users)
resource_type (VARCHAR) -- flight, crew, pairing, etc.
resource_id (VARCHAR)
action (VARCHAR) -- CREATE, UPDATE, DELETE, ACTION
changes (JSONB) -- {"field": "status", "old": "SCHEDULED", "new": "DELAYED"}
created_at (TIMESTAMPTZ)

Indexes: resource_type, resource_id, created_at
```

### Extensions Used

```sql
uuid-ossp      -- UUID generation
pgcrypto       -- Encryption functions
pg_trgm        -- Fuzzy text search (for crew search)
```

---

## Key Modules & Components

### Backend Modules Overview

| Module | Purpose | Status | Key Services |
|--------|---------|--------|--------------|
| Flights | Flight operations | ✅ Implemented | FlightsService, FlightTrackingService |
| Legality | Compliance checking | ✅ Implemented | LegalityService |
| Auth | Authentication & authorization | 🔶 Scaffolded | AuthService, JwtAuthGuard |
| Crew | Crew management | 🔶 Scaffolded | CrewService |
| Pairings | Pairing generation | 🔶 Scaffolded | PairingsService |
| Roster | Roster assignments | 🔶 Scaffolded | RosterService |
| Disruptions | Recovery planning | 🔶 Scaffolded | DisruptionsService |
| Notifications | Multi-channel notifications | 🔶 Scaffolded | NotificationsService |
| Integrations | External system adapters | 🔶 Scaffolded | AodbService, AcarsService, DcsService |
| Analytics | Reporting & analytics | 🔶 Scaffolded | AnalyticsService |
| Websocket | Real-time updates | 🔶 Scaffolded | EventsGateway |

### Frontend Components Overview

| Category | Components | Status |
|----------|-----------|--------|
| OCC | FlightTimeline, FlightBoard, FlightDetail, AlertsPanel, ActionModal, LiveMap | 🔶 Started |
| Crew | CrewRosterGrid, CrewProfile, QualificationsMatrix, SwapModal, AvailabilityCalendar | 🔶 Started |
| Pairings | PairingCard, PairingGenerator, LegalityChecker, CostEstimator | 🔶 Started |
| Disruptions | IncidentCard, RecoveryPlanner, ImpactAnalysis, TimelineView | 🔶 Started |
| UI | Button, Dialog, Dropdown, Input, Select, Table, Toast | ✅ Configured |
| Shared | Sidebar, Header, DataTable, StatCard, Chart, EmptyState | 🔶 Started |

---

## Configuration Files

### Backend Configuration Files

**`backend/package.json`**
- Dependencies: NestJS, Prisma, GraphQL, Redis, etc.
- Dev dependencies: Jest, TypeScript, ESLint, Prettier
- Scripts for build, start, lint, test, Prisma migrations

**Root `package.json`**
- Monorepo management (backend, frontend, mobile, database packages)
- Workspace scripts
- Shared dependencies

### Frontend Configuration Files

**`frontend/package.json`**
- Dependencies: Next.js, React, React Query, Tailwind, etc.
- Dev dependencies: Jest, TypeScript, Prettier, autoprefixer

### Environment Variables

**`.env.example`** contains template for:
- Database (PostgreSQL connection)
- Redis (caching)
- JWT (authentication)
- External APIs (AODB, ACARS, DCS, BRS)
- Email (SMTP)
- SMS (Twilio)
- Push notifications (VAPID keys)
- Monitoring (Sentry)
- Feature flags

### Docker Configuration

**`docker-compose.yml`** - Multi-container setup:

Services:
1. **postgres** - PostgreSQL 15 database
   - Port: 5432
   - Init scripts: schema.sql + seed files
   - Volume: postgres_data

2. **redis** - Redis 7 cache
   - Port: 6379
   - Volume: redis_data
   - Command: redis-server with appendonly

3. **backend** - NestJS API
   - Port: 3001
   - Build: ./backend/Dockerfile
   - Dependencies: postgres, redis (health checks)
   - Volume mount: backend code with node_modules exclusion

4. **frontend** - Next.js web app
   - Port: 3000
   - Build: ./frontend/Dockerfile
   - Volume mount: frontend code

5. **mobile** - React PWA crew app
   - Port: 3002
   - Build: ./mobile/Dockerfile

All services connected to `occ-cms-network`.

### Project Configuration

**`README.md`** - Main project documentation
- Feature overview
- Tech stack details
- Quick start guide
- Architecture diagrams
- Integration guides
- Deployment instructions

**`backend/MODULES_SCAFFOLD.md`** - Backend module reference
- Complete module pattern
- All planned module specifications
- DTOs, service methods, endpoints
- Implementation guidance

**`frontend/FRONTEND_ARCHITECTURE.md`** - Frontend guide
- Component structure
- Design system
- API integration patterns
- Testing approach
- Performance optimizations

---

## Development Workflow

### Setup

```bash
# Clone repository
git clone <repo>
cd OCC

# Install all dependencies
npm install

# Copy environment template
cp .env.example .env
# Edit .env with local values

# Start Docker services
docker-compose up -d postgres redis

# Set up database
npm run db:setup
npm run db:migrate
npm run db:seed

# Start development servers
npm run dev
```

### Development Servers

```bash
# Backend (with watch mode)
cd backend && npm run start:dev      # Port 3001

# Frontend (with hot reload)
cd frontend && npm run dev           # Port 3000

# Mobile PWA
cd mobile && npm run dev             # Port 3002
```

### Common Tasks

```bash
# Run tests
npm run test:backend
npm run test:frontend
npm run test:e2e

# Linting
npm run lint:backend
npm run lint:frontend

# Format code
npm run format

# Database operations
npm run db:migrate
npm run db:migrate:dev
npm run db:seed
npm run prisma:studio     # Prisma data browser

# Build for production
cd backend && npm run build
cd frontend && npm run build
```

### Git Workflow

```bash
# Feature branch
git checkout -b feature/flight-actions

# Commit with conventional commits
git commit -m "feat: add delay flight action"

# Push and create PR
git push origin feature/flight-actions
```

### Code Standards

- **TypeScript** strict mode
- **ESLint** + **Prettier** enforced
- **Conventional Commits**
- **100% coverage** for critical paths (legality engine)

---

## API Patterns & Conventions

### REST API Conventions

**Base URL:** `http://localhost:3001/api/v1`

**Response Format (with TransformInterceptor):**
```json
{
  "data": {
    "id": "flight-123",
    "flight_no": "RC1001",
    "status": "DELAYED"
  },
  "meta": {
    "timestamp": "2025-11-17T10:30:00.000Z",
    "correlationId": "req-abc123"
  }
}
```

**Error Format:**
```json
{
  "statusCode": 400,
  "message": "Invalid flight action",
  "error": "BadRequestException"
}
```

### REST Endpoint Patterns

```
GET    /api/v1/flights              # List with filters
GET    /api/v1/flights/:id          # Get one
POST   /api/v1/flights/:id/action   # Execute action
PUT    /api/v1/flights/:id/status   # Update status
```

### GraphQL (Optional)

Schema auto-generated from NestJS decorators, available at:
- Playground: `http://localhost:3001/graphql` (dev only)
- Schema file: `src/schema.gql`

### WebSocket Events

**Connection:** `io('http://localhost:3001/events')`

**Events Emitted:**
```
flight.updated        - Flight status or detail changed
flight.status.changed - Status specifically changed
roster.updated        - Crew roster assignment changed
incident.created      - New incident reported
```

**Rooms (for subscriptions):**
```
flight:{flightId}     - Subscribe to specific flight
crew:{crewId}         - Subscribe to crew roster
incident:{incidentId} - Subscribe to incident
```

### Authentication

**JWT Token Flow:**

```
1. POST /auth/login → { access_token, refresh_token }
2. Store tokens (localStorage)
3. Include in headers: Authorization: Bearer <access_token>
4. On 401: POST /auth/refresh → new tokens
```

**Guards:**
- `JwtAuthGuard` - Validates JWT
- `RolesGuard` - Checks user role

**Decorators:**
```typescript
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(UserRole.OCC_CONTROLLER, UserRole.MANAGER)
async applyFlightAction() { }
```

### Event Emitter Pattern

Services emit domain events:
```typescript
this.eventEmitter.emit('flight.action.applied', {
  flight_id: id,
  action: 'DELAY',
  timestamp: new Date()
});
```

Listeners (other services):
```typescript
@OnEvent('flight.action.applied')
async handleFlightAction(payload: any) {
  // Update cache, notify frontend, log audit
}
```

### Database Query Patterns

```typescript
// Include relations
const flight = await this.prisma.flights.findUnique({
  where: { id },
  include: {
    origin: true,
    destination: true,
    aircraft: true,
    incidents: { where: { status: 'OPEN' } }
  }
});

// Pagination
const [items, total] = await Promise.all([
  this.prisma.flights.findMany({ 
    skip: offset, 
    take: limit,
    orderBy: { scheduled_departure_utc: 'asc' }
  }),
  this.prisma.flights.count({ where })
]);

// Aggregation
const stats = await this.prisma.flights.groupBy({
  by: ['status'],
  _count: { status: true },
  _avg: { delay_minutes: true }
});
```

### Testing Patterns

**Unit Test:**
```typescript
describe('FlightsService', () => {
  let service: FlightsService;
  let prisma: PrismaService;

  beforeEach(async () => {
    const module = await Test.createTestingModule({
      providers: [
        FlightsService,
        { provide: PrismaService, useValue: mockPrisma }
      ]
    }).compile();
    
    service = module.get(FlightsService);
  });

  it('should find all flights', async () => {
    const result = await service.findAll({});
    expect(result.flights).toBeDefined();
  });
});
```

**Frontend Test:**
```typescript
describe('FlightTimeline', () => {
  it('renders flight bars', () => {
    render(<FlightTimeline flights={mockFlights} />);
    expect(screen.getByText('RC1001')).toBeInTheDocument();
  });
});
```

---

## Architecture Decision Records (ADRs)

### 1. NestJS for Backend

**Decision:** Use NestJS over Express/Fastify
**Rationale:** 
- TypeScript-first, strongly opinionated structure
- Built-in dependency injection
- Decorator-based routing and metadata
- Monolithic architecture for this scale
- Excellent for modular design

### 2. Next.js App Router

**Decision:** Use Next.js 14 App Router (not Pages Router)
**Rationale:**
- Modern React patterns (Server Components)
- Streaming and partial pre-rendering
- Built-in middleware support
- Simpler routing structure

### 3. React Query + Zustand

**Decision:** React Query for server state, Zustand for client state
**Rationale:**
- Clear separation of concerns
- React Query handles caching, refetching, sync
- Zustand lightweight and easy to test
- Avoids Redux complexity

### 4. Tailwind CSS + Radix UI

**Decision:** Utility-first CSS + unstyled accessible components
**Rationale:**
- Rapid UI development
- Consistent design system
- Radix primitives ensure WCAG compliance
- Easy dark mode support

### 5. PostgreSQL + Prisma

**Decision:** Relational database with ORM
**Rationale:**
- Type safety with Prisma
- Schema enforcement
- Complex relationships (flights, crew, pairings)
- Strong consistency for financial transactions

### 6. WebSocket for Real-time

**Decision:** Socket.io over polling
**Rationale:**
- Low latency flight status updates
- Efficient bandwidth usage
- Fallback mechanisms (polling, long-polling)
- Easy room-based subscriptions

---

## Key File Reference

| File Path | Purpose |
|-----------|---------|
| `/backend/src/main.ts` | Application bootstrap |
| `/backend/src/app.module.ts` | Root module, all imports |
| `/backend/src/modules/flights/flights.service.ts` | Flight business logic |
| `/backend/src/common/prisma/prisma.service.ts` | Database wrapper |
| `/frontend/src/app/layout.tsx` | Root layout |
| `/frontend/src/lib/api/client.ts` | API client setup |
| `/frontend/src/components/occ/FlightTimeline.tsx` | Main visualization |
| `/database/schema.sql` | Database schema |
| `/docker-compose.yml` | Container orchestration |
| `/.env.example` | Environment template |

---

## Performance Considerations

### Backend

- **Database Indexes:** Created on frequently queried columns
- **Pagination:** All list endpoints use limit/offset
- **Caching:** Redis for flight data, crew lists
- **Connection Pool:** PostgreSQL with min 2, max 10 connections
- **Slow Query Logging:** Prisma logs queries > 1000ms

### Frontend

- **Code Splitting:** Dynamic imports for heavy components
- **Image Optimization:** Next.js Image component
- **React Query Stale Time:** 60 seconds for flights, 5min for crew
- **Virtualization:** Needed for large crew rosters (1000+ rows)
- **Bundle Size:** Target <100KB main JavaScript

---

## Security Considerations

### Authentication

- **JWT with refresh tokens** - Short-lived access (24h), long-lived refresh (7d)
- **Password hashing** - bcrypt with salt rounds
- **2FA support** - TOTP-based for privileged users

### Authorization

- **Role-Based Access Control (RBAC)** - 7 roles defined
- **Guard decorators** - JwtAuthGuard, RolesGuard on protected routes
- **Scope limiting** - Users only see data for their base/role

### Data Protection

- **CORS enabled** - Configurable origins
- **Helmet security headers** - All major headers set
- **Input validation** - class-validator on all DTOs
- **SQL injection prevention** - Prisma parameterized queries
- **XSS protection** - React escapes by default, CSP headers

### Secrets Management

- Environment variables via `.env`
- Never commit secrets
- Sentry for error tracking (PII masking)
- Production checklist in `.env.example`

---

## Common Tasks & Solutions

### Adding a New Endpoint

1. Create/update DTO in `module/dto/`
2. Add controller method with guards, decorators
3. Implement service method
4. Add test case
5. Update Swagger docs with `@ApiOperation` decorator

### Modifying Database Schema

1. Update SQL in `database/schema.sql`
2. Run migration: `npm run db:migrate`
3. Update Prisma schema if separate
4. Update service queries

### Adding a New Component

1. Create file in appropriate `/components/` folder
2. Export from parent `index.ts`
3. Add unit test in `__tests__/`
4. Document props with TypeScript interface

### Debugging

**Backend:**
```typescript
// Logging
this.logger.log('message');
this.logger.warn('warning');
this.logger.error('error');

// Breakpoints
node --inspect-brk -r tsconfig-paths/register dist/main
```

**Frontend:**
```javascript
// DevTools
console.log(data)
React DevTools browser extension
Redux/React Query DevTools
```

---

## Useful Commands Reference

```bash
# Backend
npm run build                  # Compile TypeScript
npm run start                  # Production run
npm run start:dev             # Development with watch
npm run lint                  # Run ESLint
npm run format                # Run Prettier
npm run test                  # Run Jest tests
npm run test:cov              # Coverage report
npm run prisma:generate       # Update Prisma client
npm run prisma:migrate        # Run pending migrations
npm run prisma:migrate:dev    # Create & run migration
npm run prisma:studio         # Launch Prisma Studio

# Frontend
npm run dev                   # Start dev server (port 3000)
npm run build                 # Build for production
npm run start                 # Start production server
npm run lint                  # Run ESLint
npm run test                  # Run Jest
npm run test:ci               # CI test run with coverage
npm run type-check            # TypeScript check
npm run format                # Run Prettier

# Database
npm run db:setup              # Create database
npm run db:migrate            # Run migrations
npm run db:seed               # Seed sample data
npm run db:migrate:production # Production migration

# Docker
docker-compose up -d          # Start all services
docker-compose down           # Stop all services
docker-compose logs -f        # Follow logs
docker-compose ps             # List services
```

---

## Additional Resources

- **Backend Architecture:** `backend/MODULES_SCAFFOLD.md`
- **Frontend Architecture:** `frontend/FRONTEND_ARCHITECTURE.md`
- **Project README:** `README.md`
- **API Documentation:** Auto-generated at `/api/docs` (Swagger)
- **Database Schema:** `database/schema.sql`

---

**Document Last Updated:** November 17, 2025  
**Repository Status:** Active Development (Phase 1 - Core OCC & CMS)

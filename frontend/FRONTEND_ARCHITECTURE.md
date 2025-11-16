# Frontend Architecture Reference

## OCC-CMS Frontend - Next.js 14 App Router

Enterprise-grade Operations Control Center web application built with Next.js, TypeScript, Tailwind CSS, and React Query.

---

## Directory Structure

```
frontend/
├── src/
│   ├── app/                      # Next.js 14 App Router
│   │   ├── layout.tsx            # Root layout
│   │   ├── page.tsx              # Home (redirect to /occ)
│   │   ├── providers.tsx         # React Query & Theme providers
│   │   ├── globals.css           # Global styles
│   │   ├── occ/                  # OCC Dashboard
│   │   │   ├── page.tsx          # Main OCC dashboard
│   │   │   ├── flights/          # Flight operations
│   │   │   │   ├── page.tsx      # Flight list
│   │   │   │   └── [id]/page.tsx # Flight detail
│   │   │   ├── disruptions/      # Incident management
│   │   │   └── analytics/        # Real-time analytics
│   │   ├── crew/                 # Crew management
│   │   │   ├── page.tsx          # Crew list
│   │   │   ├── roster/           # Roster management
│   │   │   └── [id]/page.tsx     # Crew profile
│   │   ├── pairings/             # Pairing generation
│   │   │   ├── page.tsx          # Pairing list
│   │   │   ├── generate/page.tsx # Pairing generator
│   │   │   └── [id]/page.tsx     # Pairing detail
│   │   └── auth/                 # Authentication
│   │       ├── login/page.tsx
│   │       └── logout/page.tsx
│   ├── components/               # React components
│   │   ├── ui/                   # Base UI components (Radix + Tailwind)
│   │   │   ├── button.tsx
│   │   │   ├── dialog.tsx
│   │   │   ├── dropdown.tsx
│   │   │   ├── input.tsx
│   │   │   ├── select.tsx
│   │   │   ├── table.tsx
│   │   │   ├── toast.tsx
│   │   │   └── toaster.tsx
│   │   ├── occ/                  # OCC-specific components
│   │   │   ├── FlightTimeline.tsx       # Gantt timeline
│   │   │   ├── FlightBoard.tsx          # Operations board
│   │   │   ├── FlightDetail.tsx         # Flight detail panel
│   │   │   ├── AlertsPanel.tsx          # Active alerts
│   │   │   ├── ActionModal.tsx          # Flight actions
│   │   │   └── LiveMap.tsx              # Flight tracking map
│   │   ├── crew/                 # Crew components
│   │   │   ├── CrewRosterGrid.tsx       # Roster grid view
│   │   │   ├── CrewProfile.tsx          # Crew profile card
│   │   │   ├── QualificationsMatrix.tsx # Training matrix
│   │   │   ├── SwapModal.tsx            # Swap request modal
│   │   │   └── AvailabilityCalendar.tsx # Availability view
│   │   ├── pairings/             # Pairing components
│   │   │   ├── PairingCard.tsx          # Pairing summary
│   │   │   ├── PairingGenerator.tsx     # Generation form
│   │   │   ├── LegalityChecker.tsx      # Legality display
│   │   │   └── CostEstimator.tsx        # Cost breakdown
│   │   ├── disruptions/          # Disruption components
│   │   │   ├── IncidentCard.tsx         # Incident summary
│   │   │   ├── RecoveryPlanner.tsx      # Recovery options
│   │   │   ├── ImpactAnalysis.tsx       # Impact matrix
│   │   │   └── TimelineView.tsx         # Event timeline
│   │   └── shared/               # Shared components
│   │       ├── Layout/
│   │       │   ├── Sidebar.tsx          # Main navigation
│   │       │   ├── Header.tsx           # Top bar
│   │       │   └── Footer.tsx
│   │       ├── DataTable.tsx            # Generic data table
│   │       ├── StatCard.tsx             # KPI card
│   │       ├── Chart.tsx                # Recharts wrapper
│   │       └── EmptyState.tsx           # Empty state UI
│   ├── lib/                      # Utilities & API
│   │   ├── api/                  # API client
│   │   │   ├── client.ts         # Axios instance
│   │   │   ├── flights.ts        # Flights API
│   │   │   ├── crew.ts           # Crew API
│   │   │   ├── pairings.ts       # Pairings API
│   │   │   ├── roster.ts         # Roster API
│   │   │   ├── legality.ts       # Legality API
│   │   │   ├── disruptions.ts    # Disruptions API
│   │   │   └── auth.ts           # Auth API
│   │   ├── hooks/                # Custom React hooks
│   │   │   ├── useFlights.ts
│   │   │   ├── useCrew.ts
│   │   │   ├── usePairings.ts
│   │   │   ├── useRealtime.ts    # WebSocket hook
│   │   │   └── useAuth.ts
│   │   ├── utils/                # Utility functions
│   │   │   ├── cn.ts             # Tailwind class merger
│   │   │   ├── date.ts           # Date formatting
│   │   │   ├── format.ts         # Data formatting
│   │   │   └── validation.ts     # Form validation
│   │   └── store/                # Zustand stores
│   │       ├── authStore.ts
│   │       ├── uiStore.ts
│   │       └── filterStore.ts
│   └── styles/                   # Styles
│       └── globals.css           # Tailwind imports + custom CSS
├── public/                       # Static assets
│   ├── icons/
│   ├── images/
│   └── fonts/
└── locales/                      # i18n translations
    ├── en.json                   # English
    └── ar.json                   # Arabic
```

---

## Key Pages

### 1. OCC Dashboard (`/occ`)

**Purpose:** Primary operations control interface for day-of-ops management.

**Layout:**
```
┌─────────────────────────────────────────────────────────────┐
│  Header: Date/Time | Filters | User Menu                    │
├─────────┬───────────────────────────────────────────────────┤
│         │  Flight Timeline (Gantt)                          │
│  Side   │  ┌──────────────────────────────────────────┐    │
│  Nav    │  │ LAX-SFO =========>                       │    │
│         │  │ SFO-SEA    ========>                     │    │
│  • Home │  │ LAX-PHX      ===X (DELAYED)              │    │
│  • Ops  │  └──────────────────────────────────────────┘    │
│  • Crew │  Active Alerts                                    │
│  • Data │  ┌────────────────────────┐                       │
│         │  │ ⚠ FLT1001 Delayed 45m  │ [ACKNOWLEDGE]         │
│         │  └────────────────────────┘                       │
├─────────┴───────────────────────────┬───────────────────────┤
│                                     │  Flight Detail Panel  │
│                                     │  ┌─────────────────┐  │
│                                     │  │ RC1001          │  │
│                                     │  │ LAX → SFO       │  │
│                                     │  │ Status: DELAYED │  │
│                                     │  │ Delay: 45min    │  │
│                                     │  │ PAX: 145/180    │  │
│                                     │  │ [ACTIONS ▼]     │  │
│                                     │  └─────────────────┘  │
└─────────────────────────────────────┴───────────────────────┘
```

**Key Components:**
```tsx
// src/app/occ/page.tsx
'use client';

import { FlightTimeline } from '@/components/occ/FlightTimeline';
import { AlertsPanel } from '@/components/occ/AlertsPanel';
import { FlightDetail } from '@/components/occ/FlightDetail';
import { KPIBar } from '@/components/shared/KPIBar';
import { useFlights } from '@/lib/hooks/useFlights';
import { useRealtime } from '@/lib/hooks/useRealtime';

export default function OCCDashboard() {
  const { data: flights, isLoading } = useFlights({
    date: new Date().toISOString().split('T')[0],
  });

  const [selectedFlight, setSelectedFlight] = useState(null);

  // Subscribe to real-time updates
  useRealtime('flight.updated', (data) => {
    queryClient.invalidateQueries(['flights']);
  });

  return (
    <div className="flex h-screen">
      <Sidebar />
      <main className="flex-1 overflow-hidden">
        <Header>
          <KPIBar />
          <FlightFilters />
        </Header>

        <div className="flex h-[calc(100vh-4rem)]">
          <div className="flex-1 overflow-auto p-6">
            <FlightTimeline
              flights={flights}
              onSelectFlight={setSelectedFlight}
            />
            <AlertsPanel />
          </div>

          {selectedFlight && (
            <aside className="w-96 border-l bg-card p-6">
              <FlightDetail flightId={selectedFlight.id} />
            </aside>
          )}
        </div>
      </main>
    </div>
  );
}
```

---

### 2. Flight Timeline Component

**Interactive Gantt chart with drag-drop, zoom, and real-time updates.**

```tsx
// src/components/occ/FlightTimeline.tsx
'use client';

import { useMemo } from 'react';
import { format, addHours } from 'date-fns';
import { motion } from 'framer-motion';

interface FlightTimelineProps {
  flights: Flight[];
  onSelectFlight: (flight: Flight) => void;
}

export function FlightTimeline({ flights, onSelectFlight }: FlightTimelineProps) {
  const [zoom, setZoom] = useState(1);
  const [viewStart, setViewStart] = useState(new Date());

  // Calculate timeline bounds
  const timeRange = useMemo(() => {
    const start = viewStart;
    const end = addHours(start, 24 / zoom);
    return { start, end };
  }, [viewStart, zoom]);

  // Group flights by aircraft or route
  const groupedFlights = useMemo(() => {
    return flights.reduce((acc, flight) => {
      const key = flight.aircraft?.registration || 'Unassigned';
      if (!acc[key]) acc[key] = [];
      acc[key].push(flight);
      return acc;
    }, {});
  }, [flights]);

  return (
    <div className="relative h-full w-full overflow-x-auto">
      {/* Timeline header */}
      <TimelineHeader range={timeRange} zoom={zoom} onZoomChange={setZoom} />

      {/* Flight rows */}
      <div className="space-y-2">
        {Object.entries(groupedFlights).map(([aircraft, flightGroup]) => (
          <div key={aircraft} className="flex">
            <div className="w-32 flex-shrink-0 border-r px-4 py-2 text-sm font-medium">
              {aircraft}
            </div>
            <div className="relative flex-1">
              {flightGroup.map((flight) => (
                <FlightBar
                  key={flight.id}
                  flight={flight}
                  timeRange={timeRange}
                  onClick={() => onSelectFlight(flight)}
                />
              ))}
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}

function FlightBar({ flight, timeRange, onClick }) {
  // Calculate position based on scheduled times
  const left = calculatePosition(flight.scheduled_departure_utc, timeRange);
  const width = calculateDuration(
    flight.scheduled_departure_utc,
    flight.scheduled_arrival_utc,
    timeRange
  );

  const statusColor = {
    SCHEDULED: 'bg-blue-500',
    DELAYED: 'bg-amber-500',
    DEPARTED: 'bg-green-500',
    CANCELLED: 'bg-red-500',
  }[flight.status] || 'bg-gray-500';

  return (
    <motion.div
      layout
      className={`absolute h-8 cursor-pointer rounded px-2 py-1 text-xs text-white ${statusColor}`}
      style={{ left: `${left}%`, width: `${width}%` }}
      onClick={onClick}
      whileHover={{ scale: 1.05, zIndex: 10 }}
      transition={{ duration: 0.08 }}
    >
      <div className="truncate font-medium">{flight.flight_no}</div>
      <div className="truncate text-[10px] opacity-90">
        {flight.origin.iata_code} → {flight.destination.iata_code}
      </div>
    </motion.div>
  );
}
```

---

### 3. Crew Roster Grid

**High-performance grid with inline editing, filtering, and legality indicators.**

```tsx
// src/components/crew/CrewRosterGrid.tsx
'use client';

import { useReactTable, flexRender } from '@tanstack/react-table';
import { useMemo } from 'react';

export function CrewRosterGrid({ crew, pairings, month }) {
  const columns = useMemo(
    () => [
      {
        accessorKey: 'employee_id',
        header: 'ID',
        size: 80,
      },
      {
        accessorKey: 'name',
        header: 'Name',
        cell: ({ row }) => (
          <div>
            <div className="font-medium">
              {row.original.first_name} {row.original.last_name}
            </div>
            <div className="text-xs text-muted-foreground">
              {row.original.rank}
            </div>
          </div>
        ),
      },
      {
        accessorKey: 'base',
        header: 'Base',
        size: 60,
      },
      // Days of month (dynamic columns)
      ...Array.from({ length: 31 }, (_, i) => ({
        id: `day_${i + 1}`,
        header: `${i + 1}`,
        size: 40,
        cell: ({ row }) => {
          const pairing = getPairingForDate(row.original.id, i + 1, pairings);
          return pairing ? (
            <PairingCell pairing={pairing} />
          ) : (
            <div className="h-8 w-full border border-dashed" />
          );
        },
      })),
    ],
    [pairings]
  );

  const table = useReactTable({
    data: crew,
    columns,
    getCoreRowModel: getCoreRowModel(),
    getSortedRowModel: getSortedRowModel(),
  });

  return (
    <div className="overflow-auto">
      <table className="w-full border-collapse text-sm">
        <thead className="sticky top-0 bg-background">
          {table.getHeaderGroups().map((headerGroup) => (
            <tr key={headerGroup.id}>
              {headerGroup.headers.map((header) => (
                <th
                  key={header.id}
                  className="border-b px-2 py-2 text-left font-medium"
                  style={{ width: header.getSize() }}
                >
                  {flexRender(header.column.columnDef.header, header.getContext())}
                </th>
              ))}
            </tr>
          ))}
        </thead>
        <tbody>
          {table.getRowModel().rows.map((row) => (
            <tr key={row.id} className="hover:bg-muted/50">
              {row.getVisibleCells().map((cell) => (
                <td key={cell.id} className="border-b px-2 py-1">
                  {flexRender(cell.column.columnDef.cell, cell.getContext())}
                </td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

function PairingCell({ pairing }) {
  const legalityColor = {
    LEGAL: 'bg-green-100 text-green-800',
    WARNING: 'bg-amber-100 text-amber-800',
    ILLEGAL: 'bg-red-100 text-red-800',
  }[pairing.legality_status];

  return (
    <div className={`rounded px-1 py-0.5 text-xs ${legalityColor}`}>
      {pairing.pairing_ref}
    </div>
  );
}
```

---

### 4. Real-time Updates Hook

**WebSocket integration for live data.**

```tsx
// src/lib/hooks/useRealtime.ts
'use client';

import { useEffect } from 'react';
import { useQueryClient } from '@tanstack/react-query';
import { io, Socket } from 'socket.io-client';

let socket: Socket | null = null;

export function useRealtime(event: string, callback: (data: any) => void) {
  const queryClient = useQueryClient();

  useEffect(() => {
    // Initialize socket connection
    if (!socket) {
      socket = io(process.env.NEXT_PUBLIC_WS_URL || 'http://localhost:3001', {
        transports: ['websocket'],
        auth: {
          token: localStorage.getItem('access_token'),
        },
      });

      socket.on('connect', () => {
        console.log('WebSocket connected');
      });

      socket.on('disconnect', () => {
        console.log('WebSocket disconnected');
      });
    }

    // Subscribe to event
    socket.on(event, callback);

    return () => {
      socket?.off(event, callback);
    };
  }, [event, callback]);

  return socket;
}

// Join specific flight room for updates
export function useFlightUpdates(flightId: string) {
  const socket = useRealtime('flight.updated', (data) => {
    if (data.flight_id === flightId) {
      console.log('Flight updated:', data);
    }
  });

  useEffect(() => {
    socket?.emit('join-flight', flightId);

    return () => {
      socket?.emit('leave-flight', flightId);
    };
  }, [flightId, socket]);
}
```

---

## Design System

### Color Tokens (Tailwind)

```css
/* globals.css */
@tailwind base;
@tailwind components;
@tailwind utilities;

@layer base {
  :root {
    --background: 0 0% 100%;
    --foreground: 222.2 84% 4.9%;
    --card: 0 0% 100%;
    --card-foreground: 222.2 84% 4.9%;
    --primary: 221.2 83.2% 53.3%;
    --primary-foreground: 210 40% 98%;
    --muted: 210 40% 96.1%;
    --muted-foreground: 215.4 16.3% 46.9%;
    --border: 214.3 31.8% 91.4%;
    --radius: 0.5rem;

    /* Operational status colors */
    --status-on-time: 142 76% 36%;
    --status-delayed: 38 92% 50%;
    --status-critical: 0 84% 60%;
    --status-cancelled: 0 0% 45%;
  }

  .dark {
    --background: 222.2 84% 4.9%;
    --foreground: 210 40% 98%;
    --card: 222.2 84% 4.9%;
    --card-foreground: 210 40% 98%;
    --primary: 217.2 91.2% 59.8%;
    --muted: 217.2 32.6% 17.5%;
    --border: 217.2 32.6% 17.5%;
  }
}

/* Smooth transitions */
* {
  @apply transition-colors duration-100;
}

/* Reduced motion */
@media (prefers-reduced-motion: reduce) {
  * {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
  }
}
```

### Typography

```typescript
// Consistent font sizing
const typography = {
  h1: 'text-4xl font-bold tracking-tight',
  h2: 'text-3xl font-semibold',
  h3: 'text-2xl font-semibold',
  h4: 'text-xl font-semibold',
  body: 'text-base',
  small: 'text-sm',
  xs: 'text-xs',
};
```

### Motion Specifications

```typescript
// Framer Motion variants
const fadeIn = {
  initial: { opacity: 0, y: 10 },
  animate: { opacity: 1, y: 0 },
  exit: { opacity: 0, y: -10 },
  transition: { duration: 0.12, ease: 'easeOut' },
};

const slideIn = {
  initial: { x: 300, opacity: 0 },
  animate: { x: 0, opacity: 1 },
  exit: { x: 300, opacity: 0 },
  transition: { duration: 0.16, ease: [0.4, 0, 0.2, 1] },
};
```

---

## API Integration

### API Client

```typescript
// src/lib/api/client.ts
import axios from 'axios';

const client = axios.create({
  baseURL: process.env.NEXT_PUBLIC_API_URL || 'http://localhost:3001/api',
  timeout: 30000,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Request interceptor - add auth token
client.interceptors.request.use((config) => {
  const token = localStorage.getItem('access_token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

// Response interceptor - handle errors
client.interceptors.response.use(
  (response) => response.data,
  (error) => {
    if (error.response?.status === 401) {
      // Redirect to login
      window.location.href = '/auth/login';
    }
    return Promise.reject(error);
  }
);

export default client;
```

### React Query Hooks

```typescript
// src/lib/hooks/useFlights.ts
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import * as flightsApi from '../api/flights';

export function useFlights(params: GetFlightsParams) {
  return useQuery({
    queryKey: ['flights', params],
    queryFn: () => flightsApi.getFlights(params),
    staleTime: 30000, // 30 seconds
  });
}

export function useFlightAction() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: ({ id, action }: { id: string; action: FlightActionDto }) =>
      flightsApi.applyAction(id, action),
    onSuccess: () => {
      queryClient.invalidateQueries(['flights']);
    },
  });
}
```

---

## Testing

### Component Test Example

```typescript
// src/components/occ/__tests__/FlightTimeline.test.tsx
import { render, screen, fireEvent } from '@testing-library/react';
import { FlightTimeline } from '../FlightTimeline';

describe('FlightTimeline', () => {
  const mockFlights = [
    {
      id: '1',
      flight_no: 'RC1001',
      status: 'SCHEDULED',
      scheduled_departure_utc: new Date('2025-11-16T10:00:00Z'),
      scheduled_arrival_utc: new Date('2025-11-16T11:30:00Z'),
      origin: { iata_code: 'LAX' },
      destination: { iata_code: 'SFO' },
    },
  ];

  it('renders flight bars', () => {
    render(<FlightTimeline flights={mockFlights} onSelectFlight={jest.fn()} />);

    expect(screen.getByText('RC1001')).toBeInTheDocument();
    expect(screen.getByText('LAX → SFO')).toBeInTheDocument();
  });

  it('calls onSelectFlight when flight is clicked', () => {
    const onSelect = jest.fn();
    render(<FlightTimeline flights={mockFlights} onSelectFlight={onSelect} />);

    fireEvent.click(screen.getByText('RC1001'));
    expect(onSelect).toHaveBeenCalledWith(mockFlights[0]);
  });
});
```

---

## Accessibility

- **WCAG AA compliance**
- **Keyboard navigation** - All actions accessible via keyboard
- **Screen reader support** - ARIA labels and live regions
- **Focus management** - Clear focus indicators
- **Color contrast** - Minimum 4.5:1 for text

```tsx
// Example: Accessible button
<button
  aria-label="Delay flight RC1001 by 45 minutes"
  aria-describedby="delay-help-text"
  className="focus:ring-2 focus:ring-primary focus:ring-offset-2"
  onClick={handleDelay}
>
  Delay Flight
</button>
```

---

## Performance Optimizations

1. **Code splitting** - Dynamic imports for heavy components
2. **Virtualization** - Use `react-virtual` for large lists
3. **Memoization** - React.memo for expensive components
4. **Image optimization** - Next.js Image component
5. **Bundle analysis** - `@next/bundle-analyzer`

```tsx
// Dynamic import example
const FlightMap = dynamic(() => import('@/components/occ/FlightMap'), {
  loading: () => <MapSkeleton />,
  ssr: false,
});
```

---

## Deployment

### Environment Variables

```env
# .env.local
NEXT_PUBLIC_API_URL=https://api.occ-cms.example.com
NEXT_PUBLIC_WS_URL=wss://api.occ-cms.example.com
NEXT_PUBLIC_SENTRY_DSN=https://your-sentry-dsn
```

### Build & Deploy (Vercel)

```bash
# Build
npm run build

# Test production build locally
npm start

# Deploy to Vercel
vercel --prod
```

---

## Next Steps

1. Implement remaining pages (Crew, Pairings, Analytics)
2. Add comprehensive error boundaries
3. Implement offline support (PWA)
4. Add E2E tests with Playwright
5. Optimize for Core Web Vitals
6. Add internationalization (i18next)

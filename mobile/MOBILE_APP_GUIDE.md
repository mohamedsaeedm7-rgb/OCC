# Crew Mobile App - PWA Guide

## Progressive Web App for Crew Members

Offline-capable mobile application for crew roster management, pairing acceptance, duty logging, and notifications.

---

## Features

✅ **Offline-first** - Full roster viewing without connection
✅ **Push notifications** - Real-time roster and flight updates
✅ **Roster management** - View, accept/decline pairings
✅ **Duty logging** - Report times, delays, signatures
✅ **Document access** - Manuals, licenses, MELs (offline cached)
✅ **Native-like** - Installable, full-screen, app-like experience

---

## Architecture

### Technology Stack

- **Next.js 14** - React framework with App Router
- **PWA (next-pwa)** - Service worker & offline support
- **IndexedDB (idb)** - Local data persistence
- **Workbox** - Advanced service worker caching
- **Socket.io** - Real-time notifications
- **Tailwind CSS** - Mobile-first responsive design

### Offline Strategy

```
┌─────────────────────────────────────────────────┐
│  Cache-First Strategy                           │
├─────────────────────────────────────────────────┤
│  1. Check Cache (IndexedDB)                     │
│  2. If found → Return cached data               │
│  3. If not found → Fetch from API               │
│  4. Update cache in background                  │
│  5. Sync when online (Background Sync API)      │
└─────────────────────────────────────────────────┘
```

---

## Directory Structure

```
mobile/
├── src/
│   ├── app/
│   │   ├── layout.tsx             # Root layout with PWA meta
│   │   ├── page.tsx               # Home (redirect to /roster)
│   │   ├── roster/
│   │   │   ├── page.tsx           # Monthly roster view
│   │   │   └── [id]/page.tsx      # Pairing detail
│   │   ├── notifications/
│   │   │   └── page.tsx           # Notification center
│   │   ├── documents/
│   │   │   └── page.tsx           # Download hub
│   │   ├── profile/
│   │   │   └── page.tsx           # Crew profile & settings
│   │   └── duty-log/
│   │       └── page.tsx           # Duty event logging
│   ├── components/
│   │   ├── roster/
│   │   │   ├── RosterCalendar.tsx      # Monthly calendar
│   │   │   ├── PairingCard.tsx         # Pairing summary
│   │   │   ├── AcceptDeclineModal.tsx  # Pairing acceptance
│   │   │   └── SwapRequestCard.tsx     # Swap notifications
│   │   ├── duty/
│   │   │   ├── DutyLogger.tsx          # Event logger
│   │   │   └── SignaturePad.tsx        # E-signature
│   │   ├── documents/
│   │   │   ├── DocumentList.tsx        # Cached documents
│   │   │   └── PDFViewer.tsx           # Offline PDF viewer
│   │   └── ui/
│   │       ├── BottomNav.tsx           # Mobile navigation
│   │       ├── SwipeableCard.tsx       # Swipe actions
│   │       └── PullToRefresh.tsx       # Pull-to-refresh
│   ├── lib/
│   │   ├── offline/
│   │   │   ├── db.ts               # IndexedDB setup
│   │   │   ├── sync.ts             # Background sync
│   │   │   └── cache.ts            # Cache management
│   │   ├── notifications/
│   │   │   ├── push.ts             # Push notification handler
│   │   │   └── local.ts            # Local notifications
│   │   └── hooks/
│   │       ├── useOffline.ts       # Offline status hook
│   │       ├── useRoster.ts        # Roster data hook
│   │       └── usePushNotifications.ts
│   └── workers/
│       └── service-worker.ts       # Custom SW logic
├── public/
│   ├── manifest.json               # PWA manifest
│   ├── icons/                      # App icons (192x192, 512x512)
│   └── offline.html                # Offline fallback page
└── next.config.js                  # PWA config
```

---

## PWA Configuration

### manifest.json

```json
{
  "name": "OCC-CMS Crew App",
  "short_name": "Crew App",
  "description": "Operations Control Center - Crew Management",
  "start_url": "/",
  "display": "standalone",
  "background_color": "#ffffff",
  "theme_color": "#1e40af",
  "orientation": "portrait",
  "icons": [
    {
      "src": "/icons/icon-192.png",
      "sizes": "192x192",
      "type": "image/png",
      "purpose": "any maskable"
    },
    {
      "src": "/icons/icon-512.png",
      "sizes": "512x512",
      "type": "image/png",
      "purpose": "any maskable"
    }
  ],
  "categories": ["business", "productivity"],
  "shortcuts": [
    {
      "name": "My Roster",
      "url": "/roster",
      "icons": [{ "src": "/icons/roster.png", "sizes": "96x96" }]
    },
    {
      "name": "Notifications",
      "url": "/notifications",
      "icons": [{ "src": "/icons/notifications.png", "sizes": "96x96" }]
    }
  ]
}
```

### next.config.js (with PWA)

```javascript
const withPWA = require('next-pwa')({
  dest: 'public',
  register: true,
  skipWaiting: true,
  disable: process.env.NODE_ENV === 'development',
  runtimeCaching: [
    {
      urlPattern: /^https:\/\/api\.occ-cms\.example\.com\/api\/crew\/.*/,
      handler: 'StaleWhileRevalidate',
      options: {
        cacheName: 'api-crew',
        expiration: {
          maxEntries: 50,
          maxAgeSeconds: 24 * 60 * 60, // 24 hours
        },
      },
    },
    {
      urlPattern: /^https:\/\/api\.occ-cms\.example\.com\/api\/roster\/.*/,
      handler: 'CacheFirst',
      options: {
        cacheName: 'api-roster',
        expiration: {
          maxEntries: 100,
          maxAgeSeconds: 7 * 24 * 60 * 60, // 7 days
        },
      },
    },
    {
      urlPattern: /\.(?:png|jpg|jpeg|svg|gif)$/,
      handler: 'CacheFirst',
      options: {
        cacheName: 'images',
        expiration: {
          maxEntries: 60,
          maxAgeSeconds: 30 * 24 * 60 * 60, // 30 days
        },
      },
    },
  ],
});

module.exports = withPWA({
  reactStrictMode: true,
  // ...other config
});
```

---

## Key Components

### 1. Roster Calendar

```tsx
// src/app/roster/page.tsx
'use client';

import { useState } from 'react';
import { RosterCalendar } from '@/components/roster/RosterCalendar';
import { PairingCard } from '@/components/roster/PairingCard';
import { useRoster } from '@/lib/hooks/useRoster';
import { useOffline } from '@/lib/hooks/useOffline';

export default function RosterPage() {
  const isOffline = useOffline();
  const { data: roster, isLoading } = useRoster();
  const [selectedDate, setSelectedDate] = useState(new Date());

  return (
    <div className="min-h-screen bg-gray-50 pb-16">
      {/* Offline indicator */}
      {isOffline && (
        <div className="bg-amber-500 px-4 py-2 text-center text-sm text-white">
          📴 Offline Mode - Showing cached data
        </div>
      )}

      {/* Header */}
      <header className="bg-white px-4 py-4 shadow">
        <h1 className="text-xl font-semibold">My Roster</h1>
        <p className="text-sm text-gray-600">
          {format(new Date(), 'MMMM yyyy')}
        </p>
      </header>

      {/* Calendar */}
      <div className="p-4">
        <RosterCalendar
          roster={roster}
          selectedDate={selectedDate}
          onSelectDate={setSelectedDate}
        />
      </div>

      {/* Pairing details for selected date */}
      {roster?.pairings
        .filter((p) => isSameDay(p.duty_start_utc, selectedDate))
        .map((pairing) => (
          <PairingCard key={pairing.id} pairing={pairing} />
        ))}

      {/* Bottom navigation */}
      <BottomNav />
    </div>
  );
}
```

### 2. Accept/Decline Pairing

```tsx
// src/components/roster/AcceptDeclineModal.tsx
'use client';

import { useState } from 'react';
import { useMutation } from '@tanstack/react-query';
import * as rosterApi from '@/lib/api/roster';

export function AcceptDeclineModal({ pairing, onClose }) {
  const [reason, setReason] = useState('');

  const acceptMutation = useMutation({
    mutationFn: () => rosterApi.acceptPairing(pairing.id),
    onSuccess: () => {
      toast.success('Pairing accepted');
      onClose();
    },
  });

  const declineMutation = useMutation({
    mutationFn: (reason: string) => rosterApi.declinePairing(pairing.id, reason),
    onSuccess: () => {
      toast.success('Pairing declined');
      onClose();
    },
  });

  return (
    <motion.div
      initial={{ y: '100%' }}
      animate={{ y: 0 }}
      exit={{ y: '100%' }}
      className="fixed inset-x-0 bottom-0 rounded-t-2xl bg-white p-6 shadow-2xl"
    >
      <h2 className="mb-4 text-lg font-semibold">
        {pairing.pairing_ref}
      </h2>

      {/* Pairing details */}
      <div className="mb-6 space-y-2 text-sm">
        <div>
          <span className="text-gray-600">Duty Period:</span>{' '}
          {format(pairing.duty_start_utc, 'MMM d, HH:mm')} -{' '}
          {format(pairing.duty_end_utc, 'MMM d, HH:mm')}
        </div>
        <div>
          <span className="text-gray-600">Legs:</span>{' '}
          {pairing.legs.length}
        </div>
        <div>
          <span className="text-gray-600">Legality:</span>{' '}
          <LegalityBadge status={pairing.legality_status} />
        </div>
      </div>

      {/* Actions */}
      <div className="flex gap-3">
        <button
          onClick={() => acceptMutation.mutate()}
          disabled={acceptMutation.isLoading}
          className="flex-1 rounded-lg bg-green-600 px-4 py-3 font-medium text-white active:bg-green-700"
        >
          {acceptMutation.isLoading ? 'Accepting...' : '✓ Accept'}
        </button>

        <button
          onClick={() => {
            const reason = prompt('Reason for declining:');
            if (reason) declineMutation.mutate(reason);
          }}
          disabled={declineMutation.isLoading}
          className="flex-1 rounded-lg border-2 border-red-600 px-4 py-3 font-medium text-red-600 active:bg-red-50"
        >
          ✗ Decline
        </button>
      </div>
    </motion.div>
  );
}
```

### 3. Offline Data Management

```typescript
// src/lib/offline/db.ts
import { openDB, DBSchema, IDBPDatabase } from 'idb';

interface CrewAppDB extends DBSchema {
  roster: {
    key: string;
    value: {
      id: string;
      crew_id: string;
      month: string;
      pairings: any[];
      cached_at: number;
    };
  };
  documents: {
    key: string;
    value: {
      id: string;
      name: string;
      type: string;
      blob: Blob;
      cached_at: number;
    };
  };
  pending_actions: {
    key: number;
    value: {
      action: string;
      payload: any;
      timestamp: number;
    };
    autoIncrement: true;
  };
}

let db: IDBPDatabase<CrewAppDB>;

export async function initDB() {
  if (db) return db;

  db = await openDB<CrewAppDB>('crew-app-db', 1, {
    upgrade(db) {
      // Roster store
      db.createObjectStore('roster', { keyPath: 'id' });

      // Documents store
      db.createObjectStore('documents', { keyPath: 'id' });

      // Pending actions (for background sync)
      db.createObjectStore('pending_actions', { autoIncrement: true });
    },
  });

  return db;
}

// Cache roster data
export async function cacheRoster(crewId: string, month: string, data: any) {
  const db = await initDB();
  await db.put('roster', {
    id: `${crewId}-${month}`,
    crew_id: crewId,
    month,
    pairings: data.pairings,
    cached_at: Date.now(),
  });
}

// Get cached roster
export async function getCachedRoster(crewId: string, month: string) {
  const db = await initDB();
  return db.get('roster', `${crewId}-${month}`);
}

// Queue action for background sync
export async function queueAction(action: string, payload: any) {
  const db = await initDB();
  await db.add('pending_actions', {
    action,
    payload,
    timestamp: Date.now(),
  });
}

// Get pending actions
export async function getPendingActions() {
  const db = await initDB();
  return db.getAll('pending_actions');
}

// Clear pending action
export async function clearPendingAction(key: number) {
  const db = await initDB();
  await db.delete('pending_actions', key);
}
```

### 4. Background Sync

```typescript
// src/lib/offline/sync.ts
import { getPendingActions, clearPendingAction } from './db';
import axios from 'axios';

export async function syncPendingActions() {
  const actions = await getPendingActions();

  for (const action of actions) {
    try {
      // Execute pending action
      await executePendingAction(action.value);

      // Clear from queue
      await clearPendingAction(action.key);

      console.log(`Synced action: ${action.value.action}`);
    } catch (error) {
      console.error('Sync failed:', error);
      // Keep in queue for retry
    }
  }
}

async function executePendingAction(action: any) {
  switch (action.action) {
    case 'accept_pairing':
      await axios.post(`/api/roster/accept`, action.payload);
      break;

    case 'decline_pairing':
      await axios.post(`/api/roster/decline`, action.payload);
      break;

    case 'log_duty_event':
      await axios.post(`/api/duty-logs`, action.payload);
      break;

    default:
      console.warn(`Unknown action: ${action.action}`);
  }
}

// Register background sync (if supported)
if ('serviceWorker' in navigator && 'sync' in ServiceWorkerRegistration.prototype) {
  navigator.serviceWorker.ready.then((registration) => {
    return registration.sync.register('sync-pending-actions');
  });
}
```

### 5. Push Notifications

```typescript
// src/lib/notifications/push.ts

export async function subscribeToPushNotifications() {
  if (!('serviceWorker' in navigator) || !('PushManager' in window)) {
    console.warn('Push notifications not supported');
    return;
  }

  try {
    const registration = await navigator.serviceWorker.ready;

    // Request notification permission
    const permission = await Notification.requestPermission();

    if (permission !== 'granted') {
      console.warn('Notification permission denied');
      return;
    }

    // Subscribe to push notifications
    const subscription = await registration.pushManager.subscribe({
      userVisibleOnly: true,
      applicationServerKey: urlBase64ToUint8Array(
        process.env.NEXT_PUBLIC_VAPID_PUBLIC_KEY
      ),
    });

    // Send subscription to backend
    await axios.post('/api/notifications/subscribe', {
      subscription: JSON.stringify(subscription),
    });

    console.log('Subscribed to push notifications');
  } catch (error) {
    console.error('Failed to subscribe to push notifications:', error);
  }
}

function urlBase64ToUint8Array(base64String: string) {
  const padding = '='.repeat((4 - (base64String.length % 4)) % 4);
  const base64 = (base64String + padding).replace(/-/g, '+').replace(/_/g, '/');

  const rawData = window.atob(base64);
  const outputArray = new Uint8Array(rawData.length);

  for (let i = 0; i < rawData.length; ++i) {
    outputArray[i] = rawData.charCodeAt(i);
  }
  return outputArray;
}
```

---

## Service Worker Events

```javascript
// public/service-worker.js (custom logic)

// Background sync event
self.addEventListener('sync', (event) => {
  if (event.tag === 'sync-pending-actions') {
    event.waitUntil(syncPendingActions());
  }
});

// Push notification event
self.addEventListener('push', (event) => {
  const data = event.data.json();

  const options = {
    body: data.message,
    icon: '/icons/icon-192.png',
    badge: '/icons/badge.png',
    vibrate: [200, 100, 200],
    tag: data.tag,
    data: {
      url: data.url,
    },
  };

  event.waitUntil(
    self.registration.showNotification(data.title, options)
  );
});

// Notification click event
self.addEventListener('notificationclick', (event) => {
  event.notification.close();

  event.waitUntil(
    clients.openWindow(event.notification.data.url)
  );
});
```

---

## Mobile-Specific Features

### Pull-to-Refresh

```tsx
// src/components/ui/PullToRefresh.tsx
import { useState } from 'react';
import { motion, useMotionValue, useTransform } from 'framer-motion';

export function PullToRefresh({ onRefresh, children }) {
  const [isRefreshing, setIsRefreshing] = useState(false);
  const y = useMotionValue(0);
  const pullProgress = useTransform(y, [0, 80], [0, 1]);

  const handleDragEnd = async () => {
    if (y.get() >= 80 && !isRefreshing) {
      setIsRefreshing(true);
      await onRefresh();
      setIsRefreshing(false);
    }
    y.set(0);
  };

  return (
    <motion.div
      drag="y"
      dragConstraints={{ top: 0, bottom: 0 }}
      dragElastic={{ top: 0.5, bottom: 0 }}
      onDragEnd={handleDragEnd}
      style={{ y }}
    >
      <motion.div
        className="flex h-16 items-center justify-center"
        style={{ opacity: pullProgress }}
      >
        {isRefreshing ? (
          <Spinner />
        ) : (
          <span>Pull to refresh</span>
        )}
      </motion.div>
      {children}
    </motion.div>
  );
}
```

### Swipeable Actions

```tsx
// Swipe left/right for actions (accept/decline)
<SwipeableCard
  onSwipeLeft={() => handleDecline()}
  onSwipeRight={() => handleAccept()}
  leftAction={{ icon: '✗', color: 'red', label: 'Decline' }}
  rightAction={{ icon: '✓', color: 'green', label: 'Accept' }}
>
  <PairingCard pairing={pairing} />
</SwipeableCard>
```

---

## Testing on Mobile

### iOS Safari

1. Open Safari on iOS device
2. Navigate to `https://your-app-url.com`
3. Tap Share button → Add to Home Screen
4. Open app from home screen (runs in standalone mode)

### Android Chrome

1. Open Chrome on Android device
2. Navigate to `https://your-app-url.com`
3. Tap "Install App" prompt (or menu → Add to Home Screen)
4. Open app from home screen

### Testing Offline Mode

1. Open DevTools → Application → Service Workers
2. Check "Offline" checkbox
3. Refresh page - should load from cache
4. Test roster viewing, document access

---

## Deployment

```bash
# Build
npm run build

# Deploy to Vercel
vercel --prod

# The service worker will be automatically registered
```

---

## Performance Metrics (Target)

| Metric | Target | Lighthouse |
|--------|--------|------------|
| First Contentful Paint | <1.0s | ✓ |
| Time to Interactive | <2.5s | ✓ |
| Offline Support | 100% | ✓ |
| PWA Score | 100 | ✓ |

---

## Next Steps

1. Implement biometric authentication (Face ID / Touch ID)
2. Add geolocation tracking for duty logging
3. Implement offline PDF signing with WebCrypto
4. Add voice recording for incident reports
5. Integrate calendar sync (iCal export)

# OCC-CMS Platform - QA Checklist & Acceptance Criteria

## Quality Assurance Testing Plan

**Version:** 1.0.0
**Last Updated:** 2025-11-16
**Environment:** Staging → Production

---

## Table of Contents

1. [Test Environment Setup](#test-environment-setup)
2. [Functional Testing](#functional-testing)
3. [Integration Testing](#integration-testing)
4. [Performance Testing](#performance-testing)
5. [Security Testing](#security-testing)
6. [Accessibility Testing](#accessibility-testing)
7. [Mobile PWA Testing](#mobile-pwa-testing)
8. [Acceptance Criteria](#acceptance-criteria)
9. [Test Data](#test-data)
10. [Sign-off](#sign-off)

---

## Test Environment Setup

### Prerequisites

- [ ] Database seeded with test data (100 flights, 500 crew, 200 pairings)
- [ ] Backend API running on staging (`https://staging-api.occ-cms.example.com`)
- [ ] Frontend deployed on staging (`https://staging.occ-cms.example.com`)
- [ ] Mobile PWA deployed (`https://staging-crew.occ-cms.example.com`)
- [ ] Test user accounts created for all roles
- [ ] Integration endpoints mocked (AODB, ACARS, DCS, BRS)

### Test User Accounts

| Role | Email | Password | Access Level |
|------|-------|----------|--------------|
| OCC Controller | test.controller@airline.com | Test123! | Full ops control |
| Crew Scheduler | test.scheduler@airline.com | Test123! | Roster management |
| Crew Member | test.crew@airline.com | Test123! | Mobile app access |
| Safety Officer | test.safety@airline.com | Test123! | Compliance monitoring |
| Manager | test.manager@airline.com | Test123! | Reports & analytics |
| Auditor | test.auditor@airline.com | Test123! | Read-only audit access |

---

## 1. Functional Testing

### 1.1 Authentication & Authorization

#### Test Case 1.1.1: User Login
- [ ] **PASS** / **FAIL** - Valid credentials allow login
- [ ] **PASS** / **FAIL** - Invalid credentials show error message
- [ ] **PASS** / **FAIL** - JWT token generated and stored
- [ ] **PASS** / **FAIL** - User redirected to appropriate dashboard based on role
- [ ] **PASS** / **FAIL** - "Remember me" checkbox persists session

**Expected Result:** All login flows work correctly with proper error handling.

**Actual Result:** _____________________________________________________

**Notes:** _____________________________________________________

---

#### Test Case 1.1.2: Role-Based Access Control (RBAC)
- [ ] **PASS** / **FAIL** - OCC Controller can access all OCC functions
- [ ] **PASS** / **FAIL** - Crew Member can only access their own roster
- [ ] **PASS** / **FAIL** - Unauthorized role attempting restricted action shows 403 error
- [ ] **PASS** / **FAIL** - Auditor has read-only access (no edit/delete buttons visible)

**Expected Result:** RBAC enforced on all endpoints and UI.

**Actual Result:** _____________________________________________________

---

#### Test Case 1.1.3: Two-Factor Authentication (2FA)
- [ ] **PASS** / **FAIL** - 2FA can be enabled via QR code
- [ ] **PASS** / **FAIL** - Login requires TOTP code after enabling 2FA
- [ ] **PASS** / **FAIL** - Invalid TOTP code rejected
- [ ] **PASS** / **FAIL** - Backup codes generated and functional

**Expected Result:** 2FA works for privileged users.

**Actual Result:** _____________________________________________________

---

### 1.2 Flight Operations

#### Test Case 1.2.1: Flight List & Filtering
- [ ] **PASS** / **FAIL** - Flight list loads for current date by default
- [ ] **PASS** / **FAIL** - Filter by origin (LAX) returns correct flights
- [ ] **PASS** / **FAIL** - Filter by status (DELAYED) returns only delayed flights
- [ ] **PASS** / **FAIL** - Search by flight number finds exact match
- [ ] **PASS** / **FAIL** - Pagination works correctly (next/prev)

**Test Data:**
- Origin: LAX
- Status: DELAYED
- Flight No: RC1001

**Expected Result:** All filters work independently and combined.

**Actual Result:** _____________________________________________________

---

#### Test Case 1.2.2: Flight Detail View
- [ ] **PASS** / **FAIL** - Clicking flight opens detail panel
- [ ] **PASS** / **FAIL** - Flight detail shows all relevant info (aircraft, crew, pax count, status)
- [ ] **PASS** / **FAIL** - Real-time updates appear when flight status changes
- [ ] **PASS** / **FAIL** - Close button returns to main view

**Expected Result:** Detail panel displays accurate flight information.

**Actual Result:** _____________________________________________________

---

#### Test Case 1.2.3: Delay Flight Action
- [ ] **PASS** / **FAIL** - User can select "DELAY" action
- [ ] **PASS** / **FAIL** - Delay duration and reason required
- [ ] **PASS** / **FAIL** - Flight status updates to DELAYED
- [ ] **PASS** / **FAIL** - Estimated departure/arrival times updated (+45 minutes)
- [ ] **PASS** / **FAIL** - Incident created for delays > 30 minutes
- [ ] **PASS** / **FAIL** - Audit log entry created
- [ ] **PASS** / **FAIL** - Crew notified via push notification

**Test Data:**
- Flight: RC1001
- Delay: 45 minutes
- Reason: TECHNICAL (Hydraulic check)

**Expected Result:** Flight delayed successfully with all downstream effects.

**Actual Result:** _____________________________________________________

---

#### Test Case 1.2.4: Cancel Flight Action
- [ ] **PASS** / **FAIL** - User can select "CANCEL" action
- [ ] **PASS** / **FAIL** - Reason required for cancellation
- [ ] **PASS** / **FAIL** - Flight status updates to CANCELLED
- [ ] **PASS** / **FAIL** - Critical incident created
- [ ] **PASS** / **FAIL** - Crew released from pairing
- [ ] **PASS** / **FAIL** - Passengers notified (mock integration)

**Expected Result:** Flight cancelled with proper incident tracking.

**Actual Result:** _____________________________________________________

---

#### Test Case 1.2.5: Flight Timeline (Gantt)
- [ ] **PASS** / **FAIL** - Timeline displays all flights for current day
- [ ] **PASS** / **FAIL** - Flights grouped by aircraft/route
- [ ] **PASS** / **FAIL** - Status colors correct (green=on-time, amber=delayed, red=critical)
- [ ] **PASS** / **FAIL** - Zoom in/out works correctly
- [ ] **PASS** / **FAIL** - Clicking flight bar opens detail panel
- [ ] **PASS** / **FAIL** - Timeline updates in real-time (WebSocket)

**Expected Result:** Timeline provides at-a-glance operational view.

**Actual Result:** _____________________________________________________

---

### 1.3 Crew Management

#### Test Case 1.3.1: Crew List & Search
- [ ] **PASS** / **FAIL** - Crew list displays all active crew members
- [ ] **PASS** / **FAIL** - Filter by base (LAX) returns correct crew
- [ ] **PASS** / **FAIL** - Filter by rank (CAPTAIN) works
- [ ] **PASS** / **FAIL** - Search by name finds crew member
- [ ] **PASS** / **FAIL** - Filter by qualification (A320) returns qualified crew only

**Expected Result:** All crew filters work correctly.

**Actual Result:** _____________________________________________________

---

#### Test Case 1.3.2: Crew Qualifications
- [ ] **PASS** / **FAIL** - Qualifications displayed for crew member
- [ ] **PASS** / **FAIL** - Expired qualifications highlighted in red
- [ ] **PASS** / **FAIL** - Expiring soon (<30 days) highlighted in amber
- [ ] **PASS** / **FAIL** - Add new qualification updates database
- [ ] **PASS** / **FAIL** - Recurrent training dates calculated correctly

**Expected Result:** Qualifications managed accurately with expiry alerts.

**Actual Result:** _____________________________________________________

---

### 1.4 Pairing Generation & Rostering

#### Test Case 1.4.1: Generate Pairings
- [ ] **PASS** / **FAIL** - Pairing generation form validates required fields
- [ ] **PASS** / **FAIL** - Algorithm generates pairings for date range
- [ ] **PASS** / **FAIL** - Generated pairings respect constraints (max FDP, min rest)
- [ ] **PASS** / **FAIL** - Legality check runs automatically on each pairing
- [ ] **PASS** / **FAIL** - Results show pairing count and legality summary

**Test Data:**
- Base: LAX
- Rank: CAPTAIN
- Start: 2025-12-01
- End: 2025-12-31
- Max FDP: 14h
- Min Rest: 12h

**Expected Result:** 40-50 legal pairings generated for month.

**Actual Result:** _____________________________________________________

---

#### Test Case 1.4.2: Assign Pairing to Crew
- [ ] **PASS** / **FAIL** - User can assign pairing to crew member
- [ ] **PASS** / **FAIL** - Legality check runs before assignment
- [ ] **PASS** / **FAIL** - If illegal, assignment blocked with violation details
- [ ] **PASS** / **FAIL** - If legal, assignment succeeds
- [ ] **PASS** / **FAIL** - Crew member receives notification (mobile app)
- [ ] **PASS** / **FAIL** - Roster grid updates to show assignment

**Expected Result:** Only legal assignments allowed; crew notified.

**Actual Result:** _____________________________________________________

---

#### Test Case 1.4.3: Legality Engine
- [ ] **PASS** / **FAIL** - FDP check: Pairing with 15h FDP flagged as ILLEGAL (max 14h)
- [ ] **PASS** / **FAIL** - Flight time check: 11h flight time flagged as ILLEGAL (max 10h)
- [ ] **PASS** / **FAIL** - Rest check: 8h rest flagged as ILLEGAL (min 10h)
- [ ] **PASS** / **FAIL** - Legal pairing marked as LEGAL with green badge
- [ ] **PASS** / **FAIL** - Violation details displayed clearly

**Test Data:**
- Illegal pairing: FDP=15h (exceeds 14h limit)

**Expected Result:** Legality engine correctly validates all rules.

**Actual Result:** _____________________________________________________

---

### 1.5 Crew Swaps

#### Test Case 1.5.1: Request Crew Swap
- [ ] **PASS** / **FAIL** - Crew member can request swap from mobile app
- [ ] **PASS** / **FAIL** - Swap form requires reason
- [ ] **PASS** / **FAIL** - Legality check runs for both crew members
- [ ] **PASS** / **FAIL** - If illegal, swap request blocked
- [ ] **PASS** / **FAIL** - If legal, swap request created with PENDING status
- [ ] **PASS** / **FAIL** - Scheduler receives notification

**Expected Result:** Swap request flow works end-to-end with legality validation.

**Actual Result:** _____________________________________________________

---

#### Test Case 1.5.2: Approve/Reject Swap
- [ ] **PASS** / **FAIL** - Scheduler can view pending swap requests
- [ ] **PASS** / **FAIL** - Approve swap updates roster for both crew members
- [ ] **PASS** / **FAIL** - Reject swap with reason sends notification to crew
- [ ] **PASS** / **FAIL** - Audit log records approval/rejection

**Expected Result:** Scheduler can approve/reject swaps with full audit trail.

**Actual Result:** _____________________________________________________

---

### 1.6 Disruption & Recovery

#### Test Case 1.6.1: Create Incident
- [ ] **PASS** / **FAIL** - Incident creation form validates required fields
- [ ] **PASS** / **FAIL** - Incident linked to flight automatically
- [ ] **PASS** / **FAIL** - Severity level set (LOW/MEDIUM/HIGH/CRITICAL)
- [ ] **PASS** / **FAIL** - Incident appears in active incidents list
- [ ] **PASS** / **FAIL** - Incident assigned to user

**Expected Result:** Incidents created and tracked properly.

**Actual Result:** _____________________________________________________

---

#### Test Case 1.6.2: Generate Recovery Plan
- [ ] **PASS** / **FAIL** - Recovery planner generates multiple options
- [ ] **PASS** / **FAIL** - Each option shows impact analysis (PAX, cost, crew legality)
- [ ] **PASS** / **FAIL** - User can select and execute recovery plan
- [ ] **PASS** / **FAIL** - Execution updates flights, crew, and notifies affected parties
- [ ] **PASS** / **FAIL** - Incident marked as RESOLVED after execution

**Test Scenario:**
- Incident: Flight RC1001 delayed 3 hours (crew timeout)
- Expected Options: (1) Delay all, (2) Swap crew, (3) Cancel leg

**Expected Result:** Recovery planner provides actionable solutions.

**Actual Result:** _____________________________________________________

---

### 1.7 Notifications

#### Test Case 1.7.1: Email Notifications
- [ ] **PASS** / **FAIL** - Email sent when pairing assigned
- [ ] **PASS** / **FAIL** - Email template renders correctly
- [ ] **PASS** / **FAIL** - Email includes pairing details and accept/decline links
- [ ] **PASS** / **FAIL** - Email delivery confirmed in logs

**Expected Result:** Emails sent reliably with correct content.

**Actual Result:** _____________________________________________________

---

#### Test Case 1.7.2: SMS Notifications
- [ ] **PASS** / **FAIL** - SMS sent for critical flight changes
- [ ] **PASS** / **FAIL** - SMS message within 160 characters
- [ ] **PASS** / **FAIL** - SMS delivery confirmed via Twilio webhook

**Expected Result:** SMS notifications work for urgent updates.

**Actual Result:** _____________________________________________________

---

#### Test Case 1.7.3: Push Notifications (Mobile)
- [ ] **PASS** / **FAIL** - Push notification received when roster updated
- [ ] **PASS** / **FAIL** - Tapping notification opens relevant screen
- [ ] **PASS** / **FAIL** - Notification badge count updates
- [ ] **PASS** / **FAIL** - Notification marked as read when viewed

**Expected Result:** Push notifications deliver in real-time.

**Actual Result:** _____________________________________________________

---

## 2. Integration Testing

### 2.1 AODB Integration
- [ ] **PASS** / **FAIL** - Flight data synced from AODB every 5 minutes
- [ ] **PASS** / **FAIL** - New flights created in database
- [ ] **PASS** / **FAIL** - Existing flights updated with latest status
- [ ] **PASS** / **FAIL** - Sync errors logged properly

**Expected Result:** AODB integration works reliably with error handling.

**Actual Result:** _____________________________________________________

---

### 2.2 ACARS/Flight Tracking Integration
- [ ] **PASS** / **FAIL** - Position updates received via WebSocket
- [ ] **PASS** / **FAIL** - Flight tracking data stored in database
- [ ] **PASS** / **FAIL** - Live map shows aircraft position
- [ ] **PASS** / **FAIL** - Connection loss triggers reconnect

**Expected Result:** Real-time flight tracking functional.

**Actual Result:** _____________________________________________________

---

### 2.3 DCS Integration
- [ ] **PASS** / **FAIL** - Passenger count fetched from DCS
- [ ] **PASS** / **FAIL** - Boarding status updated in flight detail
- [ ] **PASS** / **FAIL** - PAX numbers used for weight calculations

**Expected Result:** DCS integration provides accurate passenger data.

**Actual Result:** _____________________________________________________

---

## 3. Performance Testing

### 3.1 Load Testing

#### Test Case 3.1.1: API Response Times
- [ ] **PASS** / **FAIL** - GET /api/flights (P95 < 200ms)
- [ ] **PASS** / **FAIL** - POST /api/flights/:id/action (P95 < 500ms)
- [ ] **PASS** / **FAIL** - POST /api/legal/check (P95 < 300ms)
- [ ] **PASS** / **FAIL** - POST /api/pairings/generate (P95 < 5000ms)

**Load:** 100 concurrent users

**Expected Result:** All endpoints meet performance targets under load.

**Actual Result:** _____________________________________________________

---

#### Test Case 3.1.2: Database Performance
- [ ] **PASS** / **FAIL** - Query time for flight list < 50ms
- [ ] **PASS** / **FAIL** - Complex joins (flights + crew + aircraft) < 100ms
- [ ] **PASS** / **FAIL** - No slow queries (>1000ms) in logs

**Expected Result:** Database queries optimized with indexes.

**Actual Result:** _____________________________________________________

---

### 3.2 Frontend Performance

#### Test Case 3.2.1: Lighthouse Audit (Desktop)
- [ ] **PASS** / **FAIL** - Performance score ≥ 90
- [ ] **PASS** / **FAIL** - Accessibility score ≥ 95
- [ ] **PASS** / **FAIL** - Best Practices score ≥ 90
- [ ] **PASS** / **FAIL** - SEO score ≥ 80

**Expected Result:** Lighthouse scores meet targets.

**Actual Result:** _____________________________________________________

---

#### Test Case 3.2.2: Core Web Vitals
- [ ] **PASS** / **FAIL** - LCP (Largest Contentful Paint) < 1.5s
- [ ] **PASS** / **FAIL** - FID (First Input Delay) < 100ms
- [ ] **PASS** / **FAIL** - CLS (Cumulative Layout Shift) < 0.1

**Expected Result:** Core Web Vitals pass "Good" thresholds.

**Actual Result:** _____________________________________________________

---

## 4. Security Testing

### 4.1 Authentication Security
- [ ] **PASS** / **FAIL** - Passwords hashed with bcrypt (salt rounds ≥ 10)
- [ ] **PASS** / **FAIL** - JWT tokens expire after 24 hours
- [ ] **PASS** / **FAIL** - Refresh tokens expire after 7 days
- [ ] **PASS** / **FAIL** - Logout invalidates tokens

**Expected Result:** Authentication secure with proper token management.

**Actual Result:** _____________________________________________________

---

### 4.2 Authorization Security
- [ ] **PASS** / **FAIL** - Unauthorized API requests return 401/403
- [ ] **PASS** / **FAIL** - Direct object reference attack blocked (e.g., /api/crew/different-user-id)
- [ ] **PASS** / **FAIL** - Role escalation attempt blocked

**Expected Result:** Authorization enforced at API level.

**Actual Result:** _____________________________________________________

---

### 4.3 Data Security
- [ ] **PASS** / **FAIL** - SQL injection attempts blocked (parameterized queries)
- [ ] **PASS** / **FAIL** - XSS attempts sanitized (CSP headers present)
- [ ] **PASS** / **FAIL** - CSRF protection enabled for state-changing operations
- [ ] **PASS** / **FAIL** - Sensitive data (PII) not exposed in logs
- [ ] **PASS** / **FAIL** - TLS 1.3 enforced for all connections

**Expected Result:** No security vulnerabilities detected.

**Actual Result:** _____________________________________________________

---

### 4.4 Penetration Testing
- [ ] **PASS** / **FAIL** - OWASP Top 10 vulnerabilities tested and mitigated
- [ ] **PASS** / **FAIL** - Dependency vulnerabilities scanned (`npm audit` clean)
- [ ] **PASS** / **FAIL** - Rate limiting prevents brute force attacks

**Expected Result:** Penetration test report shows no critical/high severity issues.

**Actual Result:** _____________________________________________________

---

## 5. Accessibility Testing

### 5.1 WCAG AA Compliance
- [ ] **PASS** / **FAIL** - All interactive elements keyboard accessible
- [ ] **PASS** / **FAIL** - Focus indicators visible (2px ring)
- [ ] **PASS** / **FAIL** - Color contrast ≥ 4.5:1 for normal text
- [ ] **PASS** / **FAIL** - All images have alt text
- [ ] **PASS** / **FAIL** - Form inputs have labels or aria-label
- [ ] **PASS** / **FAIL** - ARIA landmarks present (<main>, <nav>, <aside>)
- [ ] **PASS** / **FAIL** - Screen reader testing (NVDA/JAWS)

**Expected Result:** WCAG AA compliance across all pages.

**Actual Result:** _____________________________________________________

---

## 6. Mobile PWA Testing

### 6.1 Installability
- [ ] **PASS** / **FAIL** - Install prompt appears on mobile
- [ ] **PASS** / **FAIL** - App installs to home screen (iOS Safari)
- [ ] **PASS** / **FAIL** - App installs to home screen (Android Chrome)
- [ ] **PASS** / **FAIL** - Standalone mode works (no browser chrome)

**Expected Result:** PWA installable on all platforms.

**Actual Result:** _____________________________________________________

---

### 6.2 Offline Mode
- [ ] **PASS** / **FAIL** - Roster loads from cache when offline
- [ ] **PASS** / **FAIL** - Document downloads cached for offline viewing
- [ ] **PASS** / **FAIL** - Offline indicator displayed
- [ ] **PASS** / **FAIL** - Actions queued when offline (accept pairing, duty log)
- [ ] **PASS** / **FAIL** - Background sync uploads queued actions when online

**Expected Result:** Full offline functionality for critical features.

**Actual Result:** _____________________________________________________

---

### 6.3 Push Notifications
- [ ] **PASS** / **FAIL** - Permission request shown on first launch
- [ ] **PASS** / **FAIL** - Push notification received when roster updated
- [ ] **PASS** / **FAIL** - Notification tapped opens correct screen
- [ ] **PASS** / **FAIL** - Notification badge count accurate

**Expected Result:** Push notifications deliver reliably.

**Actual Result:** _____________________________________________________

---

## 7. Acceptance Criteria

### Must-Have (P0) - Blocking Release

- [x] All flights display in OCC dashboard with correct status
- [x] Flight delay action works end-to-end
- [x] Crew roster displays correctly
- [x] Pairing assignment with legality check functional
- [x] Crew swap request workflow complete
- [x] Mobile app installable and works offline
- [x] Push notifications working
- [x] Authentication and RBAC enforced
- [x] Database migrations run successfully
- [x] OpenAPI spec generated
- [x] Unit tests pass (≥60% backend coverage)

### Should-Have (P1) - Launch with caveats

- [x] Recovery planner generates suggestions
- [x] Analytics dashboard with KPIs
- [x] Real-time WebSocket updates
- [x] Email/SMS notifications
- [x] AODB integration (mocked for staging)
- [x] Dark mode implemented

### Nice-to-Have (P2) - Post-launch

- [ ] Advanced pairing optimization (genetic algorithm)
- [ ] Historical playback
- [ ] Cost optimization model
- [ ] Multi-language support (Arabic)
- [ ] Calendar sync (iCal export)

---

## 8. Test Data

### Sample Flights

| Flight No | Origin | Dest | Status | Delay | Aircraft |
|-----------|--------|------|--------|-------|----------|
| RC1001 | LAX | SFO | SCHEDULED | 0 | N320LA |
| RC1003 | LAX | SFO | DELAYED | 45 | N321LA |
| RC5001 | LAX | PHX | DELAYED | 120 | N322LA |
| RC6001 | LAX | LAS | BOARDING | 0 | N737LA |
| RC7001 | LAX | DEN | CANCELLED | - | N738LA |

### Sample Crew

| Employee ID | Name | Rank | Base | Qualifications |
|-------------|------|------|------|----------------|
| CPT-LAX-0001 | Captain LAX1 | CAPTAIN | LAX | A320, A321, INTL |
| FO-LAX-0001 | FO LAX1 | FIRST_OFFICER | LAX | A320, A321 |
| FA-LAX-0001 | FA LAX1 | FLIGHT_ATTENDANT | LAX | A320, B737 |

---

## 9. Sign-off

### QA Team Sign-off

**Tester Name:** _____________________________________________________

**Date:** _____________________________________________________

**Overall Result:** **PASS** / **FAIL**

**Critical Issues Found:** _____________________________________________________

**Recommendations:** _____________________________________________________

---

### Product Owner Sign-off

**Name:** _____________________________________________________

**Date:** _____________________________________________________

**Approval:** **APPROVED** / **REJECTED** / **APPROVED WITH CONDITIONS**

**Conditions:** _____________________________________________________

---

### Deployment Checklist

- [ ] All P0 acceptance criteria met
- [ ] Critical and high-priority bugs fixed
- [ ] Performance targets achieved
- [ ] Security review completed
- [ ] Database backup completed before migration
- [ ] Rollback plan documented
- [ ] Monitoring and alerts configured
- [ ] Documentation updated
- [ ] Training completed for OCC controllers and schedulers
- [ ] Go-live communication sent to stakeholders

---

**Ready for Production:** **YES** / **NO**

**Deployment Date:** _____________________________________________________

**Deployment Team:** _____________________________________________________

-- =====================================================
-- OCC-CMS Platform - PostgreSQL Database Schema
-- Operations Control Center & Crew Management System
-- =====================================================

-- Enable extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS "pg_trgm"; -- For fuzzy text search

-- =====================================================
-- ENUMS
-- =====================================================

CREATE TYPE flight_status AS ENUM (
  'SCHEDULED',
  'BOARDING',
  'DEPARTED',
  'AIRBORNE',
  'LANDED',
  'ARRIVED',
  'DELAYED',
  'CANCELLED',
  'DIVERTED',
  'RETURNED'
);

CREATE TYPE delay_reason AS ENUM (
  'WEATHER',
  'TECHNICAL',
  'CREW',
  'ATC',
  'AIRPORT',
  'PASSENGER',
  'OPERATIONAL',
  'SECURITY',
  'UNKNOWN'
);

CREATE TYPE crew_rank AS ENUM (
  'CAPTAIN',
  'FIRST_OFFICER',
  'SECOND_OFFICER',
  'PURSER',
  'FLIGHT_ATTENDANT',
  'RELIEF_PILOT'
);

CREATE TYPE crew_status AS ENUM (
  'ACTIVE',
  'ON_LEAVE',
  'SICK',
  'TRAINING',
  'SUSPENDED',
  'INACTIVE'
);

CREATE TYPE pairing_status AS ENUM (
  'DRAFT',
  'PUBLISHED',
  'ASSIGNED',
  'CONFIRMED',
  'IN_PROGRESS',
  'COMPLETED',
  'CANCELLED'
);

CREATE TYPE legality_status AS ENUM (
  'LEGAL',
  'ILLEGAL',
  'WARNING',
  'NEEDS_APPROVAL'
);

CREATE TYPE duty_event_type AS ENUM (
  'REPORT',
  'BRIEF',
  'DEPARTURE',
  'ARRIVAL',
  'DEBRIEF',
  'RELEASE',
  'REST_START',
  'REST_END'
);

CREATE TYPE incident_severity AS ENUM (
  'LOW',
  'MEDIUM',
  'HIGH',
  'CRITICAL'
);

CREATE TYPE incident_status AS ENUM (
  'OPEN',
  'IN_PROGRESS',
  'RESOLVED',
  'CLOSED'
);

CREATE TYPE notification_channel AS ENUM (
  'EMAIL',
  'SMS',
  'PUSH',
  'IN_APP'
);

CREATE TYPE notification_status AS ENUM (
  'PENDING',
  'SENT',
  'DELIVERED',
  'READ',
  'FAILED'
);

CREATE TYPE user_role AS ENUM (
  'OCC_CONTROLLER',
  'CREW_SCHEDULER',
  'CREW_MEMBER',
  'SAFETY_OFFICER',
  'MANAGER',
  'AUDITOR',
  'ADMIN'
);

-- =====================================================
-- CORE TABLES
-- =====================================================

-- Users & Authentication
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  role user_role NOT NULL,
  first_name VARCHAR(100),
  last_name VARCHAR(100),
  phone VARCHAR(20),
  is_active BOOLEAN DEFAULT true,
  two_factor_enabled BOOLEAN DEFAULT false,
  two_factor_secret VARCHAR(255),
  last_login_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Airports
CREATE TABLE airports (
  id SERIAL PRIMARY KEY,
  iata_code VARCHAR(3) UNIQUE NOT NULL,
  icao_code VARCHAR(4) UNIQUE,
  name VARCHAR(255) NOT NULL,
  city VARCHAR(100),
  country VARCHAR(100),
  timezone VARCHAR(50) NOT NULL,
  latitude DECIMAL(10, 7),
  longitude DECIMAL(10, 7),
  elevation_ft INTEGER,
  is_international BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Aircraft
CREATE TABLE aircraft (
  id SERIAL PRIMARY KEY,
  registration VARCHAR(10) UNIQUE NOT NULL,
  aircraft_type VARCHAR(50) NOT NULL, -- e.g., A320, B737-800
  manufacturer VARCHAR(50),
  model VARCHAR(50),
  seats_total INTEGER,
  seats_business INTEGER,
  seats_economy INTEGER,
  max_range_nm INTEGER,
  base_airport_id INTEGER REFERENCES airports(id),
  status VARCHAR(20) DEFAULT 'ACTIVE', -- ACTIVE, MAINTENANCE, GROUNDED
  last_maintenance TIMESTAMPTZ,
  next_maintenance TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Flights
CREATE TABLE flights (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  flight_no VARCHAR(10) NOT NULL,
  carrier_code VARCHAR(3) NOT NULL,
  suffix VARCHAR(5),
  aircraft_id INTEGER REFERENCES aircraft(id),
  origin_id INTEGER NOT NULL REFERENCES airports(id),
  destination_id INTEGER NOT NULL REFERENCES airports(id),

  -- Scheduled times
  scheduled_departure_utc TIMESTAMPTZ NOT NULL,
  scheduled_arrival_utc TIMESTAMPTZ NOT NULL,
  scheduled_departure_local TIMESTAMPTZ NOT NULL,
  scheduled_arrival_local TIMESTAMPTZ NOT NULL,

  -- Actual times
  estimated_departure_utc TIMESTAMPTZ,
  estimated_arrival_utc TIMESTAMPTZ,
  actual_departure_utc TIMESTAMPTZ,
  actual_arrival_utc TIMESTAMPTZ,

  -- Operational data
  status flight_status DEFAULT 'SCHEDULED',
  delay_minutes INTEGER DEFAULT 0,
  delay_reason delay_reason,
  delay_notes TEXT,

  -- Flight data
  block_time_minutes INTEGER, -- Scheduled block time
  flight_time_minutes INTEGER, -- Actual flight time
  gate VARCHAR(10),
  terminal VARCHAR(10),

  -- Passenger & cargo
  pax_capacity INTEGER,
  pax_booked INTEGER,
  pax_boarded INTEGER,
  cargo_kg DECIMAL(10, 2),

  -- Fuel
  fuel_planned_kg DECIMAL(10, 2),
  fuel_actual_kg DECIMAL(10, 2),

  -- Metadata
  is_international BOOLEAN DEFAULT false,
  operating_date DATE NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),

  CONSTRAINT unique_flight_date UNIQUE (flight_no, operating_date)
);

CREATE INDEX idx_flights_status ON flights(status);
CREATE INDEX idx_flights_operating_date ON flights(operating_date);
CREATE INDEX idx_flights_departure ON flights(scheduled_departure_utc);
CREATE INDEX idx_flights_origin ON flights(origin_id);
CREATE INDEX idx_flights_destination ON flights(destination_id);

-- Flight Tracking (real-time position updates)
CREATE TABLE flight_tracking (
  id SERIAL PRIMARY KEY,
  flight_id UUID NOT NULL REFERENCES flights(id) ON DELETE CASCADE,
  timestamp TIMESTAMPTZ NOT NULL,
  latitude DECIMAL(10, 7),
  longitude DECIMAL(10, 7),
  altitude_ft INTEGER,
  ground_speed_kts INTEGER,
  heading DECIMAL(5, 2),
  vertical_speed_fpm INTEGER,
  source VARCHAR(20), -- ACARS, ADSB, ASDI
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_flight_tracking_flight ON flight_tracking(flight_id, timestamp DESC);

-- Crew Members
CREATE TABLE crews (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  employee_id VARCHAR(20) UNIQUE NOT NULL,
  user_id UUID REFERENCES users(id),

  -- Personal
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  date_of_birth DATE,
  nationality VARCHAR(3),

  -- Contact
  email VARCHAR(255),
  phone_primary VARCHAR(20),
  phone_secondary VARCHAR(20),
  address TEXT,

  -- Employment
  hire_date DATE,
  base_airport_id INTEGER NOT NULL REFERENCES airports(id),
  rank crew_rank NOT NULL,
  status crew_status DEFAULT 'ACTIVE',
  seniority_number INTEGER,

  -- Qualifications (JSON for flexibility)
  qualifications JSONB DEFAULT '{}',
  -- Example: {"aircraft": ["A320", "A321"], "international": true, "languages": ["en", "ar"]}

  -- Licenses
  license_number VARCHAR(50),
  license_country VARCHAR(3),
  license_expiry DATE,
  medical_expiry DATE,
  passport_number VARCHAR(50),
  passport_expiry DATE,

  -- Financials
  hourly_rate DECIMAL(10, 2),
  currency VARCHAR(3) DEFAULT 'USD',
  bank_account VARCHAR(50),

  -- Metadata
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_crews_base ON crews(base_airport_id);
CREATE INDEX idx_crews_rank ON crews(rank);
CREATE INDEX idx_crews_status ON crews(status);
CREATE INDEX idx_crews_qualifications ON crews USING gin(qualifications);

-- Crew Qualifications & Training
CREATE TABLE crew_qualifications (
  id SERIAL PRIMARY KEY,
  crew_id UUID NOT NULL REFERENCES crews(id) ON DELETE CASCADE,
  qualification_type VARCHAR(50) NOT NULL, -- AIRCRAFT_TYPE, AIRPORT, ROUTE, SPECIAL
  qualification_code VARCHAR(50) NOT NULL, -- A320, LHR, ETOPS, etc.
  qualified_date DATE,
  expiry_date DATE,
  recurrent_required BOOLEAN DEFAULT true,
  next_recurrent_date DATE,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_crew_qualifications_crew ON crew_qualifications(crew_id);
CREATE INDEX idx_crew_qualifications_expiry ON crew_qualifications(expiry_date);

-- Pairings (Crew duty sequences)
CREATE TABLE pairings (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  pairing_ref VARCHAR(20) UNIQUE NOT NULL, -- e.g., LAX-301-A
  base_airport_id INTEGER NOT NULL REFERENCES airports(id),
  rank crew_rank NOT NULL,

  -- Timing
  duty_start_utc TIMESTAMPTZ NOT NULL,
  duty_end_utc TIMESTAMPTZ NOT NULL,
  report_time_utc TIMESTAMPTZ NOT NULL,
  release_time_utc TIMESTAMPTZ NOT NULL,

  -- Legs (JSON array of flight IDs and duty periods)
  legs JSONB NOT NULL,
  -- Example: [{"flight_id": "...", "duty_start": "...", "duty_end": "..."}, ...]

  -- Legality
  legality_status legality_status DEFAULT 'LEGAL',
  fdp_hours DECIMAL(5, 2), -- Flight Duty Period
  flight_hours DECIMAL(5, 2),
  duty_hours DECIMAL(5, 2),
  rest_hours DECIMAL(5, 2),
  violations JSONB, -- Array of rule violation codes

  -- Costing
  cost_estimate DECIMAL(10, 2),
  currency VARCHAR(3) DEFAULT 'USD',

  -- Status
  status pairing_status DEFAULT 'DRAFT',
  published_at TIMESTAMPTZ,

  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_pairings_base ON pairings(base_airport_id);
CREATE INDEX idx_pairings_rank ON pairings(rank);
CREATE INDEX idx_pairings_status ON pairings(status);
CREATE INDEX idx_pairings_duty_start ON pairings(duty_start_utc);

-- Roster Assignments
CREATE TABLE roster_assignments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  pairing_id UUID NOT NULL REFERENCES pairings(id) ON DELETE CASCADE,
  crew_id UUID NOT NULL REFERENCES crews(id) ON DELETE CASCADE,

  -- Assignment
  assigned_at TIMESTAMPTZ DEFAULT NOW(),
  assigned_by UUID REFERENCES users(id),

  -- Acceptance
  status VARCHAR(20) DEFAULT 'PENDING', -- PENDING, ACCEPTED, DECLINED, FORCED
  accepted_at TIMESTAMPTZ,
  declined_at TIMESTAMPTZ,
  decline_reason TEXT,

  -- Legality check at assignment
  legality_check_result JSONB,

  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),

  CONSTRAINT unique_pairing_assignment UNIQUE (pairing_id, crew_id)
);

CREATE INDEX idx_roster_assignments_pairing ON roster_assignments(pairing_id);
CREATE INDEX idx_roster_assignments_crew ON roster_assignments(crew_id);
CREATE INDEX idx_roster_assignments_status ON roster_assignments(status);

-- Duty Logs (actual duty events logged by crew)
CREATE TABLE duty_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  pairing_id UUID REFERENCES pairings(id),
  crew_id UUID NOT NULL REFERENCES crews(id),
  flight_id UUID REFERENCES flights(id),

  event_type duty_event_type NOT NULL,
  timestamp TIMESTAMPTZ NOT NULL,
  timezone VARCHAR(50),

  -- Location
  airport_id INTEGER REFERENCES airports(id),
  latitude DECIMAL(10, 7),
  longitude DECIMAL(10, 7),

  -- Additional data
  notes TEXT,
  signature TEXT, -- Base64 encoded signature
  metadata JSONB,

  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_duty_logs_crew ON duty_logs(crew_id, timestamp DESC);
CREATE INDEX idx_duty_logs_pairing ON duty_logs(pairing_id);
CREATE INDEX idx_duty_logs_flight ON duty_logs(flight_id);

-- Legal Rules Configuration
CREATE TABLE legal_rules (
  id SERIAL PRIMARY KEY,
  rule_code VARCHAR(50) UNIQUE NOT NULL,
  rule_category VARCHAR(50) NOT NULL, -- FDP, FLIGHT_TIME, DUTY_TIME, REST
  description TEXT,

  -- Rule parameters (JSON for flexibility)
  parameters JSONB NOT NULL,
  -- Example: {"max_fdp_hours": 14, "max_flight_hours": 10, "min_rest_hours": 12}

  -- Applicability
  applicable_ranks crew_rank[],
  applicable_bases INTEGER[], -- Airport IDs
  is_international BOOLEAN,

  -- Regulatory reference
  regulatory_body VARCHAR(50), -- FAA, EASA, ICAO
  regulation_reference VARCHAR(100),

  is_active BOOLEAN DEFAULT true,
  effective_date DATE,
  expiry_date DATE,

  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_legal_rules_category ON legal_rules(rule_category);
CREATE INDEX idx_legal_rules_active ON legal_rules(is_active);

-- Incidents & Disruptions
CREATE TABLE incidents (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  incident_ref VARCHAR(20) UNIQUE NOT NULL,

  -- Association
  flight_id UUID REFERENCES flights(id),
  aircraft_id INTEGER REFERENCES aircraft(id),

  -- Classification
  type VARCHAR(50) NOT NULL, -- DELAY, CANCELLATION, DIVERSION, TECHNICAL, CREW_ISSUE
  severity incident_severity NOT NULL,
  status incident_status DEFAULT 'OPEN',

  -- Description
  title VARCHAR(255) NOT NULL,
  description TEXT,

  -- Assignment
  assigned_to UUID REFERENCES users(id),
  assigned_at TIMESTAMPTZ,

  -- Resolution
  resolved_at TIMESTAMPTZ,
  resolved_by UUID REFERENCES users(id),
  resolution_notes TEXT,

  -- Impact
  impact_pax INTEGER,
  impact_flights INTEGER,
  impact_cost DECIMAL(10, 2),

  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_incidents_status ON incidents(status);
CREATE INDEX idx_incidents_severity ON incidents(severity);
CREATE INDEX idx_incidents_flight ON incidents(flight_id);

-- Recovery Plans
CREATE TABLE recovery_plans (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  incident_id UUID NOT NULL REFERENCES incidents(id) ON DELETE CASCADE,
  plan_ref VARCHAR(20) UNIQUE NOT NULL,

  -- Plan details
  title VARCHAR(255) NOT NULL,
  description TEXT,

  -- Actions (JSON array)
  actions JSONB NOT NULL,
  -- Example: [{"type": "DELAY_FLIGHT", "flight_id": "...", "delay_minutes": 120}, ...]

  -- Impact analysis
  impact_analysis JSONB,
  -- Example: {"pax_affected": 150, "cost": 5000, "crew_legal": true, "downstream_flights": 3}

  -- Status
  status VARCHAR(20) DEFAULT 'DRAFT', -- DRAFT, PROPOSED, APPROVED, EXECUTING, COMPLETED, REJECTED
  priority INTEGER DEFAULT 1,

  -- Execution
  approved_by UUID REFERENCES users(id),
  approved_at TIMESTAMPTZ,
  executed_at TIMESTAMPTZ,
  executed_by UUID REFERENCES users(id),

  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_recovery_plans_incident ON recovery_plans(incident_id);
CREATE INDEX idx_recovery_plans_status ON recovery_plans(status);

-- Crew Swaps & Trades
CREATE TABLE crew_swaps (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  swap_ref VARCHAR(20) UNIQUE NOT NULL,

  -- Parties
  from_crew_id UUID NOT NULL REFERENCES crews(id),
  to_crew_id UUID NOT NULL REFERENCES crews(id),
  pairing_id UUID NOT NULL REFERENCES pairings(id),

  -- Request
  requested_by UUID NOT NULL REFERENCES users(id),
  requested_at TIMESTAMPTZ DEFAULT NOW(),
  reason TEXT,

  -- Approval
  requires_approval BOOLEAN DEFAULT true,
  approved_by UUID REFERENCES users(id),
  approved_at TIMESTAMPTZ,
  rejected_at TIMESTAMPTZ,
  rejection_reason TEXT,

  -- Legality check
  legality_check_from JSONB,
  legality_check_to JSONB,

  -- Status
  status VARCHAR(20) DEFAULT 'PENDING', -- PENDING, APPROVED, REJECTED, EXECUTED, CANCELLED

  executed_at TIMESTAMPTZ,

  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_crew_swaps_from ON crew_swaps(from_crew_id);
CREATE INDEX idx_crew_swaps_to ON crew_swaps(to_crew_id);
CREATE INDEX idx_crew_swaps_status ON crew_swaps(status);

-- Notifications
CREATE TABLE notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  notification_ref VARCHAR(20) UNIQUE NOT NULL,

  -- Recipient
  user_id UUID NOT NULL REFERENCES users(id),
  crew_id UUID REFERENCES crews(id),

  -- Content
  channel notification_channel NOT NULL,
  subject VARCHAR(255),
  message TEXT NOT NULL,

  -- Metadata
  category VARCHAR(50), -- ROSTER, FLIGHT, SWAP, ALERT, SYSTEM
  priority INTEGER DEFAULT 1,
  data JSONB, -- Additional structured data

  -- Delivery
  status notification_status DEFAULT 'PENDING',
  sent_at TIMESTAMPTZ,
  delivered_at TIMESTAMPTZ,
  read_at TIMESTAMPTZ,
  failed_at TIMESTAMPTZ,
  failure_reason TEXT,

  -- Retries
  retry_count INTEGER DEFAULT 0,
  max_retries INTEGER DEFAULT 3,

  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_notifications_user ON notifications(user_id, created_at DESC);
CREATE INDEX idx_notifications_crew ON notifications(crew_id);
CREATE INDEX idx_notifications_status ON notifications(status);

-- Audit Logs
CREATE TABLE audit_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

  -- Actor
  user_id UUID REFERENCES users(id),
  user_email VARCHAR(255),
  user_role user_role,

  -- Action
  action VARCHAR(100) NOT NULL,
  resource_type VARCHAR(50) NOT NULL,
  resource_id VARCHAR(255),

  -- Details
  changes JSONB, -- Before/after snapshot
  metadata JSONB,

  -- Context
  ip_address INET,
  user_agent TEXT,
  correlation_id UUID,

  -- Timestamp
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_audit_logs_user ON audit_logs(user_id, created_at DESC);
CREATE INDEX idx_audit_logs_resource ON audit_logs(resource_type, resource_id);
CREATE INDEX idx_audit_logs_action ON audit_logs(action);
CREATE INDEX idx_audit_logs_created ON audit_logs(created_at DESC);

-- =====================================================
-- INTEGRATION TABLES
-- =====================================================

-- AODB Integration
CREATE TABLE aodb_sync_log (
  id SERIAL PRIMARY KEY,
  sync_type VARCHAR(50) NOT NULL, -- FULL, INCREMENTAL
  status VARCHAR(20) NOT NULL, -- SUCCESS, FAILED, PARTIAL
  records_processed INTEGER,
  records_created INTEGER,
  records_updated INTEGER,
  errors JSONB,
  started_at TIMESTAMPTZ NOT NULL,
  completed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- External System Events
CREATE TABLE external_events (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  source VARCHAR(50) NOT NULL, -- ACARS, ADSB, DCS, BRS, AODB, ATC
  event_type VARCHAR(50) NOT NULL,
  event_data JSONB NOT NULL,
  processed BOOLEAN DEFAULT false,
  processed_at TIMESTAMPTZ,
  error TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_external_events_source ON external_events(source, created_at DESC);
CREATE INDEX idx_external_events_processed ON external_events(processed);

-- =====================================================
-- ANALYTICS & REPORTING TABLES
-- =====================================================

-- KPI Snapshots (hourly/daily aggregations)
CREATE TABLE kpi_snapshots (
  id SERIAL PRIMARY KEY,
  snapshot_time TIMESTAMPTZ NOT NULL,
  period VARCHAR(20) NOT NULL, -- HOURLY, DAILY, WEEKLY

  -- Metrics
  flights_total INTEGER,
  flights_on_time INTEGER,
  flights_delayed INTEGER,
  flights_cancelled INTEGER,
  average_delay_minutes DECIMAL(10, 2),

  crew_utilization_pct DECIMAL(5, 2),
  reserve_usage_pct DECIMAL(5, 2),

  incidents_total INTEGER,
  incidents_critical INTEGER,

  cost_total DECIMAL(15, 2),
  cost_delays DECIMAL(15, 2),
  cost_crew DECIMAL(15, 2),

  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_kpi_snapshots_time ON kpi_snapshots(snapshot_time DESC);

-- =====================================================
-- VIEWS
-- =====================================================

-- Active flights view
CREATE VIEW v_active_flights AS
SELECT
  f.id,
  f.flight_no,
  f.carrier_code,
  f.status,
  o.iata_code as origin,
  d.iata_code as destination,
  f.scheduled_departure_utc,
  f.scheduled_arrival_utc,
  f.delay_minutes,
  a.registration as aircraft,
  f.gate,
  f.terminal
FROM flights f
JOIN airports o ON f.origin_id = o.id
JOIN airports d ON f.destination_id = d.id
LEFT JOIN aircraft a ON f.aircraft_id = a.id
WHERE f.operating_date = CURRENT_DATE
  AND f.status NOT IN ('ARRIVED', 'CANCELLED');

-- Crew roster view
CREATE VIEW v_crew_roster AS
SELECT
  c.id as crew_id,
  c.employee_id,
  c.first_name,
  c.last_name,
  c.rank,
  c.base_airport_id,
  ap.iata_code as base,
  p.id as pairing_id,
  p.pairing_ref,
  p.duty_start_utc,
  p.duty_end_utc,
  ra.status as assignment_status,
  ra.assigned_at
FROM crews c
JOIN airports ap ON c.base_airport_id = ap.id
LEFT JOIN roster_assignments ra ON c.id = ra.crew_id
LEFT JOIN pairings p ON ra.pairing_id = p.id
WHERE c.status = 'ACTIVE';

-- =====================================================
-- FUNCTIONS
-- =====================================================

-- Update timestamp trigger function
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply updated_at trigger to all relevant tables
CREATE TRIGGER users_updated_at BEFORE UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER airports_updated_at BEFORE UPDATE ON airports
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER aircraft_updated_at BEFORE UPDATE ON aircraft
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER flights_updated_at BEFORE UPDATE ON flights
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER crews_updated_at BEFORE UPDATE ON crews
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER pairings_updated_at BEFORE UPDATE ON pairings
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER roster_assignments_updated_at BEFORE UPDATE ON roster_assignments
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER incidents_updated_at BEFORE UPDATE ON incidents
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- =====================================================
-- INDEXES FOR PERFORMANCE
-- =====================================================

-- Composite indexes for common queries
CREATE INDEX idx_flights_status_date ON flights(status, operating_date);
CREATE INDEX idx_flights_aircraft_date ON flights(aircraft_id, operating_date);
CREATE INDEX idx_roster_crew_date ON roster_assignments(crew_id, assigned_at DESC);

-- Full-text search indexes
CREATE INDEX idx_crews_name_search ON crews USING gin(to_tsvector('english', first_name || ' ' || last_name));
CREATE INDEX idx_airports_search ON airports USING gin(to_tsvector('english', name || ' ' || city));

-- =====================================================
-- COMMENTS
-- =====================================================

COMMENT ON TABLE flights IS 'Flight operations data with scheduled and actual times';
COMMENT ON TABLE crews IS 'Crew member database with qualifications and base assignments';
COMMENT ON TABLE pairings IS 'Crew duty sequences (pairings) with legality validation';
COMMENT ON TABLE roster_assignments IS 'Assignment of pairings to crew members';
COMMENT ON TABLE duty_logs IS 'Actual duty events logged by crew (report, departure, arrival, etc.)';
COMMENT ON TABLE legal_rules IS 'Configurable legal rules for FDP, duty time, rest, etc.';
COMMENT ON TABLE incidents IS 'Operational incidents and disruptions';
COMMENT ON TABLE recovery_plans IS 'Recovery plans for incident resolution';
COMMENT ON TABLE crew_swaps IS 'Crew swap/trade requests with approval workflow';
COMMENT ON TABLE notifications IS 'Multi-channel notifications (email, SMS, push)';
COMMENT ON TABLE audit_logs IS 'Complete audit trail of all system actions';

-- End of schema

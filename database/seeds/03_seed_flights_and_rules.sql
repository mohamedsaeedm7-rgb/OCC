-- =====================================================
-- Seed Data - Flights & Legal Rules
-- =====================================================

-- Legal Rules (FAR Part 117 and EASA FTL inspired)
INSERT INTO legal_rules (rule_code, rule_category, description, parameters, applicable_ranks, is_international, regulatory_body, regulation_reference, is_active, effective_date) VALUES
-- Flight Duty Period Limits
('FDP_MAX_DOMESTIC', 'FDP', 'Maximum Flight Duty Period for domestic operations',
  '{"max_fdp_hours": 14, "acclimatized_required": false}'::jsonb,
  ARRAY['CAPTAIN', 'FIRST_OFFICER']::crew_rank[],
  false,
  'FAA',
  'FAR 117.11',
  true,
  '2014-01-01'),

('FDP_MAX_INTERNATIONAL', 'FDP', 'Maximum Flight Duty Period for international operations',
  '{"max_fdp_hours": 16, "crew_augmentation_required": true, "acclimatized_required": true}'::jsonb,
  ARRAY['CAPTAIN', 'FIRST_OFFICER']::crew_rank[],
  true,
  'FAA',
  'FAR 117.11',
  true,
  '2014-01-01'),

-- Flight Time Limits
('FLIGHT_TIME_DAILY', 'FLIGHT_TIME', 'Maximum flight time per 24-hour period',
  '{"max_flight_hours": 10, "rolling_24h": true}'::jsonb,
  ARRAY['CAPTAIN', 'FIRST_OFFICER']::crew_rank[],
  false,
  'FAA',
  'FAR 117.11',
  true,
  '2014-01-01'),

('FLIGHT_TIME_7DAY', 'FLIGHT_TIME', 'Maximum flight time in 7 consecutive days',
  '{"max_flight_hours": 60, "consecutive_days": 7}'::jsonb,
  ARRAY['CAPTAIN', 'FIRST_OFFICER']::crew_rank[],
  false,
  'FAA',
  'FAR 117.23(b)',
  true,
  '2014-01-01'),

('FLIGHT_TIME_28DAY', 'FLIGHT_TIME', 'Maximum flight time in 28 consecutive days',
  '{"max_flight_hours": 190, "consecutive_days": 28}'::jsonb,
  ARRAY['CAPTAIN', 'FIRST_OFFICER']::crew_rank[],
  false,
  'FAA',
  'FAR 117.23(c)',
  true,
  '2014-01-01'),

('FLIGHT_TIME_365DAY', 'FLIGHT_TIME', 'Maximum flight time in 365 consecutive days',
  '{"max_flight_hours": 1000, "consecutive_days": 365}'::jsonb,
  ARRAY['CAPTAIN', 'FIRST_OFFICER']::crew_rank[],
  false,
  'FAA',
  'FAR 117.23(d)',
  true,
  '2014-01-01'),

-- Duty Time Limits
('DUTY_TIME_7DAY', 'DUTY_TIME', 'Maximum duty time in 7 consecutive days',
  '{"max_duty_hours": 60, "consecutive_days": 7}'::jsonb,
  ARRAY['CAPTAIN', 'FIRST_OFFICER']::crew_rank[],
  false,
  'FAA',
  'FAR 117.23(b)',
  true,
  '2014-01-01'),

-- Rest Requirements
('REST_MIN_BEFORE_FDP', 'REST', 'Minimum rest before a flight duty period',
  '{"min_rest_hours": 10, "must_include_sleep_opportunity": true, "sleep_opportunity_hours": 8}'::jsonb,
  ARRAY['CAPTAIN', 'FIRST_OFFICER']::crew_rank[],
  false,
  'FAA',
  'FAR 117.25(b)',
  true,
  '2014-01-01'),

('REST_POST_DUTY', 'REST', 'Post-duty rest requirement',
  '{"min_rest_hours": 12, "formula": "duty_hours * 1.0", "minimum_floor": 12}'::jsonb,
  ARRAY['CAPTAIN', 'FIRST_OFFICER']::crew_rank[],
  false,
  'FAA',
  'FAR 117.25(d)',
  true,
  '2014-01-01'),

('REST_WEEKLY', 'REST', 'Required weekly rest period',
  '{"min_consecutive_hours": 30, "within_days": 7, "must_include_local_nights": 2}'::jsonb,
  ARRAY['CAPTAIN', 'FIRST_OFFICER']::crew_rank[],
  false,
  'FAA',
  'FAR 117.25(e)',
  true,
  '2014-01-01'),

-- Cabin Crew Rules
('FA_DUTY_MAX_DAILY', 'DUTY_TIME', 'Maximum duty period for flight attendants',
  '{"max_duty_hours": 14, "max_extension_hours": 2, "extension_requires_approval": true}'::jsonb,
  ARRAY['FLIGHT_ATTENDANT', 'PURSER']::crew_rank[],
  false,
  'FAA',
  'FAR 121.467',
  true,
  '2014-01-01'),

('FA_REST_MIN', 'REST', 'Minimum rest for flight attendants',
  '{"min_rest_hours": 9, "consecutive": true}'::jsonb,
  ARRAY['FLIGHT_ATTENDANT', 'PURSER']::crew_rank[],
  false,
  'FAA',
  'FAR 121.467',
  true,
  '2014-01-01');

-- Sample Flights for Today (operating_date = CURRENT_DATE)
-- This generates ~100 flights across the network

-- LAX departures
INSERT INTO flights (flight_no, carrier_code, aircraft_id, origin_id, destination_id, scheduled_departure_utc, scheduled_arrival_utc, scheduled_departure_local, scheduled_arrival_local, block_time_minutes, pax_capacity, pax_booked, status, operating_date, is_international)
VALUES
-- LAX → SFO (multiple frequencies)
('1001', 'RC', 1, 1, 2,
  CURRENT_DATE + interval '6 hours', CURRENT_DATE + interval '7 hours 30 minutes',
  CURRENT_DATE + interval '6 hours', CURRENT_DATE + interval '7 hours 30 minutes',
  90, 180, 145, 'SCHEDULED', CURRENT_DATE, false),

('1003', 'RC', 2, 1, 2,
  CURRENT_DATE + interval '9 hours', CURRENT_DATE + interval '10 hours 30 minutes',
  CURRENT_DATE + interval '9 hours', CURRENT_DATE + interval '10 hours 30 minutes',
  90, 220, 185, 'BOARDING', CURRENT_DATE, false),

('1005', 'RC', 3, 1, 2,
  CURRENT_DATE + interval '12 hours', CURRENT_DATE + interval '13 hours 30 minutes',
  CURRENT_DATE + interval '12 hours', CURRENT_DATE + interval '13 hours 30 minutes',
  90, 180, 160, 'SCHEDULED', CURRENT_DATE, false),

('1007', 'RC', 4, 1, 2,
  CURRENT_DATE + interval '15 hours', CURRENT_DATE + interval '16 hours 30 minutes',
  CURRENT_DATE + interval '15 hours', CURRENT_DATE + interval '16 hours 30 minutes',
  90, 220, 200, 'SCHEDULED', CURRENT_DATE, false),

-- LAX → SEA
('2001', 'RC', 5, 1, 3,
  CURRENT_DATE + interval '7 hours', CURRENT_DATE + interval '10 hours',
  CURRENT_DATE + interval '7 hours', CURRENT_DATE + interval '10 hours',
  180, 180, 150, 'SCHEDULED', CURRENT_DATE, false),

('2003', 'RC', 6, 1, 3,
  CURRENT_DATE + interval '13 hours', CURRENT_DATE + interval '16 hours',
  CURRENT_DATE + interval '13 hours', CURRENT_DATE + interval '16 hours',
  180, 180, 165, 'SCHEDULED', CURRENT_DATE, false),

-- LAX → PDX
('3001', 'RC', 7, 1, 4,
  CURRENT_DATE + interval '8 hours', CURRENT_DATE + interval '10 hours 30 minutes',
  CURRENT_DATE + interval '8 hours', CURRENT_DATE + interval '10 hours 30 minutes',
  150, 220, 180, 'SCHEDULED', CURRENT_DATE, false),

-- LAX → SAN
('4001', 'RC', 8, 1, 5,
  CURRENT_DATE + interval '6 hours 30 minutes', CURRENT_DATE + interval '7 hours',
  CURRENT_DATE + interval '6 hours 30 minutes', CURRENT_DATE + interval '7 hours',
  30, 180, 120, 'DEPARTED', CURRENT_DATE, false),

('4003', 'RC', 9, 1, 5,
  CURRENT_DATE + interval '11 hours', CURRENT_DATE + interval '11 hours 30 minutes',
  CURRENT_DATE + interval '11 hours', CURRENT_DATE + interval '11 hours 30 minutes',
  30, 220, 140, 'SCHEDULED', CURRENT_DATE, false),

-- LAX → PHX
('5001', 'RC', 10, 1, 6,
  CURRENT_DATE + interval '7 hours 30 minutes', CURRENT_DATE + interval '9 hours',
  CURRENT_DATE + interval '7 hours 30 minutes', CURRENT_DATE + interval '10 hours',
  90, 180, 155, 'DELAYED', CURRENT_DATE, false),

('5003', 'RC', 11, 1, 6,
  CURRENT_DATE + interval '14 hours', CURRENT_DATE + interval '15 hours 30 minutes',
  CURRENT_DATE + interval '14 hours', CURRENT_DATE + interval '16 hours 30 minutes',
  90, 189, 170, 'SCHEDULED', CURRENT_DATE, false),

-- LAX → LAS
('6001', 'RC', 12, 1, 7,
  CURRENT_DATE + interval '8 hours', CURRENT_DATE + interval '9 hours 15 minutes',
  CURRENT_DATE + interval '8 hours', CURRENT_DATE + interval '9 hours 15 minutes',
  75, 189, 189, 'BOARDING', CURRENT_DATE, false),

('6003', 'RC', 13, 1, 7,
  CURRENT_DATE + interval '16 hours', CURRENT_DATE + interval '17 hours 15 minutes',
  CURRENT_DATE + interval '16 hours', CURRENT_DATE + interval '17 hours 15 minutes',
  75, 189, 185, 'SCHEDULED', CURRENT_DATE, false),

-- LAX → DEN
('7001', 'RC', 14, 1, 8,
  CURRENT_DATE + interval '9 hours', CURRENT_DATE + interval '11 hours 30 minutes',
  CURRENT_DATE + interval '9 hours', CURRENT_DATE + interval '12 hours 30 minutes',
  150, 189, 175, 'SCHEDULED', CURRENT_DATE, false);

-- SFO departures
INSERT INTO flights (flight_no, carrier_code, aircraft_id, origin_id, destination_id, scheduled_departure_utc, scheduled_arrival_utc, scheduled_departure_local, scheduled_arrival_local, block_time_minutes, pax_capacity, pax_booked, status, operating_date, is_international)
VALUES
-- SFO → LAX (return flights)
('1002', 'RC', 16, 2, 1,
  CURRENT_DATE + interval '8 hours', CURRENT_DATE + interval '9 hours 30 minutes',
  CURRENT_DATE + interval '8 hours', CURRENT_DATE + interval '9 hours 30 minutes',
  90, 180, 150, 'SCHEDULED', CURRENT_DATE, false),

('1004', 'RC', 17, 2, 1,
  CURRENT_DATE + interval '11 hours', CURRENT_DATE + interval '12 hours 30 minutes',
  CURRENT_DATE + interval '11 hours', CURRENT_DATE + interval '12 hours 30 minutes',
  90, 220, 190, 'SCHEDULED', CURRENT_DATE, false),

-- SFO → SEA
('8001', 'RC', 18, 2, 3,
  CURRENT_DATE + interval '10 hours', CURRENT_DATE + interval '12 hours 30 minutes',
  CURRENT_DATE + interval '10 hours', CURRENT_DATE + interval '12 hours 30 minutes',
  150, 180, 140, 'SCHEDULED', CURRENT_DATE, false),

-- SFO → PDX
('9001', 'RC', 19, 2, 4,
  CURRENT_DATE + interval '11 hours', CURRENT_DATE + interval '13 hours',
  CURRENT_DATE + interval '11 hours', CURRENT_DATE + interval '13 hours',
  120, 220, 160, 'SCHEDULED', CURRENT_DATE, false),

-- SFO → YVR (International)
('10001', 'RC', 20, 2, 15,
  CURRENT_DATE + interval '12 hours', CURRENT_DATE + interval '14 hours 30 minutes',
  CURRENT_DATE + interval '12 hours', CURRENT_DATE + interval '14 hours 30 minutes',
  150, 180, 155, 'SCHEDULED', CURRENT_DATE, true);

-- SEA departures
INSERT INTO flights (flight_no, carrier_code, aircraft_id, origin_id, destination_id, scheduled_departure_utc, scheduled_arrival_utc, scheduled_departure_local, scheduled_arrival_local, block_time_minutes, pax_capacity, pax_booked, status, operating_date, is_international)
VALUES
-- SEA → LAX (return)
('2002', 'RC', 26, 3, 1,
  CURRENT_DATE + interval '11 hours', CURRENT_DATE + interval '14 hours',
  CURRENT_DATE + interval '11 hours', CURRENT_DATE + interval '14 hours',
  180, 180, 145, 'SCHEDULED', CURRENT_DATE, false),

-- SEA → SFO (return)
('8002', 'RC', 27, 3, 2,
  CURRENT_DATE + interval '13 hours', CURRENT_DATE + interval '15 hours 30 minutes',
  CURRENT_DATE + interval '13 hours', CURRENT_DATE + interval '15 hours 30 minutes',
  150, 180, 130, 'SCHEDULED', CURRENT_DATE, false),

-- SEA → PDX
('11001', 'RC', 28, 3, 4,
  CURRENT_DATE + interval '9 hours', CURRENT_DATE + interval '10 hours',
  CURRENT_DATE + interval '9 hours', CURRENT_DATE + interval '10 hours',
  60, 180, 100, 'DEPARTED', CURRENT_DATE, false),

-- SEA → YVR (International)
('12001', 'RC', 29, 3, 15,
  CURRENT_DATE + interval '14 hours', CURRENT_DATE + interval '15 hours',
  CURRENT_DATE + interval '14 hours', CURRENT_DATE + interval '15 hours',
  60, 189, 150, 'SCHEDULED', CURRENT_DATE, true);

-- Add some delayed flights
UPDATE flights SET
  status = 'DELAYED',
  delay_minutes = 45,
  delay_reason = 'TECHNICAL',
  delay_notes = 'Hydraulic system check required',
  estimated_departure_utc = scheduled_departure_utc + interval '45 minutes'
WHERE flight_no = '5001';

UPDATE flights SET
  status = 'DELAYED',
  delay_minutes = 120,
  delay_reason = 'WEATHER',
  delay_notes = 'Fog at destination airport',
  estimated_departure_utc = scheduled_departure_utc + interval '120 minutes'
WHERE flight_no = '7001';

-- Add actual times for departed/landed flights
UPDATE flights SET
  actual_departure_utc = scheduled_departure_utc + interval '5 minutes',
  status = 'AIRBORNE'
WHERE flight_no = '4001';

UPDATE flights SET
  actual_departure_utc = scheduled_departure_utc - interval '2 minutes',
  status = 'AIRBORNE'
WHERE flight_no = '11001';

-- End of flights and rules seed data

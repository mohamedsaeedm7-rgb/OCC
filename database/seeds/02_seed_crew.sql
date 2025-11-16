-- =====================================================
-- Seed Data - Crew Members (500 crew across 3 bases)
-- =====================================================

-- Helper: Generate crew user accounts first
DO $$
DECLARE
  v_user_id UUID;
BEGIN
  -- LAX Base Captains (30)
  FOR i IN 1..30 LOOP
    INSERT INTO users (email, password_hash, role, first_name, last_name, is_active)
    VALUES (
      'cpt.lax' || i || '@airline.com',
      '$2b$10$CrewHashedPassword',
      'CREW_MEMBER',
      'Captain',
      'LAX' || i,
      true
    );
  END LOOP;

  -- LAX Base First Officers (40)
  FOR i IN 1..40 LOOP
    INSERT INTO users (email, password_hash, role, first_name, last_name, is_active)
    VALUES (
      'fo.lax' || i || '@airline.com',
      '$2b$10$CrewHashedPassword',
      'CREW_MEMBER',
      'FO',
      'LAX' || i,
      true
    );
  END LOOP;

  -- LAX Base Flight Attendants (80)
  FOR i IN 1..80 LOOP
    INSERT INTO users (email, password_hash, role, first_name, last_name, is_active)
    VALUES (
      'fa.lax' || i || '@airline.com',
      '$2b$10$CrewHashedPassword',
      'CREW_MEMBER',
      'FA',
      'LAX' || i,
      true
    );
  END LOOP;

  -- SFO Base Captains (20)
  FOR i IN 1..20 LOOP
    INSERT INTO users (email, password_hash, role, first_name, last_name, is_active)
    VALUES (
      'cpt.sfo' || i || '@airline.com',
      '$2b$10$CrewHashedPassword',
      'CREW_MEMBER',
      'Captain',
      'SFO' || i,
      true
    );
  END LOOP;

  -- SFO Base First Officers (30)
  FOR i IN 1..30 LOOP
    INSERT INTO users (email, password_hash, role, first_name, last_name, is_active)
    VALUES (
      'fo.sfo' || i || '@airline.com',
      '$2b$10$CrewHashedPassword',
      'CREW_MEMBER',
      'FO',
      'SFO' || i,
      true
    );
  END LOOP;

  -- SFO Base Flight Attendants (60)
  FOR i IN 1..60 LOOP
    INSERT INTO users (email, password_hash, role, first_name, last_name, is_active)
    VALUES (
      'fa.sfo' || i || '@airline.com',
      '$2b$10$CrewHashedPassword',
      'CREW_MEMBER',
      'FA',
      'SFO' || i,
      true
    );
  END LOOP;

  -- SEA Base Captains (15)
  FOR i IN 1..15 LOOP
    INSERT INTO users (email, password_hash, role, first_name, last_name, is_active)
    VALUES (
      'cpt.sea' || i || '@airline.com',
      '$2b$10$CrewHashedPassword',
      'CREW_MEMBER',
      'Captain',
      'SEA' || i,
      true
    );
  END LOOP;

  -- SEA Base First Officers (20)
  FOR i IN 1..20 LOOP
    INSERT INTO users (email, password_hash, role, first_name, last_name, is_active)
    VALUES (
      'fo.sea' || i || '@airline.com',
      '$2b$10$CrewHashedPassword',
      'CREW_MEMBER',
      'FO',
      'SEA' || i,
      true
    );
  END LOOP;

  -- SEA Base Flight Attendants (40)
  FOR i IN 1..40 LOOP
    INSERT INTO users (email, password_hash, role, first_name, last_name, is_active)
    VALUES (
      'fa.sea' || i || '@airline.com',
      '$2b$10$CrewHashedPassword',
      'CREW_MEMBER',
      'FA',
      'SEA' || i,
      true
    );
  END LOOP;
END $$;

-- LAX Base Crew Members
-- Captains (30)
INSERT INTO crews (employee_id, user_id, first_name, last_name, date_of_birth, nationality, email, phone_primary, hire_date, base_airport_id, rank, status, seniority_number, qualifications, license_number, license_country, license_expiry, medical_expiry, passport_number, passport_expiry, hourly_rate, currency)
SELECT
  'CPT-LAX-' || LPAD(i::text, 4, '0'),
  u.id,
  'Captain',
  'LAX' || i,
  DATE '1975-01-01' + (i || ' years')::interval,
  'USA',
  'cpt.lax' || i || '@airline.com',
  '+1-310-555-' || LPAD((1000 + i)::text, 4, '0'),
  DATE '2005-01-01' + (i || ' months')::interval,
  1, -- LAX
  'CAPTAIN',
  'ACTIVE',
  i,
  jsonb_build_object(
    'aircraft', ARRAY['A320', 'A321', 'B737-800'],
    'international', true,
    'languages', ARRAY['en'],
    'airports', ARRAY['LAX', 'SFO', 'SEA', 'PDX', 'SAN', 'PHX', 'LAS', 'DEN', 'YVR'],
    'etops', true
  ),
  'ATP' || LPAD((100000 + i)::text, 6, '0'),
  'USA',
  CURRENT_DATE + interval '2 years',
  CURRENT_DATE + interval '1 year',
  'US' || LPAD((100000000 + i)::text, 9, '0'),
  CURRENT_DATE + interval '5 years',
  185.50,
  'USD'
FROM generate_series(1, 30) i
JOIN users u ON u.email = 'cpt.lax' || i || '@airline.com';

-- First Officers (40)
INSERT INTO crews (employee_id, user_id, first_name, last_name, date_of_birth, nationality, email, phone_primary, hire_date, base_airport_id, rank, status, seniority_number, qualifications, license_number, license_country, license_expiry, medical_expiry, passport_number, passport_expiry, hourly_rate, currency)
SELECT
  'FO-LAX-' || LPAD(i::text, 4, '0'),
  u.id,
  'FirstOfficer',
  'LAX' || i,
  DATE '1985-01-01' + (i || ' years')::interval,
  'USA',
  'fo.lax' || i || '@airline.com',
  '+1-310-555-' || LPAD((2000 + i)::text, 4, '0'),
  DATE '2015-01-01' + (i || ' months')::interval,
  1, -- LAX
  'FIRST_OFFICER',
  'ACTIVE',
  100 + i,
  jsonb_build_object(
    'aircraft', ARRAY['A320', 'A321'],
    'international', CASE WHEN i % 3 = 0 THEN true ELSE false END,
    'languages', ARRAY['en'],
    'airports', ARRAY['LAX', 'SFO', 'SEA', 'PDX', 'SAN', 'PHX', 'LAS']
  ),
  'CPL' || LPAD((200000 + i)::text, 6, '0'),
  'USA',
  CURRENT_DATE + interval '2 years',
  CURRENT_DATE + interval '1 year',
  'US' || LPAD((200000000 + i)::text, 9, '0'),
  CURRENT_DATE + interval '5 years',
  95.75,
  'USD'
FROM generate_series(1, 40) i
JOIN users u ON u.email = 'fo.lax' || i || '@airline.com';

-- Flight Attendants (80)
INSERT INTO crews (employee_id, user_id, first_name, last_name, date_of_birth, nationality, email, phone_primary, hire_date, base_airport_id, rank, status, seniority_number, qualifications, license_number, license_country, license_expiry, medical_expiry, passport_number, passport_expiry, hourly_rate, currency)
SELECT
  'FA-LAX-' || LPAD(i::text, 4, '0'),
  u.id,
  'FlightAttendant',
  'LAX' || i,
  DATE '1990-01-01' + (i || ' years')::interval,
  'USA',
  'fa.lax' || i || '@airline.com',
  '+1-310-555-' || LPAD((3000 + i)::text, 4, '0'),
  DATE '2018-01-01' + (i || ' months')::interval,
  1, -- LAX
  CASE WHEN i % 10 = 0 THEN 'PURSER' ELSE 'FLIGHT_ATTENDANT' END,
  'ACTIVE',
  200 + i,
  jsonb_build_object(
    'aircraft', ARRAY['A320', 'A321', 'B737-800'],
    'international', CASE WHEN i % 2 = 0 THEN true ELSE false END,
    'languages', CASE WHEN i % 5 = 0 THEN ARRAY['en', 'es'] ELSE ARRAY['en'] END,
    'safety_trained', true,
    'first_aid', true
  ),
  'FA' || LPAD((300000 + i)::text, 6, '0'),
  'USA',
  CURRENT_DATE + interval '3 years',
  CURRENT_DATE + interval '1 year',
  'US' || LPAD((300000000 + i)::text, 9, '0'),
  CURRENT_DATE + interval '5 years',
  42.50,
  'USD'
FROM generate_series(1, 80) i
JOIN users u ON u.email = 'fa.lax' || i || '@airline.com';

-- SFO Base Crew Members
-- Captains (20)
INSERT INTO crews (employee_id, user_id, first_name, last_name, date_of_birth, nationality, email, phone_primary, hire_date, base_airport_id, rank, status, seniority_number, qualifications, license_number, license_country, license_expiry, medical_expiry, passport_number, passport_expiry, hourly_rate, currency)
SELECT
  'CPT-SFO-' || LPAD(i::text, 4, '0'),
  u.id,
  'Captain',
  'SFO' || i,
  DATE '1975-01-01' + (i || ' years')::interval,
  'USA',
  'cpt.sfo' || i || '@airline.com',
  '+1-415-555-' || LPAD((1000 + i)::text, 4, '0'),
  DATE '2006-01-01' + (i || ' months')::interval,
  2, -- SFO
  'CAPTAIN',
  'ACTIVE',
  500 + i,
  jsonb_build_object(
    'aircraft', ARRAY['A320', 'A321', 'B737-800'],
    'international', true,
    'languages', ARRAY['en'],
    'airports', ARRAY['SFO', 'LAX', 'SEA', 'PDX', 'DEN', 'ORD'],
    'etops', true
  ),
  'ATP' || LPAD((500000 + i)::text, 6, '0'),
  'USA',
  CURRENT_DATE + interval '2 years',
  CURRENT_DATE + interval '1 year',
  'US' || LPAD((500000000 + i)::text, 9, '0'),
  CURRENT_DATE + interval '5 years',
  185.50,
  'USD'
FROM generate_series(1, 20) i
JOIN users u ON u.email = 'cpt.sfo' || i || '@airline.com';

-- First Officers (30)
INSERT INTO crews (employee_id, user_id, first_name, last_name, date_of_birth, nationality, email, phone_primary, hire_date, base_airport_id, rank, status, seniority_number, qualifications, license_number, license_country, license_expiry, medical_expiry, passport_number, passport_expiry, hourly_rate, currency)
SELECT
  'FO-SFO-' || LPAD(i::text, 4, '0'),
  u.id,
  'FirstOfficer',
  'SFO' || i,
  DATE '1985-01-01' + (i || ' years')::interval,
  'USA',
  'fo.sfo' || i || '@airline.com',
  '+1-415-555-' || LPAD((2000 + i)::text, 4, '0'),
  DATE '2016-01-01' + (i || ' months')::interval,
  2, -- SFO
  'FIRST_OFFICER',
  'ACTIVE',
  600 + i,
  jsonb_build_object(
    'aircraft', ARRAY['A320', 'A321'],
    'international', CASE WHEN i % 3 = 0 THEN true ELSE false END,
    'languages', ARRAY['en'],
    'airports', ARRAY['SFO', 'LAX', 'SEA', 'PDX', 'DEN']
  ),
  'CPL' || LPAD((600000 + i)::text, 6, '0'),
  'USA',
  CURRENT_DATE + interval '2 years',
  CURRENT_DATE + interval '1 year',
  'US' || LPAD((600000000 + i)::text, 9, '0'),
  CURRENT_DATE + interval '5 years',
  95.75,
  'USD'
FROM generate_series(1, 30) i
JOIN users u ON u.email = 'fo.sfo' || i || '@airline.com';

-- Flight Attendants (60)
INSERT INTO crews (employee_id, user_id, first_name, last_name, date_of_birth, nationality, email, phone_primary, hire_date, base_airport_id, rank, status, seniority_number, qualifications, license_number, license_country, license_expiry, medical_expiry, passport_number, passport_expiry, hourly_rate, currency)
SELECT
  'FA-SFO-' || LPAD(i::text, 4, '0'),
  u.id,
  'FlightAttendant',
  'SFO' || i,
  DATE '1990-01-01' + (i || ' years')::interval,
  'USA',
  'fa.sfo' || i || '@airline.com',
  '+1-415-555-' || LPAD((3000 + i)::text, 4, '0'),
  DATE '2019-01-01' + (i || ' months')::interval,
  2, -- SFO
  CASE WHEN i % 10 = 0 THEN 'PURSER' ELSE 'FLIGHT_ATTENDANT' END,
  'ACTIVE',
  700 + i,
  jsonb_build_object(
    'aircraft', ARRAY['A320', 'A321', 'B737-800'],
    'international', CASE WHEN i % 2 = 0 THEN true ELSE false END,
    'languages', CASE WHEN i % 5 = 0 THEN ARRAY['en', 'es'] ELSE ARRAY['en'] END,
    'safety_trained', true,
    'first_aid', true
  ),
  'FA' || LPAD((700000 + i)::text, 6, '0'),
  'USA',
  CURRENT_DATE + interval '3 years',
  CURRENT_DATE + interval '1 year',
  'US' || LPAD((700000000 + i)::text, 9, '0'),
  CURRENT_DATE + interval '5 years',
  42.50,
  'USD'
FROM generate_series(1, 60) i
JOIN users u ON u.email = 'fa.sfo' || i || '@airline.com';

-- SEA Base Crew Members
-- Captains (15)
INSERT INTO crews (employee_id, user_id, first_name, last_name, date_of_birth, nationality, email, phone_primary, hire_date, base_airport_id, rank, status, seniority_number, qualifications, license_number, license_country, license_expiry, medical_expiry, passport_number, passport_expiry, hourly_rate, currency)
SELECT
  'CPT-SEA-' || LPAD(i::text, 4, '0'),
  u.id,
  'Captain',
  'SEA' || i,
  DATE '1975-01-01' + (i || ' years')::interval,
  'USA',
  'cpt.sea' || i || '@airline.com',
  '+1-206-555-' || LPAD((1000 + i)::text, 4, '0'),
  DATE '2007-01-01' + (i || ' months')::interval,
  3, -- SEA
  'CAPTAIN',
  'ACTIVE',
  900 + i,
  jsonb_build_object(
    'aircraft', ARRAY['A320', 'B737-800'],
    'international', true,
    'languages', ARRAY['en'],
    'airports', ARRAY['SEA', 'LAX', 'SFO', 'PDX', 'YVR'],
    'etops', true
  ),
  'ATP' || LPAD((900000 + i)::text, 6, '0'),
  'USA',
  CURRENT_DATE + interval '2 years',
  CURRENT_DATE + interval '1 year',
  'US' || LPAD((900000000 + i)::text, 9, '0'),
  CURRENT_DATE + interval '5 years',
  185.50,
  'USD'
FROM generate_series(1, 15) i
JOIN users u ON u.email = 'cpt.sea' || i || '@airline.com';

-- First Officers (20)
INSERT INTO crews (employee_id, user_id, first_name, last_name, date_of_birth, nationality, email, phone_primary, hire_date, base_airport_id, rank, status, seniority_number, qualifications, license_number, license_country, license_expiry, medical_expiry, passport_number, passport_expiry, hourly_rate, currency)
SELECT
  'FO-SEA-' || LPAD(i::text, 4, '0'),
  u.id,
  'FirstOfficer',
  'SEA' || i,
  DATE '1985-01-01' + (i || ' years')::interval,
  'USA',
  'fo.sea' || i || '@airline.com',
  '+1-206-555-' || LPAD((2000 + i)::text, 4, '0'),
  DATE '2017-01-01' + (i || ' months')::interval,
  3, -- SEA
  'FIRST_OFFICER',
  'ACTIVE',
  1000 + i,
  jsonb_build_object(
    'aircraft', ARRAY['A320', 'B737-800'],
    'international', CASE WHEN i % 3 = 0 THEN true ELSE false END,
    'languages', ARRAY['en'],
    'airports', ARRAY['SEA', 'LAX', 'SFO', 'PDX', 'YVR']
  ),
  'CPL' || LPAD((1000000 + i)::text, 7, '0'),
  'USA',
  CURRENT_DATE + interval '2 years',
  CURRENT_DATE + interval '1 year',
  'US' || LPAD((1000000000 + i)::text, 10, '0'),
  CURRENT_DATE + interval '5 years',
  95.75,
  'USD'
FROM generate_series(1, 20) i
JOIN users u ON u.email = 'fo.sea' || i || '@airline.com';

-- Flight Attendants (40)
INSERT INTO crews (employee_id, user_id, first_name, last_name, date_of_birth, nationality, email, phone_primary, hire_date, base_airport_id, rank, status, seniority_number, qualifications, license_number, license_country, license_expiry, medical_expiry, passport_number, passport_expiry, hourly_rate, currency)
SELECT
  'FA-SEA-' || LPAD(i::text, 4, '0'),
  u.id,
  'FlightAttendant',
  'SEA' || i,
  DATE '1990-01-01' + (i || ' years')::interval,
  'USA',
  'fa.sea' || i || '@airline.com',
  '+1-206-555-' || LPAD((3000 + i)::text, 4, '0'),
  DATE '2020-01-01' + (i || ' months')::interval,
  3, -- SEA
  CASE WHEN i % 10 = 0 THEN 'PURSER' ELSE 'FLIGHT_ATTENDANT' END,
  'ACTIVE',
  1100 + i,
  jsonb_build_object(
    'aircraft', ARRAY['A320', 'B737-800'],
    'international', CASE WHEN i % 2 = 0 THEN true ELSE false END,
    'languages', CASE WHEN i % 5 = 0 THEN ARRAY['en', 'es'] ELSE ARRAY['en'] END,
    'safety_trained', true,
    'first_aid', true
  ),
  'FA' || LPAD((1100000 + i)::text, 7, '0'),
  'USA',
  CURRENT_DATE + interval '3 years',
  CURRENT_DATE + interval '1 year',
  'US' || LPAD((1100000000 + i)::text, 10, '0'),
  CURRENT_DATE + interval '5 years',
  42.50,
  'USD'
FROM generate_series(1, 40) i
JOIN users u ON u.email = 'fa.sea' || i || '@airline.com';

-- Add crew qualifications for sample crew
INSERT INTO crew_qualifications (crew_id, qualification_type, qualification_code, qualified_date, expiry_date, recurrent_required, next_recurrent_date)
SELECT
  c.id,
  'AIRCRAFT_TYPE',
  unnest(ARRAY['A320', 'A321', 'B737-800']),
  c.hire_date + interval '3 months',
  CURRENT_DATE + interval '2 years',
  true,
  CURRENT_DATE + interval '1 year'
FROM crews c
WHERE c.rank IN ('CAPTAIN', 'FIRST_OFFICER')
LIMIT 50;

-- End of crew seed data

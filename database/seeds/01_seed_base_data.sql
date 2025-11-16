-- =====================================================
-- Seed Data - Base Data (Airports, Aircraft, Users)
-- =====================================================

-- Airports (Major hubs for regional carrier)
INSERT INTO airports (iata_code, icao_code, name, city, country, timezone, latitude, longitude, elevation_ft, is_international) VALUES
('LAX', 'KLAX', 'Los Angeles International Airport', 'Los Angeles', 'USA', 'America/Los_Angeles', 33.942536, -118.408075, 125, true),
('SFO', 'KSFO', 'San Francisco International Airport', 'San Francisco', 'USA', 'America/Los_Angeles', 37.618972, -122.374889, 13, true),
('SEA', 'KSEA', 'Seattle-Tacoma International Airport', 'Seattle', 'USA', 'America/Los_Angeles', 47.449, -122.309306, 433, true),
('PDX', 'KPDX', 'Portland International Airport', 'Portland', 'USA', 'America/Los_Angeles', 45.588722, -122.5975, 30, true),
('SAN', 'KSAN', 'San Diego International Airport', 'San Diego', 'USA', 'America/Los_Angeles', 32.733556, -117.189667, 17, false),
('PHX', 'KPHX', 'Phoenix Sky Harbor International Airport', 'Phoenix', 'USA', 'America/Phoenix', 33.434278, -112.011583, 1135, true),
('LAS', 'KLAS', 'Las Vegas Harry Reid International Airport', 'Las Vegas', 'USA', 'America/Los_Angeles', 36.080056, -115.15225, 2181, true),
('DEN', 'KDEN', 'Denver International Airport', 'Denver', 'USA', 'America/Denver', 39.861656, -104.673178, 5431, true),
('ORD', 'KORD', 'Chicago O''Hare International Airport', 'Chicago', 'USA', 'America/Chicago', 41.978603, -87.904842, 672, true),
('DFW', 'KDFW', 'Dallas/Fort Worth International Airport', 'Dallas', 'USA', 'America/Chicago', 32.896828, -97.037997, 607, true),
('JFK', 'KJFK', 'John F. Kennedy International Airport', 'New York', 'USA', 'America/New_York', 40.639751, -73.778925, 13, true),
('BOS', 'KBOS', 'Boston Logan International Airport', 'Boston', 'USA', 'America/New_York', 42.364347, -71.005181, 20, true),
('MIA', 'KMIA', 'Miami International Airport', 'Miami', 'USA', 'America/New_York', 25.79325, -80.290556, 8, true),
('ATL', 'KATL', 'Hartsfield-Jackson Atlanta International Airport', 'Atlanta', 'USA', 'America/New_York', 33.640067, -84.427956, 1026, true),
('YVR', 'CYVR', 'Vancouver International Airport', 'Vancouver', 'Canada', 'America/Vancouver', 49.193889, -123.184444, 14, true);

-- Aircraft (Regional fleet: A320 family and B737)
INSERT INTO aircraft (registration, aircraft_type, manufacturer, model, seats_total, seats_business, seats_economy, max_range_nm, base_airport_id, status) VALUES
-- LAX Base (30 aircraft)
('N320LA', 'A320', 'Airbus', 'A320-200', 180, 12, 168, 3300, 1, 'ACTIVE'),
('N321LA', 'A321', 'Airbus', 'A321-200', 220, 16, 204, 3200, 1, 'ACTIVE'),
('N322LA', 'A320', 'Airbus', 'A320-200', 180, 12, 168, 3300, 1, 'ACTIVE'),
('N323LA', 'A321', 'Airbus', 'A321-200', 220, 16, 204, 3200, 1, 'ACTIVE'),
('N324LA', 'A320', 'Airbus', 'A320-200', 180, 12, 168, 3300, 1, 'ACTIVE'),
('N325LA', 'A320', 'Airbus', 'A320-200', 180, 12, 168, 3300, 1, 'ACTIVE'),
('N326LA', 'A321', 'Airbus', 'A321-200', 220, 16, 204, 3200, 1, 'ACTIVE'),
('N327LA', 'A320', 'Airbus', 'A320-200', 180, 12, 168, 3300, 1, 'ACTIVE'),
('N328LA', 'A321', 'Airbus', 'A321-200', 220, 16, 204, 3200, 1, 'ACTIVE'),
('N329LA', 'A320', 'Airbus', 'A320-200', 180, 12, 168, 3300, 1, 'ACTIVE'),
('N737LA', 'B737-800', 'Boeing', '737-800', 189, 16, 173, 2935, 1, 'ACTIVE'),
('N738LA', 'B737-800', 'Boeing', '737-800', 189, 16, 173, 2935, 1, 'ACTIVE'),
('N739LA', 'B737-800', 'Boeing', '737-800', 189, 16, 173, 2935, 1, 'ACTIVE'),
('N740LA', 'B737-800', 'Boeing', '737-800', 189, 16, 173, 2935, 1, 'ACTIVE'),
('N741LA', 'B737-MAX8', 'Boeing', '737-MAX8', 178, 16, 162, 3550, 1, 'ACTIVE'),

-- SFO Base (20 aircraft)
('N320SF', 'A320', 'Airbus', 'A320-200', 180, 12, 168, 3300, 2, 'ACTIVE'),
('N321SF', 'A321', 'Airbus', 'A321-200', 220, 16, 204, 3200, 2, 'ACTIVE'),
('N322SF', 'A320', 'Airbus', 'A320-200', 180, 12, 168, 3300, 2, 'ACTIVE'),
('N323SF', 'A321', 'Airbus', 'A321-200', 220, 16, 204, 3200, 2, 'ACTIVE'),
('N324SF', 'A320', 'Airbus', 'A320-200', 180, 12, 168, 3300, 2, 'ACTIVE'),
('N737SF', 'B737-800', 'Boeing', '737-800', 189, 16, 173, 2935, 2, 'ACTIVE'),
('N738SF', 'B737-800', 'Boeing', '737-800', 189, 16, 173, 2935, 2, 'ACTIVE'),
('N739SF', 'B737-800', 'Boeing', '737-800', 189, 16, 173, 2935, 2, 'ACTIVE'),

-- SEA Base (15 aircraft)
('N320SE', 'A320', 'Airbus', 'A320-200', 180, 12, 168, 3300, 3, 'ACTIVE'),
('N321SE', 'A321', 'Airbus', 'A321-200', 220, 16, 204, 3200, 3, 'ACTIVE'),
('N322SE', 'A320', 'Airbus', 'A320-200', 180, 12, 168, 3300, 3, 'ACTIVE'),
('N737SE', 'B737-800', 'Boeing', '737-800', 189, 16, 173, 2935, 3, 'ACTIVE'),
('N738SE', 'B737-800', 'Boeing', '737-800', 189, 16, 173, 2935, 3, 'ACTIVE');

-- Users (OCC staff, schedulers, sample crew)
INSERT INTO users (email, password_hash, role, first_name, last_name, phone, is_active) VALUES
-- OCC Controllers
('john.controller@airline.com', '$2b$10$YourHashedPassword1', 'OCC_CONTROLLER', 'John', 'Martinez', '+1-310-555-0101', true),
('sarah.controller@airline.com', '$2b$10$YourHashedPassword2', 'OCC_CONTROLLER', 'Sarah', 'Johnson', '+1-310-555-0102', true),
('mike.controller@airline.com', '$2b$10$YourHashedPassword3', 'OCC_CONTROLLER', 'Michael', 'Chen', '+1-415-555-0103', true),

-- Crew Schedulers
('lisa.scheduler@airline.com', '$2b$10$YourHashedPassword4', 'CREW_SCHEDULER', 'Lisa', 'Thompson', '+1-310-555-0201', true),
('david.scheduler@airline.com', '$2b$10$YourHashedPassword5', 'CREW_SCHEDULER', 'David', 'Rodriguez', '+1-415-555-0202', true),

-- Safety Officers
('emma.safety@airline.com', '$2b$10$YourHashedPassword6', 'SAFETY_OFFICER', 'Emma', 'Wilson', '+1-310-555-0301', true),

-- Managers
('robert.manager@airline.com', '$2b$10$YourHashedPassword7', 'MANAGER', 'Robert', 'Taylor', '+1-310-555-0401', true),

-- Admin
('admin@airline.com', '$2b$10$YourHashedPassword8', 'ADMIN', 'System', 'Administrator', '+1-310-555-0001', true);

-- End of base data seed

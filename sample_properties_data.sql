-- ============================================================
-- AI Property Assistant; Properties Table Setup
-- Project: AI Property Assistant via n8n & PgAdmin
-- ============================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================
-- DROP the existing table if re-running setup
-- ============================================================
DROP TABLE IF EXISTS properties;

-- ============================================================
-- Creating the properties table
-- ============================================================
CREATE TABLE properties (
  id            UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  property_type VARCHAR(50)      NOT NULL,          -- e.g., Apartment, Villa, Studio
  price         NUMERIC(12, 2)   NOT NULL,           -- Listing price
  city          VARCHAR(100)     NOT NULL,           -- City location
  state         VARCHAR(100)     NOT NULL,           -- State / Province
  availability  BOOLEAN          NOT NULL DEFAULT TRUE, -- Is it currently for lease/sale?
  bedrooms      INTEGER          NOT NULL DEFAULT 1, -- Number of bedrooms
  amenities     TEXT[]           DEFAULT '{}'        -- Array of features e.g. {Gym, Pool}
);

-- ============================================================
-- Indexes for common search filters
-- ============================================================
CREATE INDEX idx_properties_city          ON properties (city);
CREATE INDEX idx_properties_property_type ON properties (property_type);
CREATE INDEX idx_properties_price         ON properties (price);
CREATE INDEX idx_properties_availability  ON properties (availability);
CREATE INDEX idx_properties_bedrooms      ON properties (bedrooms);

-- ============================================================
-- Row Level Security (RLS); enable and allow public reads
-- Adjusting policies according to auth requirements
-- ============================================================
ALTER TABLE properties ENABLE ROW LEVEL SECURITY;

-- Allow public read access (for the chatbot queries)
CREATE POLICY "Allow public read"
  ON properties FOR SELECT
  USING (true);

-- ============================================================
-- Seed Data; Sample properties for testing the chatbot
-- ============================================================
INSERT INTO properties (property_type, price, city, state, availability, bedrooms, amenities) VALUES
  -- New York - Apartments
  ('Apartment', 2500.00,  'New York', 'NY', TRUE,  1, ARRAY['Gym', 'Doorman', 'Elevator']),
  ('Apartment', 3200.00,  'New York', 'NY', TRUE,  2, ARRAY['Gym', 'Rooftop', 'Pool']),
  ('Apartment', 3800.00,  'New York', 'NY', TRUE,  3, ARRAY['Pool', 'Parking', 'Concierge']),
  ('Apartment', 4500.00,  'New York', 'NY', FALSE, 2, ARRAY['Gym', 'Balcony']),
  ('Apartment', 2200.00,  'New York', 'NY', TRUE,  1, ARRAY['Laundry', 'Storage']),

  -- New York - Studios
  ('Studio',    1800.00,  'New York', 'NY', TRUE,  1, ARRAY['Gym', 'Elevator']),
  ('Studio',    2100.00,  'New York', 'NY', TRUE,  1, ARRAY['Rooftop', 'Doorman']),
  ('Studio',    1950.00,  'New York', 'NY', FALSE, 1, ARRAY['Laundry', 'Pet Friendly']),
  ('Studio',    2400.00,  'New York', 'NY', TRUE,  1, ARRAY['Pool', 'Concierge']),

  -- New York - Villas
  ('Villa',     7500.00,  'New York', 'NY', TRUE,  5, ARRAY['Pool', 'Garden', 'Garage', 'Gym']),
  ('Villa',     9200.00,  'New York', 'NY', TRUE,  6, ARRAY['Pool', 'Gym', 'Spa', 'Theater']),

  -- Miami - Apartments
  ('Apartment', 1800.00,  'Miami', 'FL', TRUE,  1, ARRAY['Pool', 'Beach Access']),
  ('Apartment', 2600.00,  'Miami', 'FL', TRUE,  2, ARRAY['Gym', 'Pool', 'Parking']),
  ('Apartment', 3100.00,  'Miami', 'FL', TRUE,  3, ARRAY['Ocean View', 'Gym', 'Concierge']),

  -- Miami - Studios
  ('Studio',    1400.00,  'Miami', 'FL', TRUE,  1, ARRAY['Pool', 'Pet Friendly']),
  ('Studio',    1700.00,  'Miami', 'FL', FALSE, 1, ARRAY['Beach Access', 'Gym']),

  -- Miami - Villas
  ('Villa',     6000.00,  'Miami', 'FL', TRUE,  4, ARRAY['Pool', 'Garden', 'Garage']),
  ('Villa',     8500.00,  'Miami', 'FL', TRUE,  5, ARRAY['Pool', 'Spa', 'Gym', 'Jacuzzi']),

  -- Los Angeles - Apartments
  ('Apartment', 2900.00,  'Los Angeles', 'CA', TRUE,  2, ARRAY['Gym', 'Parking', 'Rooftop']),
  ('Apartment', 3500.00,  'Los Angeles', 'CA', TRUE,  3, ARRAY['Pool', 'Gym', 'EV Charging']),
  ('Apartment', 2100.00,  'Los Angeles', 'CA', TRUE,  1, ARRAY['Gym', 'Pet Friendly']),

  -- Los Angeles - Studios
  ('Studio',    1900.00,  'Los Angeles', 'CA', TRUE,  1, ARRAY['Gym', 'Rooftop']),
  ('Studio',    2200.00,  'Los Angeles', 'CA', TRUE,  1, ARRAY['Pool', 'Parking']),

  -- Los Angeles - Villas
  ('Villa',    11000.00,  'Los Angeles', 'CA', TRUE,  6, ARRAY['Pool', 'Gym', 'Cinema', 'Garden', 'Garage']),

  -- Chicago - Apartments
  ('Apartment', 1700.00,  'Chicago', 'IL', TRUE,  1, ARRAY['Gym', 'Storage']),
  ('Apartment', 2400.00,  'Chicago', 'IL', TRUE,  2, ARRAY['Gym', 'Pool', 'Doorman']),
  ('Apartment', 3000.00,  'Chicago', 'IL', FALSE, 3, ARRAY['Rooftop', 'Concierge']),

  -- Chicago - Studios
  ('Studio',    1300.00,  'Chicago', 'IL', TRUE,  1, ARRAY['Laundry', 'Bike Storage']),
  ('Studio',    1600.00,  'Chicago', 'IL', TRUE,  1, ARRAY['Gym', 'Elevator']);


SELECT * FROM properties
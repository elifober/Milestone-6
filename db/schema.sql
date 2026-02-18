-- Solar Quote Prototype – Database Schema (SQLite)
-- Run with: sqlite3 db/solar-quote.db < db/schema.sql

-- 1. Users – registered app users
CREATE TABLE IF NOT EXISTS Users (
  user_id INTEGER PRIMARY KEY AUTOINCREMENT,
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  first_name VARCHAR(100),
  last_name VARCHAR(100),
  phone_number VARCHAR(20),
  account_type VARCHAR(20),
  created_at DATETIME DEFAULT (datetime('now')),
  last_login DATETIME,
  is_active INTEGER DEFAULT 1
);
CREATE UNIQUE INDEX IF NOT EXISTS idx_users_email ON Users(email);

-- 2. Properties – user properties (residential or commercial)
CREATE TABLE IF NOT EXISTS Properties (
  property_id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL,
  property_type VARCHAR(20),
  address_line1 VARCHAR(255),
  address_line2 VARCHAR(255),
  city VARCHAR(100),
  state VARCHAR(50),
  zip_code VARCHAR(10),
  square_footage REAL,
  num_stories INTEGER,
  roof_type VARCHAR(50),
  roof_condition VARCHAR(50),
  avg_monthly_kwh REAL,
  avg_monthly_bill REAL,
  shade_level VARCHAR(20),
  created_at DATETIME DEFAULT (datetime('now')),
  updated_at DATETIME DEFAULT (datetime('now')),
  FOREIGN KEY (user_id) REFERENCES Users(user_id)
);
CREATE INDEX IF NOT EXISTS idx_properties_user ON Properties(user_id);

-- 3. Providers – solar panel installers
CREATE TABLE IF NOT EXISTS Providers (
  provider_id INTEGER PRIMARY KEY AUTOINCREMENT,
  company_name VARCHAR(255),
  contact_email VARCHAR(255),
  contact_phone VARCHAR(20),
  website_url VARCHAR(255),
  address_line1 VARCHAR(255),
  city VARCHAR(100),
  state VARCHAR(50),
  zip_code VARCHAR(10),
  avg_rating REAL,
  num_reviews INTEGER,
  service_area TEXT,
  is_certified INTEGER DEFAULT 0,
  certifications TEXT,
  created_at DATETIME DEFAULT (datetime('now')),
  updated_at DATETIME DEFAULT (datetime('now'))
);

-- 4. TaxIncentives – catalog of incentives
CREATE TABLE IF NOT EXISTS TaxIncentives (
  incentive_id INTEGER PRIMARY KEY AUTOINCREMENT,
  incentive_name VARCHAR(255),
  incentive_type VARCHAR(50),
  description TEXT,
  amount REAL,
  amount_type VARCHAR(20),
  eligibility_criteria TEXT,
  state VARCHAR(50),
  city VARCHAR(100),
  effective_date DATE,
  expiration_date DATE,
  is_active INTEGER DEFAULT 1,
  created_at DATETIME DEFAULT (datetime('now')),
  updated_at DATETIME DEFAULT (datetime('now'))
);

-- 5. SolarPlans – quotes/plans linking users, properties, and providers
CREATE TABLE IF NOT EXISTS SolarPlans (
  plan_id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL,
  property_id INTEGER NOT NULL,
  provider_id INTEGER NOT NULL,
  plan_name VARCHAR(100),
  system_size_kw REAL,
  num_panels INTEGER,
  estimated_annual_production_kwh REAL,
  total_system_cost REAL,
  federal_tax_credit REAL,
  state_incentives REAL,
  local_incentives REAL,
  net_cost REAL,
  estimated_monthly_savings REAL,
  estimated_annual_savings REAL,
  payback_period_years REAL,
  energy_feasibility_score REAL,
  plan_status VARCHAR(20),
  created_at DATETIME DEFAULT (datetime('now')),
  updated_at DATETIME DEFAULT (datetime('now')),
  FOREIGN KEY (user_id) REFERENCES Users(user_id),
  FOREIGN KEY (property_id) REFERENCES Properties(property_id),
  FOREIGN KEY (provider_id) REFERENCES Providers(provider_id)
);
CREATE INDEX IF NOT EXISTS idx_solar_plans_user ON SolarPlans(user_id);
CREATE INDEX IF NOT EXISTS idx_solar_plans_property ON SolarPlans(property_id);
CREATE INDEX IF NOT EXISTS idx_solar_plans_provider ON SolarPlans(provider_id);

-- 6. InstallmentOptions – financing options per plan
CREATE TABLE IF NOT EXISTS InstallmentOptions (
  installment_id INTEGER PRIMARY KEY AUTOINCREMENT,
  plan_id INTEGER NOT NULL,
  financing_type VARCHAR(50),
  lender_name VARCHAR(255),
  down_payment REAL,
  monthly_payment REAL,
  term_months INTEGER,
  interest_rate REAL,
  total_amount_financed REAL,
  terms_conditions TEXT,
  created_at DATETIME DEFAULT (datetime('now')),
  FOREIGN KEY (plan_id) REFERENCES SolarPlans(plan_id)
);
CREATE INDEX IF NOT EXISTS idx_installment_plan ON InstallmentOptions(plan_id);

-- 7. PlanIncentives – junction: which incentives apply to which plans
CREATE TABLE IF NOT EXISTS PlanIncentives (
  plan_incentive_id INTEGER PRIMARY KEY AUTOINCREMENT,
  plan_id INTEGER NOT NULL,
  incentive_id INTEGER NOT NULL,
  applied_amount REAL,
  created_at DATETIME DEFAULT (datetime('now')),
  FOREIGN KEY (plan_id) REFERENCES SolarPlans(plan_id),
  FOREIGN KEY (incentive_id) REFERENCES TaxIncentives(incentive_id)
);
CREATE INDEX IF NOT EXISTS idx_plan_incentives_plan ON PlanIncentives(plan_id);
CREATE INDEX IF NOT EXISTS idx_plan_incentives_incentive ON PlanIncentives(incentive_id);

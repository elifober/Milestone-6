-- Solar Quote Prototype – Sample Data (SQLite)
-- Run after schema.sql: sqlite3 db/solar-quote.db < db/seed.sql
-- Seed user password: password123 (bcrypt hash below)

-- Users (password_hash for 'password123')
INSERT OR IGNORE INTO Users (user_id, email, password_hash, first_name, last_name, account_type, is_active) VALUES
(1, 'demo@example.com', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', 'Demo', 'User', 'residential', 1),
(2, 'jane@example.com', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', 'Jane', 'Smith', 'residential', 1);

-- Properties (user_id 1 and 2)
INSERT OR IGNORE INTO Properties (property_id, user_id, property_type, address_line1, city, state, zip_code, square_footage, roof_type, avg_monthly_bill, shade_level) VALUES
(1, 1, 'residential', '123 Solar Lane', 'Austin', 'TX', '78701', 2200, 'composition', 150, 'minimal'),
(2, 2, 'residential', '456 Green St', 'Austin', 'TX', '78702', 1800, 'metal', 120, 'some');

-- Providers
INSERT OR IGNORE INTO Providers (provider_id, company_name, contact_email, contact_phone, website_url, city, state, avg_rating, num_reviews, is_certified) VALUES
(1, 'SunPower Local', 'contact@sunpowerlocal.com', '(555) 100-2000', 'https://sunpowerlocal.example.com', 'Austin', 'TX', 4.8, 120, 1),
(2, 'GreenVolt Solar', 'info@greenvoltsolar.com', '(555) 200-3000', 'https://greenvoltsolar.example.com', 'Austin', 'TX', 4.6, 85, 1),
(3, 'BrightSky Installers', 'hello@brightsky.com', '(555) 300-4000', 'https://brightsky.example.com', 'Austin', 'TX', 4.7, 200, 1);

-- TaxIncentives
INSERT OR IGNORE INTO TaxIncentives (incentive_id, incentive_name, incentive_type, description, amount, amount_type, state, is_active) VALUES
(1, 'Federal Solar Tax Credit', 'federal', '30% of system cost', 30, 'percent', NULL, 1),
(2, 'Texas Property Tax Exemption', 'state', 'Solar installation value exempt from property tax', 0, 'exemption', 'TX', 1),
(3, 'Austin Energy Rebate', 'local', 'Per-watt rebate for residential', 0.50, 'per_watt', 'TX', 1);

-- SolarPlans (user 1, property 1, provider 1 and 2)
INSERT OR IGNORE INTO SolarPlans (plan_id, user_id, property_id, provider_id, plan_name, system_size_kw, num_panels, estimated_annual_production_kwh, total_system_cost, federal_tax_credit, net_cost, estimated_annual_savings, payback_period_years, plan_status) VALUES
(1, 1, 1, 1, 'Residential 8kW', 8.0, 20, 11200, 23200, 6960, 16240, 1344, 12.1, 'quote'),
(2, 1, 1, 2, 'Residential 7.5kW', 7.5, 18, 10500, 21750, 6525, 15225, 1260, 12.1, 'quote');

-- InstallmentOptions (for plan 1)
INSERT OR IGNORE INTO InstallmentOptions (installment_id, plan_id, financing_type, lender_name, down_payment, monthly_payment, term_months, interest_rate, total_amount_financed) VALUES
(1, 1, 'loan', 'Solar Finance Co', 3248, 135, 120, 4.99, 12992),
(2, 1, 'lease', 'SunLease Inc', 0, 95, 240, 0, 16240);

-- PlanIncentives (link plans to incentives)
INSERT OR IGNORE INTO PlanIncentives (plan_incentive_id, plan_id, incentive_id, applied_amount) VALUES
(1, 1, 1, 6960),
(2, 1, 2, 0),
(3, 2, 1, 6525);

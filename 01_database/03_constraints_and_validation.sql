-- 03_constraints_and_validation.sql
-- Additional business integrity rules and row-count validation.
ALTER TABLE listings ADD CONSTRAINT uq_property_listing_date UNIQUE(property_id, listed_on);
ALTER TABLE deals ADD CONSTRAINT chk_deal_contract_prefix CHECK (contract_no LIKE 'RE-%');
ALTER TABLE viewing_appointments ADD CONSTRAINT chk_appointment_future_or_past CHECK (appointment_at IS NOT NULL);

SELECT 'branches' AS table_name, COUNT(*) AS row_count FROM branches
UNION ALL SELECT 'property_types', COUNT(*) FROM property_types
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'buyers', COUNT(*) FROM buyers
UNION ALL SELECT 'agents', COUNT(*) FROM agents
UNION ALL SELECT 'properties', COUNT(*) FROM properties
UNION ALL SELECT 'listings', COUNT(*) FROM listings
UNION ALL SELECT 'deals', COUNT(*) FROM deals
UNION ALL SELECT 'payments', COUNT(*) FROM payments;

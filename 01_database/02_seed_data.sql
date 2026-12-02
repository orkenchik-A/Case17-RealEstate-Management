-- Deterministic demo dataset. Run after 01_schema.sql.
INSERT INTO branches(branch_name,city,phone,opened_on) VALUES
('Central Office','Almaty','+7-727-111-1001','2018-03-01'),
('Astana Office','Astana','+7-717-222-1002','2019-06-15'),
('Shymkent Office','Shymkent','+7-725-333-1003','2020-01-10'),
('Taraz Office','Taraz','+7-726-444-1004','2021-09-01'),
('Aktobe Office','Aktobe','+7-713-555-1005','2022-04-20');
INSERT INTO property_types(type_name,description,default_commission_rate,is_residential) VALUES
('Apartment','Multi-unit residential apartment',2.50,TRUE),
('House','Detached private house',3.00,TRUE),
('Land','Residential or commercial land plot',2.00,FALSE),
('Office','Commercial office premises',3.50,FALSE),
('Retail','Retail/commercial unit',3.50,FALSE),
('Warehouse','Storage and logistics property',3.00,FALSE),
('Townhouse','Attached multi-floor residence',2.75,TRUE),
('Studio','Compact studio apartment',2.50,TRUE),
('Cottage','Country house / cottage',3.00,TRUE),
('Industrial','Industrial premises',4.00,FALSE);
INSERT INTO sellers(first_name,last_name,email,phone,registered_at,seller_kind,is_verified)
SELECT 'Seller'||g, 'Family'||g, 'seller'||g||'@example.kz', '+7701'||LPAD(g::text,7,'0'),
       DATE '2022-01-01'+(g%1400), CASE WHEN g%8=0 THEN 'COMPANY' ELSE 'PERSON' END, g%5<>0
FROM generate_series(1,180) g;
INSERT INTO buyers(first_name,last_name,email,phone,registered_at,budget_min,budget_max)
SELECT 'Buyer'||g, 'Client'||g, 'buyer'||g||'@example.kz', '+7702'||LPAD(g::text,7,'0'),
       DATE '2022-04-01'+(g%1300), 5000000+(g%10)*2000000, 25000000+(g%20)*5000000
FROM generate_series(1,240) g;
INSERT INTO agents(branch_id,first_name,last_name,email,hire_date,base_salary,rating,is_active)
SELECT ((g-1)%5)+1, 'Agent'||g, 'Broker'||g, 'agent'||g||'@realty.kz',
       DATE '2019-01-01'+(g%1800), 250000+(g%6)*25000, (3.5+(g%16)*0.1)::numeric(3,2), g%13<>0
FROM generate_series(1,35) g;
INSERT INTO properties(seller_id,property_type_id,title,description,area_sqm,bedrooms,bathrooms,year_built,condition_status,created_at,is_verified)
SELECT ((g-1)%180)+1, ((g-1)%10)+1,
       'Property listing '||g, 'Demo property record for real-estate case study #'||g,
       (35+(g%220))::numeric(8,2), CASE WHEN g%10 IN (2,3,4,5,6,7) THEN 1+(g%4) ELSE 0 END,
       1+(g%3), 1985+(g%40),
       CASE WHEN g%9=0 THEN 'NEEDS_REPAIR' WHEN g%4=0 THEN 'NEW' ELSE 'GOOD' END,
       DATE '2022-01-01'+(g%1500), g%7<>0
FROM generate_series(1,550) g;
INSERT INTO property_addresses(property_id,city,district,street,building_no,postal_code,latitude,longitude)
SELECT g,
       CASE g%5 WHEN 0 THEN 'Almaty' WHEN 1 THEN 'Astana' WHEN 2 THEN 'Shymkent' WHEN 3 THEN 'Taraz' ELSE 'Aktobe' END,
       CASE g%6 WHEN 0 THEN 'Central' WHEN 1 THEN 'North' WHEN 2 THEN 'South' WHEN 3 THEN 'East' WHEN 4 THEN 'West' ELSE 'Riverside' END,
       'Abay Street', (10+(g%180))::text, '050'||LPAD((g%999)::text,3,'0'),
       (43.2+(g%100)/1000.0)::numeric(9,6), (76.8+(g%100)/1000.0)::numeric(9,6)
FROM generate_series(1,550) g;
INSERT INTO property_features(property_id,feature_name,feature_value)
SELECT g, f.feature_name, f.feature_value
FROM generate_series(1,550) g
CROSS JOIN LATERAL (VALUES
 ('Parking',CASE WHEN g%2=0 THEN 'Available' ELSE 'Not available' END),
 ('Furnished',CASE WHEN g%3=0 THEN 'Yes' ELSE 'No' END)
) AS f(feature_name,feature_value);
INSERT INTO listings(property_id,agent_id,listing_type,asking_price,currency,listed_on,expires_on,listing_status,views_count)
SELECT g, ((g-1)%35)+1, CASE WHEN g%4=0 THEN 'RENT' ELSE 'SALE' END,
       CASE WHEN g%4=0 THEN 150000+(g%20)*25000 ELSE 12000000+(g%90)*1500000 END,
       'KZT', DATE '2023-01-01'+(g%1000), DATE '2023-01-01'+(g%1000)+90,
       CASE WHEN g%17=0 THEN 'SOLD' WHEN g%19=0 THEN 'RENTED'
            WHEN g%23=0 THEN 'WITHDRAWN' WHEN g%7=0 THEN 'UNDER_OFFER' ELSE 'ACTIVE' END,
       (g*37)%5000
FROM generate_series(1,550) g;
INSERT INTO viewing_appointments(listing_id,buyer_id,agent_id,appointment_at,appointment_status,feedback)
SELECT ((g-1)%550)+1, ((g-1)%240)+1, ((g-1)%35)+1,
       TIMESTAMP '2024-01-01 10:00:00'+(g%600)*INTERVAL '1 day',
       CASE WHEN g%10=0 THEN 'CANCELLED' WHEN g%8=0 THEN 'NO_SHOW'
            WHEN g%3=0 THEN 'SCHEDULED' ELSE 'COMPLETED' END,
       CASE WHEN g%3=0 THEN 'Interested; requested more details' ELSE 'Viewing recorded' END
FROM generate_series(1,420) g;
INSERT INTO deals(listing_id,buyer_id,agent_id,deal_type,deal_date,deal_amount,deal_status,contract_no)
SELECT g, ((g-1)%240)+1, ((g-1)%35)+1,
       CASE WHEN g%4=0 THEN 'RENT' ELSE 'SALE' END,
       DATE '2023-06-01'+(g%900),
       CASE WHEN g%4=0 THEN 150000+(g%20)*25000 ELSE 11000000+(g%80)*1400000 END,
       CASE WHEN g%12=0 THEN 'CANCELLED' WHEN g%9=0 THEN 'PENDING' ELSE 'COMPLETED' END,
       'RE-2025-'||LPAD(g::text,5,'0')
FROM generate_series(1,300) g;
INSERT INTO deal_participants(deal_id,participant_role,participant_name,participant_contact)
SELECT d.deal_id, r.role, r.pname, r.contact
FROM deals d
CROSS JOIN LATERAL (VALUES
 ('BUYER','Buyer participant '||d.buyer_id,'buyer'||d.buyer_id||'@example.kz'),
 ('SELLER','Seller participant '||d.listing_id,'seller'||d.listing_id||'@example.kz')
) r(role,pname,contact);
-- Exactly 691 payments: two for 191 deals and three for 103 deals (191*2 + 103*3 = 691).
INSERT INTO payments(deal_id,payment_date,amount,payment_method,payment_status,reference_no)
SELECT d.deal_id,
       d.deal_date + (n*7),
       ROUND((d.deal_amount / CASE WHEN d.deal_id<=191 THEN 2 ELSE 3 END)::numeric,2),
       CASE WHEN (d.deal_id+n)%3=0 THEN 'CARD' WHEN (d.deal_id+n)%3=1 THEN 'BANK_TRANSFER' ELSE 'CASH' END,
       CASE WHEN (d.deal_id+n)%17=0 THEN 'PENDING' WHEN (d.deal_id+n)%29=0 THEN 'FAILED' ELSE 'PAID' END,
       'PAY-'||LPAD(d.deal_id::text,5,'0')||'-'||n
FROM deals d
CROSS JOIN LATERAL generate_series(1, CASE WHEN d.deal_id<=191 THEN 2 WHEN d.deal_id<=294 THEN 3 ELSE 0 END) n;
INSERT INTO commissions(deal_id,agent_id,commission_rate,commission_amount,paid_status,calculated_at)
SELECT d.deal_id,d.agent_id,pt.default_commission_rate,
       ROUND(d.deal_amount*pt.default_commission_rate/100,2),
       d.deal_status='COMPLETED',d.deal_date
FROM deals d
JOIN listings l ON l.listing_id=d.listing_id
JOIN properties p ON p.property_id=l.property_id
JOIN property_types pt ON pt.property_type_id=p.property_type_id;
INSERT INTO reviews(agent_id,buyer_id,deal_id,rating,review_text,review_date,is_published)
SELECT d.agent_id,d.buyer_id,d.deal_id, (3+(d.deal_id%3))::smallint,
       'Professional service review for deal '||d.deal_id,
       d.deal_date+15, d.deal_id%10<>0
FROM deals d WHERE d.deal_id<=120;

-- Expected row counts: properties=550, listings=550, deals=300, payments=691.

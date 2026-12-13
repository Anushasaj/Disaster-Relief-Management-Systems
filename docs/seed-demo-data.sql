-- Demo data for Disaster Relief Management System
-- Idempotent: safe to run multiple times (uses NOT EXISTS guards).
-- Matches the data described in DATABASE_SEED_SUMMARY.md / README.md.

USE disaster_management;

-- ============================================================
-- 1. DISASTER EVENTS (keep the existing TVM earthquake)
-- ============================================================
INSERT INTO disaster_events (type, severity, status, location, date, description)
SELECT 'FLOOD', 'HIGH', 'ACTIVE', 'Mumbai, Maharashtra', CURDATE() - INTERVAL 5 DAY,
       'Heavy rainfall causing severe flooding in urban areas'
WHERE NOT EXISTS (SELECT 1 FROM disaster_events WHERE type = 'FLOOD' AND location = 'Mumbai, Maharashtra');

INSERT INTO disaster_events (type, severity, status, location, date, description)
SELECT 'EARTHQUAKE', 'CRITICAL', 'UNDER_CONTROL', 'Delhi NCR', CURDATE() - INTERVAL 10 DAY,
       '6.2 magnitude earthquake with aftershocks'
WHERE NOT EXISTS (SELECT 1 FROM disaster_events WHERE type = 'EARTHQUAKE' AND location = 'Delhi NCR');

INSERT INTO disaster_events (type, severity, status, location, date, description)
SELECT 'CYCLONE', 'MEDIUM', 'RESOLVED', 'Visakhapatnam, Andhra Pradesh', CURDATE() - INTERVAL 20 DAY,
       'Cyclone with wind speeds up to 100 km/h'
WHERE NOT EXISTS (SELECT 1 FROM disaster_events WHERE type = 'CYCLONE' AND location = 'Visakhapatnam, Andhra Pradesh');

INSERT INTO disaster_events (type, severity, status, location, date, description)
SELECT 'FIRE', 'LOW', 'CLOSED', 'Bangalore, Karnataka', CURDATE() - INTERVAL 30 DAY,
       'Forest fire contained with minimal damage'
WHERE NOT EXISTS (SELECT 1 FROM disaster_events WHERE type = 'FIRE' AND location = 'Bangalore, Karnataka');

SET @ev_tvm    := (SELECT event_id FROM disaster_events WHERE type = 'EARTHQUAKE' AND location = 'TVM' LIMIT 1);
SET @ev_flood  := (SELECT event_id FROM disaster_events WHERE type = 'FLOOD' AND location = 'Mumbai, Maharashtra' LIMIT 1);
SET @ev_delhi  := (SELECT event_id FROM disaster_events WHERE type = 'EARTHQUAKE' AND location = 'Delhi NCR' LIMIT 1);
SET @ev_cyclone:= (SELECT event_id FROM disaster_events WHERE type = 'CYCLONE' AND location = 'Visakhapatnam, Andhra Pradesh' LIMIT 1);
SET @ev_fire   := (SELECT event_id FROM disaster_events WHERE type = 'FIRE' AND location = 'Bangalore, Karnataka' LIMIT 1);

-- ============================================================
-- 2. RELIEF CENTERS (keep existing TVM Center, link it to the TVM event)
-- ============================================================
UPDATE relief_centers SET event_id = @ev_tvm
WHERE name = 'TVM Center' AND event_id IS NULL AND @ev_tvm IS NOT NULL;

INSERT INTO relief_centers (name, location, capacity, description, event_id)
SELECT 'Mumbai Central Relief Camp', 'Bandra West, Mumbai', 500,
       'Primary relief center for flood victims', @ev_flood
WHERE NOT EXISTS (SELECT 1 FROM relief_centers WHERE name = 'Mumbai Central Relief Camp');

INSERT INTO relief_centers (name, location, capacity, description, event_id)
SELECT 'Andheri Relief Station', 'Andheri East, Mumbai', 300,
       'Secondary relief center with medical facilities', @ev_flood
WHERE NOT EXISTS (SELECT 1 FROM relief_centers WHERE name = 'Andheri Relief Station');

INSERT INTO relief_centers (name, location, capacity, description, event_id)
SELECT 'Delhi Emergency Center', 'Connaught Place, Delhi', 800,
       'Main coordination center for earthquake relief', @ev_delhi
WHERE NOT EXISTS (SELECT 1 FROM relief_centers WHERE name = 'Delhi Emergency Center');

INSERT INTO relief_centers (name, location, capacity, description, event_id)
SELECT 'Visakhapatnam Cyclone Shelter', 'Beach Road, Visakhapatnam', 400,
       'Cyclone relief and rehabilitation center', @ev_cyclone
WHERE NOT EXISTS (SELECT 1 FROM relief_centers WHERE name = 'Visakhapatnam Cyclone Shelter');

SET @ctr_mumbai  := (SELECT center_id FROM relief_centers WHERE name = 'Mumbai Central Relief Camp' LIMIT 1);
SET @ctr_andheri := (SELECT center_id FROM relief_centers WHERE name = 'Andheri Relief Station' LIMIT 1);
SET @ctr_delhi   := (SELECT center_id FROM relief_centers WHERE name = 'Delhi Emergency Center' LIMIT 1);
SET @ctr_vizag   := (SELECT center_id FROM relief_centers WHERE name = 'Visakhapatnam Cyclone Shelter' LIMIT 1);

-- ============================================================
-- 3. RESOURCES (the existing 12 stay on TVM Center)
-- ============================================================
INSERT INTO resources (name, quantity, type, center_id, description)
SELECT 'Drinking Water', 5000, 'WATER', @ctr_mumbai, 'Bottled water supply'
WHERE NOT EXISTS (SELECT 1 FROM resources WHERE name = 'Drinking Water' AND center_id = @ctr_mumbai);
INSERT INTO resources (name, quantity, type, center_id, description)
SELECT 'Rice Bags', 300, 'FOOD', @ctr_mumbai, '50kg rice bags'
WHERE NOT EXISTS (SELECT 1 FROM resources WHERE name = 'Rice Bags' AND center_id = @ctr_mumbai);
INSERT INTO resources (name, quantity, type, center_id, description)
SELECT 'First Aid Kits', 100, 'MEDICINE', @ctr_mumbai, 'Complete first aid supplies'
WHERE NOT EXISTS (SELECT 1 FROM resources WHERE name = 'First Aid Kits' AND center_id = @ctr_mumbai);
INSERT INTO resources (name, quantity, type, center_id, description)
SELECT 'Blankets', 500, 'CLOTHES', @ctr_mumbai, 'Winter blankets'
WHERE NOT EXISTS (SELECT 1 FROM resources WHERE name = 'Blankets' AND center_id = @ctr_mumbai);

INSERT INTO resources (name, quantity, type, center_id, description)
SELECT 'Medical Supplies', 200, 'MEDICINE', @ctr_andheri, 'Essential medicines'
WHERE NOT EXISTS (SELECT 1 FROM resources WHERE name = 'Medical Supplies' AND center_id = @ctr_andheri);
INSERT INTO resources (name, quantity, type, center_id, description)
SELECT 'Tents', 50, 'EQUIPMENT', @ctr_andheri, 'Temporary shelter tents'
WHERE NOT EXISTS (SELECT 1 FROM resources WHERE name = 'Tents' AND center_id = @ctr_andheri);
INSERT INTO resources (name, quantity, type, center_id, description)
SELECT 'Clothing', 400, 'CLOTHES', @ctr_andheri, 'Mixed clothing items'
WHERE NOT EXISTS (SELECT 1 FROM resources WHERE name = 'Clothing' AND center_id = @ctr_andheri);

INSERT INTO resources (name, quantity, type, center_id, description)
SELECT 'Emergency Kits', 150, 'EQUIPMENT', @ctr_delhi, 'Earthquake emergency kits'
WHERE NOT EXISTS (SELECT 1 FROM resources WHERE name = 'Emergency Kits' AND center_id = @ctr_delhi);
INSERT INTO resources (name, quantity, type, center_id, description)
SELECT 'Food Packets', 1000, 'FOOD', @ctr_delhi, 'Ready-to-eat meals'
WHERE NOT EXISTS (SELECT 1 FROM resources WHERE name = 'Food Packets' AND center_id = @ctr_delhi);
INSERT INTO resources (name, quantity, type, center_id, description)
SELECT 'Water Purifiers', 30, 'EQUIPMENT', @ctr_delhi, 'Portable water purifiers'
WHERE NOT EXISTS (SELECT 1 FROM resources WHERE name = 'Water Purifiers' AND center_id = @ctr_delhi);

INSERT INTO resources (name, quantity, type, center_id, description)
SELECT 'Generators', 10, 'EQUIPMENT', @ctr_vizag, 'Backup power generators'
WHERE NOT EXISTS (SELECT 1 FROM resources WHERE name = 'Generators' AND center_id = @ctr_vizag);
INSERT INTO resources (name, quantity, type, center_id, description)
SELECT 'Canned Food', 800, 'FOOD', @ctr_vizag, 'Canned food supplies'
WHERE NOT EXISTS (SELECT 1 FROM resources WHERE name = 'Canned Food' AND center_id = @ctr_vizag);

SET @res_mumbai_water  := (SELECT resource_id FROM resources WHERE name = 'Drinking Water' AND center_id = @ctr_mumbai LIMIT 1);
SET @res_mumbai_rice   := (SELECT resource_id FROM resources WHERE name = 'Rice Bags' AND center_id = @ctr_mumbai LIMIT 1);
SET @res_mumbai_blank  := (SELECT resource_id FROM resources WHERE name = 'Blankets' AND center_id = @ctr_mumbai LIMIT 1);
SET @res_andheri_med   := (SELECT resource_id FROM resources WHERE name = 'Medical Supplies' AND center_id = @ctr_andheri LIMIT 1);
SET @res_delhi_kits    := (SELECT resource_id FROM resources WHERE name = 'Emergency Kits' AND center_id = @ctr_delhi LIMIT 1);

-- ============================================================
-- 4. DONATIONS
-- ============================================================
SET @donor_john := (SELECT user_id FROM users WHERE email = 'john.smith@email.com' LIMIT 1);
SET @donor_tech := (SELECT user_id FROM users WHERE email = 'foundation@techcorp.com' LIMIT 1);
SET @donor_char := (SELECT user_id FROM users WHERE email = 'info@communitycharity.org' LIMIT 1);

INSERT INTO donations (type, amount, payment_method, date, donor_id, event_id, description, receipt_number)
SELECT 'MONEY', 50000, 'UPI', CURDATE() - INTERVAL 4 DAY, @donor_john, @ev_flood,
       'Emergency flood relief donation', 'RCP-DEMO-001'
WHERE NOT EXISTS (SELECT 1 FROM donations WHERE receipt_number = 'RCP-DEMO-001');

INSERT INTO donations (type, amount, payment_method, date, donor_id, event_id, description, receipt_number)
SELECT 'MONEY', 500000, 'NET_BANKING', CURDATE() - INTERVAL 8 DAY, @donor_tech, @ev_delhi,
       'Corporate CSR donation for earthquake relief', 'RCP-DEMO-002'
WHERE NOT EXISTS (SELECT 1 FROM donations WHERE receipt_number = 'RCP-DEMO-002');

INSERT INTO donations (type, amount, payment_method, date, donor_id, event_id, description, receipt_number)
SELECT 'EQUIPMENT', 200000, 'CARD', CURDATE() - INTERVAL 12 DAY, @donor_tech, @ev_delhi,
       'Medical equipment donation', 'RCP-DEMO-003'
WHERE NOT EXISTS (SELECT 1 FROM donations WHERE receipt_number = 'RCP-DEMO-003');

INSERT INTO donations (type, amount, payment_method, date, donor_id, event_id, description, receipt_number)
SELECT 'FOOD', 75000, 'CASH', CURDATE() - INTERVAL 15 DAY, @donor_char, @ev_cyclone,
       'Food supplies donation', 'RCP-DEMO-004'
WHERE NOT EXISTS (SELECT 1 FROM donations WHERE receipt_number = 'RCP-DEMO-004');

INSERT INTO donations (type, amount, payment_method, date, donor_id, event_id, description, receipt_number)
SELECT 'CLOTHES', 30000, 'UPI', CURDATE() - INTERVAL 6 DAY, @donor_john, @ev_flood,
       'Clothing donation for flood victims', 'RCP-DEMO-005'
WHERE NOT EXISTS (SELECT 1 FROM donations WHERE receipt_number = 'RCP-DEMO-005');

-- ============================================================
-- 5. RESOURCE REQUESTS
-- ============================================================
SET @admin1 := (SELECT user_id FROM users WHERE email = 'admin@disaster.org' LIMIT 1);
SET @admin2 := (SELECT user_id FROM users WHERE email = 'sysadmin@disaster.org' LIMIT 1);

INSERT INTO resource_requests (request_date, status, center_id, resource_id, requested_quantity, description)
SELECT CURDATE() - INTERVAL 2 DAY, 'PENDING', @ctr_mumbai, @res_mumbai_water, 1000,
       'Urgent need for additional drinking water'
WHERE NOT EXISTS (SELECT 1 FROM resource_requests WHERE description = 'Urgent need for additional drinking water');

INSERT INTO resource_requests (request_date, status, center_id, resource_id, requested_quantity, description)
SELECT CURDATE() - INTERVAL 1 DAY, 'PENDING', @ctr_andheri, @res_andheri_med, 50,
       'Emergency medical supplies needed'
WHERE NOT EXISTS (SELECT 1 FROM resource_requests WHERE description = 'Emergency medical supplies needed');

INSERT INTO resource_requests (request_date, status, center_id, resource_id, requested_quantity, description)
SELECT CURDATE() - INTERVAL 5 DAY, 'PENDING', @ctr_delhi, @res_delhi_kits, 50,
       'Emergency kits for earthquake victims'
WHERE NOT EXISTS (SELECT 1 FROM resource_requests WHERE description = 'Emergency kits for earthquake victims');

INSERT INTO resource_requests (request_date, status, center_id, resource_id, requested_quantity, description)
SELECT CURDATE() - INTERVAL 3 DAY, 'PENDING', @ctr_mumbai, @res_mumbai_rice, 100,
       'Food supplies running low'
WHERE NOT EXISTS (SELECT 1 FROM resource_requests WHERE description = 'Food supplies running low');

SET @req_delhi := (SELECT request_id FROM resource_requests WHERE description = 'Emergency kits for earthquake victims' LIMIT 1);
SET @req_rice  := (SELECT request_id FROM resource_requests WHERE description = 'Food supplies running low' LIMIT 1);

UPDATE resource_requests SET status = 'APPROVED', approved_by = COALESCE(@admin1, @admin2)
WHERE request_id = @req_delhi AND status = 'PENDING';

UPDATE resource_requests SET status = 'APPROVED', approved_by = COALESCE(@admin1, @admin2)
WHERE request_id = @req_rice AND status = 'PENDING';

-- ============================================================
-- 6. ALLOCATIONS
-- ============================================================
INSERT INTO allocations (allocation_date, status, resource_id, center_id, request_id, allocated_quantity, notes)
SELECT CURDATE() - INTERVAL 4 DAY, 'DELIVERED', @res_delhi_kits, @ctr_delhi, @req_delhi, 50,
       CONCAT('Approved by Admin - Priority delivery')
WHERE @req_delhi IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM allocations WHERE request_id = @req_delhi);

INSERT INTO allocations (allocation_date, status, resource_id, center_id, request_id, allocated_quantity, notes)
SELECT CURDATE() - INTERVAL 2 DAY, 'IN_TRANSIT', @res_mumbai_rice, @ctr_mumbai, @req_rice, 100,
       'Approved by Admin - In transit'
WHERE @req_rice IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM allocations WHERE request_id = @req_rice);

INSERT INTO allocations (allocation_date, status, resource_id, center_id, allocated_quantity, notes)
SELECT CURDATE() - INTERVAL 6 DAY, 'SCHEDULED', @res_mumbai_blank, @ctr_mumbai, 200,
       'Scheduled allocation for winter supplies'
WHERE NOT EXISTS (SELECT 1 FROM allocations WHERE notes = 'Scheduled allocation for winter supplies');

-- ============================================================
-- 7. REPORTS
-- ============================================================
INSERT INTO reports (report_type, generated_date, event_id, generated_by, content, file_path)
SELECT 'Daily Status Report', CURDATE() - INTERVAL 1 DAY, @ev_flood, COALESCE(@admin1, @admin2),
       'Mumbai Flood Relief - Day 4 Report:\n\nTotal affected: 10,000+ people\nRelief centers operational: 2\nResources distributed: Food (500 packets), Water (2000 bottles)\nMedical cases attended: 150\nStatus: Situation improving, water levels receding.',
       '/reports/flood-mumbai-day4.pdf'
WHERE NOT EXISTS (SELECT 1 FROM reports WHERE report_type = 'Daily Status Report' AND event_id = @ev_flood);

INSERT INTO reports (report_type, generated_date, event_id, generated_by, content, file_path)
SELECT 'Resource Inventory Report', CURDATE() - INTERVAL 3 DAY, @ev_delhi, COALESCE(@admin2, @admin1),
       'Delhi Earthquake Relief - Resource Status:\n\nAvailable Resources:\n- Emergency Kits: 150\n- Food Packets: 1000\n- Water Purifiers: 30\n\nCritical Needs: Medical supplies, temporary shelter',
       '/reports/earthquake-delhi-inventory.pdf'
WHERE NOT EXISTS (SELECT 1 FROM reports WHERE report_type = 'Resource Inventory Report' AND event_id = @ev_delhi);

INSERT INTO reports (report_type, generated_date, event_id, generated_by, content, file_path)
SELECT 'Donation Summary Report', CURDATE() - INTERVAL 2 DAY, @ev_flood, COALESCE(@admin1, @admin2),
       'Flood Relief Donation Summary:\n\nTotal Donations Received: INR 8,05,000\nNumber of Donors: 3\nBreakdown:\n- Money: INR 5,50,000\n- Equipment: INR 2,00,000\n- Clothes: INR 55,000',
       '/reports/flood-donations-summary.pdf'
WHERE NOT EXISTS (SELECT 1 FROM reports WHERE report_type = 'Donation Summary Report' AND event_id = @ev_flood);

INSERT INTO reports (report_type, generated_date, event_id, generated_by, content, file_path)
SELECT 'Final Assessment Report', CURDATE() - INTERVAL 10 DAY, @ev_cyclone, COALESCE(@admin2, @admin1),
       'Cyclone Visakhapatnam - Final Assessment:\n\nEvent Duration: 3 days\nTotal affected: 5,000 people\nRelief operations completed successfully\nAll evacuees returned home\nDamage assessment: Moderate\nStatus: RESOLVED',
       '/reports/cyclone-visakhapatnam-final.pdf'
WHERE NOT EXISTS (SELECT 1 FROM reports WHERE report_type = 'Final Assessment Report' AND event_id = @ev_cyclone);

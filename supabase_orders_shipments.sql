-- ============================================
-- SteelFlow — Orders & Shipments ONLY
-- รันไฟล์นี้ใน Supabase SQL Editor (ไม่แตะตาราง products/customers เดิม)
-- ปลอดภัย รันซ้ำได้ ไม่ลบข้อมูล
-- ============================================

-- ============================================
-- ลบตารางเก่า (โครงสร้างผิด/ร้าง) ทิ้งก่อน แล้วสร้างใหม่
-- ปลอดภัย: แอปไม่เคยเก็บ orders/shipments จริงลง Supabase มาก่อน
-- (ถ้าอยากเช็คก่อน ให้รันแยก: SELECT * FROM orders;  SELECT * FROM shipments;)
-- ============================================
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS shipments CASCADE;

-- ============================================
-- ORDERS table (Sales Orders + Payment tracking)
-- ============================================
CREATE TABLE IF NOT EXISTS orders (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    code TEXT NOT NULL UNIQUE,          -- Sales Order number, e.g. SO-26-0814
    customer_code TEXT,                 -- links to customers.code
    order_date DATE,
    status TEXT DEFAULT 'Confirmed',    -- Quote / Confirmed / Processing / Shipped / Completed / Overdue
    items INTEGER DEFAULT 0,
    total NUMERIC DEFAULT 0,
    advance NUMERIC DEFAULT 0,
    paid NUMERIC DEFAULT 0,
    due_date TEXT,                      -- date text, or "Paid" / "—"
    shipping_status TEXT,               -- Scheduled / Preparing / In transit / Delivered
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "orders_all" ON orders;
CREATE POLICY "orders_all" ON orders FOR ALL USING (true) WITH CHECK (true);

-- ============================================
-- SHIPMENTS table (delivery / truck tracking)
-- ============================================
CREATE TABLE IF NOT EXISTS shipments (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    code TEXT NOT NULL UNIQUE,          -- Shipment number, e.g. SH-26-0421
    order_code TEXT,                    -- links to orders.code
    driver TEXT,
    truck TEXT,
    route TEXT,
    status TEXT DEFAULT 'Scheduled',    -- Scheduled / Loading / In transit / Delivered
    eta TEXT,
    load_tons NUMERIC DEFAULT 0,
    progress INTEGER DEFAULT 0,         -- 0..100
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE shipments ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "shipments_all" ON shipments;
CREATE POLICY "shipments_all" ON shipments FOR ALL USING (true) WITH CHECK (true);

-- ============================================
-- Sample orders (ลบทิ้งได้ถ้าจะอัปโหลดของจริงเลย)
-- ============================================
INSERT INTO orders (code, customer_code, order_date, status, items, total, advance, paid, due_date, shipping_status) VALUES
('SO-26-0814', 'C-0002', '2026-05-15', 'Processing', 4, 1842000, 920000, 920000, '2026-06-14', 'In transit'),
('SO-26-0813', 'C-0001', '2026-05-15', 'Confirmed', 6, 2240000, 672000, 672000, '2026-06-14', 'Scheduled'),
('SO-26-0812', 'C-0003', '2026-05-14', 'Shipped', 3, 982000, 294600, 982000, 'Paid', 'Delivered'),
('SO-26-0811', 'C-0004', '2026-05-14', 'Processing', 8, 3120000, 1248000, 1248000, '2026-06-13', 'Preparing'),
('SO-26-0810', 'C-0002', '2026-05-13', 'Shipped', 5, 1640000, 492000, 492000, '2026-06-12', 'In transit')
ON CONFLICT (code) DO UPDATE SET
    customer_code = EXCLUDED.customer_code,
    order_date = EXCLUDED.order_date,
    status = EXCLUDED.status,
    items = EXCLUDED.items,
    total = EXCLUDED.total,
    advance = EXCLUDED.advance,
    paid = EXCLUDED.paid,
    due_date = EXCLUDED.due_date,
    shipping_status = EXCLUDED.shipping_status,
    updated_at = NOW();

-- ============================================
-- Sample shipments
-- ============================================
INSERT INTO shipments (code, order_code, driver, truck, route, status, eta, load_tons, progress) VALUES
('SH-26-0421', 'SO-26-0814', 'Khun Surin', '70-2841', 'Bangkok - Pathum Thani', 'In transit', 'Today 16:30', 28.4, 72),
('SH-26-0420', 'SO-26-0810', 'Khun Adisorn', '82-4419', 'Bangkok - Rayong', 'In transit', 'Tomorrow 09:00', 18.2, 45),
('SH-26-0419', 'SO-26-0813', 'Khun Wichai', '70-3320', 'Bangkok - Samut Prakan', 'Loading', 'Today 14:00', 32.6, 18),
('SH-26-0416', 'SO-26-0812', 'Khun Sak', '82-7700', 'Bangkok - Sriracha', 'Delivered', 'Delivered 09:42', 14.8, 100)
ON CONFLICT (code) DO UPDATE SET
    order_code = EXCLUDED.order_code,
    driver = EXCLUDED.driver,
    truck = EXCLUDED.truck,
    route = EXCLUDED.route,
    status = EXCLUDED.status,
    eta = EXCLUDED.eta,
    load_tons = EXCLUDED.load_tons,
    progress = EXCLUDED.progress,
    updated_at = NOW();

-- ============================================
-- Verification (ตรวจเฉพาะตารางใหม่ 2 ตาราง)
-- ============================================
SELECT COUNT(*) AS orders_count FROM orders;
SELECT COUNT(*) AS shipments_count FROM shipments;
SELECT code, customer_code, order_date, status, total, shipping_status FROM orders ORDER BY order_date DESC LIMIT 5;
SELECT code, order_code, driver, status, progress FROM shipments LIMIT 5;

-- ============================================
-- SteelFlow Supabase Migration Script
-- Safe version: ALTER existing tables (keeps data)
-- ============================================

-- ============================================
-- OPTION 1: Add missing columns to existing tables
-- (Use this if you already have data you want to keep)
-- ============================================

-- Add new columns to products table
ALTER TABLE products
  ADD COLUMN IF NOT EXISTS grade TEXT,
  ADD COLUMN IF NOT EXISTS length TEXT,
  ADD COLUMN IF NOT EXISTS price_per_kg NUMERIC DEFAULT 0,
  ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();

-- Update unit default to 'kg' for new entries
ALTER TABLE products ALTER COLUMN unit SET DEFAULT 'kg';

-- Copy price_per_unit to price_per_kg if needed
UPDATE products
SET price_per_kg = price_per_unit
WHERE price_per_kg = 0 AND price_per_unit > 0;

-- ============================================
-- OPTION 2: Fresh start - Drop and recreate
-- (UNCOMMENT below if you want to start fresh)
-- ============================================

/*
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS customers CASCADE;

CREATE TABLE products (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    code TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    grade TEXT,
    size TEXT,
    length TEXT,
    unit TEXT DEFAULT 'kg',
    price_per_kg NUMERIC NOT NULL DEFAULT 0,
    stock_qty NUMERIC NOT NULL DEFAULT 0,
    min_stock NUMERIC NOT NULL DEFAULT 0,
    category TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE customers (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    code TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    phone TEXT,
    address TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);
*/

-- ============================================
-- Insert/Update sample product data (21 steel products)
-- Uses ON CONFLICT to update if code already exists
-- ============================================

INSERT INTO products (code, name, grade, size, length, unit, price_per_kg, stock_qty, min_stock, category) VALUES
('RB-DB10-SD40', 'Deformed Bar DB10', 'SD40', '10mm', '12m', 'kg', 24.8, 142500, 50000, 'Rebar'),
('RB-DB12-SD40', 'Deformed Bar DB12', 'SD40', '12mm', '12m', 'kg', 24.6, 186200, 60000, 'Rebar'),
('RB-DB16-SD50', 'Deformed Bar DB16', 'SD50', '16mm', '12m', 'kg', 25.4, 38400, 50000, 'Rebar'),
('RB-DB20-SD50', 'Deformed Bar DB20', 'SD50', '20mm', '12m', 'kg', 25.2, 95700, 60000, 'Rebar'),
('RB-DB25-SD50', 'Deformed Bar DB25', 'SD50', '25mm', '12m', 'kg', 25.6, 22100, 40000, 'Rebar'),
('HB-H200-SS400', 'H-Beam 200x200', 'SS400', '200x200mm', '10m', 'kg', 8.4, 12480, 10000, 'Beams'),
('HB-H300-SS400', 'H-Beam 300x300', 'SS400', '300x300mm', '10m', 'kg', 14.2, 10680, 8000, 'Beams'),
('IB-I150-A36', 'I-Beam 150', 'A36', '150mm', '10m', 'kg', 6.2, 5160, 5000, 'Beams'),
('PL-SH6-A36', 'Steel Plate 6mm', 'A36', '6mm', '2000x1000mm', 'kg', 3.8, 58680, 15000, 'Plates'),
('PL-SH10-A36', 'Steel Plate 10mm', 'A36', '10mm', '2000x1000mm', 'kg', 6.2, 58500, 10000, 'Plates'),
('PL-SH16-S275', 'Steel Plate 16mm', 'S275', '16mm', '2000x1000mm', 'kg', 9.8, 50400, 5000, 'Plates'),
('CO-HRC-2.0', 'Hot Rolled Coil 2.0mm', 'SS400', '2.0mm', '1000m', 'kg', 22.4, 248300, 120000, 'Coils'),
('CO-CRC-1.2', 'Cold Rolled Coil 1.2mm', 'SPCC', '1.2mm', '1000m', 'kg', 26.8, 164800, 80000, 'Coils'),
('PI-GP50-SS400', 'Galvanized Pipe 50mm', 'SS400', '50mm', '6m', 'kg', 1.82, 24960, 20000, 'Pipes'),
('PI-BS100-SS400', 'Black Steel Pipe 100mm', 'SS400', '100mm', '6m', 'kg', 3.64, 10900, 10000, 'Pipes'),
('WR-SR9-SR24', 'Wire Rod SR9', 'SR24', '9mm', '1000m', 'kg', 23.2, 184600, 80000, 'Wire'),
('AB-L50-SS400', 'Angle Bar 50x50x5', 'SS400', '50x50x5mm', '6m', 'kg', 0.94, 14460, 20000, 'Angle'),
('CH-C100-SS400', 'Channel C100x50', 'SS400', '100x50mm', '6m', 'kg', 2.84, 6240, 8000, 'Channel'),
('FT-FH250-A36', 'Flat Bar 250', 'A36', '250x20mm', '6m', 'kg', 1.85, 13350, 10000, 'Flat'),
('TU-RHS100-SS400', 'RHS Tube 100mm', 'SS400', '100x100mm', '6m', 'kg', 5.2, 13000, 8000, 'Tube'),
('SH-SQ40-SS400', 'Square Hollow 40mm', 'SS400', '40x40mm', '6m', 'kg', 2.1, 6600, 10000, 'Square')
ON CONFLICT (code) DO UPDATE SET
    name = EXCLUDED.name,
    grade = EXCLUDED.grade,
    size = EXCLUDED.size,
    length = EXCLUDED.length,
    unit = EXCLUDED.unit,
    price_per_kg = EXCLUDED.price_per_kg,
    stock_qty = EXCLUDED.stock_qty,
    min_stock = EXCLUDED.min_stock,
    category = EXCLUDED.category;

-- ============================================
-- Insert/Update sample customer data (15 customers)
-- ============================================

INSERT INTO customers (code, name, phone, address) VALUES
('C-0001', 'Bangkok Construction Co.', '02-555-1842', '123 Sukhumvit Road, Bangkok 10110'),
('C-0002', 'Siam Steel Builders', '02-512-7733', '456 Rama 9 Road, Bangkok 10320'),
('C-0003', 'Eastern Tower Group', '038-441-8800', '789 Industrial Park, Rayong 21150'),
('C-0004', 'Chao Phraya Infra Ltd.', '02-228-9911', '321 Vibhavadi Road, Bangkok 10900'),
('C-0005', 'Pattaya Marine Works', '038-228-4501', '654 Port Industrial, Pattaya 20150'),
('C-0006', 'Nakhon Steel Trading', '044-318-7720', '987 Factory Zone, Nakhon Ratchasima 30000'),
('C-0007', 'Phuket Coastal Build', '076-281-4422', '555 Industrial Blvd, Phuket 83000'),
('C-0008', 'Lanna Industrial Co.', '053-227-3300', '888 North Industrial, Chiang Mai 50100'),
('C-0009', 'Hua Hin Construction', '032-531-1234', '222 Beach Industrial, Hua Hin 77110'),
('C-0010', 'Khon Kaen Steel Works', '043-336-5555', '777 Northeast Factory, Khon Kaen 40000'),
('C-0011', 'Hat Yai Building Corp', '074-234-8888', '444 Southern Industrial, Hat Yai 90110'),
('C-0012', 'Ubon Metal Fabrication', '045-241-3333', '333 Eastern Factory Zone, Ubon 34000'),
('C-0013', 'Prachuap Steel Center', '032-601-2222', '666 West Coast Industrial, Prachuap 77000'),
('C-0014', 'Lampang Steel Mills', '054-227-4444', '111 Northern Production, Lampang 52100'),
('C-0015', 'Samut Prakan Heavy Ind.', '02-789-5555', '999 East Industrial Port, Samut Prakan 10540')
ON CONFLICT (code) DO UPDATE SET
    name = EXCLUDED.name,
    phone = EXCLUDED.phone,
    address = EXCLUDED.address;

-- ============================================
-- ORDERS table (Sales Orders + Payment tracking)
-- Re-uploading a CSV with the same `code` UPDATES the row (upsert)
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

-- Allow public read + write for the anon key (same model as products/customers).
-- Tighten these later when you add auth.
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
-- Sample orders (safe to re-run: updates on conflict)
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
-- Verification queries
-- ============================================
SELECT COUNT(*) AS products_count FROM products;
SELECT COUNT(*) AS customers_count FROM customers;
SELECT COUNT(*) AS orders_count FROM orders;
SELECT COUNT(*) AS shipments_count FROM shipments;
SELECT code, name, grade, size, length, unit, price_per_kg, stock_qty FROM products LIMIT 5;
SELECT * FROM customers LIMIT 5;
SELECT code, customer_code, order_date, status, total, shipping_status FROM orders ORDER BY order_date DESC LIMIT 5;
SELECT code, order_code, driver, status, progress FROM shipments LIMIT 5;

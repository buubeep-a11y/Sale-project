-- ============================================
-- SteelFlow Supabase Migration Script
-- Run this in Supabase SQL Editor
-- ============================================

-- 1. Drop existing products table if you want to start fresh
-- WARNING: This will delete all existing product data!
DROP TABLE IF EXISTS products CASCADE;

-- 2. Create new products table with updated schema
CREATE TABLE products (
    id BIGSERIAL PRIMARY KEY,
    code VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(200) NOT NULL,
    grade VARCHAR(50),
    size VARCHAR(100),
    length VARCHAR(100),
    unit VARCHAR(20) DEFAULT 'kg',
    price_per_kg DECIMAL(10, 2) NOT NULL DEFAULT 0,
    stock_qty INTEGER NOT NULL DEFAULT 0,
    min_stock INTEGER NOT NULL DEFAULT 0,
    category VARCHAR(50),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Create index for faster lookups
CREATE INDEX idx_products_code ON products(code);
CREATE INDEX idx_products_category ON products(category);

-- 4. Drop existing customers table if needed
DROP TABLE IF EXISTS customers CASCADE;

-- 5. Create customers table
CREATE TABLE customers (
    id BIGSERIAL PRIMARY KEY,
    code VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(200) NOT NULL,
    phone VARCHAR(50),
    address TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_customers_code ON customers(code);

-- 6. Create updated_at trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- 7. Apply triggers
CREATE TRIGGER update_products_updated_at
    BEFORE UPDATE ON products
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_customers_updated_at
    BEFORE UPDATE ON customers
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- 8. Enable Row Level Security (RLS) - Optional but recommended
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE customers ENABLE ROW LEVEL SECURITY;

-- 9. Create policies to allow public read/write (adjust as needed)
CREATE POLICY "Allow public read access on products" ON products
    FOR SELECT USING (true);

CREATE POLICY "Allow public insert on products" ON products
    FOR INSERT WITH CHECK (true);

CREATE POLICY "Allow public update on products" ON products
    FOR UPDATE USING (true);

CREATE POLICY "Allow public delete on products" ON products
    FOR DELETE USING (true);

CREATE POLICY "Allow public read access on customers" ON customers
    FOR SELECT USING (true);

CREATE POLICY "Allow public insert on customers" ON customers
    FOR INSERT WITH CHECK (true);

CREATE POLICY "Allow public update on customers" ON customers
    FOR UPDATE USING (true);

CREATE POLICY "Allow public delete on customers" ON customers
    FOR DELETE USING (true);

-- 10. Insert sample product data (21 steel products)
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
('SH-SQ40-SS400', 'Square Hollow 40mm', 'SS400', '40x40mm', '6m', 'kg', 2.1, 6600, 10000, 'Square');

-- 11. Insert sample customer data (15 customers)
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
('C-0015', 'Samut Prakan Heavy Ind.', '02-789-5555', '999 East Industrial Port, Samut Prakan 10540');

-- ============================================
-- Verification queries (run these to verify)
-- ============================================
SELECT COUNT(*) AS products_count FROM products;
SELECT COUNT(*) AS customers_count FROM customers;
SELECT * FROM products LIMIT 5;
SELECT * FROM customers LIMIT 5;

-- ===============================================
-- 🍽️ COMPLETE RESTAURANT MANAGEMENT DATABASE
-- ===============================================
-- Free Tier: Supabase PostgreSQL
-- Author: Enhanced Restaurant System
-- Features: Orders, Menu, Users, Loyalty, Reviews, Analytics
-- ===============================================

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "vector";
CREATE EXTENSION IF NOT EXISTS "pg_trgm";

-- ===============================================
-- 1️⃣ USERS & AUTHENTICATION
-- ===============================================

CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    telegram_id BIGINT UNIQUE NOT NULL,
    phone VARCHAR(20),
    name VARCHAR(100),
    email VARCHAR(100),
    language VARCHAR(10) DEFAULT 'ar',
    loyalty_points INTEGER DEFAULT 0,
    total_orders INTEGER DEFAULT 0,
    total_spent DECIMAL(10,2) DEFAULT 0,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    last_active TIMESTAMP DEFAULT NOW(),
    is_blocked BOOLEAN DEFAULT FALSE,
    preferences JSONB DEFAULT '{}'::jsonb
);

CREATE INDEX idx_users_telegram ON users(telegram_id);
CREATE INDEX idx_users_phone ON users(phone);

-- ===============================================
-- 2️⃣ MENU MANAGEMENT
-- ===============================================

CREATE TABLE IF NOT EXISTS categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name_ar VARCHAR(100) NOT NULL,
    name_en VARCHAR(100),
    description_ar TEXT,
    description_en TEXT,
    icon VARCHAR(50),
    display_order INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS menu_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    category_id UUID REFERENCES categories(id) ON DELETE CASCADE,
    name_ar VARCHAR(200) NOT NULL,
    name_en VARCHAR(200),
    description_ar TEXT,
    description_en TEXT,
    price DECIMAL(10,2) NOT NULL,
    original_price DECIMAL(10,2), -- للخصومات
    image_url TEXT,
    calories INTEGER,
    preparation_time INTEGER DEFAULT 15, -- minutes
    is_available BOOLEAN DEFAULT TRUE,
    is_featured BOOLEAN DEFAULT FALSE,
    is_spicy BOOLEAN DEFAULT FALSE,
    is_vegetarian BOOLEAN DEFAULT FALSE,
    tags TEXT[], -- ['حار', 'جديد', 'مميز']
    ingredients_ar TEXT[],
    ingredients_en TEXT[],
    allergens TEXT[],
    display_order INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_menu_category ON menu_items(category_id);
CREATE INDEX idx_menu_available ON menu_items(is_available);
CREATE INDEX idx_menu_featured ON menu_items(is_featured);
CREATE INDEX idx_menu_price ON menu_items(price);

-- ===============================================
-- 3️⃣ CART SYSTEM
-- ===============================================

CREATE TABLE IF NOT EXISTS cart_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    menu_item_id UUID REFERENCES menu_items(id) ON DELETE CASCADE,
    quantity INTEGER DEFAULT 1 CHECK (quantity > 0),
    special_instructions TEXT,
    customizations JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(user_id, menu_item_id)
);

CREATE INDEX idx_cart_user ON cart_items(user_id);

-- ===============================================
-- 4️⃣ ORDERS SYSTEM
-- ===============================================

CREATE TABLE IF NOT EXISTS orders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    order_number VARCHAR(20) UNIQUE NOT NULL,
    user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    user_telegram_id BIGINT NOT NULL,
    status VARCHAR(50) DEFAULT 'pending', 
    -- pending, confirmed, preparing, ready, delivering, delivered, cancelled
    total_amount DECIMAL(10,2) NOT NULL,
    discount_amount DECIMAL(10,2) DEFAULT 0,
    delivery_fee DECIMAL(10,2) DEFAULT 0,
    final_amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(50) DEFAULT 'cash', -- cash, card, vodafone_cash, etc
    payment_status VARCHAR(50) DEFAULT 'pending', -- pending, paid, refunded
    delivery_address TEXT NOT NULL,
    delivery_latitude DECIMAL(10,8),
    delivery_longitude DECIMAL(11,8),
    phone VARCHAR(20) NOT NULL,
    customer_name VARCHAR(100),
    special_instructions TEXT,
    estimated_time INTEGER DEFAULT 45, -- minutes
    actual_delivery_time INTEGER,
    assigned_driver_id UUID,
    driver_phone VARCHAR(20),
    promo_code VARCHAR(50),
    loyalty_points_used INTEGER DEFAULT 0,
    loyalty_points_earned INTEGER DEFAULT 0,
    cancellation_reason TEXT,
    cancelled_by VARCHAR(50), -- customer, restaurant, system
    rating INTEGER CHECK (rating >= 1 AND rating <= 5),
    review_text TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    confirmed_at TIMESTAMP,
    ready_at TIMESTAMP,
    delivered_at TIMESTAMP,
    cancelled_at TIMESTAMP,
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_orders_user ON orders(user_id);
CREATE INDEX idx_orders_telegram ON orders(user_telegram_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_number ON orders(order_number);
CREATE INDEX idx_orders_date ON orders(created_at DESC);

-- Order Items
CREATE TABLE IF NOT EXISTS order_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
    menu_item_id UUID REFERENCES menu_items(id),
    menu_item_name VARCHAR(200) NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL,
    total_price DECIMAL(10,2) NOT NULL,
    special_instructions TEXT,
    customizations JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_order_items_order ON order_items(order_id);

-- ===============================================
-- 5️⃣ PROMOTIONS & DISCOUNTS
-- ===============================================

CREATE TABLE IF NOT EXISTS promo_codes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    code VARCHAR(50) UNIQUE NOT NULL,
    description_ar TEXT,
    description_en TEXT,
    discount_type VARCHAR(20) NOT NULL, -- percentage, fixed, free_delivery
    discount_value DECIMAL(10,2) NOT NULL,
    min_order_amount DECIMAL(10,2) DEFAULT 0,
    max_discount_amount DECIMAL(10,2),
    usage_limit INTEGER,
    usage_count INTEGER DEFAULT 0,
    valid_from TIMESTAMP NOT NULL,
    valid_until TIMESTAMP NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    applicable_categories UUID[],
    applicable_items UUID[],
    first_order_only BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_promo_code ON promo_codes(code);
CREATE INDEX idx_promo_active ON promo_codes(is_active);

-- ===============================================
-- 6️⃣ LOYALTY PROGRAM
-- ===============================================

CREATE TABLE IF NOT EXISTS loyalty_transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    order_id UUID REFERENCES orders(id),
    points INTEGER NOT NULL,
    transaction_type VARCHAR(50) NOT NULL, -- earned, redeemed, bonus, expired
    description TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_loyalty_user ON loyalty_transactions(user_id);

CREATE TABLE IF NOT EXISTS loyalty_rewards (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name_ar VARCHAR(200) NOT NULL,
    name_en VARCHAR(200),
    description_ar TEXT,
    description_en TEXT,
    points_required INTEGER NOT NULL,
    reward_type VARCHAR(50) NOT NULL, -- discount, free_item, free_delivery
    reward_value JSONB NOT NULL, -- {item_id, discount_percentage, etc}
    is_active BOOLEAN DEFAULT TRUE,
    usage_count INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT NOW()
);

-- ===============================================
-- 7️⃣ REVIEWS & RATINGS
-- ===============================================

CREATE TABLE IF NOT EXISTS reviews (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    food_quality INTEGER CHECK (food_quality >= 1 AND food_quality <= 5),
    delivery_speed INTEGER CHECK (delivery_speed >= 1 AND delivery_speed <= 5),
    service_quality INTEGER CHECK (service_quality >= 1 AND service_quality <= 5),
    review_text TEXT,
    photos TEXT[],
    is_public BOOLEAN DEFAULT TRUE,
    helpful_count INTEGER DEFAULT 0,
    response_text TEXT,
    responded_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_reviews_order ON reviews(order_id);
CREATE INDEX idx_reviews_user ON reviews(user_id);
CREATE INDEX idx_reviews_rating ON reviews(rating);

-- ===============================================
-- 8️⃣ DELIVERY MANAGEMENT
-- ===============================================

CREATE TABLE IF NOT EXISTS drivers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) UNIQUE NOT NULL,
    telegram_id BIGINT UNIQUE,
    vehicle_type VARCHAR(50), -- bike, motorcycle, car
    vehicle_number VARCHAR(20),
    is_available BOOLEAN DEFAULT TRUE,
    is_active BOOLEAN DEFAULT TRUE,
    current_latitude DECIMAL(10,8),
    current_longitude DECIMAL(11,8),
    rating DECIMAL(3,2) DEFAULT 5.0,
    total_deliveries INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS delivery_zones (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name_ar VARCHAR(100) NOT NULL,
    name_en VARCHAR(100),
    delivery_fee DECIMAL(10,2) NOT NULL,
    min_order_amount DECIMAL(10,2) DEFAULT 0,
    estimated_time INTEGER DEFAULT 45, -- minutes
    is_active BOOLEAN DEFAULT TRUE,
    polygon_coordinates JSONB NOT NULL, -- GeoJSON polygon
    created_at TIMESTAMP DEFAULT NOW()
);

-- ===============================================
-- 9️⃣ BRANCHES & LOCATIONS
-- ===============================================

CREATE TABLE IF NOT EXISTS branches (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name_ar VARCHAR(200) NOT NULL,
    name_en VARCHAR(200),
    address_ar TEXT NOT NULL,
    address_en TEXT,
    latitude DECIMAL(10,8) NOT NULL,
    longitude DECIMAL(11,8) NOT NULL,
    phone VARCHAR(20),
    whatsapp VARCHAR(20),
    working_hours JSONB NOT NULL, -- {day: {open, close}}
    is_active BOOLEAN DEFAULT TRUE,
    accepts_orders BOOLEAN DEFAULT TRUE,
    delivery_zones UUID[],
    created_at TIMESTAMP DEFAULT NOW()
);

-- ===============================================
-- 🔟 NOTIFICATIONS
-- ===============================================

CREATE TABLE IF NOT EXISTS notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    type VARCHAR(50) NOT NULL, -- order_update, promo, system
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    data JSONB DEFAULT '{}'::jsonb,
    is_read BOOLEAN DEFAULT FALSE,
    sent_at TIMESTAMP DEFAULT NOW(),
    read_at TIMESTAMP
);

CREATE INDEX idx_notifications_user ON notifications(user_id);
CREATE INDEX idx_notifications_unread ON notifications(user_id, is_read);

-- ===============================================
-- 1️⃣1️⃣ ANALYTICS & REPORTS
-- ===============================================

CREATE TABLE IF NOT EXISTS daily_stats (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    report_date DATE UNIQUE NOT NULL,
    total_orders INTEGER DEFAULT 0,
    completed_orders INTEGER DEFAULT 0,
    cancelled_orders INTEGER DEFAULT 0,
    total_revenue DECIMAL(10,2) DEFAULT 0,
    total_discount DECIMAL(10,2) DEFAULT 0,
    avg_order_value DECIMAL(10,2) DEFAULT 0,
    avg_delivery_time INTEGER DEFAULT 0,
    new_customers INTEGER DEFAULT 0,
    returning_customers INTEGER DEFAULT 0,
    top_items JSONB DEFAULT '[]'::jsonb,
    peak_hours JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMP DEFAULT NOW()
);

-- ===============================================
-- 🔧 STORED PROCEDURES & FUNCTIONS
-- ===============================================

-- Generate unique order number
CREATE OR REPLACE FUNCTION generate_order_number()
RETURNS VARCHAR(20) AS $$
DECLARE
    new_number VARCHAR(20);
    exists BOOLEAN;
BEGIN
    LOOP
        new_number := 'ORD' || LPAD(FLOOR(RANDOM() * 10000)::TEXT, 4, '0');
        SELECT EXISTS(SELECT 1 FROM orders WHERE order_number = new_number) INTO exists;
        EXIT WHEN NOT exists;
    END LOOP;
    RETURN new_number;
END;
$$ LANGUAGE plpgsql;

-- Auto-generate order number before insert
CREATE OR REPLACE FUNCTION set_order_number()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.order_number IS NULL THEN
        NEW.order_number := generate_order_number();
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_set_order_number
BEFORE INSERT ON orders
FOR EACH ROW
EXECUTE FUNCTION set_order_number();

-- Get user cart with menu details
CREATE OR REPLACE FUNCTION get_user_cart(user_telegram_id BIGINT)
RETURNS TABLE (
    item_id UUID,
    item_name VARCHAR,
    price DECIMAL,
    quantity INTEGER,
    subtotal DECIMAL,
    image_url TEXT
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        m.id,
        m.name_ar,
        m.price,
        c.quantity,
        m.price * c.quantity,
        m.image_url
    FROM cart_items c
    JOIN menu_items m ON c.menu_item_id = m.id
    JOIN users u ON c.user_id = u.id
    WHERE u.telegram_id = user_telegram_id
    AND m.is_available = TRUE;
END;
$$ LANGUAGE plpgsql;

-- Calculate loyalty points
CREATE OR REPLACE FUNCTION calculate_loyalty_points(order_amount DECIMAL)
RETURNS INTEGER AS $$
BEGIN
    -- 1 point per 10 EGP spent
    RETURN FLOOR(order_amount / 10);
END;
$$ LANGUAGE plpgsql;

-- Update user stats after order
CREATE OR REPLACE FUNCTION update_user_stats()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'delivered' AND OLD.status != 'delivered' THEN
        UPDATE users
        SET 
            total_orders = total_orders + 1,
            total_spent = total_spent + NEW.final_amount,
            loyalty_points = loyalty_points + NEW.loyalty_points_earned
        WHERE id = NEW.user_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_user_stats
AFTER UPDATE ON orders
FOR EACH ROW
EXECUTE FUNCTION update_user_stats();

-- Generate daily report
CREATE OR REPLACE FUNCTION generate_daily_report(report_date DATE)
RETURNS JSONB AS $$
DECLARE
    report JSONB;
BEGIN
    WITH daily_data AS (
        SELECT
            COUNT(*) as total_orders,
            COUNT(*) FILTER (WHERE status = 'delivered') as completed_orders,
            COUNT(*) FILTER (WHERE status = 'cancelled') as cancelled_orders,
            COALESCE(SUM(final_amount) FILTER (WHERE status = 'delivered'), 0) as total_revenue,
            COALESCE(SUM(discount_amount), 0) as total_discount,
            COALESCE(AVG(final_amount) FILTER (WHERE status = 'delivered'), 0) as avg_order_value,
            COALESCE(AVG(actual_delivery_time) FILTER (WHERE status = 'delivered'), 0) as avg_delivery_time
        FROM orders
        WHERE DATE(created_at) = report_date
    ),
    top_items AS (
        SELECT jsonb_agg(
            jsonb_build_object(
                'name', oi.menu_item_name,
                'count', COUNT(*),
                'revenue', SUM(oi.total_price)
            ) ORDER BY COUNT(*) DESC
        ) FILTER (WHERE o.status = 'delivered')
        FROM order_items oi
        JOIN orders o ON oi.order_id = o.id
        WHERE DATE(o.created_at) = report_date
        LIMIT 10
    ),
    customer_stats AS (
        SELECT
            COUNT(DISTINCT CASE WHEN u.created_at::DATE = report_date THEN u.id END) as new_customers,
            COUNT(DISTINCT CASE WHEN u.created_at::DATE < report_date THEN u.id END) as returning_customers
        FROM orders o
        LEFT JOIN users u ON o.user_id = u.id
        WHERE DATE(o.created_at) = report_date
        AND o.status = 'delivered'
    )
    SELECT jsonb_build_object(
        'date', report_date,
        'total_orders', d.total_orders,
        'completed_orders', d.completed_orders,
        'cancelled_orders', d.cancelled_orders,
        'total_sales', d.total_revenue,
        'total_discount', d.total_discount,
        'avg_order_value', ROUND(d.avg_order_value, 2),
        'avg_delivery_time', ROUND(d.avg_delivery_time, 0),
        'new_customers', c.new_customers,
        'returning_customers', c.returning_customers,
        'top_items', COALESCE(t.jsonb_agg, '[]'::jsonb),
        'avg_rating', COALESCE((
            SELECT AVG(rating) FROM reviews r
            JOIN orders o ON r.order_id = o.id
            WHERE DATE(r.created_at) = report_date
        ), 0),
        'review_count', COALESCE((
            SELECT COUNT(*) FROM reviews r
            JOIN orders o ON r.order_id = o.id
            WHERE DATE(r.created_at) = report_date
        ), 0)
    ) INTO report
    FROM daily_data d
    CROSS JOIN top_items t
    CROSS JOIN customer_stats c;
    
    RETURN report;
END;
$$ LANGUAGE plpgsql;

-- Check if promo code is valid
CREATE OR REPLACE FUNCTION validate_promo_code(
    code_input VARCHAR,
    user_id_input UUID,
    order_amount DECIMAL
)
RETURNS JSONB AS $$
DECLARE
    promo promo_codes;
    result JSONB;
    discount DECIMAL;
BEGIN
    SELECT * INTO promo FROM promo_codes
    WHERE code = code_input
    AND is_active = TRUE
    AND NOW() BETWEEN valid_from AND valid_until
    AND (usage_limit IS NULL OR usage_count < usage_limit)
    AND order_amount >= min_order_amount;
    
    IF NOT FOUND THEN
        RETURN jsonb_build_object('valid', false, 'reason', 'كود غير صالح أو منتهي');
    END IF;
    
    -- Check first order only
    IF promo.first_order_only THEN
        IF EXISTS(SELECT 1 FROM orders WHERE user_id = user_id_input AND status = 'delivered') THEN
            RETURN jsonb_build_object('valid', false, 'reason', 'هذا الكود للطلب الأول فقط');
        END IF;
    END IF;
    
    -- Calculate discount
    IF promo.discount_type = 'percentage' THEN
        discount := order_amount * promo.discount_value / 100;
        IF promo.max_discount_amount IS NOT NULL THEN
            discount := LEAST(discount, promo.max_discount_amount);
        END IF;
    ELSIF promo.discount_type = 'fixed' THEN
        discount := promo.discount_value;
    ELSIF promo.discount_type = 'free_delivery' THEN
        discount := 0; -- Handle separately in delivery fee
    END IF;
    
    RETURN jsonb_build_object(
        'valid', true,
        'discount', discount,
        'type', promo.discount_type,
        'description', promo.description_ar
    );
END;
$$ LANGUAGE plpgsql;

-- ===============================================
-- 📊 VIEWS FOR ANALYTICS
-- ===============================================

CREATE OR REPLACE VIEW active_orders_view AS
SELECT 
    o.id,
    o.order_number,
    o.status,
    o.created_at,
    o.estimated_time,
    o.user_telegram_id,
    u.name as customer_name,
    o.phone,
    o.delivery_address,
    o.final_amount,
    d.name as driver_name,
    d.phone as driver_phone
FROM orders o
LEFT JOIN users u ON o.user_id = u.id
LEFT JOIN drivers d ON o.assigned_driver_id = d.id
WHERE o.status IN ('pending', 'confirmed', 'preparing', 'ready', 'delivering')
ORDER BY o.created_at DESC;

CREATE OR REPLACE VIEW popular_items_view AS
SELECT 
    m.id,
    m.name_ar,
    m.price,
    COUNT(oi.id) as order_count,
    SUM(oi.quantity) as total_quantity,
    SUM(oi.total_price) as total_revenue,
    AVG(r.rating) as avg_rating
FROM menu_items m
JOIN order_items oi ON m.id = oi.menu_item_id
JOIN orders o ON oi.order_id = o.id
LEFT JOIN reviews r ON o.id = r.order_id
WHERE o.status = 'delivered'
AND o.created_at >= NOW() - INTERVAL '30 days'
GROUP BY m.id, m.name_ar, m.price
ORDER BY order_count DESC;

-- ===============================================
-- 🔒 ROW LEVEL SECURITY (RLS)
-- ===============================================

ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE cart_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- Users can see their own data
CREATE POLICY users_select_own ON users
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY users_update_own ON users
    FOR UPDATE USING (auth.uid() = id);

-- Orders policies
CREATE POLICY orders_select_own ON orders
    FOR SELECT USING (auth.uid()::TEXT = user_id::TEXT);

CREATE POLICY orders_insert_own ON orders
    FOR INSERT WITH CHECK (auth.uid()::TEXT = user_id::TEXT);

-- ===============================================
-- 🌱 SEED DATA - Sample Menu
-- ===============================================

INSERT INTO categories (name_ar, name_en, icon, display_order) VALUES
('مقبلات', 'Appetizers', '🥗', 1),
('وجبات رئيسية', 'Main Dishes', '🍖', 2),
('بيتزا', 'Pizza', '🍕', 3),
('برجر', 'Burgers', '🍔', 4),
('مشروبات', 'Drinks', '🥤', 5),
('حلويات', 'Desserts', '🍰', 6);

INSERT INTO menu_items (category_id, name_ar, name_en, description_ar, price, preparation_time, is_available, is_featured) 
SELECT 
    c.id,
    'سلطة سيزر',
    'Caesar Salad',
    'سلطة سيزر كلاسيكية مع الدجاج المشوي',
    45.00,
    10,
    true,
    true
FROM categories c WHERE c.name_ar = 'مقبلات';

INSERT INTO menu_items (category_id, name_ar, name_en, description_ar, price, preparation_time, is_available, is_featured)
SELECT 
    c.id,
    'بيتزا مارجريتا',
    'Margherita Pizza',
    'بيتزا إيطالية كلاسيكية مع الموتزاريلا والريحان',
    85.00,
    20,
    true,
    true
FROM categories c WHERE c.name_ar = 'بيتزا';

-- Sample promo codes
INSERT INTO promo_codes (code, description_ar, discount_type, discount_value, min_order_amount, valid_from, valid_until, first_order_only)
VALUES
('FIRST50', 'خصم 50% على الطلب الأول', 'percentage', 50, 100, NOW(), NOW() + INTERVAL '30 days', true),
('SAVE20', 'خصم 20 جنيه', 'fixed', 20, 150, NOW(), NOW() + INTERVAL '60 days', false),
('FREEDEL', 'توصيل مجاني', 'free_delivery', 0, 100, NOW(), NOW() + INTERVAL '90 days', false);

-- ===============================================
-- 🎉 DATABASE SETUP COMPLETE!
-- ===============================================

-- Grant permissions (adjust as needed for your Supabase setup)
GRANT ALL ON ALL TABLES IN SCHEMA public TO authenticated;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO authenticated;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO authenticated;

-- Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_orders_created_date ON orders(DATE(created_at));
CREATE INDEX IF NOT EXISTS idx_orders_status_created ON orders(status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_menu_items_search ON menu_items USING gin(to_tsvector('arabic', name_ar));

-- Success message
DO $$
BEGIN
    RAISE NOTICE '✅ Database setup completed successfully!';
    RAISE NOTICE '📊 Total tables created: 15+';
    RAISE NOTICE '🔧 Functions created: 6+';
    RAISE NOTICE '📈 Views created: 2';
    RAISE NOTICE '🌱 Sample data inserted';
    RAISE NOTICE '';
    RAISE NOTICE '🚀 Your restaurant management system is ready!';
END $$;

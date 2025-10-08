BEGIN;

-- ========================================
-- Price Configurations
-- ========================================
CREATE TABLE IF NOT EXISTS price_configurations (
    price_config_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    cinema_id UUID NOT NULL REFERENCES cinemas(cinema_id) ON DELETE CASCADE,
    day_type VARCHAR(20) NOT NULL,
    time_slot_start TIME NOT NULL,
    time_slot_end TIME NOT NULL,
    price_multiplier NUMERIC(5,2) DEFAULT 1.0,
    valid_from DATE,
    valid_until DATE,
    status VARCHAR(20) DEFAULT 'active',
    priority INT DEFAULT 1,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_price_config_cinema_status ON price_configurations(cinema_id, status);

CREATE TRIGGER trg_price_config_updated_at
BEFORE UPDATE ON price_configurations
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ========================================
-- Promotions
-- ========================================
CREATE TABLE IF NOT EXISTS promotions (
    promotion_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    promo_code VARCHAR(50) UNIQUE NOT NULL,
    promo_name VARCHAR(100) NOT NULL,
    description TEXT,
    discount_type VARCHAR(20) NOT NULL,
    discount_value NUMERIC(10,2) NOT NULL,
    min_transaction NUMERIC(10,2) DEFAULT 0,
    max_usage_per_user INT DEFAULT 1,
    total_usage_limit INT,
    current_usage_count INT DEFAULT 0,
    valid_from TIMESTAMPTZ,
    valid_until TIMESTAMPTZ,
    status VARCHAR(20) DEFAULT 'active',
    conditions JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TRIGGER trg_promotions_updated_at
BEFORE UPDATE ON promotions
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ========================================
-- Promotion Usage
-- ========================================
CREATE TABLE IF NOT EXISTS promotion_usage (
    usage_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    promotion_id UUID REFERENCES promotions(promotion_id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    booking_id UUID REFERENCES bookings(booking_id) ON DELETE SET NULL,
    discount_amount NUMERIC(10,2),
    used_at TIMESTAMPTZ DEFAULT NOW(),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_promo_usage_user ON promotion_usage(user_id, promotion_id);

COMMIT;

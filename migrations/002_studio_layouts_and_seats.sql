BEGIN;

-- ========================================
-- Studio Layouts
-- ========================================
CREATE TABLE IF NOT EXISTS studio_layouts (
    layout_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    studio_id UUID NOT NULL REFERENCES studios(studio_id) ON DELETE CASCADE,
    layout_metadata JSONB NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TRIGGER trg_studio_layouts_updated_at
BEFORE UPDATE ON studio_layouts
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ========================================
-- Seats
-- ========================================
CREATE TABLE IF NOT EXISTS seats (
    seat_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    layout_id UUID NOT NULL REFERENCES studio_layouts(layout_id) ON DELETE CASCADE,
    row_label VARCHAR(5) NOT NULL,
    seat_number INT NOT NULL,
    row_position INT,
    column_position INT,
    seat_type VARCHAR(20) DEFAULT 'regular',
    price_modifier NUMERIC(5,2) DEFAULT 1.0,
    status VARCHAR(20) NOT NULL DEFAULT 'available',
    seat_attributes JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(layout_id, row_label, seat_number)
);

CREATE INDEX idx_seats_layout_status ON seats(layout_id, status);

CREATE TRIGGER trg_seats_updated_at
BEFORE UPDATE ON seats
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

COMMIT;

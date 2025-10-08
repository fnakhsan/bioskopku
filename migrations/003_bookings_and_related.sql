BEGIN;

-- ========================================
-- Bookings
-- ========================================
CREATE TABLE IF NOT EXISTS bookings (
    booking_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    booking_code VARCHAR(20) UNIQUE NOT NULL,
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE RESTRICT,
    showtime_id UUID NOT NULL REFERENCES showtimes(showtime_id) ON DELETE RESTRICT,
    total_seats INT NOT NULL,
    total_amount NUMERIC(10,2) NOT NULL,
    status booking_status NOT NULL DEFAULT 'pending',
    booked_at TIMESTAMPTZ DEFAULT NOW(),
    expired_at TIMESTAMPTZ,
    confirmed_at TIMESTAMPTZ,
    cancelled_at TIMESTAMPTZ,
    cancellation_reason TEXT,
    cancelled_by VARCHAR(100),
    promotion_id UUID REFERENCES promotions(promotion_id) ON DELETE SET NULL,
    discount_amount NUMERIC(10,2) DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    version INT NOT NULL DEFAULT 0
);

CREATE INDEX idx_bookings_user_status ON bookings(user_id, status);
CREATE INDEX idx_bookings_showtime_status ON bookings(showtime_id, status);

CREATE TRIGGER trg_bookings_updated_at
BEFORE UPDATE ON bookings
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ========================================
-- Booking Seats
-- ========================================
CREATE TABLE IF NOT EXISTS booking_seats (
    booking_seat_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    booking_id UUID NOT NULL REFERENCES bookings(booking_id) ON DELETE CASCADE,
    seat_id UUID NOT NULL REFERENCES seats(seat_id) ON DELETE RESTRICT,
    row_label VARCHAR(5) NOT NULL,
    seat_number INT NOT NULL,
    seat_price NUMERIC(10,2) NOT NULL,
    status VARCHAR(20) DEFAULT 'reserved',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(booking_id, seat_id)
);

CREATE INDEX idx_booking_seats_booking ON booking_seats(booking_id);

CREATE TRIGGER trg_booking_seats_updated_at
BEFORE UPDATE ON booking_seats
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

COMMIT;

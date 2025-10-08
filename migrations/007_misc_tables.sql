-- (idempotency, snapshots, webhooks)
BEGIN;

-- ========================================
-- Idempotency Keys
-- ========================================
CREATE TABLE IF NOT EXISTS idempotency_keys (
    idempotency_key_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    idempotency_key VARCHAR(100) UNIQUE NOT NULL,
    request_type VARCHAR(50),
    request_payload JSONB,
    response_payload JSONB,
    status VARCHAR(20),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    expires_at TIMESTAMPTZ
);

-- ========================================
-- Showtime Snapshots
-- ========================================
CREATE TABLE IF NOT EXISTS showtime_snapshots (
    snapshot_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    showtime_id UUID REFERENCES showtimes(showtime_id) ON DELETE CASCADE,
    available_seats_snapshot INT NOT NULL,
    snapshot_at TIMESTAMPTZ DEFAULT NOW(),
    trigger_event VARCHAR(50)
);

-- ========================================
-- Payment Webhooks
-- ========================================
CREATE TABLE IF NOT EXISTS payment_webhooks (
    webhook_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    payment_id UUID REFERENCES payments(payment_id) ON DELETE CASCADE,
    provider VARCHAR(50),
    event_type VARCHAR(50),
    payload JSONB,
    status VARCHAR(20) DEFAULT 'pending',
    retry_count INT DEFAULT 0,
    received_at TIMESTAMPTZ DEFAULT NOW(),
    processed_at TIMESTAMPTZ,
    error_message TEXT
);

COMMIT;

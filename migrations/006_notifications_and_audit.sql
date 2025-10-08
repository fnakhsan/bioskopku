BEGIN;

-- ========================================
-- Notifications
-- ========================================
CREATE TABLE IF NOT EXISTS notifications (
    notification_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    notification_type VARCHAR(50),
    channel VARCHAR(20),
    title VARCHAR(255),
    message TEXT,
    metadata JSONB,
    status VARCHAR(20) DEFAULT 'pending',
    sent_at TIMESTAMPTZ,
    read_status VARCHAR(20) DEFAULT 'unread',
    read_at TIMESTAMPTZ,
    retry_count INT DEFAULT 0,
    error_message TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_notifications_user_status ON notifications(user_id, status);

-- ========================================
-- Audit Logs
-- ========================================
CREATE TABLE IF NOT EXISTS audit_logs (
    audit_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    table_name VARCHAR(100),
    record_id UUID,
    action VARCHAR(50),
    old_values JSONB,
    new_values JSONB,
    changed_by_user_id UUID REFERENCES users(user_id),
    ip_address VARCHAR(50),
    user_agent JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

COMMIT;

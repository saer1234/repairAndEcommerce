-- V34: Record whether payment for an in-person sale has actually been received.
-- Existing V31-V33 sales never recorded payment status, so keep them UNKNOWN.
-- UNKNOWN must never be counted as collected cash.
ALTER TABLE manual_sales
    ADD COLUMN payment_status VARCHAR(16) NOT NULL DEFAULT 'UNKNOWN',
    ADD COLUMN paid_at DATETIME(6) NULL,
    ADD CONSTRAINT ck_manual_sales_payment_status
        CHECK (payment_status IN ('PAID', 'UNPAID', 'UNKNOWN'));

CREATE INDEX idx_manual_sales_payment_status
    ON manual_sales(company_id, payment_status);

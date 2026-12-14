-- New discounts are stored as snapshots; existing records have no discount.
ALTER TABLE manual_sales
    ADD COLUMN discount_type VARCHAR(12) NOT NULL DEFAULT 'NONE',
    ADD COLUMN discount_value DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    ADD COLUMN discount_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    ADD CONSTRAINT ck_manual_sale_discount_type CHECK (discount_type IN ('NONE','PERCENT','FIXED')),
    ADD CONSTRAINT ck_manual_sale_discount_values CHECK (discount_value >= 0 AND discount_amount >= 0);

ALTER TABLE invoices
    ADD COLUMN discount_type VARCHAR(12) NOT NULL DEFAULT 'NONE',
    ADD COLUMN discount_value DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    ADD COLUMN discount_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    ADD CONSTRAINT ck_invoice_discount_type CHECK (discount_type IN ('NONE','PERCENT','FIXED')),
    ADD CONSTRAINT ck_invoice_discount_values CHECK (discount_value >= 0 AND discount_amount >= 0);

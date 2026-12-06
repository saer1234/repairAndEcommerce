-- Offline/in-person sales entered by a company owner or manager.
-- These do not create a public shopping order, online payment or tax invoice.
CREATE TABLE manual_sales (
    id BIGINT NOT NULL AUTO_INCREMENT,
    company_id BIGINT NOT NULL,
    item_id BIGINT NOT NULL,
    recorded_by_user_id BIGINT NOT NULL,
    customer_name VARCHAR(150) NOT NULL,
    item_name_snapshot VARCHAR(180) NOT NULL,
    item_sku_snapshot VARCHAR(90) NOT NULL,
    quantity INT NOT NULL,
    unit_selling_price DECIMAL(12,2) NOT NULL,
    unit_cost_price DECIMAL(12,2) NOT NULL,
    currency_code CHAR(3) NOT NULL,
    purchase_date DATE NOT NULL,
    recorded_at DATETIME(6) NOT NULL,
    PRIMARY KEY(id),
    CONSTRAINT fk_manual_sales_company FOREIGN KEY (company_id) REFERENCES companies(id),
    CONSTRAINT fk_manual_sales_item FOREIGN KEY (item_id) REFERENCES items(id),
    CONSTRAINT fk_manual_sales_actor FOREIGN KEY (recorded_by_user_id) REFERENCES users(id),
    CONSTRAINT ck_manual_sales_quantity CHECK(quantity > 0),
    CONSTRAINT ck_manual_sales_selling_price CHECK(unit_selling_price >= 0),
    CONSTRAINT ck_manual_sales_cost_price CHECK(unit_cost_price >= 0),
    INDEX idx_manual_sales_company_date (company_id, purchase_date, id)
) ENGINE=InnoDB;

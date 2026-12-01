-- Vistara Ads - Flyway Migration V2: Full PRD Features Expansion

CREATE TABLE publisher_blocklists (
    id VARCHAR(36) PRIMARY KEY,
    publisher_id VARCHAR(36) NOT NULL,
    blocked_category VARCHAR(100),
    blocked_domain VARCHAR(255),
    created_at TIMESTAMP NOT NULL,
    CONSTRAINT fk_blk_pub FOREIGN KEY (publisher_id) REFERENCES publishers(id)
);

CREATE TABLE payout_methods (
    id VARCHAR(36) PRIMARY KEY,
    publisher_id VARCHAR(36) NOT NULL,
    method_type VARCHAR(50) NOT NULL, -- BANK_TRANSFER, UPI
    account_holder VARCHAR(255),
    account_number VARCHAR(100),
    ifsc_code VARCHAR(50),
    upi_id VARCHAR(100),
    is_default BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL,
    CONSTRAINT fk_pm_pub FOREIGN KEY (publisher_id) REFERENCES publishers(id)
);

CREATE TABLE conversion_actions (
    id VARCHAR(36) PRIMARY KEY,
    advertiser_id VARCHAR(36) NOT NULL,
    name VARCHAR(255) NOT NULL,
    category VARCHAR(50) NOT NULL, -- PURCHASE, SIGNUP, LEAD, APP_INSTALL
    postback_url VARCHAR(1000),
    pixel_code VARCHAR(1000),
    created_at TIMESTAMP NOT NULL,
    CONSTRAINT fk_ca_adv FOREIGN KEY (advertiser_id) REFERENCES advertisers(id)
);

CREATE TABLE invoices (
    id VARCHAR(36) PRIMARY KEY,
    advertiser_id VARCHAR(36) NOT NULL,
    invoice_number VARCHAR(100) NOT NULL UNIQUE,
    amount_micros BIGINT NOT NULL,
    tax_micros BIGINT NOT NULL,
    total_micros BIGINT NOT NULL,
    status VARCHAR(50) NOT NULL, -- PAID, ISSUED, VOID
    period VARCHAR(50) NOT NULL,
    created_at TIMESTAMP NOT NULL,
    CONSTRAINT fk_inv_adv FOREIGN KEY (advertiser_id) REFERENCES advertisers(id)
);

CREATE TABLE violations (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    policy_name VARCHAR(255) NOT NULL,
    reason VARCHAR(1000) NOT NULL,
    severity VARCHAR(50) NOT NULL, -- WARNING, RESTRICTION, SUSPENSION
    status VARCHAR(50) NOT NULL, -- OPEN, APPEALED, RESOLVED
    created_at TIMESTAMP NOT NULL
);

CREATE TABLE appeals (
    id VARCHAR(36) PRIMARY KEY,
    violation_id VARCHAR(36) NOT NULL,
    explanation VARCHAR(2000) NOT NULL,
    evidence VARCHAR(1000),
    status VARCHAR(50) NOT NULL, -- PENDING, APPROVED, REJECTED
    created_at TIMESTAMP NOT NULL,
    CONSTRAINT fk_app_viol FOREIGN KEY (violation_id) REFERENCES violations(id)
);

CREATE TABLE categories (
    id VARCHAR(36) PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255),
    is_prohibited BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL
);

-- Seed standard marketplace categories & prohibited categories
INSERT INTO categories (id, name, description, is_prohibited, created_at)
VALUES
('cat_tech', 'Technology & Computing', 'Hardware, software, web and mobile apps', FALSE, CURRENT_TIMESTAMP),
('cat_ecom', 'E-commerce & Retail', 'Consumer shopping, electronics, fashion', FALSE, CURRENT_TIMESTAMP),
('cat_game', 'Gaming', 'Online, console and mobile games', FALSE, CURRENT_TIMESTAMP),
('cat_fin', 'Finance & Banking', 'Investments, banking, and personal finance', FALSE, CURRENT_TIMESTAMP),
('cat_edu', 'Education & Careers', 'Online learning, degrees and courses', FALSE, CURRENT_TIMESTAMP),
('cat_ill', 'Illegal Goods & Services', 'Prohibited by marketplace policy', TRUE, CURRENT_TIMESTAMP),
('cat_tob', 'Tobacco & Vaping', 'Prohibited by marketplace policy', TRUE, CURRENT_TIMESTAMP),
('cat_mal', 'Malicious & Phishing Content', 'Prohibited by marketplace policy', TRUE, CURRENT_TIMESTAMP);

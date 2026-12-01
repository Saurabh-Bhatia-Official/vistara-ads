-- Vistara Ads - Flyway Initial Schema V1
-- Supports PostgreSQL (Neon) and H2 (Development & Testing)

CREATE TABLE users (
    id VARCHAR(36) PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    role VARCHAR(50) NOT NULL,
    status VARCHAR(50) NOT NULL,
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL
);

CREATE TABLE publishers (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    company_name VARCHAR(255),
    tax_id VARCHAR(100),
    payment_details VARCHAR(500),
    created_at TIMESTAMP NOT NULL,
    CONSTRAINT fk_pub_user FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE properties (
    id VARCHAR(36) PRIMARY KEY,
    publisher_id VARCHAR(36) NOT NULL,
    name VARCHAR(255) NOT NULL,
    type VARCHAR(50) NOT NULL,
    domain_or_bundle VARCHAR(255) NOT NULL,
    verification_token VARCHAR(100) NOT NULL,
    verification_status VARCHAR(50) NOT NULL,
    verification_method VARCHAR(50),
    created_at TIMESTAMP NOT NULL,
    CONSTRAINT fk_prop_pub FOREIGN KEY (publisher_id) REFERENCES publishers(id)
);

CREATE TABLE placements (
    id VARCHAR(36) PRIMARY KEY,
    property_id VARCHAR(36) NOT NULL,
    name VARCHAR(255) NOT NULL,
    format VARCHAR(50) NOT NULL,
    width INT NOT NULL,
    height INT NOT NULL,
    floor_cpm_micros BIGINT NOT NULL DEFAULT 0,
    status VARCHAR(50) NOT NULL,
    created_at TIMESTAMP NOT NULL,
    CONSTRAINT fk_plc_prop FOREIGN KEY (property_id) REFERENCES properties(id)
);

CREATE TABLE advertisers (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    company_name VARCHAR(255),
    billing_profile VARCHAR(500),
    balance_micros BIGINT NOT NULL DEFAULT 0,
    reserved_micros BIGINT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL,
    CONSTRAINT fk_adv_user FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE campaigns (
    id VARCHAR(36) PRIMARY KEY,
    advertiser_id VARCHAR(36) NOT NULL,
    name VARCHAR(255) NOT NULL,
    status VARCHAR(50) NOT NULL,
    pricing_model VARCHAR(20) NOT NULL,
    bid_micros BIGINT NOT NULL,
    daily_budget_micros BIGINT NOT NULL,
    total_budget_micros BIGINT NOT NULL,
    spent_micros BIGINT NOT NULL DEFAULT 0,
    target_country VARCHAR(10),
    target_device VARCHAR(20),
    start_time TIMESTAMP,
    end_time TIMESTAMP,
    created_at TIMESTAMP NOT NULL,
    CONSTRAINT fk_camp_adv FOREIGN KEY (advertiser_id) REFERENCES advertisers(id)
);

CREATE TABLE creatives (
    id VARCHAR(36) PRIMARY KEY,
    campaign_id VARCHAR(36) NOT NULL,
    name VARCHAR(255) NOT NULL,
    format VARCHAR(50) NOT NULL,
    width INT NOT NULL,
    height INT NOT NULL,
    image_url VARCHAR(500),
    title VARCHAR(255),
    description VARCHAR(500),
    landing_url VARCHAR(1000) NOT NULL,
    status VARCHAR(50) NOT NULL,
    created_at TIMESTAMP NOT NULL,
    CONSTRAINT fk_crt_camp FOREIGN KEY (campaign_id) REFERENCES campaigns(id)
);

CREATE TABLE ad_requests (
    id VARCHAR(36) PRIMARY KEY,
    placement_id VARCHAR(36) NOT NULL,
    ip_address VARCHAR(100),
    user_agent VARCHAR(500),
    country VARCHAR(10),
    device VARCHAR(50),
    filled BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL
);

CREATE TABLE impressions (
    id VARCHAR(36) PRIMARY KEY,
    request_id VARCHAR(36),
    placement_id VARCHAR(36) NOT NULL,
    campaign_id VARCHAR(36) NOT NULL,
    creative_id VARCHAR(36) NOT NULL,
    bid_micros BIGINT NOT NULL,
    publisher_share_micros BIGINT NOT NULL,
    platform_revenue_micros BIGINT NOT NULL,
    pricing_model VARCHAR(20) NOT NULL,
    status VARCHAR(50) NOT NULL,
    created_at TIMESTAMP NOT NULL
);

CREATE TABLE clicks (
    id VARCHAR(36) PRIMARY KEY,
    impression_id VARCHAR(36) NOT NULL,
    placement_id VARCHAR(36) NOT NULL,
    campaign_id VARCHAR(36) NOT NULL,
    creative_id VARCHAR(36) NOT NULL,
    cost_micros BIGINT NOT NULL,
    publisher_share_micros BIGINT NOT NULL,
    platform_revenue_micros BIGINT NOT NULL,
    status VARCHAR(50) NOT NULL,
    created_at TIMESTAMP NOT NULL
);

CREATE TABLE conversions (
    id VARCHAR(36) PRIMARY KEY,
    click_id VARCHAR(36),
    campaign_id VARCHAR(36) NOT NULL,
    action_name VARCHAR(100) NOT NULL,
    value_micros BIGINT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL
);

CREATE TABLE ledger_accounts (
    id VARCHAR(36) PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    account_type VARCHAR(50) NOT NULL,
    balance_micros BIGINT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL
);

CREATE TABLE transactions (
    id VARCHAR(36) PRIMARY KEY,
    idempotency_key VARCHAR(100) UNIQUE,
    type VARCHAR(50) NOT NULL,
    description VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL
);

CREATE TABLE ledger_entries (
    id VARCHAR(36) PRIMARY KEY,
    transaction_id VARCHAR(36) NOT NULL,
    account_id VARCHAR(36) NOT NULL,
    entry_type VARCHAR(20) NOT NULL,
    amount_micros BIGINT NOT NULL,
    balance_after_micros BIGINT NOT NULL,
    created_at TIMESTAMP NOT NULL,
    CONSTRAINT fk_entry_tx FOREIGN KEY (transaction_id) REFERENCES transactions(id),
    CONSTRAINT fk_entry_acc FOREIGN KEY (account_id) REFERENCES ledger_accounts(id)
);

CREATE TABLE revenue_share_rules (
    id VARCHAR(36) PRIMARY KEY,
    publisher_percentage NUMERIC(5,2) NOT NULL,
    platform_percentage NUMERIC(5,2) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    effective_from TIMESTAMP NOT NULL
);

CREATE TABLE payout_requests (
    id VARCHAR(36) PRIMARY KEY,
    publisher_id VARCHAR(36) NOT NULL,
    amount_micros BIGINT NOT NULL,
    status VARCHAR(50) NOT NULL,
    payment_reference VARCHAR(100),
    notes VARCHAR(500),
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL,
    CONSTRAINT fk_payout_pub FOREIGN KEY (publisher_id) REFERENCES publishers(id)
);

CREATE TABLE fraud_rules (
    id VARCHAR(36) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    rule_type VARCHAR(50) NOT NULL,
    threshold_val NUMERIC(10,2) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    action VARCHAR(50) NOT NULL
);

CREATE TABLE fraud_alerts (
    id VARCHAR(36) PRIMARY KEY,
    entity_type VARCHAR(50) NOT NULL,
    entity_id VARCHAR(36) NOT NULL,
    severity VARCHAR(50) NOT NULL,
    description VARCHAR(500) NOT NULL,
    status VARCHAR(50) NOT NULL,
    created_at TIMESTAMP NOT NULL
);

CREATE TABLE stats_daily (
    id VARCHAR(36) PRIMARY KEY,
    date_val DATE NOT NULL,
    placement_id VARCHAR(36),
    campaign_id VARCHAR(36),
    requests_count BIGINT NOT NULL DEFAULT 0,
    impressions_count BIGINT NOT NULL DEFAULT 0,
    clicks_count BIGINT NOT NULL DEFAULT 0,
    spend_micros BIGINT NOT NULL DEFAULT 0,
    publisher_earnings_micros BIGINT NOT NULL DEFAULT 0
);

CREATE TABLE audit_logs (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36),
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(50) NOT NULL,
    entity_id VARCHAR(36) NOT NULL,
    details VARCHAR(1000),
    created_at TIMESTAMP NOT NULL
);

-- Seed initial ledger accounts
INSERT INTO ledger_accounts (id, code, name, account_type, balance_micros, created_at)
VALUES 
('acc_adv_bal', 'ADVERTISER_BALANCE', 'Advertiser Balances', 'LIABILITY', 0, CURRENT_TIMESTAMP),
('acc_adv_res', 'ADVERTISER_RESERVED', 'Advertiser Reserved Funds', 'LIABILITY', 0, CURRENT_TIMESTAMP),
('acc_pub_pen', 'PUBLISHER_PENDING', 'Publisher Pending Earnings', 'LIABILITY', 0, CURRENT_TIMESTAMP),
('acc_pub_avl', 'PUBLISHER_AVAILABLE', 'Publisher Available Earnings', 'LIABILITY', 0, CURRENT_TIMESTAMP),
('acc_plt_rev', 'PLATFORM_REVENUE', 'Platform Commission Revenue', 'REVENUE', 0, CURRENT_TIMESTAMP),
('acc_pay_clr', 'PAYOUT_CLEARING', 'Payout Clearing Account', 'ASSET', 0, CURRENT_TIMESTAMP),
('acc_ref_adj', 'REFUNDS_ADJUSTMENTS', 'Refunds & Adjustments', 'EXPENSE', 0, CURRENT_TIMESTAMP);

-- Seed default revenue share rule (68% publisher, 32% platform as specified in PRD Section 17)
INSERT INTO revenue_share_rules (id, publisher_percentage, platform_percentage, is_active, effective_from)
VALUES ('rule_default', 68.00, 32.00, TRUE, CURRENT_TIMESTAMP);

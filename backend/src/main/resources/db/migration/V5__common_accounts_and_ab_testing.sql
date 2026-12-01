-- Vistara Ads - Flyway Migration V5: Common Accounts & A/B Testing Models

ALTER TABLE users ADD COLUMN IF NOT EXISTS two_factor_enabled BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE users ADD COLUMN IF NOT EXISTS two_factor_secret VARCHAR(100);
ALTER TABLE users ADD COLUMN IF NOT EXISTS email_verified BOOLEAN NOT NULL DEFAULT TRUE;
ALTER TABLE users ADD COLUMN IF NOT EXISTS mobile_number VARCHAR(50);
ALTER TABLE users ADD COLUMN IF NOT EXISTS mobile_verified BOOLEAN NOT NULL DEFAULT FALSE;

CREATE TABLE IF NOT EXISTS user_login_activities (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    ip_address VARCHAR(100),
    user_agent VARCHAR(500),
    device_type VARCHAR(50),
    location VARCHAR(100),
    login_time TIMESTAMP NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'ACTIVE',
    CONSTRAINT fk_log_user FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS password_reset_tokens (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    token VARCHAR(100) NOT NULL UNIQUE,
    expires_at TIMESTAMP NOT NULL,
    used_at TIMESTAMP,
    CONSTRAINT fk_prt_user FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS ab_experiments (
    id VARCHAR(36) PRIMARY KEY,
    advertiser_id VARCHAR(36) NOT NULL,
    name VARCHAR(255) NOT NULL,
    campaign_a_id VARCHAR(36) NOT NULL,
    campaign_b_id VARCHAR(36) NOT NULL,
    split_percentage INT NOT NULL DEFAULT 50,
    metric VARCHAR(50) NOT NULL DEFAULT 'CTR',
    status VARCHAR(50) NOT NULL DEFAULT 'RUNNING',
    winner_campaign_id VARCHAR(36),
    created_at TIMESTAMP NOT NULL,
    CONSTRAINT fk_ab_adv FOREIGN KEY (advertiser_id) REFERENCES advertisers(id),
    CONSTRAINT fk_ab_camp_a FOREIGN KEY (campaign_a_id) REFERENCES campaigns(id),
    CONSTRAINT fk_ab_camp_b FOREIGN KEY (campaign_b_id) REFERENCES campaigns(id)
);

-- Vistara Ads - Flyway Migration V4: System Settings, Audit Logs, and Audience Segments

CREATE TABLE platform_settings (
    config_key VARCHAR(100) PRIMARY KEY,
    config_value VARCHAR(2000) NOT NULL,
    description VARCHAR(500),
    updated_at TIMESTAMP NOT NULL
);

INSERT INTO platform_settings (config_key, config_value, description, updated_at) VALUES
('platform_name', 'Vistara Ads', 'Platform Network Brand Name', CURRENT_TIMESTAMP),
('company_name', 'Vistara Media Systems Inc.', 'Platform Operating Corporate Entity', CURRENT_TIMESTAMP),
('primary_currency', 'INR', 'Default Base Ledger Currency', CURRENT_TIMESTAMP),
('min_payout_threshold_micros', '100000000', 'Minimum Publisher Payout in Micros (INR 100)', CURRENT_TIMESTAMP),
('default_pub_rev_share', '70.0', 'Default Publisher Revenue Share Percentage', CURRENT_TIMESTAMP),
('default_plat_rev_share', '30.0', 'Default Platform Commission Percentage', CURRENT_TIMESTAMP),
('supported_countries', 'IN,US,GB,AE,SG,CA,AU,DE', 'Operating Supported Country Codes', CURRENT_TIMESTAMP),
('ad_quality_review_enabled', 'true', 'Require Super Admin Approval for Creatives', CURRENT_TIMESTAMP),
('brand_safety_filter_enabled', 'true', 'Automated Content & Category Brand Safety', CURRENT_TIMESTAMP);

ALTER TABLE audit_logs ADD COLUMN IF NOT EXISTS ip_address VARCHAR(100);

CREATE TABLE audience_segments (
    id VARCHAR(36) PRIMARY KEY,
    advertiser_id VARCHAR(36) NOT NULL,
    name VARCHAR(255) NOT NULL,
    type VARCHAR(50) NOT NULL, -- RETARGETING, INTEREST, DEMOGRAPHIC
    definition VARCHAR(2000),
    estimated_reach BIGINT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL,
    CONSTRAINT fk_aud_adv FOREIGN KEY (advertiser_id) REFERENCES advertisers(id)
);

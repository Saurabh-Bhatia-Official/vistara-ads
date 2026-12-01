-- Vistara Ads - Flyway Migration V3: Support Tickets, Notifications, and Marketplace

CREATE TABLE support_tickets (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    user_role VARCHAR(50) NOT NULL,
    subject VARCHAR(255) NOT NULL,
    category VARCHAR(50) NOT NULL, -- BILLING, PAYOUTS, INTEGRATION, POLICY, GENERAL
    priority VARCHAR(50) NOT NULL DEFAULT 'MEDIUM', -- LOW, MEDIUM, HIGH, URGENT
    status VARCHAR(50) NOT NULL DEFAULT 'OPEN', -- OPEN, IN_PROGRESS, RESOLVED, CLOSED
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL
);

CREATE TABLE ticket_messages (
    id VARCHAR(36) PRIMARY KEY,
    ticket_id VARCHAR(36) NOT NULL,
    sender_id VARCHAR(36) NOT NULL,
    sender_role VARCHAR(50) NOT NULL,
    message VARCHAR(2000) NOT NULL,
    attachment_url VARCHAR(1000),
    created_at TIMESTAMP NOT NULL,
    CONSTRAINT fk_tm_ticket FOREIGN KEY (ticket_id) REFERENCES support_tickets(id)
);

CREATE TABLE notifications (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    title VARCHAR(255) NOT NULL,
    message VARCHAR(1000) NOT NULL,
    type VARCHAR(50) NOT NULL, -- INFO, SUCCESS, WARNING, ALERT
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL
);

CREATE TABLE direct_deals (
    id VARCHAR(36) PRIMARY KEY,
    advertiser_id VARCHAR(36) NOT NULL,
    publisher_id VARCHAR(36) NOT NULL,
    placement_id VARCHAR(36) NOT NULL,
    deal_name VARCHAR(255) NOT NULL,
    fixed_cpm_micros BIGINT NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'ACTIVE', -- ACTIVE, PAUSED, EXPIRED
    created_at TIMESTAMP NOT NULL,
    CONSTRAINT fk_dd_adv FOREIGN KEY (advertiser_id) REFERENCES advertisers(id),
    CONSTRAINT fk_dd_pub FOREIGN KEY (publisher_id) REFERENCES publishers(id),
    CONSTRAINT fk_dd_plc FOREIGN KEY (placement_id) REFERENCES placements(id)
);

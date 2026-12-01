-- Migration V6: Add unique API token for publishers
ALTER TABLE publishers ADD COLUMN api_token VARCHAR(128);
CREATE UNIQUE INDEX idx_publishers_api_token ON publishers(api_token);

-- Modelo paralelo. Sin permisos efectivos ni cambios en las tablas originales.
CREATE TABLE IF NOT EXISTS f1_devices (
 id CHAR(64) PRIMARY KEY,
 legacy_device VARCHAR(64) NOT NULL UNIQUE,
 mac VARCHAR(64) NOT NULL UNIQUE,
 device_type VARCHAR(32),
 last_seen BIGINT NOT NULL,
 legacy_revision BIGINT NOT NULL
);

CREATE TABLE IF NOT EXISTS f1_providers (
 id CHAR(64) PRIMARY KEY,
 legacy_id VARCHAR(191) NOT NULL UNIQUE,
 display_name VARCHAR(255) NOT NULL
);

CREATE TABLE IF NOT EXISTS f1_endpoints (
 provider_id CHAR(64) NOT NULL,
 revision_id CHAR(64) NOT NULL,
 address VARCHAR(2048) NOT NULL,
 PRIMARY KEY(provider_id, revision_id),
 FOREIGN KEY(provider_id) REFERENCES f1_providers(id)
);

CREATE TABLE IF NOT EXISTS f1_accounts (
 id CHAR(64) PRIMARY KEY,
 provider_id CHAR(64) NOT NULL,
 external_id VARCHAR(191),
 username_key VARCHAR(256) NOT NULL,
 external_until_ms BIGINT,
 identity_state VARCHAR(24) NOT NULL,
 UNIQUE(provider_id,external_id),
 UNIQUE(provider_id,username_key),
 FOREIGN KEY(provider_id) REFERENCES f1_providers(id)
);

CREATE TABLE IF NOT EXISTS f1_device_accounts (
 id CHAR(64) PRIMARY KEY,
 device_id CHAR(64) NOT NULL,
 account_id CHAR(64) NOT NULL,
 UNIQUE(device_id,account_id),
 UNIQUE(device_id,id),
 FOREIGN KEY(device_id) REFERENCES f1_devices(id),
 FOREIGN KEY(account_id) REFERENCES f1_accounts(id)
);

CREATE TABLE IF NOT EXISTS f1_sources (
 id CHAR(64) PRIMARY KEY,
 device_id CHAR(64) NOT NULL,
 link_id CHAR(64),
 source_kind VARCHAR(24) NOT NULL,
 legacy_key VARCHAR(191) NOT NULL,
 starts_ms BIGINT,
 ends_ms BIGINT,
 UNIQUE(device_id,source_kind,legacy_key),
 UNIQUE(device_id,id),
 FOREIGN KEY(device_id) REFERENCES f1_devices(id),
 FOREIGN KEY(device_id,link_id) REFERENCES f1_device_accounts(device_id,id)
);

CREATE TABLE IF NOT EXISTS f1_playlists (
 id CHAR(64) PRIMARY KEY,
 device_id CHAR(64) NOT NULL,
 source_id CHAR(64) NOT NULL UNIQUE,
 list_type VARCHAR(32) NOT NULL,
 FOREIGN KEY(device_id,source_id) REFERENCES f1_sources(device_id,id)
);

CREATE TABLE IF NOT EXISTS f1_demo_windows (
 device_id CHAR(64) PRIMARY KEY,
 started_ms BIGINT NOT NULL,
 expires_ms BIGINT NOT NULL,
 CHECK(expires_ms>started_ms),
 FOREIGN KEY(device_id) REFERENCES f1_devices(id)
);

CREATE TABLE IF NOT EXISTS f1_login_requests (
 id CHAR(64) PRIMARY KEY,
 device_id CHAR(64) NOT NULL,
 provider_id CHAR(64),
 username_key VARCHAR(256) NOT NULL,
 request_state VARCHAR(24) NOT NULL,
 expires_ms BIGINT NOT NULL,
 FOREIGN KEY(device_id) REFERENCES f1_devices(id),
 FOREIGN KEY(provider_id) REFERENCES f1_providers(id)
);

CREATE TABLE IF NOT EXISTS f1_legacy_map (
 source_kind VARCHAR(32) NOT NULL,
 source_ref CHAR(64) NOT NULL,
 target_kind VARCHAR(32) NOT NULL,
 target_id CHAR(64) NOT NULL,
 PRIMARY KEY(source_kind,source_ref,target_kind)
);

CREATE TABLE IF NOT EXISTS f1_pending_assignments (
 legacy_id VARCHAR(191) PRIMARY KEY,
 provider_id CHAR(64),
 username_key VARCHAR(256) NOT NULL,
 requested_mac VARCHAR(64) NOT NULL,
 FOREIGN KEY(provider_id) REFERENCES f1_providers(id)
);

CREATE INDEX IF NOT EXISTS f1_account_lookup ON f1_accounts(username_key,provider_id);
CREATE INDEX IF NOT EXISTS f1_request_expiry ON f1_login_requests(request_state,expires_ms);
CREATE INDEX IF NOT EXISTS f1_pending_mac ON f1_pending_assignments(requested_mac);

CREATE TABLE IF NOT EXISTS f2_routes (
 device_id CHAR(64) NOT NULL,
 username_key VARCHAR(256) NOT NULL,
 provider_id CHAR(64) NOT NULL,
 revision_id CHAR(64) NOT NULL,
 request_id CHAR(64),
 PRIMARY KEY(device_id,username_key,provider_id),
 FOREIGN KEY(device_id) REFERENCES f1_devices(id),
 FOREIGN KEY(provider_id,revision_id) REFERENCES f1_endpoints(provider_id,revision_id),
 FOREIGN KEY(request_id) REFERENCES f1_login_requests(id)
);
CREATE TABLE IF NOT EXISTS f2_directory (
 generation CHAR(64) NOT NULL,
 username_key VARCHAR(256) NOT NULL,
 provider_id CHAR(64) NOT NULL,
 PRIMARY KEY(generation,username_key,provider_id)
);
CREATE TABLE IF NOT EXISTS f2_snapshot (
 slot INT PRIMARY KEY,
 generation CHAR(64) NOT NULL,
 catalog_hash CHAR(64) NOT NULL,
 expires_ms BIGINT NOT NULL
);

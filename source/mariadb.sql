CREATE TABLE IF NOT EXISTS trials (
  code VARCHAR(32) PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  expires BIGINT NOT NULL,
  enabled TINYINT NOT NULL DEFAULT 1,
  device VARCHAR(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS panel_records (
  id VARCHAR(191) PRIMARY KEY,
  kind VARCHAR(32) NOT NULL,
  data LONGTEXT NOT NULL,
  mac_key VARCHAR(64) AS (NULLIF(JSON_UNQUOTE(JSON_EXTRACT(data, '$.mac')), '')) STORED,
  KEY panel_mac_lookup (kind, mac_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Existing MariaDB installations: keep lookup performance and allow several accounts per MAC.
ALTER TABLE panel_records ADD INDEX IF NOT EXISTS panel_mac_lookup (kind, mac_key),
 DROP INDEX IF EXISTS unique_user_mac;

CREATE TABLE IF NOT EXISTS web_login_limits (
  id VARCHAR(191) PRIMARY KEY,
  period BIGINT NOT NULL,
  attempts INT NOT NULL,
  KEY web_login_limits_period (period)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


CREATE TABLE IF NOT EXISTS imperium_device_profiles (
 mac VARCHAR(64) PRIMARY KEY,
 device_type VARCHAR(16) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

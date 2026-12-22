CREATE TABLE trials (code TEXT PRIMARY KEY, name TEXT NOT NULL, expires INTEGER NOT NULL, enabled INTEGER DEFAULT 1, device TEXT DEFAULT NULL);

CREATE TABLE panel_records (id TEXT PRIMARY KEY, kind TEXT NOT NULL, data TEXT NOT NULL);
--> statement-breakpoint
CREATE UNIQUE INDEX unique_mac ON panel_records(json_extract(data,'$.mac')) WHERE kind='user';

CREATE TABLE IF NOT EXISTS web_login_limits (id TEXT PRIMARY KEY, period INTEGER NOT NULL, attempts INTEGER NOT NULL);

CREATE INDEX IF NOT EXISTS web_login_limits_period ON web_login_limits (period);

CREATE INDEX IF NOT EXISTS web_login_user ON panel_records (json_extract(data,'$.username')) WHERE kind='user';

CREATE TABLE IF NOT EXISTS demo_windows (
  device TEXT PRIMARY KEY NOT NULL,
  started_at INTEGER NOT NULL,
  expires_at INTEGER NOT NULL CHECK(expires_at > 0)
);

CREATE TABLE devices (mac TEXT PRIMARY KEY, device TEXT UNIQUE NOT NULL, proof TEXT NOT NULL, seen INTEGER NOT NULL, mode TEXT NOT NULL DEFAULT 'pending', expires INTEGER DEFAULT 0, payload TEXT, client TEXT, revision INTEGER DEFAULT 0);

CREATE TABLE tv_lists (device TEXT NOT NULL, id TEXT NOT NULL, payload TEXT NOT NULL, PRIMARY KEY(device,id));
--> statement-breakpoint
CREATE TABLE tv_settings (id INTEGER PRIMARY KEY, config TEXT NOT NULL);

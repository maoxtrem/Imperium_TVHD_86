CREATE TABLE panel_records (id TEXT PRIMARY KEY, kind TEXT NOT NULL, data TEXT NOT NULL);
--> statement-breakpoint
CREATE UNIQUE INDEX unique_mac ON panel_records(json_extract(data,'$.mac')) WHERE kind='user';

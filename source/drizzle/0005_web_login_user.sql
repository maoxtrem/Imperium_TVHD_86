CREATE INDEX IF NOT EXISTS web_login_user ON panel_records (json_extract(data,'$.username')) WHERE kind='user';

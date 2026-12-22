-- Únicamente en una copia de SQLite tras revisar la lógica de listas.
BEGIN;
DROP INDEX IF EXISTS unique_mac;
CREATE INDEX IF NOT EXISTS panel_mac ON panel_records(json_extract(data,'$.mac')) WHERE kind='user';
COMMIT;

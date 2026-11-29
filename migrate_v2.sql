-- Only for a database created with the first version of schema.sql.
-- Run once:  npx wrangler d1 execute tt-launcher --remote --file=migrate_v2.sql
-- (If a line says "duplicate column name", that column already exists: ignore it.)
ALTER TABLE accounts ADD COLUMN status TEXT DEFAULT 'active';
ALTER TABLE accounts ADD COLUMN status_note TEXT;
ALTER TABLE accounts ADD COLUMN balance REAL;
ALTER TABLE accounts ADD COLUMN currency TEXT;
ALTER TABLE accounts ADD COLUMN last_checked INTEGER DEFAULT 0;
ALTER TABLE ads ADD COLUMN item_id TEXT;
ALTER TABLE ads ADD COLUMN created_at INTEGER;
ALTER TABLE clicks ADD COLUMN item_id TEXT;
ALTER TABLE appeal_log ADD COLUMN advertiser_id TEXT;
-- spend and ads changed primary keys: rebuild them (history is kept).
ALTER TABLE spend RENAME TO spend_old;
CREATE TABLE spend (day TEXT, advertiser_id TEXT, campaign_id TEXT, adgroup_id TEXT, ad_id TEXT, spark_code TEXT, spend REAL, PRIMARY KEY (day, adgroup_id));
INSERT OR REPLACE INTO spend SELECT day, advertiser_id, campaign_id, adgroup_id, ad_id, spark_code, spend FROM spend_old;
DROP TABLE spend_old;
ALTER TABLE ads RENAME TO ads_old;
CREATE TABLE ads (ad_id TEXT, adgroup_id TEXT PRIMARY KEY, campaign_id TEXT, advertiser_id TEXT, spark_code TEXT, item_id TEXT, status TEXT, appeals INTEGER DEFAULT 0, created_at INTEGER);
INSERT OR REPLACE INTO ads (ad_id, adgroup_id, campaign_id, advertiser_id, spark_code, item_id, status, appeals, created_at)
  SELECT ad_id, adgroup_id, campaign_id, advertiser_id, spark_code, item_id, status, appeals, created_at FROM ads_old;
DROP TABLE ads_old;
CREATE INDEX IF NOT EXISTS ads_spark ON ads(spark_code);
CREATE INDEX IF NOT EXISTS ads_adv ON ads(advertiser_id);
CREATE INDEX IF NOT EXISTS clicks_spark ON clicks(spark_code);
CREATE INDEX IF NOT EXISTS clicks_ts ON clicks(ts);
CREATE INDEX IF NOT EXISTS conv_click ON conversions(click_id);
CREATE INDEX IF NOT EXISTS conv_ts ON conversions(ts);
CREATE INDEX IF NOT EXISTS spend_spark ON spend(spark_code);
CREATE INDEX IF NOT EXISTS appeal_ad ON appeal_log(ad_id);
CREATE TABLE IF NOT EXISTS spark_names (spark_code TEXT PRIMARY KEY, name TEXT);

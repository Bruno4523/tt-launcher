-- Launchpad schema (v2). Safe to run on a fresh database.
-- Existing v1 database? Run migrate_v2.sql instead.
CREATE TABLE IF NOT EXISTS bcs (id TEXT PRIMARY KEY, name TEXT, bc_id TEXT, token_enc TEXT, created_at INTEGER);
CREATE TABLE IF NOT EXISTS accounts (
  advertiser_id TEXT PRIMARY KEY, bc_key TEXT, name TEXT, identity_id TEXT,
  status TEXT DEFAULT 'active',        -- active | suspended | error
  status_note TEXT, balance REAL, currency TEXT, last_checked INTEGER DEFAULT 0
);
CREATE TABLE IF NOT EXISTS presets (id TEXT PRIMARY KEY, name TEXT, config TEXT, updated_at INTEGER);
CREATE TABLE IF NOT EXISTS launches (
  id TEXT PRIMARY KEY, advertiser_id TEXT, spark_code TEXT, preset_id TEXT,
  campaign_id TEXT, status TEXT, error TEXT, created_at INTEGER
);
-- one row per ad group (each ad group holds exactly one Spark ad)
CREATE TABLE IF NOT EXISTS ads (
  ad_id TEXT, adgroup_id TEXT PRIMARY KEY, campaign_id TEXT, advertiser_id TEXT,
  spark_code TEXT, item_id TEXT, status TEXT, appeals INTEGER DEFAULT 0, created_at INTEGER, offer_id TEXT
);
CREATE INDEX IF NOT EXISTS ads_spark ON ads(spark_code);
CREATE INDEX IF NOT EXISTS ads_adv ON ads(advertiser_id);
-- click rows carry spark/account/campaign/adgroup as STATIC values written at launch,
-- so attribution survives suspended accounts and relaunches.
CREATE TABLE IF NOT EXISTS clicks (
  click_id TEXT PRIMARY KEY, advertiser_id TEXT, campaign_id TEXT, adgroup_id TEXT,
  ad_id TEXT, spark_code TEXT, item_id TEXT, ts INTEGER, offer_id TEXT
);
CREATE INDEX IF NOT EXISTS clicks_spark ON clicks(spark_code);
CREATE INDEX IF NOT EXISTS clicks_ts ON clicks(ts);
CREATE TABLE IF NOT EXISTS conversions (id INTEGER PRIMARY KEY AUTOINCREMENT, click_id TEXT, payout REAL, ts INTEGER);
CREATE INDEX IF NOT EXISTS conv_click ON conversions(click_id);
CREATE INDEX IF NOT EXISTS conv_ts ON conversions(ts);
-- spend is keyed per day + ad group and is never deleted, so history of a suspended account stays
CREATE TABLE IF NOT EXISTS spend (
  day TEXT, advertiser_id TEXT, campaign_id TEXT, adgroup_id TEXT, ad_id TEXT,
  spark_code TEXT, spend REAL, offer_id TEXT, PRIMARY KEY (day, adgroup_id)
);
CREATE INDEX IF NOT EXISTS spend_spark ON spend(spark_code);
CREATE TABLE IF NOT EXISTS appeal_log (ts INTEGER, ad_id TEXT, advertiser_id TEXT, result TEXT);
CREATE INDEX IF NOT EXISTS appeal_ad ON appeal_log(ad_id);
-- friendly names for Spark codes
CREATE TABLE IF NOT EXISTS spark_names (spark_code TEXT PRIMARY KEY, name TEXT);
CREATE TABLE IF NOT EXISTS cards (id TEXT PRIMARY KEY, name TEXT, mime TEXT, data TEXT, created_at INTEGER);
CREATE TABLE IF NOT EXISTS card_uploads (card_id TEXT, advertiser_id TEXT, image_id TEXT, PRIMARY KEY (card_id, advertiser_id));
CREATE TABLE IF NOT EXISTS offers (id TEXT PRIMARY KEY, name TEXT, logo TEXT, created_at INTEGER);
CREATE INDEX IF NOT EXISTS clicks_offer ON clicks(offer_id);
CREATE INDEX IF NOT EXISTS spend_offer ON spend(offer_id);

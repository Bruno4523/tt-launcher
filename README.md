# Launchpad v2 (Smart+ edition)

Deploy: upload these files to your GitHub repo (Workers Builds picks them up), or `npx wrangler deploy`.

**Existing database (v1)?** Run once: `npx wrangler d1 execute tt-launcher --remote --file=migrate_v2.sql`
**Fresh database?** `npx wrangler d1 execute tt-launcher --remote --file=schema.sql`

Secrets: `API_KEY`, `ENC_KEY` (base64 of 32 random bytes). Optional: `PB_SECRET` (then add `&key=...` to the postback URL).

## How ROAS survives a suspended account
Every ad's click link carries the Spark code, account, campaign and ad group as fixed values written at launch.
Spend rows are stored per day and ad group and are never deleted. Relaunch the same Spark code on another account
and its numbers merge under the same Spark (Sparks page, lifetime).

## Not tested against live TikTok yet (marked VERIFY in src/index.ts)
- Smart+ field names: campaign / ad group / ad create payloads, end card (pop-up card) field, identity fields
- `/tt_video/info/` response shape for a Spark code; a code may need to be authorized per advertiser
- Report level for Smart+ ad groups (`AUCTION_ADGROUP`) in `/report/integrated/get/`
- `/bc/asset/get/` (import accounts) and `/advertiser/info/` (status) response shapes
- `/smart_plus/ad/appeal/` behavior and limits
- Country location IDs in `/api/countries` (GeoNames ids)
First real launch on one test account will show any mismatch in Launch history with the TikTok error text.

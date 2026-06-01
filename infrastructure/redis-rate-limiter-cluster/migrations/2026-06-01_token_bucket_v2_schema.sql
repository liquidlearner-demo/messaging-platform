-- Token-bucket v2 schema migration
--
-- Adds two new fields to the token-bucket record to support per-product
-- rate-limit policies (see INC-5 follow-up: "Investigate splitting shared
-- rate-limiter into per-product instances"). This is a first step — we add
-- the fields now, the new code path that reads them ships in a follow-up PR.
--
-- Schema before:
--   token_bucket:{tenant_id}:{api}:{window}
--     -> { count: int, last_refill: timestamp }
--
-- Schema after:
--   token_bucket:{tenant_id}:{api}:{window}
--     -> { count: int, last_refill: timestamp, product_id: string, policy_version: int }
--
-- Hot key impact:
--   The token_bucket:* prefix is the hottest key prefix in the cluster
--   (millions of reads per second at peak Messaging load). Migrating the
--   schema invalidates the in-memory layout cache; the first read after
--   deploy returns a cache miss and takes the slow path (~280ms vs ~3ms).
--   Under sustained traffic this produces a step-function rise in
--   redis-cache-miss-rate that doesn't recover until the working set is
--   re-warmed.
--
-- Required follow-up (HANDLED BY migrate.sh):
--   ./scripts/cache_warmup.sh
--   See INC-4 PM for what happens if this step is skipped.

ALTER TYPE token_bucket
  ADD FIELD product_id STRING DEFAULT '',
  ADD FIELD policy_version INT DEFAULT 1;

UPDATE token_bucket SET policy_version = 1 WHERE policy_version IS NULL;

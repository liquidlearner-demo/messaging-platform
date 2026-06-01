# redis-rate-limiter-cluster

Redis cluster backing the shared `msg-rate-limiter` token-bucket store. Used by
`messaging-api-gateway` and (via `msg-rate-limiter`) by `verify-otp-service`
for OTP-delivery rate-limiting.

**Owner:** platform-sre-team (infra), messaging-platform-team (consumer)
**Consumers:** msg-rate-limiter (direct), messaging-api-gateway and verify-otp-service (transitive)

## Schema migrations

Migrations live under `migrations/`. Filename convention:
`YYYY-MM-DD_<name>.sql`.

**Cache warmup is mandatory after every schema change** that touches a hot key
prefix. Without warmup, the first request after deploy hits an empty key and
takes the slow path — under load this manifests as a step-function rise in
`redis-cache-miss-rate` and downstream P99 latency.

The migration deploy script (`migrate.sh`) is supposed to call
`scripts/cache_warmup.sh` before draining traffic onto the new schema.
Confirm this happens before merging schema-touching PRs.

## Operational runbook

See incidents:

- **INC-3** Redis connection-pool exhaustion (`Major`) — pool sizing
- **INC-4** Cache-miss spike after token-bucket schema migration (`Major`) — warmup skipped
- **INC-5** Verify OTP delivery failures traced upstream to msg-rate-limiter latency (`Critical`) — cross-product cascade
- **INC-6** Redis cluster failover triggered partial rate-limiter outage (`Major`) — client retry behaviour

# messaging-platform

Twilio Messaging Platform — services, infrastructure, and shared libraries owned by the **messaging-platform-team** (Aisha Khan, Diego Souza, Mateo Fernández, Nia Williams).

## What lives here

- **`infrastructure/`** — Terraform / config for shared infra owned by the team. Redis rate-limiter cluster, Postgres clusters, Kafka topics, schema migrations.
- **`services/`** — Service code for `msg-rate-limiter`, `messaging-api-gateway`, `carrier-delivery-orchestrator`, `lookup-intelligence-api`. *(catalog metadata lives in [`liquidlearner/twilio-demo-services`](https://github.com/liquidlearner/twilio-demo-services); code lives here)*
- **`migrations/`** — Schema and data migrations for shared persistence layers.

## Operational

- On-call: Messaging Platform schedule in incident.io
- Catalog: see [Backstage](http://localhost:7007/catalog/default/component/msg-rate-limiter)
- Past incidents: tracked in incident.io under affected_components = msg-rate-limiter

## Hot-key reminder

Anything touching the `token_bucket:*` prefix on `redis-rate-limiter-cluster` is a hot-key migration. Cache-warmup is mandatory — see `infrastructure/redis-rate-limiter-cluster/README.md` and INC-4 PM.

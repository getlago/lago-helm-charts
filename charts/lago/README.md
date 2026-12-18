# lago

![Version: 2.2.0](https://img.shields.io/badge/Version-2.2.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: v1.41.2](https://img.shields.io/badge/AppVersion-v1.41.2-informational?style=flat-square)

A Helm chart for Kubernetes

## Requirements

| Repository | Name | Version |
|------------|------|---------|
| file://../lago-config | config(lago-config) | 2.2.0 |
| file://../lago-events-processor-worker | product-events-processor-worker(lago-events-processor-worker) | 2.2.0 |
| file://../lago-events-processor-worker | events-processor-worker(lago-events-processor-worker) | 2.2.0 |
| file://../lago-front | front(lago-front) | 2.2.0 |
| file://../lago-pdf | pdf(lago-pdf) | 2.2.0 |
| file://../lago-rails | pdf-worker(lago-rails) | 2.2.0 |
| file://../lago-rails | usage-attribution-consumer-worker(lago-rails) | 2.2.0 |
| file://../lago-rails | clock-worker(lago-rails) | 2.2.0 |
| file://../lago-rails | events-worker(lago-rails) | 2.2.0 |
| file://../lago-rails | webhook-worker(lago-rails) | 2.2.0 |
| file://../lago-rails | webhook-alert-worker(lago-rails) | 2.2.0 |
| file://../lago-rails | analytics-worker(lago-rails) | 2.2.0 |
| file://../lago-rails | clock(lago-rails) | 2.2.0 |
| file://../lago-rails | events-consumer-worker(lago-rails) | 2.2.0 |
| file://../lago-rails | wallet-refresh-consumer-worker(lago-rails) | 2.2.0 |
| file://../lago-rails | wallet-alerts-consumer-worker(lago-rails) | 2.2.0 |
| file://../lago-rails | billing-worker(lago-rails) | 2.2.0 |
| file://../lago-rails | usage-alerts-consumer-worker(lago-rails) | 2.2.0 |
| file://../lago-rails | product-charged-in-advance-consumer-worker(lago-rails) | 2.2.0 |
| file://../lago-rails | worker(lago-rails) | 2.2.0 |
| file://../lago-rails | api(lago-rails) | 2.2.0 |
| file://../lago-rails | alerts-worker(lago-rails) | 2.2.0 |
| file://../lago-rails | wallets-worker(lago-rails) | 2.2.0 |
| file://../lago-rails | dedicated-worker(lago-rails) | 2.2.0 |
| file://../lago-rails | ai-agent-worker(lago-rails) | 2.2.0 |
| file://../lago-rails | streaming-worker(lago-rails) | 2.2.0 |

## Values

### lago-config

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| config | object | See child values | lago-config subchart overrides |
| config.nameOverride | string | `"lago-config"` | Override the config subchart release name |

### API

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| api | object | See child values | lago-api subchart overrides (lago-rails) |
| api.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| api.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| api.config.web.sidekiq | bool | `true` | Enable Sidekiq embedded mode in the API process |
| api.nameOverride | string | `"lago-api"` | Override the API subchart release name |

### API / Architectures

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| api.architectures | object | `{"amd64":{"nodeSelector":{},"replicaCount":null,"tolerations":[]},"arm64":{"nodeSelector":{"kubernetes.io/arch":"arm64"},"replicaCount":0,"tolerations":[]}}` | Replica split and scheduling overrides for each CPU architecture. Null amd64 values retain the existing workload values. |

### Frontend

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| front | object | See child values | lago-front subchart overrides |
| front.config.enabled | bool | `false` | Disable nested config |
| front.nameOverride | string | `"lago-front"` | Override the front subchart release name |

### Default Worker

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| worker | object | See child values | Default Sidekiq worker subchart overrides (lago-rails) |
| worker.nameOverride | string | `"lago-worker"` | Override the worker subchart release name |
| worker.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| worker.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| worker.service.enabled | bool | `false` | Disable service for the worker (no inbound traffic) |
| worker.livenessProbe | object | `{"enabled":false}` | Liveness probe (disabled for workers) |
| worker.readinessProbe | object | `{"enabled":false}` | Readiness probe (disabled for workers) |
| worker.container.command | list | `["./scripts/start.worker.sh"]` | Worker entrypoint command |
| worker.container.ports | list | `[]` | Worker container ports (none needed) |

### Default Worker / Architectures

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| worker.architectures | object | `{"amd64":{"nodeSelector":{},"replicaCount":null,"tolerations":[]},"arm64":{"nodeSelector":{"kubernetes.io/arch":"arm64"},"replicaCount":0,"tolerations":[]}}` | Replica split and scheduling overrides for each CPU architecture. Null amd64 values retain the existing workload values. |

### Clock

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| clock | object | See child values | Clock scheduler subchart overrides (lago-rails) |
| clock.nameOverride | string | `"lago-clock"` | Override the clock subchart release name |
| clock.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| clock.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| clock.livenessProbe | object | `{"enabled":false}` | Liveness probe (disabled for clock) |
| clock.readinessProbe | object | `{"enabled":false}` | Readiness probe (disabled for clock) |
| clock.service.enabled | bool | `false` | Disable service for the clock (no inbound traffic) |
| clock.container.command | list | `["./scripts/start.clock.sh"]` | Clock entrypoint command |
| clock.container.ports | list | `[]` | Clock container ports (none needed) |

### Analytics Worker

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| analytics-worker | object | See child values | Analytics worker subchart overrides (lago-rails, conditional on `global.sidekiq.queues.analytics`) |
| analytics-worker.nameOverride | string | `"lago-analytics-worker"` | Override the analytics-worker subchart release name |
| analytics-worker.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| analytics-worker.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| analytics-worker.livenessProbe | object | `{"enabled":false}` | Liveness probe (disabled for workers) |
| analytics-worker.readinessProbe | object | `{"enabled":false}` | Readiness probe (disabled for workers) |
| analytics-worker.service.enabled | bool | `false` | Disable service (no inbound traffic) |
| analytics-worker.container.command | list | `["./scripts/start.analytics.worker.sh"]` | Analytics worker entrypoint command |
| analytics-worker.container.ports | list | `[]` | Container ports (none needed) |
| analytics-worker.extraEnv | object | `{"LAGO_CLICKHOUSE_HOST":{"valueFrom":{"configMapKeyRef":{"key":"LAGO_CLICKHOUSE_HOST_READ_ONLY","name":"lago-config-streaming","optional":true}}}}` | Override `LAGO_CLICKHOUSE_HOST` on this Deployment only, reading `LAGO_CLICKHOUSE_HOST_READ_ONLY` from the streaming ConfigMap (published by lago-config when `global.streaming_ingestion.clickhouse.hostReadOnly` is set). Rendered AFTER `envFrom`, so it wins for the analytics-worker pod while every other lago-rails alias keeps reading the primary. Username + password aren't overridden — CH Cloud data warehouses share a user directory across their compute services, so the primary `LAGO_CLICKHOUSE_USERNAME` / `LAGO_CLICKHOUSE_PASSWORD` mounted via `envFrom` authenticate against the replica too. `optional: true` — if the ConfigMap key is absent the env var is empty and the primary host mounted via `envFrom` survives. |

### Billing Worker

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| billing-worker | object | See child values | Billing worker subchart overrides (lago-rails, conditional on `global.sidekiq.queues.billing`) |
| billing-worker.nameOverride | string | `"lago-billing-worker"` | Override the billing-worker subchart release name |
| billing-worker.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| billing-worker.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| billing-worker.livenessProbe | object | `{"enabled":false}` | Liveness probe (disabled for workers) |
| billing-worker.readinessProbe | object | `{"enabled":false}` | Readiness probe (disabled for workers) |
| billing-worker.service.enabled | bool | `false` | Disable service (no inbound traffic) |
| billing-worker.container.command | list | `["./scripts/start.billing.worker.sh"]` | Billing worker entrypoint command |
| billing-worker.container.ports | list | `[]` | Container ports (none needed) |

### Alerts Worker

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| alerts-worker | object | See child values | Alerts worker subchart overrides (lago-rails, conditional on `global.sidekiq.queues.alerts`) |
| alerts-worker.nameOverride | string | `"lago-alerts-worker"` | Override the alerts-worker subchart release name |
| alerts-worker.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| alerts-worker.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| alerts-worker.livenessProbe | object | `{"enabled":false}` | Liveness probe (disabled for workers) |
| alerts-worker.readinessProbe | object | `{"enabled":false}` | Readiness probe (disabled for workers) |
| alerts-worker.service.enabled | bool | `false` | Disable service (no inbound traffic) |
| alerts-worker.container.command | list | `["./scripts/start.alerts.worker.sh"]` | Alerts worker entrypoint command |
| alerts-worker.container.ports | list | `[]` | Container ports (none needed) |

### Wallets Worker

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| wallets-worker | object | See child values | Wallets worker subchart overrides (lago-rails, conditional on `global.sidekiq.queues.wallets`) |
| wallets-worker.nameOverride | string | `"lago-wallets-worker"` | Override the wallets-worker subchart release name |
| wallets-worker.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| wallets-worker.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| wallets-worker.livenessProbe | object | `{"enabled":false}` | Liveness probe (disabled for workers) |
| wallets-worker.readinessProbe | object | `{"enabled":false}` | Readiness probe (disabled for workers) |
| wallets-worker.service.enabled | bool | `false` | Disable service (no inbound traffic) |
| wallets-worker.container.command | list | `["./scripts/start.wallets.worker.sh"]` | Wallets worker entrypoint command |
| wallets-worker.container.ports | list | `[]` | Container ports (none needed) |

### Dedicated Worker

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| dedicated-worker | object | See child values | Dedicated worker subchart overrides (lago-rails, conditional on `global.sidekiq.dedicated.enabled`). Runs `bundle exec sidekiq -C config/sidekiq/sidekiq_dedicated.yml` which consumes the hard-coded `dedicated_alerts` + `dedicated_wallets` queues. The tenant org routing list is set once at `global.sidekiq.dedicated.orgIds` and rendered as `LAGO_DEDICATED_WORKER_ORG_IDS` on every rails pod (enqueue side + consume side stay in sync automatically). |
| dedicated-worker.nameOverride | string | `"lago-dedicated-worker"` | Override the dedicated-worker subchart release name |
| dedicated-worker.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| dedicated-worker.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| dedicated-worker.livenessProbe | object | `{"enabled":false}` | Liveness probe (disabled for workers) |
| dedicated-worker.readinessProbe | object | `{"enabled":false}` | Readiness probe (disabled for workers) |
| dedicated-worker.service.enabled | bool | `false` | Disable service (no inbound traffic) |
| dedicated-worker.container.command | list | `["./scripts/start.dedicated.worker.sh"]` | Dedicated worker entrypoint command — invokes sidekiq with the `sidekiq_dedicated.yml` config that hard-codes the two dedicated queues. |
| dedicated-worker.container.ports | list | `[]` | Container ports (none needed) |

### AI Agent Worker

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| ai-agent-worker | object | See child values | AI agent worker subchart overrides (lago-rails, conditional on `global.sidekiq.queues.aiAgent`). Runs `bundle exec sidekiq -C config/sidekiq/sidekiq_ai_agent.yml` which consumes the hard-coded `ai_agent` queue. Enqueuing side is gated by `SIDEKIQ_AI_AGENT` (rendered on every rails workload from the same toggle); `AiConversations::StreamJob` reads it to pick `:ai_agent` vs `:default`. |
| ai-agent-worker.nameOverride | string | `"lago-ai-agent-worker"` | Override the ai-agent-worker subchart release name |
| ai-agent-worker.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| ai-agent-worker.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| ai-agent-worker.livenessProbe | object | `{"enabled":false}` | Liveness probe (disabled for workers) |
| ai-agent-worker.readinessProbe | object | `{"enabled":false}` | Readiness probe (disabled for workers) |
| ai-agent-worker.service.enabled | bool | `false` | Disable service (no inbound traffic) |
| ai-agent-worker.container.command | list | `["./scripts/start.ai_agent.worker.sh"]` | AI agent worker entrypoint command — invokes sidekiq with the `sidekiq_ai_agent.yml` config that hard-codes the `ai_agent` queue. |
| ai-agent-worker.container.ports | list | `[]` | Container ports (none needed) |

### Streaming Worker

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| streaming-worker | object | See child values | Streaming worker subchart overrides (lago-rails, conditional on `global.sidekiq.queues.streaming`). Runs `bundle exec sidekiq -C config/sidekiq/sidekiq_streaming.yml`, which consumes the hard-coded `streaming` queue. `DeliverEventJob` writes each event to the transport named by the organization's `streaming_destinations` row, so this pod assumes an external IAM role. Give its ServiceAccount that permission through EKS Pod Identity. |
| streaming-worker.nameOverride | string | `"lago-streaming-worker"` | Override the streaming-worker subchart release name |
| streaming-worker.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| streaming-worker.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| streaming-worker.livenessProbe | object | `{"enabled":false}` | Liveness probe (disabled for workers) |
| streaming-worker.readinessProbe | object | `{"enabled":false}` | Readiness probe (disabled for workers) |
| streaming-worker.service.enabled | bool | `false` | Disable service (no inbound traffic) |
| streaming-worker.container.command | list | `["./scripts/start.streaming.worker.sh"]` | Streaming worker entrypoint command — invokes sidekiq with the `sidekiq_streaming.yml` config that hard-codes the `streaming` queue. |
| streaming-worker.container.ports | list | `[]` | Container ports (none needed) |

### Clock Worker

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| clock-worker | object | See child values | Clock worker subchart overrides (lago-rails, conditional on `global.sidekiq.queues.clock`) |
| clock-worker.nameOverride | string | `"lago-clock-worker"` | Override the clock-worker subchart release name |
| clock-worker.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| clock-worker.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| clock-worker.livenessProbe | object | `{"enabled":false}` | Liveness probe (disabled for workers) |
| clock-worker.readinessProbe | object | `{"enabled":false}` | Readiness probe (disabled for workers) |
| clock-worker.service.enabled | bool | `false` | Disable service (no inbound traffic) |
| clock-worker.container.command | list | `["./scripts/start.clock.worker.sh"]` | Clock worker entrypoint command |
| clock-worker.container.ports | list | `[]` | Container ports (none needed) |

### Events Worker

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| events-worker | object | See child values | Events worker subchart overrides (lago-rails, conditional on `global.sidekiq.queues.events`) |
| events-worker.nameOverride | string | `"lago-events-worker"` | Override the events-worker subchart release name |
| events-worker.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| events-worker.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| events-worker.livenessProbe | object | `{"enabled":false}` | Liveness probe (disabled for workers) |
| events-worker.readinessProbe | object | `{"enabled":false}` | Readiness probe (disabled for workers) |
| events-worker.service.enabled | bool | `false` | Disable service (no inbound traffic) |
| events-worker.container.command | list | `["./scripts/start.events.worker.sh"]` | Events worker entrypoint command |
| events-worker.container.ports | list | `[]` | Container ports (none needed) |

### Webhook Worker

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| webhook-worker | object | See child values | Webhook worker subchart overrides (lago-rails, conditional on `global.sidekiq.queues.webhook`) |
| webhook-worker.nameOverride | string | `"lago-webhook-worker"` | Override the webhook-worker subchart release name |
| webhook-worker.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| webhook-worker.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| webhook-worker.livenessProbe | object | `{"enabled":false}` | Liveness probe (disabled for workers) |
| webhook-worker.readinessProbe | object | `{"enabled":false}` | Readiness probe (disabled for workers) |
| webhook-worker.service.enabled | bool | `false` | Disable service (no inbound traffic) |
| webhook-worker.container.command | list | `["./scripts/start.webhook.worker.sh"]` | Webhook worker entrypoint command |
| webhook-worker.container.ports | list | `[]` | Container ports (none needed) |

### Webhook Alert Worker

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| webhook-alert-worker | object | See child values | Webhook alert worker subchart overrides (lago-rails, conditional on `global.sidekiq.queues.webhookAlert`) |
| webhook-alert-worker.nameOverride | string | `"lago-webhook-alert-worker"` | Override the webhook-alert-worker subchart release name |
| webhook-alert-worker.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| webhook-alert-worker.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| webhook-alert-worker.livenessProbe | object | `{"enabled":false}` | Liveness probe (disabled for workers) |
| webhook-alert-worker.readinessProbe | object | `{"enabled":false}` | Readiness probe (disabled for workers) |
| webhook-alert-worker.service.enabled | bool | `false` | Disable service (no inbound traffic) |
| webhook-alert-worker.container.command | list | `["./scripts/start.webhook_alert.worker.sh"]` | Webhook alert worker entrypoint command |
| webhook-alert-worker.container.ports | list | `[]` | Container ports (none needed) |

### PDF Worker

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| pdf-worker | object | See child values | PDF worker subchart overrides (lago-rails, conditional on `global.sidekiq.queues.pdf`) |
| pdf-worker.nameOverride | string | `"lago-pdf-worker"` | Override the pdf-worker subchart release name |
| pdf-worker.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| pdf-worker.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| pdf-worker.livenessProbe | object | `{"enabled":false}` | Liveness probe (disabled for workers) |
| pdf-worker.readinessProbe | object | `{"enabled":false}` | Readiness probe (disabled for workers) |
| pdf-worker.service.enabled | bool | `false` | Disable service (no inbound traffic) |
| pdf-worker.container.command | list | `["./scripts/start.pdfs.worker.sh"]` | PDF worker entrypoint command |
| pdf-worker.container.ports | list | `[]` | Container ports (none needed) |

### PDF

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| pdf | object | See child values | PDF stack (gotenberg) subchart overrides |
| pdf.nameOverride | string | `"lago-pdf"` | Override the PDF subchart release name |
| pdf.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| pdf.config.nameOverride | string | `"lago-config"` | Config subchart name override |

### Events Consumer Worker

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| events-consumer-worker | object | See child values | Events consumer worker subchart overrides (lago-rails, conditional on `global.streaming_ingestion.enabled`) |
| events-consumer-worker.nameOverride | string | `"lago-events-consumer-worker"` | Override the events-consumer-worker subchart release name |
| events-consumer-worker.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| events-consumer-worker.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| events-consumer-worker.livenessProbe | object | `{"enabled":false}` | Liveness probe (disabled for workers) |
| events-consumer-worker.readinessProbe | object | `{"enabled":false}` | Readiness probe (disabled for workers) |
| events-consumer-worker.service.enabled | bool | `false` | Disable service (no inbound traffic) |
| events-consumer-worker.container.command | list | `["bundle","exec","karafka","server","--include_consumer_groups","lago_events_charged_in_advance_consumer"]` | Karafka server pinned to the `lago_events_charged_in_advance_consumer` group. lago-api fixes the group name in `karafka.rb`; Karafka refuses to boot with a group it does not know, so a wrong name fails at start. |
| events-consumer-worker.container.ports | list | `[]` | Container ports (none needed) |

### Product Charged In Advance Consumer Worker

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| product-charged-in-advance-consumer-worker | object | See child values | Product Charged In Advance consumer worker subchart overrides (lago-rails). Runs the Karafka `ProductEventsChargedInAdvanceConsumer` on `kafka.topics.productEventsChargedInAdvance`; the Kafka settings and the topic come from the streaming ConfigMap/Secret. Deployed with `global.streaming_ingestion.productChargedInAdvanceConsumer`. |
| product-charged-in-advance-consumer-worker.nameOverride | string | `"lago-product-charged-in-advance-consumer-worker"` | Override the product-charged-in-advance-consumer-worker subchart release name |
| product-charged-in-advance-consumer-worker.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| product-charged-in-advance-consumer-worker.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| product-charged-in-advance-consumer-worker.livenessProbe | object | `{"enabled":false}` | Liveness probe (disabled for workers) |
| product-charged-in-advance-consumer-worker.readinessProbe | object | `{"enabled":false}` | Readiness probe (disabled for workers) |
| product-charged-in-advance-consumer-worker.service.enabled | bool | `false` | Disable service (no inbound traffic) |
| product-charged-in-advance-consumer-worker.container.command | list | `["bundle","exec","karafka","server","--include_consumer_groups","lago_product_events_charged_in_advance_consumer"]` | Karafka server pinned to the `lago_product_events_charged_in_advance_consumer` group. lago-api fixes the group name in `karafka.rb`; Karafka refuses to boot with a group it does not know, so a wrong name fails at start. |
| product-charged-in-advance-consumer-worker.container.ports | list | `[]` | Container ports (none needed) |

### Wallet Refresh Consumer Worker

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| wallet-refresh-consumer-worker | object | See child values | Wallet Refresh consumer worker subchart overrides (lago-rails). Runs the Karafka `WalletRefreshTriggersConsumer` on `kafka.topics.realtimeUsageTriggers`; the Kafka settings and the topic come from the streaming ConfigMap/Secret. Deployed with `global.streaming_ingestion.walletRefreshConsumer`. |
| wallet-refresh-consumer-worker.nameOverride | string | `"lago-wallet-refresh-consumer-worker"` | Override the wallet-refresh-consumer-worker subchart release name |
| wallet-refresh-consumer-worker.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| wallet-refresh-consumer-worker.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| wallet-refresh-consumer-worker.livenessProbe | object | `{"enabled":false}` | Liveness probe (disabled for workers) |
| wallet-refresh-consumer-worker.readinessProbe | object | `{"enabled":false}` | Readiness probe (disabled for workers) |
| wallet-refresh-consumer-worker.service.enabled | bool | `false` | Disable service (no inbound traffic) |
| wallet-refresh-consumer-worker.container.command | list | `["bundle","exec","karafka","server","--include_consumer_groups","lago_wallet_refresh_triggers_consumer"]` | Karafka server pinned to the `lago_wallet_refresh_triggers_consumer` group. lago-api fixes the group name in `karafka.rb`; Karafka refuses to boot with a group it does not know, so a wrong name fails at start. |
| wallet-refresh-consumer-worker.container.ports | list | `[]` | Container ports (none needed) |

### Wallet Alerts Consumer Worker

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| wallet-alerts-consumer-worker | object | See child values | Wallet Alerts consumer worker subchart overrides (lago-rails). Runs the Karafka `WalletAlertsConsumer` on `kafka.topics.walletAlerts`; the Kafka settings and the topic come from the streaming ConfigMap/Secret. Deployed with `global.streaming_ingestion.walletAlertsConsumer`. |
| wallet-alerts-consumer-worker.nameOverride | string | `"lago-wallet-alerts-consumer-worker"` | Override the wallet-alerts-consumer-worker subchart release name |
| wallet-alerts-consumer-worker.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| wallet-alerts-consumer-worker.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| wallet-alerts-consumer-worker.livenessProbe | object | `{"enabled":false}` | Liveness probe (disabled for workers) |
| wallet-alerts-consumer-worker.readinessProbe | object | `{"enabled":false}` | Readiness probe (disabled for workers) |
| wallet-alerts-consumer-worker.service.enabled | bool | `false` | Disable service (no inbound traffic) |
| wallet-alerts-consumer-worker.container.command | list | `["bundle","exec","karafka","server","--include_consumer_groups","lago_wallet_alerts_consumer"]` | Karafka server pinned to the `lago_wallet_alerts_consumer` group. lago-api fixes the group name in `karafka.rb`; Karafka refuses to boot with a group it does not know, so a wrong name fails at start. |
| wallet-alerts-consumer-worker.container.ports | list | `[]` | Container ports (none needed) |

### Usage Attribution Consumer Worker

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| usage-attribution-consumer-worker | object | See child values | Usage Attribution consumer worker subchart overrides (lago-rails). Runs the Karafka `UsageAttributionValuesConsumer` on `kafka.topics.usageAttributionValues`; the Kafka settings and the topic come from the streaming ConfigMap/Secret. Deployed with `global.streaming_ingestion.usageAttributionConsumer`. |
| usage-attribution-consumer-worker.nameOverride | string | `"lago-usage-attribution-consumer-worker"` | Override the usage-attribution-consumer-worker subchart release name |
| usage-attribution-consumer-worker.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| usage-attribution-consumer-worker.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| usage-attribution-consumer-worker.livenessProbe | object | `{"enabled":false}` | Liveness probe (disabled for workers) |
| usage-attribution-consumer-worker.readinessProbe | object | `{"enabled":false}` | Readiness probe (disabled for workers) |
| usage-attribution-consumer-worker.service.enabled | bool | `false` | Disable service (no inbound traffic) |
| usage-attribution-consumer-worker.container.command | list | `["bundle","exec","karafka","server","--include_consumer_groups","lago_usage_attribution_values_consumer"]` | Karafka server pinned to the `lago_usage_attribution_values_consumer` group. lago-api fixes the group name in `karafka.rb`; Karafka refuses to boot with a group it does not know, so a wrong name fails at start. |
| usage-attribution-consumer-worker.container.ports | list | `[]` | Container ports (none needed) |

### Usage Alerts Consumer Worker

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| usage-alerts-consumer-worker | object | See child values | Usage Alerts consumer worker subchart overrides (lago-rails). Runs the Karafka `SubscriptionUsageAlertsConsumer` on `kafka.topics.realtimeUsageTriggers` and the `ContractUsageAlertsConsumer` on `kafka.topics.realtimeContractUsageTriggers`; the Kafka settings and the topics come from the streaming ConfigMap/Secret. Deployed with `global.streaming_ingestion.usageAlertsConsumer`. |
| usage-alerts-consumer-worker.nameOverride | string | `"lago-usage-alerts-consumer-worker"` | Override the usage-alerts-consumer-worker subchart release name |
| usage-alerts-consumer-worker.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| usage-alerts-consumer-worker.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| usage-alerts-consumer-worker.livenessProbe | object | `{"enabled":false}` | Liveness probe (disabled for workers) |
| usage-alerts-consumer-worker.readinessProbe | object | `{"enabled":false}` | Readiness probe (disabled for workers) |
| usage-alerts-consumer-worker.service.enabled | bool | `false` | Disable service (no inbound traffic) |
| usage-alerts-consumer-worker.container.command | list | `["bundle","exec","karafka","server","--include_consumer_groups","lago_usage_alerts_consumer"]` | Karafka server pinned to the `lago_usage_alerts_consumer` group. lago-api fixes the group name in `karafka.rb`; Karafka refuses to boot with a group it does not know, so a wrong name fails at start. |
| usage-alerts-consumer-worker.container.ports | list | `[]` | Container ports (none needed) |
| usage-alerts-consumer-worker.extraEnv | object | `{"LAGO_REALTIME_USAGE_ALERTS_ENABLED":"true"}` | Draws the usage alerts group in this pod only. The group still skips every message until the install also sets `LAGO_REALTIME_USAGE_ENABLED: "true"` here, as for the wallet refresh worker, and each organization has the `realtime_usage_alerts` flag. |

### Events Processor Worker

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| events-processor-worker | object | See child values | Events processor worker subchart overrides (conditional on `global.streaming_ingestion.enabled`) |
| events-processor-worker.nameOverride | string | `"lago-events-processor-worker"` | Override the events-processor-worker subchart release name |
| events-processor-worker.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| events-processor-worker.config.nameOverride | string | `"lago-config"` | Config subchart name override |

### Product Events Processor Worker

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| product-events-processor-worker | object | See child values | Product events processor worker subchart overrides (lago-events-processor-worker). Same image as the events processor, running its product events pipeline in its own deployment so a product events failure or backlog never holds back subscription events. Deployed with `global.streaming_ingestion.productEventsProcessor`. |
| product-events-processor-worker.nameOverride | string | `"lago-product-events-processor-worker"` | Override the product-events-processor-worker subchart release name |
| product-events-processor-worker.config.enabled | bool | `false` | Disable nested config (uses parent config subchart) |
| product-events-processor-worker.config.nameOverride | string | `"lago-config"` | Config subchart name override |
| product-events-processor-worker.extraEnv | object | `{"LAGO_EVENTS_PROCESSOR_PIPELINE":"product_events"}` | Selects the product events pipeline. Merged with the subchart's default `extraEnv`, so the consumer group override still applies; the processor derives each pipeline's group name from its topic, so they never share one. |

### Database Migration

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| migrate | object | See child values | Database migration job configuration |
| migrate.enabled | bool | `false` | Enable the database migration job |
| migrate.image.repository | string | `"getlago/api"` | Migration job image repository |
| migrate.image.tag | string | `""` | Override the migration job image tag |
| migrate.image.pullPolicy | string | `"IfNotPresent"` | Image pull policy |
| migrate.command | list | `["./scripts/migrate.sh"]` | Command to run for migrations |
| migrate.args | list | `[]` | Arguments for the migration command |
| migrate.hookWeight | string | `"-5"` | Helm hook weight (lower runs first) |
| migrate.hookDeletePolicy | string | `"before-hook-creation"` | Hook delete policy (`hook-succeeded`, `hook-failed`, `before-hook-creation`) |
| migrate.backoffLimit | int | `3` | Job backoff limit |
| migrate.restartPolicy | string | `"Never"` | Restart policy for the job pod |
| migrate.ttlSecondsAfterFinished | int | `0` | TTL for cleaning up finished jobs (seconds) |
| migrate.activeDeadlineSeconds | int | `600` | Active deadline for the job (seconds) |
| migrate.annotations | object | `{}` | Additional annotations for the Job |
| migrate.podAnnotations | object | `{}` | Additional annotations for the pod |
| migrate.podLabels | object | `{}` | Additional labels for the pod |
| migrate.serviceAccountName | string | `""` | Service account name for the job |
| migrate.imagePullSecrets | list | `[]` | Image pull secrets |
| migrate.podSecurityContext | object | `{}` | Pod security context |
| migrate.securityContext | object | `{}` | Container security context |
| migrate.resources | object | `{}` | Resource requests and limits |
| migrate.extraEnv | object | `{}` | Extra environment variables (map format, deep-mergeable) |
| migrate.extraEnvFrom | list | `[]` | Extra envFrom sources |
| migrate.volumes | list | `[]` | Additional volumes |
| migrate.volumeMounts | list | `[]` | Additional volume mounts |
| migrate.nodeSelector | object | `{}` | Node selector constraints |
| migrate.tolerations | list | `[]` | Pod tolerations |
| migrate.affinity | object | `{}` | Pod affinity rules |
| migrate.initContainers | list | `[]` | Init containers to run before the migration (e.g. wait for database readiness) |

### Database Migration / Config

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| migrate.config | object | See [values.yaml](./values.yaml#L644) | Local rails config |
| migrate.config.log.level | string | `"info"` | Log level (`debug`, `info`, `warn`, `error`) |
| migrate.config.log.stdout | bool | `true` | Log to stdout |
| migrate.config.database.pool | int | `nil` | Override the global database pool size for this instance |
| migrate.config.database.preparedStatement | bool | `nil` | Override `global.database.preparedStatement` for this instance |

### Create Topics Job

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| createTopics | object | See child values | Kafka topic creation job configuration |
| createTopics.enabled | bool | `false` | Enable the Kafka topic creation job. It is a `pre-install` hook, so with plain Helm it only runs on the first install: topics added to `global.streaming_ingestion.kafka.topics` later (e.g. `walletAlerts`) must be created by hand on an existing release. |
| createTopics.image.repository | string | `"alpine"` | Topic job image repository |
| createTopics.image.tag | string | `"3.20"` | Topic job image tag |
| createTopics.image.pullPolicy | string | `"IfNotPresent"` | Image pull policy |
| createTopics.hookWeight | string | `"-1"` | Helm hook weight (lower runs first) |
| createTopics.hookDeletePolicy | string | `"before-hook-creation"` | Hook delete policy (`hook-succeeded`, `hook-failed`, `before-hook-creation`) |
| createTopics.backoffLimit | int | `3` | Job backoff limit |
| createTopics.restartPolicy | string | `"Never"` | Restart policy for the job pod |
| createTopics.ttlSecondsAfterFinished | int | `300` | TTL for cleaning up finished jobs (seconds) |
| createTopics.activeDeadlineSeconds | int | `300` | Active deadline for the job (seconds) |
| createTopics.annotations | object | `{}` | Additional annotations for the Job |
| createTopics.podAnnotations | object | `{}` | Additional annotations for the pod |
| createTopics.podLabels | object | `{}` | Additional labels for the pod |
| createTopics.serviceAccountName | string | `""` | Service account name for the job |
| createTopics.imagePullSecrets | list | `[]` | Image pull secrets |
| createTopics.podSecurityContext | object | `{}` | Pod security context |
| createTopics.securityContext | object | `{}` | Container security context |
| createTopics.resources | object | `{}` | Resource requests and limits |
| createTopics.extraEnv | object | `{}` | Extra environment variables (map format, deep-mergeable) |
| createTopics.nodeSelector | object | `{}` | Node selector constraints |
| createTopics.tolerations | list | `[]` | Pod tolerations |
| createTopics.affinity | object | `{}` | Pod affinity rules |

### Delete Topics Job

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| deleteTopics | object | See child values | Kafka topic deletion job configuration |
| deleteTopics.enabled | bool | `false` | Enable the Kafka topic deletion job |
| deleteTopics.image.repository | string | `"alpine"` | Topic job image repository |
| deleteTopics.image.tag | string | `"3.20"` | Topic job image tag |
| deleteTopics.image.pullPolicy | string | `"IfNotPresent"` | Image pull policy |
| deleteTopics.hookWeight | string | `"1"` | Helm hook weight (lower runs first) |
| deleteTopics.hookDeletePolicy | string | `"before-hook-creation"` | Hook delete policy (`hook-succeeded`, `hook-failed`, `before-hook-creation`) |
| deleteTopics.backoffLimit | int | `3` | Job backoff limit |
| deleteTopics.restartPolicy | string | `"Never"` | Restart policy for the job pod |
| deleteTopics.ttlSecondsAfterFinished | int | `300` | TTL for cleaning up finished jobs (seconds) |
| deleteTopics.activeDeadlineSeconds | int | `300` | Active deadline for the job (seconds) |
| deleteTopics.annotations | object | `{}` | Additional annotations for the Job |
| deleteTopics.podAnnotations | object | `{}` | Additional annotations for the pod |
| deleteTopics.podLabels | object | `{}` | Additional labels for the pod |
| deleteTopics.serviceAccountName | string | `""` | Service account name for the job |
| deleteTopics.imagePullSecrets | list | `[]` | Image pull secrets |
| deleteTopics.podSecurityContext | object | `{}` | Pod security context |
| deleteTopics.securityContext | object | `{}` | Container security context |
| deleteTopics.resources | object | `{}` | Resource requests and limits |
| deleteTopics.extraEnv | object | `{}` | Extra environment variables (map format, deep-mergeable) |
| deleteTopics.nodeSelector | object | `{}` | Node selector constraints |
| deleteTopics.tolerations | list | `[]` | Pod tolerations |
| deleteTopics.affinity | object | `{}` | Pod affinity rules |

### Extra Objects

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| extraObjects | list | `[]` | Array of extra K8s manifests to deploy |

----------------------------------------------
Autogenerated from chart metadata using [helm-docs v1.14.2](https://github.com/norwoodj/helm-docs/releases/v1.14.2)

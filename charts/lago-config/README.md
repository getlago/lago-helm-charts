# lago-config

![Version: 2.2.0](https://img.shields.io/badge/Version-2.2.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square)

A Helm chart for Kubernetes

## Values

### Lago

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.lago.version | string | `""` | Override the application Docker image tag (defaults to Chart appVersion) |
| global.lago.env | string | `"production"` | Rails environment (`production`, `staging`, `development`) |
| global.lago.license | string | `""` | Lago Premium license key |
| global.lago.signup | bool | `false` | Enable self-service signup |
| global.lago.cloud | bool | `false` | Enable Lago Cloud mode |
| global.lago.pdfGeneration | bool | `false` | Enable PDF generation support |

### Sidekiq

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.sidekiq.pro | bool | `false` | Enable Sidekiq Pro (requires valid license) |
| global.sidekiq.queues.analytics | bool | `false` | Enable the analytics background queue |
| global.sidekiq.queues.billing | bool | `false` | Enable the billing background queue |
| global.sidekiq.queues.clock | bool | `false` | Enable the clock background queue |
| global.sidekiq.queues.events | bool | `false` | Enable the events background queue |
| global.sidekiq.queues.webhook | bool | `false` | Enable the webhook background queue |
| global.sidekiq.queues.pdf | bool | `false` | Enable the PDF background queue |
| global.sidekiq.queues.dedicated | object | `{"enabled":false,"orgIds":"","refreshIntervalSeconds":""}` | Dedicated worker queue toggle (dict, unlike other queue flags). See charts/lago/values.yaml for the full contract. |
| global.sidekiq.queues.dedicated.enabled | bool | `false` | Gate for the dedicated worker: writes sidekiq.dedicated.* keys to the shared ConfigMap when true. |
| global.sidekiq.queues.dedicated.orgIds | string | `""` | Comma-separated tenant org UUIDs (LAGO_DEDICATED_WORKER_ORG_IDS). |
| global.sidekiq.queues.dedicated.refreshIntervalSeconds | string | `""` | Optional refresh cadence (LAGO_DEDICATED_REFRESH_INTERVAL_SECONDS). |

### Config

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.config.configmap | string | `nil` | Name of an existing ConfigMap for shared configuration (bypasses auto-generated configmap) |
| global.config.secret | string | `nil` | Name of an existing Secret for shared configuration (bypasses auto-generated secret) |

### URLs

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.urls.api | string | `""` | Public URL of the Lago API |
| global.urls.front | string | `""` | Public URL of the Lago frontend |
| global.urls.pdf | string | `"lago-pdf"` | Internal URL of the PDF service (Gotenberg) |

### Database

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.database.uri | string | `""` | PostgreSQL connection URI |
| global.database.pool | int | `20` | Database connection pool size |
| global.database.preparedStatement | bool | `nil` | Enable ActiveRecord prepared statements. Leave unset to use the Rails default (`true`); set to `false` when running behind a connection pooler that can't multiplex sessions issuing prepared statements. Renders the `DATABASE_PREPARED_STATEMENTS` env var on Rails pods only when explicitly set. |

### Encryption

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.encryption.key | string | `""` | Primary encryption key (`openssl rand -hex 16`) |
| global.encryption.salt | string | `""` | Key derivation salt (`openssl rand -hex 16`) |

### Signing

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.signing.hmac | string | `""` | HMAC signing key used by webhooks and message verifier (HS256) |
| global.signing.rsa | string | `""` | RSA private key for webhook signatures (RS256), base64-encoded |

### Redis

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.redis.uri | string | `""` | Redis URI for Sidekiq job queue |
| global.redis.password | string | `""` | Redis password (appended to URI if set) |
| global.redis.sentinels | string | `""` | Comma-separated Sentinel addresses for Sidekiq (`host:port,host:port`). When this is set and `uri` is empty, workloads do not require `REDIS_URL`. |
| global.redis.masterName | string | `""` | Sentinel master name for Sidekiq. The application defaults to `master` when this is empty. |
| global.redis.sentinelUsername | string | `""` | Sentinel username for Sidekiq discovery. Independent of `password`. |
| global.redis.sentinelPassword | string | `""` | Sentinel password for Sidekiq discovery. Independent of `password`. |
| global.redisCache.uri | string | `""` | Redis URI for Rails cache |
| global.redisCache.password | string | `""` | Redis cache password |
| global.redisCache.sentinels | string | `""` | Comma-separated Sentinel addresses for the Rails cache (`host:port,host:port`) |
| global.redisCache.masterName | string | `""` | Sentinel master name for the Rails cache. The application defaults to `master` when this is empty. |
| global.redisCache.sentinelUsername | string | `""` | Sentinel username for cache discovery. Independent of `password`. |
| global.redisCache.sentinelPassword | string | `""` | Sentinel password for cache discovery. Independent of `password`. |
| global.redisStore.uri | string | `""` | Redis URI for the subscription refresh queue (`LAGO_REDIS_STORE_URL`) |
| global.redisStore.password | string | `""` | Redis store password |
| global.redisCable.uri | string | `""` | Redis URL for ActionCable (`LAGO_REDIS_CABLE_URL`). Falls back to `REDIS_URL` when empty. |
| global.redisCable.password | string | `""` | Password for the ActionCable Redis URL. Used only when `uri` is set. |

### Observability

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.sentry.environment | string | `""` | Sentry environment name (e.g. "production", "staging"), injected as SENTRY_ENVIRONMENT into every component that reports to Sentry |
| global.sentry.dsn.back | string | `""` | Sentry DSN for the Ruby backend / Sidekiq workers (lago-rails) |
| global.sentry.dsn.events | string | `""` | Sentry DSN for the events processor worker (separate Sentry project from `back`) |
| global.sentry.dsn.front | string | `""` | Sentry DSN for the JavaScript frontend (lago-front) |
| global.segmentWriteKey | string | `""` | Segment write key for analytics |
| global.newRelic.enabled | bool | `false` | Enable the New Relic APM agent. Off by default — clusters without a provisioned license key otherwise see the agent 401 at boot and spam the log with restart attempts. |
| global.newRelic.licenseKey | string | `""` | New Relic license key. Written to the shared Secret when `newRelic.enabled` is true; leave empty and point `global.config.secret` at an externally managed Secret exposing `newRelic.licenseKey` instead. |

### Nango

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.nango.secretKey | string | `""` | Nango secret key for OAuth integrations |
| global.nango.publicKey | string | `""` | Nango public key for frontend OAuth flows |

### S3

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.s3.enabled | bool | `false` | Enable S3-compatible object storage |
| global.s3.accessKeyId | string | `""` | S3 access key ID. Leave empty to authenticate via IRSA / EKS Pod Identity. |
| global.s3.secretAccessKey | string | `""` | S3 secret access key. Leave empty to authenticate via IRSA / EKS Pod Identity. |
| global.s3.bucket | string | `""` | S3 bucket name |
| global.s3.region | string | `""` | S3 region |
| global.s3.endpoint | string | `""` | S3 custom endpoint (for MinIO, etc.) |
| global.s3.pathStyle | bool | `nil` | Use path-style addressing instead of virtual-hosted-style |

### GCS

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.gcs.enabled | bool | `false` | Enable Google Cloud Storage. Mutually exclusive with `global.s3.enabled`. |
| global.gcs.project | string | `""` | GCP project ID that owns the bucket |
| global.gcs.bucket | string | `""` | GCS bucket name |
| global.gcs.iam | bool | `nil` | Sign URLs through the IAM API instead of a keyfile's private key. Requires `gsaEmail`. |
| global.gcs.gsaEmail | string | `""` | Google service account email used to sign URLs when `iam` is true |
| global.gcs.keyfileJsonPath | string | `""` | Path to a service account keyfile inside the container. The chart does not mount it; use `volumes` / `volumeMounts` on the Rails components. |

### SMTP

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.smtp.enabled | bool | `false` | Enable SMTP for outbound email |
| global.smtp.username | string | `""` | SMTP username |
| global.smtp.password | string | `""` | SMTP password |
| global.smtp.from | string | `""` | Sender email address |
| global.smtp.port | int | `25` | SMTP port |
| global.smtp.address | string | `""` | SMTP server address |

### Google

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.google.enabled | bool | `false` | Enable Google OAuth |
| global.google.clientId | string | `nil` | Google OAuth client ID |
| global.google.clientSecret | string | `nil` | Google OAuth client secret |

### GoCardless

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.gocardless.enabled | bool | `false` | Enable GoCardless integration |
| global.gocardless.clientId | string | `nil` | GoCardless client ID |
| global.gocardless.clientSecret | string | `nil` | GoCardless client secret |
| global.gocardless.proxy | string | `nil` | GoCardless API proxy URL |

### MCP

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.mcp.enabled | bool | `false` | Enable MCP (Model Context Protocol) integration |
| global.mcp.clientId | string | `nil` | Mistral agent ID used by the AI assistant (exported to the api as `MISTRAL_AGENT_ID`). Same value as the lago-mcp-server chart's `config.mistral.agentID` |
| global.mcp.clientSecret | string | `nil` | Mistral API key used by the AI assistant (exported to the api as `MISTRAL_API_KEY`). Same value as the lago-mcp-server chart's `config.mistral.apiKey` |
| global.mcp.endpoint | string | `nil` | MCP endpoint URL |

### Data

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.data.enabled | bool | `false` | Enable Lago Data analytics |
| global.data.token | string | `nil` | Lago Data API token |
| global.data.endpoint | string | `nil` | Lago Data API endpoint |

### Streaming Ingestion

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.streaming_ingestion.enabled | bool | `false` | Enable streaming ingestion (ClickHouse + Kafka) |
| global.streaming_ingestion.productEventsProcessor | bool | `false` | Run `product-events-processor-worker` and put the product events topics in the streaming ConfigMap. lago-api produces to `productEventsRaw` as soon as it is there |
| global.streaming_ingestion.productChargedInAdvanceConsumer | bool | `false` | Run `product-charged-in-advance-consumer-worker` and put `productEventsChargedInAdvance` in the streaming ConfigMap. To turn the product events off, keep this on until the lag of `lago_product_events_charged_in_advance_consumer` is 0 |
| global.streaming_ingestion.walletAlertsConsumer | bool | `false` | Run `wallet-alerts-consumer-worker` and put `walletAlerts` in the streaming ConfigMap. lago-api produces to the topic as soon as it is there. To turn it off without a loss, use two upgrades. First, with this still true, set `wallet-alerts-consumer-worker.annotations` to `helm.sh/resource-policy: keep` (and `argocd.argoproj.io/sync-options: Prune=false` with Argo CD) and `wallet-alerts-consumer-worker.extraEnv.LAGO_KAFKA_WALLET_ALERTS_TOPIC` to the topic name (`kafka.topics.walletAlerts`, `wallet_alerts` when blank), and upgrade. Then set this to false, upgrade, restart the other Lago pods, wait until the lag of `lago_wallet_alerts_consumer` is 0, and delete the kept Deployment |
| global.streaming_ingestion.walletRefreshConsumer | bool | `false` | Run `wallet-refresh-consumer-worker` and put `realtimeUsageTriggers` in the streaming ConfigMap |
| global.streaming_ingestion.usageAlertsConsumer | bool | `false` | Run `usage-alerts-consumer-worker` and put `realtimeUsageTriggers` in the streaming ConfigMap |
| global.streaming_ingestion.usageAttributionConsumer | bool | `false` | Run `usage-attribution-consumer-worker` and put `usageAttributionValues` in the streaming ConfigMap |
| global.streaming_ingestion.configmap | string | `""` | Name of an existing ConfigMap for streaming config |
| global.streaming_ingestion.secret | string | `""` | Name of an existing Secret for streaming credentials |

### Streaming Ingestion / ClickHouse

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.streaming_ingestion.clickhouse.username | string | `""` | ClickHouse username (not required when using an external secret) |
| global.streaming_ingestion.clickhouse.password | string | `""` | ClickHouse password (not required when using an external secret) |
| global.streaming_ingestion.clickhouse.port | int | `9000` | ClickHouse native protocol port |
| global.streaming_ingestion.clickhouse.address | string | `"clickhouse"` | ClickHouse server address |
| global.streaming_ingestion.clickhouse.tls | bool | `false` | Enable TLS for ClickHouse connections |
| global.streaming_ingestion.clickhouse.database | string | `"default"` | ClickHouse database name |
| global.streaming_ingestion.clickhouse.migrationsEnabled | bool | `true` | Enable in-Rails ClickHouse migrations (`LAGO_CLICKHOUSE_MIGRATIONS_ENABLED`). Set to `false` when ClickHouse schema is managed out-of-band (dedicated migration job, dbt, or a CI pipeline). Default `true` for back-compat with earlier chart versions that hardcoded it. |
| global.streaming_ingestion.clickhouse.hostReadOnly | string | `""` | ClickHouse read-replica hostname, published as `LAGO_CLICKHOUSE_HOST_READ_ONLY` in the streaming ConfigMap when set. The umbrella lago chart's `analytics-worker` alias reads this key via `optional: true` extraEnv to override `LAGO_CLICKHOUSE_HOST` on that Deployment only. Username + password are NOT split — CH Cloud data warehouses share a user directory across all their compute services, so the primary `LAGO_CLICKHOUSE_USERNAME` / `LAGO_CLICKHOUSE_PASSWORD` mounted via `envFrom` authenticate against the replica too. Empty string = no extra key is written. |

### Streaming Ingestion / Kafka

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.streaming_ingestion.kafka.username | string | `""` | Kafka username (not required when using an external secret) |
| global.streaming_ingestion.kafka.password | string | `""` | Kafka password (not required when using an external secret) |
| global.streaming_ingestion.kafka.tls | bool | `false` | Enable TLS for Kafka connections |
| global.streaming_ingestion.kafka.saslMechanisms | string | `nil` | Kafka SASL mechanism (`SCRAM-SHA-512`, `SCRAM-SHA-256`) |
| global.streaming_ingestion.kafka.securityProtocol | string | `nil` | Kafka Security Protocol (`SASL_SSL`) |
| global.streaming_ingestion.kafka.consumerGroup | string | `"events_consumer"` | Kafka consumer group name for the Rails events consumer (`LAGO_KAFKA_CONSUMER_GROUP`). Published in the streaming ConfigMap. Sub-charts that need a distinct group (e.g. the Go events-processor) flip their own `useKafkaConsumerGroupEventsProcessor` flag and read `consumerGroupEventsProcessor` (below) from the same ConfigMap instead. |
| global.streaming_ingestion.kafka.consumerGroupEventsProcessor | string | `""` | Kafka consumer group for the Go events-processor worker, published as `LAGO_KAFKA_CONSUMER_GROUP_EVENTS_PROCESSOR` in the streaming ConfigMap when set. The `lago-events-processor-worker` subchart's `useKafkaConsumerGroupEventsProcessor` flag (defaulted on by the umbrella lago chart) redirects that worker's `LAGO_KAFKA_CONSUMER_GROUP` env at this key, so the processor consumes in parallel with the Rails events consumer instead of competing on the same group. Empty string = no extra key is written. |
| global.streaming_ingestion.kafka.clickhouseConsumerGroup | string | `""` | Kafka consumer group for the ClickHouse Kafka engine (`LAGO_KAFKA_CLICKHOUSE_CONSUMER_GROUP`). Only relevant when ClickHouse ingests directly from Kafka via its Kafka table engine (staging/dev). Leave empty in production stacks that rely on ClickPipes / dedicated processor workers — the `LAGO_KAFKA_CLICKHOUSE_CONSUMER_GROUP` env var is omitted from the streaming ConfigMap when this value is empty. |
| global.streaming_ingestion.kafka.bootstrapServers | list | `[]` | List of Kafka bootstrap servers |
| global.streaming_ingestion.kafka.topics.eventsRaw | string | `""` | Kafka topic for raw events. Blank uses `events_raw` |
| global.streaming_ingestion.kafka.topics.productEventsRaw | string | `""` | Kafka topic for raw product events. In the ConfigMap only with `global.streaming_ingestion.productEventsProcessor`. Blank uses `product_events_raw` |
| global.streaming_ingestion.kafka.topics.walletAlerts | string | `""` | Kafka topic for wallet alerts evaluation. In the ConfigMap only with `global.streaming_ingestion.walletAlertsConsumer`. Blank uses `wallet_alerts` |
| global.streaming_ingestion.kafka.topics.activityLogs | string | `""` | Kafka topic for activity logs. Blank uses `activity_logs` |
| global.streaming_ingestion.kafka.topics.apiLogs | string | `""` | Kafka topic for API logs. Blank uses `api_logs` |
| global.streaming_ingestion.kafka.topics.securityLogs | string | `""` | Kafka topic for security logs. Blank uses `security_logs` |
| global.streaming_ingestion.kafka.topics.unprocessedEvents | string | `"unprocessed_events"` | Kafka topic for unprocessed events (dead-letter for pre-enrichment failures). lago-api fixes this name in `karafka.rb`, so the chart puts it in no ConfigMap |
| global.streaming_ingestion.kafka.topics.eventsEnriched | string | `""` | Kafka topic for enriched events. Blank uses `events_enriched` |
| global.streaming_ingestion.kafka.topics.eventsEnrichedExpanded | string | `""` | Kafka topic for expanded enriched events. Blank uses `events_enriched_expanded` |
| global.streaming_ingestion.kafka.topics.eventsDeadLetter | string | `""` | Kafka topic for dead-letter events. Blank uses `events_dead_letter` |
| global.streaming_ingestion.kafka.topics.eventsChargedInAdvance | string | `""` | Kafka topic for charged-in-advance events. Blank uses `events_charged_in_advance` |
| global.streaming_ingestion.kafka.topics.usageAttributionValues | string | `""` | Kafka topic for usage attribution values. In the ConfigMap only with `global.streaming_ingestion.usageAttributionConsumer`. Blank uses `usage_attribution_values` |
| global.streaming_ingestion.kafka.topics.productEventsEnriched | string | `""` | Kafka topic for enriched product events. In the ConfigMap only with `global.streaming_ingestion.productEventsProcessor`. Blank uses `product_events_enriched` |
| global.streaming_ingestion.kafka.topics.productEventsDeadLetter | string | `""` | Kafka topic for dead-letter product events. In the ConfigMap only with `global.streaming_ingestion.productEventsProcessor`. Blank uses `product_events_dead_letter` |
| global.streaming_ingestion.kafka.topics.productEventsChargedInAdvance | string | `""` | Kafka topic for product events charged in advance. In the ConfigMap only with `global.streaming_ingestion.productChargedInAdvanceConsumer`. Blank uses `product_events_charged_in_advance` |
| global.streaming_ingestion.kafka.topics.realtimeUsageTriggers | string | `""` | Kafka topic for realtime usage triggers. In the ConfigMap only with `global.streaming_ingestion.walletRefreshConsumer` or `usageAlertsConsumer`. Blank uses `realtime_usage_triggers` |

### ConfigMap

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| configmap.create | bool | `true` | Create the ConfigMap (set to false when using an externally managed ConfigMap) |
| configmap.name | string | `""` | Override the ConfigMap name (generated from fullname if not set) |
| configmap.labels | object | `{}` | Additional labels for the ConfigMap |
| configmap.annotations | object | `{}` | Additional annotations for the ConfigMap |

### Secret

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| secret.create | bool | `true` | Create the Secret for sensitive configuration |
| secret.name | string | `""` | Override the Secret name (generated from fullname if not set) |
| secret.labels | object | `{}` | Additional labels for the Secret |
| secret.annotations | object | `{}` | Additional annotations for the Secret |

### Streaming ConfigMap

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| configmapStreaming.name | string | `""` | Override the streaming ConfigMap name (generated from fullname if not set) |
| configmapStreaming.labels | object | `{}` | Additional labels for the streaming ConfigMap |
| configmapStreaming.annotations | object | `{}` | Additional annotations for the streaming ConfigMap |

### Streaming Secret

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| secretStreaming.create | bool | `true` | Create the streaming Secret for sensitive streaming credentials |
| secretStreaming.name | string | `""` | Override the streaming Secret name (generated from fullname if not set) |
| secretStreaming.labels | object | `{}` | Additional labels for the streaming Secret |
| secretStreaming.annotations | object | `{}` | Additional annotations for the streaming Secret |

----------------------------------------------
Autogenerated from chart metadata using [helm-docs v1.14.2](https://github.com/norwoodj/helm-docs/releases/v1.14.2)

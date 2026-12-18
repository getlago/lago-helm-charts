# Upgrading

Read the section of each version between your release and the target release.

## Next release

### What changes

With `global.streaming_ingestion.usageAlertsConsumer: true`, the streaming ConfigMap also sets
`LAGO_KAFKA_REALTIME_CONTRACT_USAGE_TRIGGERS_TOPIC` (`kafka.topics.realtimeContractUsageTriggers`,
`realtime_contract_usage_triggers` when blank). `usage-alerts-consumer-worker` then also runs the
contract alerts of the usage alerts group, from lago-api after v1.58.0. An older lago-api ignores
the env.

### Before you upgrade

If `usageAlertsConsumer` is on:

1. Create the topic. `createTopics` is a `pre-install` hook, so it does not run on an upgrade.
   The contract alerts run in their own Karafka subscription group, so a missing topic does not
   hold back the subscription alerts.
2. If `usage-alerts-consumer-worker.extraEnv` sets `LAGO_KAFKA_REALTIME_CONTRACT_USAGE_TRIGGERS_TOPIC`,
   remove it. If your topic is not `realtime_contract_usage_triggers`, set
   `kafka.topics.realtimeContractUsageTriggers`.

## 2.2.0

This version changes only the streaming ingestion (`global.streaming_ingestion.enabled: true`).
Without streaming ingestion, the render is the same as 2.1.4.

### What changes

Before 2.2.0, `events-consumer-worker` ran every Karafka consumer group that lago-api
draws. lago-api draws a group when the topic env of that group is set. In 2.2.0, each pod
runs one group. `events-consumer-worker` runs only `lago_events_charged_in_advance_consumer`.
Each other group has its own worker and its own switch in `global.streaming_ingestion`:

| Switch | Worker | Karafka group | Topic key |
|---|---|---|---|
| (always on) | `events-consumer-worker` | `lago_events_charged_in_advance_consumer` | `eventsChargedInAdvance` |
| `productEventsProcessor` | `product-events-processor-worker` | (not Karafka) | `productEventsRaw`, `productEventsEnriched`, `productEventsDeadLetter` |
| `productChargedInAdvanceConsumer` (new) | `product-charged-in-advance-consumer-worker` (new) | `lago_product_events_charged_in_advance_consumer` | `productEventsChargedInAdvance` |
| `walletAlertsConsumer` (new) | `wallet-alerts-consumer-worker` (new) | `lago_wallet_alerts_consumer` | `walletAlerts` |
| `walletRefreshConsumer` | `wallet-refresh-consumer-worker` | `lago_wallet_refresh_triggers_consumer` | `realtimeUsageTriggers` |
| `usageAlertsConsumer` (new) | `usage-alerts-consumer-worker` (new) | `lago_usage_alerts_consumer` | `realtimeUsageTriggers` |
| `usageAttributionConsumer` (new) | `usage-attribution-consumer-worker` (new) | `lago_usage_attribution_values_consumer` | `usageAttributionValues` |

The switch deploys the worker and puts its topic in the streaming ConfigMap. All the topic
keys are under `global.streaming_ingestion.kafka.topics`.

A blank topic key now uses the key in snake case as the topic name. For example,
`walletAlerts` becomes `wallet_alerts`. These are the same names as the 2.1.4 defaults, and
`realtime_usage_triggers` is the name that 2.1.4 set on `wallet-refresh-consumer-worker`.
A topic name that you set does not change. The standalone `lago-rails`, `lago-pdf` and
`lago-events-processor-worker` charts keep `securityLogs` as the security logs topic.

The product events topics are in the streaming ConfigMap only with `productEventsProcessor`.
In 2.1.4 they were always there, so lago-api produced to `productEventsRaw` with no
processor to read it.

### Before you upgrade

Do the steps that apply to your values. The render fails for steps 1 and 2 until you do
them. It does not fail for step 3.

1. If `events-consumer-worker.extraEnv` sets `LAGO_KAFKA_USAGE_ATTRIBUTION_VALUES_TOPIC`,
   remove it and set `usageAttributionConsumer: true`. If your topic is not
   `usage_attribution_values`, set `kafka.topics.usageAttributionValues`.
2. If you set an optional topic key, set its switch. For example, `productEventsChargedInAdvance`
   requires `productChargedInAdvanceConsumer: true`. The error names the switch.
3. If you turned on another Karafka group with an env in `events-consumer-worker.extraEnv`
   (for example `LAGO_REALTIME_USAGE_ALERTS_ENABLED` or `LAGO_KAFKA_REALTIME_USAGE_TRIGGERS_TOPIC`),
   the pod no longer runs it. Set the switch of that group and remove the env.
4. Give the new workers resources and replicas, as for the other workers.
5. Create the topic of each switch that you turn on. `createTopics` is a `pre-install` hook,
   so it does not run on an upgrade.

Example: a 2.1.4 release with usage attribution and product events charged in advance.

```yaml
# 2.1.4
global:
  streaming_ingestion:
    enabled: true
    productEventsProcessor: true
    kafka:
      topics:
        productEventsChargedInAdvance: product_events_charged_in_advance
events-consumer-worker:
  extraEnv:
    LAGO_KAFKA_USAGE_ATTRIBUTION_VALUES_TOPIC: usage_attribution_values
```

```yaml
# 2.2.0
global:
  streaming_ingestion:
    enabled: true
    productEventsProcessor: true
    productChargedInAdvanceConsumer: true
    usageAttributionConsumer: true
```

### During the upgrade

The consumer groups keep their names, so the new workers continue from the committed
offsets. While the old `events-consumer-worker` pods stop, the old and the new pods share
each group.

To turn a consumer off later, keep its switch on until the lag of its group is 0. The
comment of each switch in `charts/lago/values.yaml` gives the steps.

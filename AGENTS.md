# lago-helm-charts — guide for agents

Helm charts for Lago and its data plane. This file is for any coding agent.
`CLAUDE.md` imports it.

- Base branch: `main`. Open PRs against `main`.
- Do not change `version:` in a `Chart.yaml` (see [Versioning](#versioning)).
- Recipes: [Sidekiq worker](#add-a-sidekiq-worker),
  [Redpanda consumer](#add-a-redpanda-kafka-consumer),
  [topic](#add-a-kafka-topic), [producer](#add-a-kafka-producer).

## How the umbrella chart works

`charts/lago` is the umbrella chart. Most Lago pods are one subchart that
`charts/lago/Chart.yaml` lists many times under different aliases:

| Subchart | Used for | Example aliases |
| --- | --- | --- |
| `lago-rails` | every lago-api pod: API, Sidekiq workers, Karafka consumers | `api`, `worker`, `billing-worker`, `wallet-alerts-consumer-worker` |
| `lago-events-processor-worker` | the Go events processor, one Deployment per pipeline | `events-processor-worker`, `product-events-processor-worker` |
| `lago-config` | the shared ConfigMaps and Secrets, including the streaming ConfigMap | `config` |

Three facts drive every recipe below:

1. **A subchart sees only its own values and `global`.** A switch that more
   than one subchart reads (the worker, the shared ConfigMap, the validations)
   must be under `global`.
2. **An alias is turned on by its `condition:`** in `charts/lago/Chart.yaml`,
   and configured by the top-level key with the alias name in
   `charts/lago/values.yaml`.
3. **Every `lago-rails` pod loads the whole streaming ConfigMap** when
   `global.streaming_ingestion.enabled` is true
   (`charts/lago-rails/templates/deployment.yaml`, `envFrom`). lago-api
   produces to a topic as soon as its env var is set. So an optional topic
   must be in the ConfigMap **only** when the pod that consumes it runs.
   Otherwise messages pile up with no reader.

4. **Some `global` keys are copied into several `values.yaml` files.** The
   streaming topic keys are in `charts/lago`, `charts/lago-config`,
   `charts/lago-rails`, `charts/lago-events-processor-worker` and
   `charts/lago-pdf`. The streaming switches are in `charts/lago` and
   `charts/lago-config`. Only the `lago-config` copy is read by a template.
   The others keep each subchart's README and standalone defaults complete.
   Rule: when you add a streaming key under `global`, add it to every
   `values.yaml` that has the key next to it. Find them with `grep`, for
   example `grep -ln 'walletAlerts:' charts/*/values.yaml`. A new Sidekiq
   queue switch goes only in `charts/lago/values.yaml`, like `aiAgent`.

The chart starts what lago-api and the events processor already do. Before
you add a worker, a consumer or a topic, find the matching code in
getlago/lago-api (or getlago/lago, `events-processor/`). The recipes name the
file to look for. If the code does not exist, stop: the chart cannot add the
feature.

## Add a Sidekiq worker

A Sidekiq worker is a `lago-rails` alias that runs one queue. In this example
the queue is `payments`. Use your queue name in place of `payments`, and
`Payments` in titles.

**lago-api must already have:**

- `scripts/start.payments.worker.sh`, which runs
  `bundle exec sidekiq -C config/sidekiq/sidekiq_payments.yml`.
- `config/sidekiq/sidekiq_payments.yml`.
- The enqueue flag, if the queue has one: jobs that read
  `ENV["SIDEKIQ_PAYMENTS"]` to pick the queue
  (`git grep SIDEKIQ_PAYMENTS app/`).

**Steps:**

1. `charts/lago/values.yaml`: add the switch under `global.sidekiq.queues`,
   after the last boolean queue and before `dedicated:`, off by default,
   with a `# --` comment and `# @section -- Sidekiq`:

   ```yaml
   global:
     sidekiq:
       queues:
         # -- Enable the payments worker (isolates the `payments` Sidekiq queue
         # on a separate deployment)
         # @section -- Sidekiq
         payments: false
   ```

2. `charts/lago/Chart.yaml`: add the alias after the last Sidekiq worker
   alias. Copy the `version:` of the other entries exactly:

   ```yaml
     - name: lago-rails
       alias: payments-worker
       version: <same as the other entries>
       repository: "file://../lago-rails"
       condition: global.sidekiq.queues.payments
   ```

3. `charts/lago/values.yaml`: add a top-level `payments-worker:` block,
   after the last `*-worker:` block of a Sidekiq queue. Copy the
   `ai-agent-worker:` block, then change the name, the `@section` and the
   command:

   ```yaml
   # -- Payments worker subchart overrides (lago-rails, conditional on `global.sidekiq.queues.payments`)
   # @default -- See child values
   # @section -- Payments Worker
   payments-worker:
     nameOverride: lago-payments-worker
     config:
       enabled: false
       nameOverride: lago-config
     livenessProbe:
       enabled: false
     readinessProbe:
       enabled: false
     service:
       enabled: false
     container:
       command: ["./scripts/start.payments.worker.sh"]
       ports: []
   ```

   This snippet is shortened. Copy the full `ai-agent-worker:` block: it has
   a `# --` comment and an `# @section -- …` line above each key, and
   `helm-docs` builds the README from them.

4. **Only if lago-api reads an enqueue flag:**
   `charts/lago-rails/templates/deployment.yaml`, next to the other
   `SIDEKIQ_*` variables. Every rails pod needs the flag, not only the
   worker: the API and the other workers enqueue the jobs. Read the switch
   with `dig`: `lago-rails` then renders alone, with no new key in
   `charts/lago-rails/values.yaml`. Like `SIDEKIQ_BILLING`, the variable is
   always set: `"true"` or `"false"`:

   ```yaml
               - name: SIDEKIQ_PAYMENTS
                 value: {{ dig "sidekiq" "queues" "payments" false .Values.global | quote }}
   ```

5. `charts/lago/tests/payments_worker_test.yaml`: copy
   `ai_agent_worker_test.yaml`. The template path of an alias is
   `charts/<alias>/templates/deployment.yaml`
   (here `charts/payments-worker/templates/deployment.yaml`). Test that:
   - the worker does not render by default. helm-unittest refuses a test
     whose only template is in a disabled subchart, so copy the
     "renders nothing by default" test of
     `wallet_alerts_consumer_worker_test.yaml` (it adds the `api` template and
     a `documentSelector` with `skipEmptyTemplates`);
   - with the switch on, it renders and runs the start script;
   - if you did step 4, `SIDEKIQ_PAYMENTS` is `"true"` on the `api`
     Deployment with the switch on, and `"false"` with it off.

6. Run the [checks](#checks).

## Add a Redpanda (Kafka) consumer

A consumer is a `lago-rails` alias that runs one Karafka consumer group. In
this example the group is `lago_wallet_alerts_consumer`, the switch is
`walletAlertsConsumer` and the topic key is `walletAlerts`.

**lago-api must already have,** in `karafka.rb`:

```ruby
if ENV["LAGO_KAFKA_WALLET_ALERTS_TOPIC"].present?
  consumer_group :lago_wallet_alerts_consumer do
    topic ENV["LAGO_KAFKA_WALLET_ALERTS_TOPIC"] do
```

Note the group name and the topic env var: the chart must use them exactly.
Karafka refuses to boot with a group it does not know, so a wrong name makes
the pod crash-loop. If the group has another condition (for example
`lago_usage_alerts_consumer` also needs `LAGO_REALTIME_USAGE_ALERTS_ENABLED`),
set it in the worker's `extraEnv` (see `usage-alerts-consumer-worker`).

**Steps:**

1. `charts/lago/values.yaml`: add the switch under
   `global.streaming_ingestion`, after the last consumer switch, off by
   default. Say which worker it runs and which topic it puts in the
   ConfigMap. Also add it to `charts/lago-config/values.yaml` (fact 4):

   ```yaml
   global:
     streaming_ingestion:
       # -- Run `wallet-alerts-consumer-worker` and put `walletAlerts` in the streaming ConfigMap
       # @section -- Streaming Ingestion
       walletAlertsConsumer: false
   ```

2. `charts/lago/Chart.yaml`: add the alias after the last consumer alias,
   with the switch as its condition:

   ```yaml
     - name: lago-rails
       alias: wallet-alerts-consumer-worker
       version: <same as the other entries>
       repository: "file://../lago-rails"
       condition: global.streaming_ingestion.walletAlertsConsumer
   ```

3. `charts/lago/values.yaml`: add the top-level block. Copy
   `wallet-alerts-consumer-worker:` and change the name and the group. The
   command pins the pod to **one** group:

   ```yaml
     container:
       command: ["bundle", "exec", "karafka", "server", "--include_consumer_groups", "lago_wallet_alerts_consumer"]
       ports: []
   ```

4. Add the topic, gated by the switch: follow [Add a Kafka topic](#add-a-kafka-topic),
   "optional topic".

5. `charts/lago/templates/validations.yaml`: add the switch to the guard that
   requires `global.streaming_ingestion.enabled` (the `or $s.walletRefreshConsumer
   $s.walletAlertsConsumer …` list). The worker reads its Kafka settings from
   the streaming ConfigMap, which exists only when streaming is on.

6. Tests:
   - `charts/lago/tests/<name>_consumer_worker_test.yaml`: copy
     `wallet_alerts_consumer_worker_test.yaml`. Nothing renders by default.
     With the switch on, there is one Deployment, the command is pinned to
     the group, and `envFrom` has the streaming ConfigMap.
   - `charts/lago/tests/validations_test.yaml`: the switch without
     `streaming_ingestion.enabled` fails.
   - The topic tests listed in [Add a Kafka topic](#add-a-kafka-topic).

7. Run the [checks](#checks).

## Add a Kafka topic

All topic names are under `global.streaming_ingestion.kafka.topics`. One
helper, `lago-config.streaming.topics` in
`charts/lago-config/templates/_helpers.tpl`, maps each env var to its topic.
The streaming ConfigMap and both topic jobs (`create-topic-job.yaml`,
`delete-topic-job.yaml`) read that helper, so a topic you add there reaches
all three. A blank key uses the key in snake_case: `walletAlerts` becomes
`wallet_alerts`.

**Find the env var first:** the exact name that lago-api or the events
processor reads (`git grep 'LAGO_KAFKA_.*_TOPIC'`).

**Decide: always on, or optional?**

- **Always on:** every streaming install has a producer and a reader for it
  (for example `eventsRaw`).
- **Optional:** only some installs run its consumer. Gate it with the
  consumer's switch. This is the safe default for a new topic (see fact 3 in
  [How the umbrella chart works](#how-the-umbrella-chart-works)).

**Steps:**

1. `charts/lago/values.yaml`, under `global.streaming_ingestion.kafka.topics`:
   add the key, blank by default. For an optional topic, name the switch:

   ```yaml
           # -- Kafka topic for wallet alerts evaluation. In the ConfigMap only with
           # `global.streaming_ingestion.walletAlertsConsumer`. Blank uses `wallet_alerts`
           # @section -- Streaming Ingestion / Kafka
           walletAlerts: ""
   ```

   Add the key to every other `values.yaml` that has the topic keys
   (fact 4): today `lago-config`, `lago-rails`,
   `lago-events-processor-worker` and `lago-pdf`.

2. `charts/lago-config/templates/_helpers.tpl`, in
   `lago-config.streaming.topics`:
   - **Always on:** add `"LAGO_KAFKA_<NAME>_TOPIC" "<key>"` to the `$keys`
     dict at the top.
   - **Optional:** add a block under its switch, and add the key to
     `$switches`, so a topic set without its switch fails the render:

     ```
     {{- if $s.walletAlertsConsumer }}
     {{- $_ := set $keys "LAGO_KAFKA_WALLET_ALERTS_TOPIC" "walletAlerts" }}
     {{- end }}
     ```

     ```
       "walletAlerts" "walletAlertsConsumer"
     ```

3. The create-topics Job is a `pre-install` hook: on an existing release it
   does not run again, so it does not create the new topic. Say in the PR
   (and in the key's `# --` comment, like `walletAlerts`) that existing
   installs must create the topic by hand before they turn the switch on.

4. Tests, in `charts/lago-config/tests/streaming_configmap_data_test.yaml`:
   - With streaming on (and the switch on, for an optional topic), the
     ConfigMap has the env var with the snake_case default.
   - A set key overrides the default.
   - Optional topic: with the switch off, the env var is absent, and a set key
     fails the render.

   In `charts/lago/tests/topic_jobs_test.yaml`, check that the create job
   lists the topic.

5. Run the [checks](#checks).

## Add a Kafka producer

A producer writes to a topic. Find which kind it is.

**lago-api produces** (a service that reads `ENV["LAGO_KAFKA_<NAME>_TOPIC"]`):
the chart has no pod to add. Every rails pod already loads the streaming
ConfigMap. Add the topic with [Add a Kafka topic](#add-a-kafka-topic), and
gate it with the switch of its consumer. lago-api starts to produce when the
env var appears.

**A new events processor pipeline** (the Go processor, selected by
`LAGO_EVENTS_PROCESSOR_PIPELINE`): add a `lago-events-processor-worker`
alias. In this example the pipeline is `product_events`.

1. `charts/lago/values.yaml`: add a switch under `global.streaming_ingestion`
   (`productEventsProcessor: false`).
2. `charts/lago/Chart.yaml`:

   ```yaml
     - name: lago-events-processor-worker
       alias: product-events-processor-worker
       version: <same as the other entries>
       repository: "file://../lago-events-processor-worker"
       condition: global.streaming_ingestion.productEventsProcessor
   ```

3. `charts/lago/values.yaml`: add the top-level block. Copy
   `product-events-processor-worker:` and select the pipeline in `extraEnv`:

   ```yaml
   product-events-processor-worker:
     nameOverride: lago-product-events-processor-worker
     config:
       enabled: false
       nameOverride: lago-config
     extraEnv:
       LAGO_EVENTS_PROCESSOR_PIPELINE: product_events
   ```

4. Add every topic the pipeline reads or writes, gated by the switch
   ([Add a Kafka topic](#add-a-kafka-topic)). If a topic it writes has its own
   consumer, that topic follows the consumer's switch instead.
5. Add the switch to the `global.streaming_ingestion.enabled` guard in
   `charts/lago/templates/validations.yaml`.
6. Tests: copy `charts/lago/tests/product_events_processor_worker_test.yaml`.
7. Run the [checks](#checks).

## Checks

Run all of these before you open a PR. CI runs only the lint and the unit
tests, and nothing checks that the READMEs are current.

```sh
helm dependency update charts/lago     # after a Chart.yaml change: rewrites Chart.lock
task lint                              # ct lint on the changed charts
task test:unit                         # helm-unittest (untt) on the charts in tasks.test:unit.deps
task docs:lago                         # helm-docs: run docs:<chart> for every chart whose values.yaml you changed
```

- Commit `charts/lago/Chart.lock`. `task lint` and `task test:unit` also run
  `helm dependency update`, so the lock file can change even when you did not
  touch `Chart.yaml`.
- Commit each README as `task docs:<chart>` generates it. The READMEs are
  regenerated with every chart change, so the diff should show only your
  keys. If it shows more, a README was stale: say so in the PR.

Then render the umbrella chart with your switch on, and read the result.
Replace `<your switch>` with the key you added
(`global.sidekiq.queues.payments`, `global.streaming_ingestion.walletAlertsConsumer`, …):

```sh
helm template t charts/lago -f charts/lago/ci/e2e-values.yaml \
  --set global.streaming_ingestion.enabled=true \
  --set 'global.streaming_ingestion.kafka.bootstrapServers={kafka:9092}' \
  --set createTopics.enabled=true \
  --set <your switch>=true
```

Check the new Deployment (command, env), the streaming ConfigMap (topic env
var and name) and the create-topics Job (topic list).

## Repo layout

- `charts/<name>/`: one chart per directory.
- `.github/scripts/release.sh`: the release (bump, package, publish OCI to
  GHCR, upload tarballs, update the gh-pages index). Run by
  `.github/workflows/chart-release.yml`.
- `scripts/oci-push-all.sh`: the manual OCI push. It has its own chart list:
  keep it in sync with `release.sh`.
- `Taskfile.yaml`: `task lint`, `task test:unit`, `task render`,
  `task test:e2e`, `task docs:<chart>`.
- `tests-common/<deployment|cronjob>/common_patterns_test.yaml`: shared
  `helm-unittest` fixtures, copied into each chart at test time.
- `tools/{ct,chart_schema,lintconf}.yaml`: `chart-testing` config.

## Chart conventions

The reference chart is `charts/lago-data-rev-rec/`. When in doubt, copy its
style.

- **`values.yaml` shape:** the primary resource's attributes at the root
  (`image`, `annotations`, `labels`, `replicaCount`, …). A subordinate
  resource under its own key (for example `submitter:`), with everything
  that only it uses.
- **Runtime config is named `config:`**, with sub-keys and an `extraConfig:`
  map for free-form additions.
- **`serviceAccount:`** has `create`, `automount`, `annotations`, `name`, and a
  `serviceaccount.yaml` gated on `.Values.serviceAccount.create`.
- **Template file names:** the primary resource is `<kind>.yaml`
  (`deployment.yaml`, `cronjob.yaml`). A subordinate resource has a prefix
  (`submitter-job.yaml`, `migrate-job.yaml`). `rbac.yaml` for Role and
  RoleBinding.
- **Config keys are inline in templates**, with `required` for mandatory
  values and `| default` for optional ones. Do not move config blocks into
  `_helpers.tpl`.
- **No ArgoCD annotations in templates.** The caller sets them through values.
- **Labels and annotations:** template labels first, then `.Values.labels`.
  Annotations come only from values, gated with `with`.
- **Helper names:** `<chart>.fullname`, `<chart>.labels`,
  `<chart>.selectorLabels`, `<chart>.serviceAccountName`.

## Versioning

All charts share one `version`. `charts/lago/Chart.yaml` is the source of
truth: the release script reads it and replaces that exact string in every
other `Chart.yaml`.

- Do not change `version:` in a feature PR. The release workflow bumps it in
  its own commit (`chore: bump chart versions to X.Y.Z`).
- A new alias in `charts/lago/Chart.yaml` copies the `version:` of the other
  entries.
- A new chart copies the umbrella's current `version:` exactly. A chart with
  another version is skipped by every later release.

## Add a new chart

Add the chart name in three places:

1. `.github/scripts/release.sh`: the `CHARTS=()` array.
2. `scripts/oci-push-all.sh`: the `CHARTS=()` array.
3. `Taskfile.yaml`: `vars.CHARTS.map` (the value is the primary template
   type: `deployment`, `cronjob` or `""`), and `tasks.test:unit.deps` if the
   chart has unit tests.

## Git and GitHub

- Base branch: `main`.
- Do not push or open a PR unless asked.
- Commit messages: a conventional prefix (`feat:`, `fix:`, `chore:`, …),
  short prose, no co-author line.
- This repo is public: do not name private repos, clusters or internal hosts
  in code, commits or PRs.

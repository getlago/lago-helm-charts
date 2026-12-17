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

Four facts drive every recipe below:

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
   Otherwise messages pile up with no reader. The pods do not restart when
   the ConfigMap changes: they keep the env they started with.
4. **Some `global` keys are copied into several `values.yaml` files.** The
   streaming topic keys are in `charts/lago`, `charts/lago-config`,
   `charts/lago-rails`, `charts/lago-events-processor-worker` and
   `charts/lago-pdf`. The streaming switches are in `charts/lago` and
   `charts/lago-config`. In an install of the umbrella chart, the
   `charts/lago` copy takes effect: it overrides the others. The other copies
   are the defaults of each subchart alone, and its README. Rule: when you add
   a streaming key under `global`, add it to every `values.yaml` that has the
   key next to it. Find them with `grep`, for example
   `grep -ln 'walletAlerts:' charts/*/values.yaml`. A new Sidekiq queue switch
   goes only in `charts/lago/values.yaml`, like `aiAgent`.

The chart starts what lago-api and the events processor already do. Before
you add a worker, a consumer or a topic, find the matching code in
getlago/lago-api (or getlago/lago, `events-processor/`). The recipes name the
file to look for. If the code does not exist, stop: the chart cannot add the
feature.

The code must be in a **released** Lago version, not only on `main`. The
lago-api pods and the events processor pods both run the image tag
`global.lago.version` (default: the chart's `appVersion`). A switch for code that the running image does not have makes
the pod crash-loop. Find the first release with the code
(`git tag --contains <commit>` in lago-api), and write it in the switch's
`# --` comment: "Requires Lago vX.Y.Z or later".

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
   with a `# --` comment and `# @section -- Sidekiq`. Only the dedicated
   worker reads this queue, so jobs still in it when the switch goes off have
   no worker. Say so in the comment:

   ```yaml
   global:
     sidekiq:
       queues:
         # -- Enable the payments worker (isolates the `payments` Sidekiq queue
         # on a separate deployment). Requires Lago vX.Y.Z or later. Before
         # you turn it off, wait until the `payments` queue is empty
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
this example the group is `lago_invoice_events_consumer`, the switch is
`invoiceEventsConsumer`, the alias is `invoice-events-consumer-worker` and
the topic key is `invoiceEvents`. Use your own names: the chart has no such
consumer. The blocks to copy are those of the existing
`wallet-alerts-consumer-worker`.

**lago-api must already have,** in `karafka.rb`, in a released version:

```ruby
if ENV["LAGO_KAFKA_INVOICE_EVENTS_TOPIC"].present?
  consumer_group :lago_invoice_events_consumer do
    topic ENV["LAGO_KAFKA_INVOICE_EVENTS_TOPIC"] do
```

Note the group name and the topic env var: the chart must use them exactly.
Karafka refuses to boot with a group it does not know, so a wrong name makes
the pod crash-loop. If the group has another condition (for example
`lago_usage_alerts_consumer` also needs `LAGO_REALTIME_USAGE_ALERTS_ENABLED`),
set it in the worker's `extraEnv` (see `usage-alerts-consumer-worker`).

**Steps:**

1. `charts/lago/values.yaml`: add the switch under
   `global.streaming_ingestion`, after the last consumer switch, off by
   default. Also add it to `charts/lago-config/values.yaml` (fact 4).
   The comment says which worker it runs and which topic it adds, the Lago
   version, and how to turn it off without a loss. Copy the turn-off text of
   `walletAlertsConsumer`. Why it has two upgrades: when the switch goes off,
   the worker is deleted at once, but the other pods keep the topic env until
   they restart (fact 3), and keep producing to a topic with no reader. So the
   operator first keeps the worker, in an upgrade with the switch still on:
   - Helm reads `helm.sh/resource-policy: keep` from the live Deployment. Set
     with the switch off, it never reaches the cluster, and Helm deletes the
     worker. Argo CD ignores it: it needs
     `argocd.argoproj.io/sync-options: Prune=false`.
   - The topic env must be pinned in `extraEnv`. Once the switch is off, the
     ConfigMap has no topic, and a kept pod that restarts without it
     crash-loops on its unknown group.

   `lago-rails` puts the worker's `annotations` on the Deployment, and its
   `extraEnv` overrides the ConfigMap.

   ```yaml
   global:
     streaming_ingestion:
       # -- Run `invoice-events-consumer-worker` and put `invoiceEvents` in the streaming ConfigMap.
       # Requires Lago vX.Y.Z or later. lago-api produces to the topic as soon as it is there.
       # To turn it off without a loss, use two upgrades. First, with this still true, set
       # `invoice-events-consumer-worker.annotations` to `helm.sh/resource-policy: keep` (and
       # `argocd.argoproj.io/sync-options: Prune=false` with Argo CD) and
       # `invoice-events-consumer-worker.extraEnv.LAGO_KAFKA_INVOICE_EVENTS_TOPIC` to the topic
       # name (`kafka.topics.invoiceEvents`, `invoice_events` when blank), and upgrade. Then set
       # this to false, upgrade, restart the other Lago pods, wait until the lag of
       # `lago_invoice_events_consumer` is 0, and delete the kept Deployment
       # @section -- Streaming Ingestion
       invoiceEventsConsumer: false
   ```

2. `charts/lago/Chart.yaml`: add the alias after the last consumer alias,
   with the switch as its condition:

   ```yaml
     - name: lago-rails
       alias: invoice-events-consumer-worker
       version: <same as the other entries>
       repository: "file://../lago-rails"
       condition: global.streaming_ingestion.invoiceEventsConsumer
   ```

3. `charts/lago/values.yaml`: add a top-level `invoice-events-consumer-worker:`
   block after the last consumer block. Copy the full
   `wallet-alerts-consumer-worker:` block, then change the name, the
   `@section` and the group. The command pins the pod to **one** group:

   ```yaml
     container:
       command: ["bundle", "exec", "karafka", "server", "--include_consumer_groups", "lago_invoice_events_consumer"]
       ports: []
   ```

4. Add the topic, gated by the switch: follow [Add a Kafka topic](#add-a-kafka-topic),
   "optional topic".

5. `charts/lago/templates/validations.yaml`: add the switch to the guard that
   requires `global.streaming_ingestion.enabled` (the `or $s.walletRefreshConsumer
   $s.walletAlertsConsumer …` list). The worker reads its Kafka settings from
   the streaming ConfigMap, which exists only when streaming is on.

6. Tests:
   - `charts/lago/tests/invoice_events_consumer_worker_test.yaml`: copy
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
all three. A blank key uses the key in snake_case: `invoiceEvents` becomes
`invoice_events`.

**Find the env var first:** the exact name that lago-api or the events
processor reads (`git grep 'LAGO_KAFKA_.*_TOPIC'`).

**Decide: always on, or optional?**

- **Always on:** every streaming install has a producer and a reader for it
  (for example `eventsRaw`).
- **Optional:** only some installs run its consumer. Gate it with the
  consumer's switch. This is the safe default for a new topic (see fact 3 in
  [How the umbrella chart works](#how-the-umbrella-chart-works)).
- **Read by more than one pod** (for example a consumer and a processor
  pipeline): gate it with `or` of their switches, like `realtimeUsageTriggers`
  (`if or $s.walletRefreshConsumer $s.usageAlertsConsumer`), and write
  `"walletRefreshConsumer or usageAlertsConsumer"`-style text in `$switches`.

**Steps:**

1. `charts/lago/values.yaml`, under `global.streaming_ingestion.kafka.topics`:
   add the key, blank by default. For an optional topic, name the switch, and
   say that an existing release must create the topic by hand (step 3):

   ```yaml
           # -- Kafka topic for invoice events. In the ConfigMap only with
           # `global.streaming_ingestion.invoiceEventsConsumer`. Blank uses `invoice_events`.
           # On an existing release, create the topic before you turn the switch on
           # @section -- Streaming Ingestion / Kafka
           invoiceEvents: ""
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
     {{- if $s.invoiceEventsConsumer }}
     {{- $_ := set $keys "LAGO_KAFKA_INVOICE_EVENTS_TOPIC" "invoiceEvents" }}
     {{- end }}
     ```

     ```
       "invoiceEvents" "invoiceEventsConsumer"
     ```

3. The create-topics Job is a `pre-install` hook. With plain Helm it runs
   only on the first install, so an existing release does not get the new
   topic. (Argo CD runs the hook on every sync.)
   - **Optional topic:** the topic must exist before the switch goes on. The
     comment from step 1 says so. The Job creates topics with
     `rpk topic create --partitions 3 <name>` (`charts/lago/scripts/create-topics.sh`):
     use the same command by hand.
   - **Always-on topic:** there is no switch, so the chart upgrade itself
     makes lago-api produce to it. Until the topic exists, every produce
     fails: the messages are lost, and an install without Sentry also returns
     the error to API callers. Add a step to the "Before you upgrade" section of
     the release in `UPGRADING.md`: create the topic before the upgrade.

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
alias. In this example the pipeline is `invoice_events`, the switch is
`invoiceEventsProcessor` and the alias is `invoice-events-processor-worker`.
Use your own names: the chart has no such pipeline. The block to copy is the
existing `product-events-processor-worker:`.

1. `charts/lago/values.yaml`: add the switch under
   `global.streaming_ingestion`, off by default
   (`invoiceEventsProcessor: false`), with the Lago version in its
   comment. Also add it to `charts/lago-config/values.yaml` (fact 4).
2. `charts/lago/Chart.yaml`, after the last `lago-events-processor-worker`
   alias:

   ```yaml
     - name: lago-events-processor-worker
       alias: invoice-events-processor-worker
       version: <same as the other entries>
       repository: "file://../lago-events-processor-worker"
       condition: global.streaming_ingestion.invoiceEventsProcessor
   ```

3. `charts/lago/values.yaml`: add a top-level
   `invoice-events-processor-worker:` block. Copy the full
   `product-events-processor-worker:` block, change the names, and select the
   pipeline in `extraEnv`:

   ```yaml
   invoice-events-processor-worker:
     nameOverride: lago-invoice-events-processor-worker
     config:
       enabled: false
       nameOverride: lago-config
     extraEnv:
       LAGO_EVENTS_PROCESSOR_PIPELINE: invoice_events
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
tests.

```sh
helm dependency update charts/lago     # after a Chart.yaml change: rewrites Chart.lock
task lint                              # ct lint on the changed charts
task test:unit                         # helm-unittest (untt) on the charts in tasks.test:unit.deps
task docs:lago                         # and docs:<chart> for each chart in: git diff --name-only | grep values.yaml
```

- After a `Chart.yaml` change, use `helm dependency update`, not `build`:
  `build` only reads `Chart.lock`, and fails when the lock no longer matches
  `Chart.yaml`. `task lint` runs `build` (through `ct`), so run the update
  first. `task test:unit` runs `update` itself.
- Commit `charts/lago/Chart.lock`.
- Commit each README as `task docs:<chart>` generates it. The release
  workflow regenerates every README in its version bump commit, so a README
  diff shows your keys. It can also reorder rows of the dependencies table
  that point to the same chart (several `lago-rails` aliases): that is
  helm-docs output, keep it. Do not edit a README by hand.

Then render the umbrella chart with your switch on, and read the result.
Replace `<your switch>` with the key you added
(`global.sidekiq.queues.payments`, `global.streaming_ingestion.invoiceEventsConsumer`, …).
Add one `--set` per switch if you added more than one, and render once with
them off: no new object must appear.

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
- **Container `command` / `args`:** both default to `[]`, never to null or an
  empty key, so the value type is known. Render each one in its own
  multi-line `with` block, so the image ENTRYPOINT and CMD run by default.
  Reference: `charts/lago-front/templates/deployment.yaml`. Exception: when
  one image serves several roles, the default command picks the role
  (lago-rails: API, worker, clock).
- **Changing a default that breaks running deployments** (a start command, a
  port, an image layout) takes two releases. First release: keep the old
  default, document the next one in the value's helm-docs comment, and print
  a warning from `NOTES.txt` while the old setting is in use. Helm shows only
  the top-level chart's NOTES, so a subchart warning lives in a named template
  that the umbrella's `NOTES.txt` also includes. Argo CD never shows NOTES, so
  add the same warning to the GitHub release notes. Next major release:
  change the default, and `fail` on a setting that no longer works.
  Reference: `lago-data-api.debianImageWarning` in
  `charts/lago-data-api/templates/_helpers.tpl`.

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
- Exception: `lago-data-agent` is not in the release (`CHARTS=()` in
  `release.sh`). It keeps its own `version:`, and this release does not
  publish it.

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
  short prose, no co-author line, no bullet lists in the body.
- This repo is public: do not name private repos, clusters or internal hosts
  in code, commits or PRs.

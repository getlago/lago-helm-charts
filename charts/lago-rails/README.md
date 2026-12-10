# lago-rails

![Version: 2.2.0](https://img.shields.io/badge/Version-2.2.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: v1.41.2](https://img.shields.io/badge/AppVersion-v1.41.2-informational?style=flat-square)

A Helm chart for Kubernetes

## Requirements

| Repository | Name | Version |
|------------|------|---------|
| file://../lago-config | config(lago-config) | 2.2.0 |

## Values

### Config

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| config | object | See [values.yaml](./values.yaml#L295) | Local lago-config subchart settings |
| config.enabled | bool | `true` | Deploy the lago-config subchart |
| config.nameOverride | string | `"lago-config"` | Override the config subchart release name |
| config.log.level | string | `"info"` | Log level (`debug`, `info`, `warn`, `error`) |
| config.log.stdout | bool | `true` | Log to stdout |
| config.database.pool | int | `nil` | Override the global database pool size for this instance |
| config.database.preparedStatement | bool | `nil` | Override `global.database.preparedStatement` for this instance |
| config.database.proxy | string | `nil` | Name of the secret key that provides `DATABASE_PROXY_URL`. Optional. When set, the pod is exposed to a pooler / RDS Proxy URL in addition to the (direct) `DATABASE_URL`. The app decides routing: `:writing` traffic goes through the pooler, `:direct` traffic bypasses it. Setting this also implies `DATABASE_PREPARED_STATEMENTS=false` (unless overridden here or globally) — RDS Proxy session-pins on prepared statements, so the two knobs must move together. Point at `database.proxy.uri` (or a custom key) in the lago-config secret. |
| config.otel.enabled | bool | `false` | Enable OpenTelemetry tracing |
| config.otel.endpoint | string | `nil` | OpenTelemetry collector endpoint |
| config.otel.serviceName | string | `nil` | OpenTelemetry service name |
| config.otel.tracesSamplerArg | string | `nil` | Traces sampler argument (e.g. sampling ratio) |
| config.otel.tracesSampler | string | `nil` | Traces sampler type (e.g. `parentbased_traceidratio`) |
| config.web.maxThreads | int | `nil` | Puma maximum threads |
| config.web.minThreads | int | `nil` | Puma minimum threads |
| config.web.concurrency | int | `nil` | Puma worker count (processes) |
| config.web.sidekiq | bool | `false` | Set to true when this instance runs Sidekiq instead of Puma |
| config.sidekiq.pro | bool | `false` | Enable Sidekiq Pro for this instance |
| config.sidekiq.maxDeadJobs | int | `1000000` | Maximum dead jobs to retain |
| config.sidekiq.concurrency | int | `5` | Sidekiq concurrency (threads per process) |
| config.configMap.name | string | `""` | Use an existing ConfigMap by name (bypasses generated configmap) |
| config.secret.name | string | `""` | Use an existing Secret by name (bypasses generated secret) |

### Container

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| container.name | string | `""` | Override the container name (defaults to chart fullname) |
| container.command | list | `["./scripts/start.api.sh"]` | Container entrypoint command |
| container.args | list | `[]` | Container command arguments |
| container.ports | list | `[{"containerPort":3000,"name":"http","protocol":"TCP"}]` | Container ports. Set to `[]` (in the parent chart) to disable, e.g. for workers/clock. Lists replace on merge, so an empty list from a parent value cleanly overrides. |

### Deployment

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| replicaCount | int | `1` | Number of replicas (ignored when autoscaling is enabled) |
| annotations | object | `{}` | Deployment metadata annotations (e.g. Stakater Reloader) |
| nameOverride | string | `""` | Override the chart name |
| fullnameOverride | string | `""` | Override the full release name |

### Image

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| image.repository | string | `"getlago/api"` | Container image repository |
| image.pullPolicy | string | `"IfNotPresent"` | Image pull policy |
| image.tag | string | `nil` | Override the image tag (defaults to Chart appVersion) |
| imagePullSecrets | list | `[]` | Image pull secrets for private registries |

### Service Account

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| serviceAccount.create | bool | `true` | Create a ServiceAccount |
| serviceAccount.automount | bool | `true` | Automount the ServiceAccount API credentials |
| serviceAccount.annotations | object | `{}` | Annotations to add to the ServiceAccount |
| serviceAccount.name | string | `""` | ServiceAccount name (generated from fullname if not set) |

### Pod

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| podAnnotations | object | `{}` | Additional pod annotations |
| podLabels | object | `{}` | Additional pod labels |
| podSecurityContext | object | `{}` | Pod-level security context |
| securityContext | object | `{}` | Container-level security context |
| extraEnv | object | `{}` | Extra environment variables (map format, deep-mergeable) |
| extraEnvFrom | list | `[]` (See [values.yaml]) | Extra envFrom sources |
| resources | object | `{}` | Resource requests and limits |
| livenessProbe | object | See [values.yaml](./values.yaml#L532) | Liveness probe configuration. Disable by setting `enabled: false` (e.g. for workers/clock). Full replacement (e.g. `exec` for workers) goes through `customLivenessProbe`. |
| customLivenessProbe | object | `{}` | Custom liveness probe. When set (non-empty), this ProbeSpec replaces the default `livenessProbe` above wholesale — useful for swapping `httpGet` for `exec` on workers without leaking the child's default. |
| readinessProbe | object | See [values.yaml](./values.yaml#L545) | Readiness probe configuration. Disable by setting `enabled: false` (e.g. for workers/clock). Full replacement goes through `customReadinessProbe`. |
| customReadinessProbe | object | `{}` | Custom readiness probe. When set (non-empty), this ProbeSpec replaces the default `readinessProbe`. |
| terminationGracePeriodSeconds | int | `nil` | Pod termination grace period (seconds). Unset uses the K8s default (30) |
| lifecycle | object | `{}` | Container lifecycle hooks (e.g. a preStop sleep to drain connections on shutdown) |
| volumes | list | `[]` | Additional volumes |
| volumeMounts | list | `[]` | Additional volume mounts |
| nodeSelector | object | `{}` | Node selector constraints |
| tolerations | list | `[]` | Pod tolerations |
| affinity | object | `{}` | Pod affinity rules |
| topologySpreadConstraints | list | `[]` | Pod topology spread constraints |

### Service

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| service.enabled | bool | `true` | Create a Service |
| service.type | string | `"ClusterIP"` | Service type (`ClusterIP`, `NodePort`, `LoadBalancer`) |
| service.port | int | `80` | Service port |

### Ingress

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| ingress.enabled | bool | `false` | Enable Ingress |
| ingress.className | string | `""` | Ingress class name |
| ingress.annotations | object | `{}` | Ingress annotations |
| ingress.hosts | list | See [values.yaml](./values.yaml#L487) | Ingress host rules |
| ingress.tls | list | `[]` | Ingress TLS configuration |

### HTTPRoute

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| httpRoute | object | See [values.yaml](./values.yaml#L499) | Expose the service via Gateway API HTTPRoute |
| httpRoute.enabled | bool | `false` | Enable HTTPRoute |
| httpRoute.annotations | object | `{}` | HTTPRoute annotations |
| httpRoute.parentRefs | list | See [values.yaml](./values.yaml#L509) | Parent gateway references |
| httpRoute.hostnames | list | `["chart-example.local"]` | Hostnames to match |
| httpRoute.rules | list | See [values.yaml](./values.yaml#L519) | Routing rules and filters |

### Autoscaling

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| autoscaling.enabled | bool | `false` | Enable Horizontal Pod Autoscaler |
| autoscaling.external | bool | `false` | Set to true when using an external autoscaler (e.g. KEDA) to skip built-in HPA |
| autoscaling.minReplicas | int | `1` | Minimum replicas |
| autoscaling.maxReplicas | int | `100` | Maximum replicas |
| autoscaling.targetCPUUtilizationPercentage | int | `80` | Target CPU utilization percentage |

### Architectures

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| architectures | object | `{"amd64":{"nodeSelector":{},"replicaCount":null,"tolerations":[]},"arm64":{"autoscaling":{"enabled":false,"external":false,"maxReplicas":100,"minReplicas":1,"targetCPUUtilizationPercentage":80},"nodeSelector":{"kubernetes.io/arch":"arm64"},"replicaCount":0,"tolerations":[]}}` | Replica and scheduling overrides for each supported CPU architecture. The amd64 values fall back to the existing top-level workload values. The arm64 deployment uses the same workload values and applies only these architecture-specific overrides. |
| architectures.amd64.replicaCount | string | `nil` | Override the existing `replicaCount` for the amd64 deployment |
| architectures.amd64.nodeSelector | object | `{}` | Additional node selector constraints for the amd64 deployment |
| architectures.amd64.tolerations | list | `[]` | Additional tolerations for the amd64 deployment |
| architectures.arm64.replicaCount | int | `0` | Replica count for the arm64 deployment. Zero disables this workload. |
| architectures.arm64.nodeSelector | object | `{"kubernetes.io/arch":"arm64"}` | Additional node selector constraints for the arm64 deployment |
| architectures.arm64.tolerations | list | `[]` | Additional tolerations for the arm64 deployment |
| architectures.arm64.autoscaling.enabled | bool | `false` | Enable the built-in HPA for the arm64 deployment |
| architectures.arm64.autoscaling.external | bool | `false` | Set to true when an external autoscaler controls the arm64 deployment |
| architectures.arm64.autoscaling.minReplicas | int | `1` | Minimum arm64 replicas |
| architectures.arm64.autoscaling.maxReplicas | int | `100` | Maximum arm64 replicas |
| architectures.arm64.autoscaling.targetCPUUtilizationPercentage | int | `80` | Target CPU utilization percentage for arm64 pods |

### Pod Disruption Budget

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| podDisruptionBudget.enabled | bool | `false` | Create a PodDisruptionBudget. Only enable on multi-replica deployments |
| podDisruptionBudget.minAvailable | int/string | `nil` | Minimum pods that must stay available (mutually exclusive with maxUnavailable) |
| podDisruptionBudget.maxUnavailable | int/string | `1` | Maximum pods that may be unavailable during disruption |

### Extra Objects

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| extraObjects | list | `[]` | Array of extra K8s manifests to deploy |

----------------------------------------------
Autogenerated from chart metadata using [helm-docs v1.14.2](https://github.com/norwoodj/helm-docs/releases/v1.14.2)

# lago-billing-accounts

![Version: 2.1.4](https://img.shields.io/badge/Version-2.1.4-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: 0.1.0](https://img.shields.io/badge/AppVersion-0.1.0-informational?style=flat-square)

Billing accounts service of self-serve Lago Cloud (Stripe customer, billing-org customer and subscription, production organization activation)

## Values

### Image

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| image.repository | string | `""` | Container image repository (required) |
| image.tag | string | `""` | Container image tag (required) |
| image.pullPolicy | string | `"IfNotPresent"` | Image pull policy |
| imagePullSecrets | list | `[]` | Image pull secrets for private registries, used by the Deployment and the migration Job |

### Deployment

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| annotations | object | `{}` | Deployment metadata annotations (e.g. Stakater Reloader) |
| labels | object | `{}` | Additional Deployment labels, merged after the chart labels |
| replicaCount | int | `1` | Number of replicas (ignored when autoscaling is enabled) |
| nameOverride | string | `""` | Override the chart name |
| fullnameOverride | string | `""` | Override the full release name |

### Config

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| config.frontUrl | string | `""` | Origin of lago-front, the only origin allowed by CORS (required) |
| config.api.url | string | `""` | Public lago-api URL, used to check the caller's session token through GraphQL (required) |
| config.api.internalUrl | string | `""` | lago-api internal ingress, where the service activates production organizations (required) |
| config.billing.apiUrl | string | `""` | API URL of our billing organization (required) |
| config.billing.defaultPlanCode | string | `""` | Code of the plan every self-serve organization subscribes to (required) |
| config.billing.stripeProviderCode | string | `""` | Stripe provider code in the billing organization, only needed when it has more than one |
| config.logLevel | string | `"info"` | Rails log level (`debug`, `info`, `warn`, `error`) |
| config.sentryEnvironment | string | `""` | Sentry environment (defaults to the Rails environment, `production`) |
| config.maxThreads | int | `3` | Puma threads per process, also the database pool size |

### Secrets

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| existingSecret | string | `""` | Name of an existing Secret holding the credentials. It must have the keys `secretKeyBase`, `databaseUrl`, `billingApiKey`, `billingAccountsKey`, `stripeSecretKey` and, optionally, `sentryDsn`. When empty, the chart creates the Secret from `secrets`. |
| secrets.secretKeyBase | string | `""` | Rails `SECRET_KEY_BASE` |
| secrets.databaseUrl | string | `""` | Postgres URL of the service's own database |
| secrets.billingApiKey | string | `""` | API key of our billing organization |
| secrets.billingAccountsKey | string | `""` | Key of this region's lago-api admin route (`LAGO_ADMIN_API_BILLING_ACCOUNTS_KEY`, same value as in lago-api) |
| secrets.stripeSecretKey | string | `""` | Stripe secret key |
| secrets.sentryDsn | string | `""` | Sentry DSN (optional) |

### Container

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| container.ports.http | int | `3000` | HTTP container port (Puma) |
| container.command | list | `["/app/scripts/start.api.sh"]` | Container command |
| container.args | list | `[]` | Container arguments |

### Probes

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| readinessProbe | object | `{"failureThreshold":3,"httpGet":{"path":"/health","port":"http"},"periodSeconds":10,"timeoutSeconds":5}` | Readiness probe. `/health` checks the database, so it only gates traffic. |
| livenessProbe | object | `{"failureThreshold":3,"periodSeconds":10,"tcpSocket":{"port":"http"},"timeoutSeconds":5}` | Liveness probe. A TCP check so a database outage does not restart the pods. |
| startupProbe | object | `{"failureThreshold":24,"periodSeconds":5,"tcpSocket":{"port":"http"}}` | Startup probe, covers the Rails boot |

### Database Migration

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| migrate.enabled | bool | `true` | Run `db:prepare` in a Job before each install and upgrade (Helm hook, an Argo CD PreSync hook) |
| migrate.command | list | `["/app/scripts/migrate.sh"]` | Migration command |
| migrate.annotations | object | `{}` | Additional Job annotations |
| migrate.backoffLimit | int | `3` | Job retries |
| migrate.activeDeadlineSeconds | int | `600` | Seconds before a running migration is stopped |
| migrate.resources | object | `{}` | Resource requests and limits of the migration Job |

### Service Account

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| serviceAccount.create | bool | `true` | Create a ServiceAccount |
| serviceAccount.automount | bool | `false` | Automount the ServiceAccount API credentials |
| serviceAccount.annotations | object | `{}` | Annotations to add to the ServiceAccount |
| serviceAccount.name | string | `""` | ServiceAccount name (generated from fullname if not set, required when `create` is false) |

### Service

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| service.type | string | `"ClusterIP"` | Service type (`ClusterIP`, `NodePort`, `LoadBalancer`) |
| service.port | int | `80` | Service port |

### Ingress

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| ingress.enabled | bool | `false` | Enable Ingress |
| ingress.className | string | `""` | Ingress class name |
| ingress.annotations | object | `{}` | Ingress annotations |
| ingress.hosts | list | `[]` | Ingress hosts, each with its `paths` (default `/`) |
| ingress.tls | list | `[]` | Ingress TLS configuration |

### HTTPRoute

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| httpRoute.enabled | bool | `false` | Enable a Gateway API HTTPRoute |
| httpRoute.annotations | object | `{}` | HTTPRoute annotations |
| httpRoute.parentRefs | list | `[]` | Parent gateway references |
| httpRoute.hostnames | list | `[]` | Hostnames to match |
| httpRoute.rules | list | `[{"matches":[{"path":{"type":"PathPrefix","value":"/"}}]}]` | Routing rules. A rule without `backendRefs` routes to this chart's Service. |

### Autoscaling

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| autoscaling.enabled | bool | `false` | Enable Horizontal Pod Autoscaler |
| autoscaling.minReplicas | int | `1` | Minimum replicas |
| autoscaling.maxReplicas | int | `3` | Maximum replicas |
| autoscaling.targetCPUUtilizationPercentage | int | `80` | Target CPU utilization percentage |

### Pod

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| podAnnotations | object | `{}` | Additional pod annotations |
| podLabels | object | `{}` | Additional pod labels |
| podSecurityContext | object | `{}` | Pod-level security context |
| securityContext | object | `{}` | Container-level security context |
| extraEnv | object | `{}` | Extra environment variables (map format, deep-mergeable), on the Deployment and the migration Job |
| extraEnvFrom | list | `[]` | Extra envFrom sources, on the Deployment and the migration Job |
| resources | object | `{}` | Resource requests and limits |
| volumes | list | `[]` | Additional volumes |
| volumeMounts | list | `[]` | Additional volume mounts |
| nodeSelector | object | `{}` | Node selector constraints, on the Deployment and the migration Job |
| tolerations | list | `[]` | Pod tolerations, on the Deployment and the migration Job |
| affinity | object | `{}` | Pod affinity rules |
| topologySpreadConstraints | list | `[]` | Pod topology spread constraints |

----------------------------------------------
Autogenerated from chart metadata using [helm-docs v1.14.2](https://github.com/norwoodj/helm-docs/releases/v1.14.2)

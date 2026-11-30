{{/*
Expand the name of the chart.
*/}}
{{- define "lago-billing-accounts.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Fully qualified app name: <release>-lago-billing-accounts, like lago-mcp-server, so several
charts can share one release name in a namespace. Truncated at 63 characters (DNS names).
*/}}
{{- define "lago-billing-accounts.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{- define "lago-billing-accounts.labels" -}}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{ include "lago-billing-accounts.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "lago-billing-accounts.selectorLabels" -}}
app.kubernetes.io/name: {{ include "lago-billing-accounts.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "lago-billing-accounts.serviceAccountName" -}}
{{- if .Values.serviceAccount.create -}}
{{- default (include "lago-billing-accounts.fullname" .) .Values.serviceAccount.name -}}
{{- else -}}
{{- required "serviceAccount.name is required when serviceAccount.create is false" .Values.serviceAccount.name -}}
{{- end -}}
{{- end -}}

{{- define "lago-billing-accounts.image" -}}
{{- $repo := required "image.repository is required" .Values.image.repository -}}
{{- $tag  := required "image.tag is required"        .Values.image.tag -}}
{{- printf "%s:%s" $repo $tag -}}
{{- end -}}

{{- define "lago-billing-accounts.secretName" -}}
{{- default (include "lago-billing-accounts.fullname" .) .Values.existingSecret -}}
{{- end -}}

{{/*
Environment shared by the Deployment and the migration Job. The Job only needs the database,
but Rails boots the whole app, so it gets the same environment.
*/}}
{{- define "lago-billing-accounts.env" -}}
- name: RAILS_ENV
  value: production
- name: RAILS_MAX_THREADS
  value: {{ .Values.config.maxThreads | quote }}
- name: PORT
  value: {{ .Values.container.ports.http | quote }}
- name: LAGO_LOG_LEVEL
  value: {{ .Values.config.logLevel | default "info" | quote }}
- name: LAGO_FRONT_URL
  value: {{ required "config.frontUrl is required" .Values.config.frontUrl | quote }}
- name: LAGO_API_URL
  value: {{ required "config.api.url is required" .Values.config.api.url | quote }}
- name: LAGO_API_INTERNAL_URL
  value: {{ required "config.api.internalUrl is required" .Values.config.api.internalUrl | quote }}
- name: LAGO_BILLING_API_URL
  value: {{ required "config.billing.apiUrl is required" .Values.config.billing.apiUrl | quote }}
- name: LAGO_SELF_SERVE_DEFAULT_PLAN_CODE
  value: {{ required "config.billing.defaultPlanCode is required" .Values.config.billing.defaultPlanCode | quote }}
{{- with .Values.config.billing.stripeProviderCode }}
- name: LAGO_BILLING_STRIPE_PROVIDER_CODE
  value: {{ . | quote }}
{{- end }}
{{- with .Values.config.sentryEnvironment }}
- name: SENTRY_ENVIRONMENT
  value: {{ . | quote }}
{{- end }}
{{- $secret := include "lago-billing-accounts.secretName" . }}
{{- range $name, $key := dict "SECRET_KEY_BASE" "secretKeyBase" "DATABASE_URL" "databaseUrl" "LAGO_BILLING_API_KEY" "billingApiKey" "LAGO_ADMIN_API_BILLING_ACCOUNTS_KEY" "billingAccountsKey" "STRIPE_SECRET_KEY" "stripeSecretKey" }}
- name: {{ $name }}
  valueFrom:
    secretKeyRef:
      name: {{ $secret }}
      key: {{ $key }}
{{- end }}
- name: SENTRY_DSN
  valueFrom:
    secretKeyRef:
      name: {{ $secret }}
      key: sentryDsn
      optional: true
{{- range $name, $val := .Values.extraEnv }}
{{- if kindIs "map" $val }}
- name: {{ $name }}
  {{- toYaml $val | nindent 2 }}
{{- else }}
- name: {{ $name }}
  value: {{ $val | quote }}
{{- end }}
{{- end }}
{{- end -}}

{{/*
Expand the name of the chart.
*/}}
{{- define "lago-config.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "lago-config.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else if contains .Release.Name $name }}
{{- $name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "lago-config.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "lago-config.labels" -}}
helm.sh/chart: {{ include "lago-config.chart" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the config map to use
*/}}
{{- define "lago-config.configMapName" -}}
{{- if and .Values.configmap .Values.configmap.name }}
{{- .Values.configmap.name }}
{{- else if and .Values.config .Values.config.configmap .Values.config.configmap.name }}
{{- .Values.config.configmap.name }}
{{- else if and .Values.global .Values.global.config .Values.global.config.configmap }}
{{- .Values.global.config.configmap }}
{{- else }}
{{- include "lago-config.fullname" . }}
{{- end }}
{{- end }}

{{- define "lago-config.streaming.configMapName" -}}
{{- if and .Values.configmapStreaming .Values.configmapStreaming.name }}
{{- .Values.configmapStreaming.name }}
{{- else if and .Values.config .Values.config.configmapStreaming .Values.config.configmapStreaming.name }}
{{- .Values.config.configmapStreaming.name }}
{{- else if and .Values.global .Values.global.streaming_ingestion .Values.global.streaming_ingestion.configmap }}
{{- .Values.global.streaming_ingestion.configmap }}
{{- else }}
{{- include "lago-config.fullname" . }}-streaming
{{- end }}
{{- end }}


{{/*
Create the name of the secret to use
*/}}
{{- define "lago-config.secretName" -}}
{{- if and .Values.secret .Values.secret.name }}
{{- .Values.secret.name }}
{{- else if and .Values.config .Values.config.secret .Values.config.secret.name }}
{{- .Values.config.secret.name }}
{{- else if and .Values.global .Values.global.config .Values.global.config.secret }}
{{- .Values.global.config.secret }}
{{- else }}
{{- include "lago-config.fullname" . }}
{{- end }}
{{- end }}

{{- define "lago-config.streaming.secretName" -}}
{{- if and .Values.secretStreaming .Values.secretStreaming.name }}
{{- .Values.secretStreaming.name }}
{{- else if and .Values.config .Values.config.secretStreaming .Values.config.secretStreaming.name }}
{{- .Values.config.secretStreaming.name }}
{{- else if and .Values.global .Values.global.streaming_ingestion .Values.global.streaming_ingestion.secret }}
{{- .Values.global.streaming_ingestion.secret }}
{{- else }}
{{- include "lago-config.fullname" . }}-streaming
{{- end }}
{{- end }}

{{/*
The Kafka topics of the streaming ConfigMap, as JSON: env var => topic name.
A blank topic key uses the key in snake_case. An optional topic is in the map
only when its switch is on, because lago-api produces to a topic it can see.
A set optional topic with its switch off fails the render.
*/}}
{{- define "lago-config.streaming.topics" -}}
{{- $s := .Values.global.streaming_ingestion -}}
{{- $t := $s.kafka.topics | default dict -}}
{{- $keys := dict
  "LAGO_KAFKA_RAW_EVENTS_TOPIC" "eventsRaw"
  "LAGO_KAFKA_ENRICHED_EVENTS_TOPIC" "eventsEnriched"
  "LAGO_KAFKA_ENRICHED_EVENTS_EXPANDED_TOPIC" "eventsEnrichedExpanded"
  "LAGO_KAFKA_EVENTS_DEAD_LETTER_TOPIC" "eventsDeadLetter"
  "LAGO_KAFKA_EVENTS_CHARGED_IN_ADVANCE_TOPIC" "eventsChargedInAdvance"
  "LAGO_KAFKA_ACTIVITY_LOGS_TOPIC" "activityLogs"
  "LAGO_KAFKA_API_LOGS_TOPIC" "apiLogs"
  "LAGO_KAFKA_SECURITY_LOGS_TOPIC" "securityLogs" -}}
{{- if $s.productEventsProcessor }}
{{- $_ := set $keys "LAGO_KAFKA_PRODUCT_RAW_EVENTS_TOPIC" "productEventsRaw" }}
{{- $_ := set $keys "LAGO_KAFKA_PRODUCT_ENRICHED_EVENTS_TOPIC" "productEventsEnriched" }}
{{- $_ := set $keys "LAGO_KAFKA_PRODUCT_EVENTS_DEAD_LETTER_TOPIC" "productEventsDeadLetter" }}
{{- end }}
{{- if $s.productChargedInAdvanceConsumer }}
{{- $_ := set $keys "LAGO_KAFKA_PRODUCT_EVENTS_CHARGED_IN_ADVANCE_TOPIC" "productEventsChargedInAdvance" }}
{{- end }}
{{- if $s.walletAlertsConsumer }}
{{- $_ := set $keys "LAGO_KAFKA_WALLET_ALERTS_TOPIC" "walletAlerts" }}
{{- end }}
{{- if or $s.walletRefreshConsumer $s.usageAlertsConsumer }}
{{- $_ := set $keys "LAGO_KAFKA_REALTIME_USAGE_TRIGGERS_TOPIC" "realtimeUsageTriggers" }}
{{- end }}
{{- if $s.usageAttributionConsumer }}
{{- $_ := set $keys "LAGO_KAFKA_USAGE_ATTRIBUTION_VALUES_TOPIC" "usageAttributionValues" }}
{{- end }}
{{- $switches := dict
  "productEventsRaw" "productEventsProcessor"
  "productEventsEnriched" "productEventsProcessor"
  "productEventsDeadLetter" "productEventsProcessor"
  "productEventsChargedInAdvance" "productChargedInAdvanceConsumer"
  "walletAlerts" "walletAlertsConsumer"
  "realtimeUsageTriggers" "walletRefreshConsumer or usageAlertsConsumer"
  "usageAttributionValues" "usageAttributionConsumer" -}}
{{- range $key, $switch := $switches }}
{{- if and (get $t $key) (not (has $key (values $keys))) }}
{{- fail (printf "global.streaming_ingestion.kafka.topics.%s requires global.streaming_ingestion.%s: without it the topic is not in the streaming ConfigMap" $key $switch) }}
{{- end }}
{{- end }}
{{- $out := dict -}}
{{- range $env, $key := $keys }}
{{- $_ := set $out $env (get $t $key | default (snakecase $key)) }}
{{- end }}
{{- toJson $out -}}
{{- end }}

{{/*
Optional Redis Sentinel and ActionCable env vars.
Sidekiq uses LAGO_REDIS_SIDEKIQ_SENTINELS. The cache uses LAGO_REDIS_CACHE_SENTINELS.
ActionCable uses LAGO_REDIS_CABLE_URL and falls back to REDIS_URL when that is unset.
Refs are optional so an external Secret or ConfigMap can supply the keys.
*/}}
{{- define "lago-config.redisSentinelEnv" -}}
- name: LAGO_REDIS_SIDEKIQ_SENTINELS
  valueFrom:
    configMapKeyRef:
      name: {{ .configMap }}
      key: redis.sentinels
      optional: true
- name: LAGO_REDIS_SIDEKIQ_MASTER_NAME
  valueFrom:
    configMapKeyRef:
      name: {{ .configMap }}
      key: redis.masterName
      optional: true
- name: LAGO_REDIS_SIDEKIQ_SENTINEL_USERNAME
  valueFrom:
    secretKeyRef:
      name: {{ .secret }}
      key: redis.sentinelUsername
      optional: true
- name: LAGO_REDIS_SIDEKIQ_SENTINEL_PASSWORD
  valueFrom:
    secretKeyRef:
      name: {{ .secret }}
      key: redis.sentinelPassword
      optional: true
- name: LAGO_REDIS_CACHE_SENTINELS
  valueFrom:
    configMapKeyRef:
      name: {{ .configMap }}
      key: redisCache.sentinels
      optional: true
- name: LAGO_REDIS_CACHE_MASTER_NAME
  valueFrom:
    configMapKeyRef:
      name: {{ .configMap }}
      key: redisCache.masterName
      optional: true
- name: LAGO_REDIS_CACHE_SENTINEL_USERNAME
  valueFrom:
    secretKeyRef:
      name: {{ .secret }}
      key: redisCache.sentinelUsername
      optional: true
- name: LAGO_REDIS_CACHE_SENTINEL_PASSWORD
  valueFrom:
    secretKeyRef:
      name: {{ .secret }}
      key: redisCache.sentinelPassword
      optional: true
- name: LAGO_REDIS_CABLE_URL
  valueFrom:
    configMapKeyRef:
      name: {{ .configMap }}
      key: redisCable.uri
      optional: true
- name: LAGO_REDIS_CABLE_PASSWORD
  valueFrom:
    secretKeyRef:
      name: {{ .secret }}
      key: redisCable.password
      optional: true
{{- end }}

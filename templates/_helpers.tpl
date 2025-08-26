{{/*
Expand the name of the chart.
*/}}
{{- define "pinot.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "pinot.fullname" -}}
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

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "pinot.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "pinot.labels" -}}
helm.sh/chart: {{ include "pinot.chart" . }}
{{ include "pinot.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- with .Values.global.commonLabels }}
{{ toYaml . }}
{{- end }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "pinot.selectorLabels" -}}
app.kubernetes.io/name: {{ include "pinot.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "pinot.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "pinot.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Get the image repository
*/}}
{{- define "pinot.image.repository" -}}
{{- if .Values.global.imageRegistry }}
{{- printf "%s/%s" .Values.global.imageRegistry .Values.image.repository }}
{{- else }}
{{- printf "%s/%s" .Values.image.registry .Values.image.repository }}
{{- end }}
{{- end }}

{{/*
Get the image tag
*/}}
{{- define "pinot.image.tag" -}}
{{- default .Chart.AppVersion .Values.image.tag }}
{{- end }}

{{/*
Zookeeper connection string
*/}}
{{- define "pinot.zookeeper.connectionString" -}}
{{- if .Values.zookeeper.enabled }}
{{- $replicaCount := int .Values.zookeeper.replicaCount }}
{{- $zookeeperFullname := include "pinot.fullname" . }}
{{- $zookeeperHeadlessServiceName := printf "%s-%s" $zookeeperFullname "zookeeper-headless" }}
{{- $releaseNamespace := .Release.Namespace }}
{{- $clusterDomain := .Values.global.clusterDomain }}
{{- $zookeeperPort := 2181 }}
{{- range $i := until $replicaCount }}
{{- if $i }},{{ end }}
{{- printf "%s-zookeeper-%d.%s.%s.%s:%d" $zookeeperFullname $i $zookeeperHeadlessServiceName $releaseNamespace $clusterDomain $zookeeperPort }}
{{- end }}
{{- else }}
{{- .Values.zookeeper.external.servers }}
{{- end }}
{{- end }}

{{/*
Component specific labels
*/}}
{{- define "pinot.componentLabels" -}}
{{ include "pinot.labels" . }}
app.kubernetes.io/component: {{ .component }}
{{- end }}

{{/*
Component specific selector labels
*/}}
{{- define "pinot.componentSelectorLabels" -}}
{{ include "pinot.selectorLabels" . }}
app.kubernetes.io/component: {{ .component }}
{{- end }}
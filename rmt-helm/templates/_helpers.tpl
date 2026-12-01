{{/*
Expand the name of the chart.
*/}}
{{- define "rmt.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "rmt.fullname" -}}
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
{{- define "rmt.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "rmt.labels" -}}
helm.sh/chart: {{ include "rmt.chart" . }}
{{ include "rmt.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "rmt.selectorLabels" -}}
app.kubernetes.io/name: {{ include "rmt.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "rmt.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "rmt.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Name of the Secret holding the database credentials.
Only honors secrets.existingDbSecret when the Secret is managed externally
(secrets.create=false). When the chart creates the Secret it always uses
the default "<fullname>-db".
*/}}
{{- define "rmt.dbSecretName" -}}
{{- if .Values.secrets.create -}}
{{- printf "%s-db" (include "rmt.fullname" .) -}}
{{- else -}}
{{- default (printf "%s-db" (include "rmt.fullname" .)) .Values.secrets.existingDbSecret -}}
{{- end -}}
{{- end }}

{{/*
Name of the Secret holding the SCC (app) credentials.
Only honors secrets.existingAppSecret when the Secret is managed externally
(secrets.create=false). When the chart creates the Secret it always uses
the default "<fullname>-app".
*/}}
{{- define "rmt.appSecretName" -}}
{{- if .Values.secrets.create -}}
{{- printf "%s-app" (include "rmt.fullname" .) -}}
{{- else -}}
{{- default (printf "%s-app" (include "rmt.fullname" .)) .Values.secrets.existingAppSecret -}}
{{- end -}}
{{- end }}
{{/*
Resolve the DB PVC name.
Returns .Values.db.storage.existingClaim if set, otherwise the chart-managed default.
*/}}
{{- define "rmt.db.pvcName" -}}
{{- .Values.db.storage.existingClaim | default (printf "%s-db" (include "rmt.fullname" .)) -}}
{{- end }}

{{/*
Resolve the App PVC name.
Returns .Values.app.storage.existingClaim if set, otherwise the chart-managed default.
*/}}
{{- define "rmt.app.pvcName" -}}
{{- .Values.app.storage.existingClaim | default (printf "%s-app" (include "rmt.fullname" .)) -}}
{{- end }}

{{/*
Component label value for the cronjob pods.
*/}}
{{- define "rmt.jobComponent" -}}
{{- printf "%s-job" "app" -}}
{{- end }}

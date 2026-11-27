{{- define "caphe.name" -}}
{{- default .root.Chart.Name .root.Values.nameOverride | trunc 63 | trimSuffix "-"}}
{{- end}}


{{- define "caphe.fullname" -}}
{{- if .root.Values.fullnameOverride }}
{{- .root.Values.fullnameOverride | trunc 63 | trimSuffix "-"}}
{{- else }}
{{- $name := default .root.Chart.Name .root.Values.nameOverride }}
{{- if contains $name .root.Release.Name }}
{{- .root.Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .root.Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{- define "caphe.labels" -}}
helm.sh/chart: {{ .root.Chart.Name }}-{{ .root.Chart.Version | replace "+" "_" }}
{{ include "caphe.selectorLabels" (dict "root" .root "component" .component)}}
{{- if .root.Chart.AppVersion }}
app.kubernetes.io/version: {{ .root.Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .root.Release.Service }}
{{- end }}

{{- define "caphe.selectorLabels" -}}
app.kubernetes.io/name: {{ include "caphe.name" (dict "root" .root)}}
app.kubernetes.io/instance: {{ .root.Release.Name }}
app.kubernetes.io/component: {{ .component }}
{{- end }}

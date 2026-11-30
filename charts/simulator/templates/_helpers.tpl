{{/* The release name is the component name, e.g. simulator */}}
{{- define "simulator.name" -}}
{{- .Release.Name -}}
{{- end -}}

{{/* The version without its digest, for the version label: 1.1.0@sha256:... -> 1.1.0 */}}
{{- define "simulator.version" -}}
{{- splitList "@" .Values.image.tag | first -}}
{{- end -}}

{{- define "simulator.selectorLabels" -}}
app.kubernetes.io/name: {{ include "simulator.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "simulator.labels" -}}
{{ include "simulator.selectorLabels" . }}
app.kubernetes.io/version: {{ include "simulator.version" . | quote }}
app.kubernetes.io/part-of: yamcs-lab
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version }}
{{- end -}}

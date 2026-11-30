{{/* The release name is the component name, e.g. yamcs-server */}}
{{- define "yamcs-server.name" -}}
{{- .Release.Name -}}
{{- end -}}

{{/* The version without its digest, for the version label: 1.1.0@sha256:... -> 1.1.0 */}}
{{- define "yamcs-server.version" -}}
{{- splitList "@" .Values.image.tag | first -}}
{{- end -}}

{{- define "yamcs-server.selectorLabels" -}}
app.kubernetes.io/name: {{ include "yamcs-server.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "yamcs-server.labels" -}}
{{ include "yamcs-server.selectorLabels" . }}
app.kubernetes.io/version: {{ include "yamcs-server.version" . | quote }}
app.kubernetes.io/part-of: yamcs-lab
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version }}
{{- end -}}

{{- define "travelbooking.selector" -}}
app.kubernetes.io/name: {{ . }}
{{- end -}}

{{- define "travelbooking.labels" -}}
app.kubernetes.io/name: {{ . }}
app.kubernetes.io/part-of: travel-booking
{{- end -}}

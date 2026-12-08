{{- define "day3.enabled" -}}
{{- $localEnabled := true -}}
{{- if hasKey .Values "enabled" -}}
  {{- $localEnabled = .Values.enabled -}}
{{- end -}}
{{- $globalEnabled := dig .Chart.Name "enabled" true .Values -}}
{{- if and $localEnabled $globalEnabled -}}
true
{{- end -}}
{{- end -}}

{{- define "day3.defaultStorageClass" -}}
{{- .Values.global.defaultStorageClass | default (.Values.defaultStorageClass | default "gp3-csi") -}}
{{- end -}}

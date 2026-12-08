{{- define "day1.enabled" -}}
{{- $localEnabled := true -}}
{{- if hasKey .Values "enabled" -}}
  {{- $localEnabled = .Values.enabled -}}
{{- end -}}
{{- $globalEnabled := dig .Chart.Name "enabled" true .Values -}}
{{- if and $localEnabled $globalEnabled -}}
true
{{- end -}}
{{- end -}}

{{- define "day1.clusterName" -}}
{{- .Values.global.clusterName | default (.Values.clusterName | default "cluster-abcde") -}}
{{- end -}}

{{- define "day1.awsRegion" -}}
{{- .Values.global.awsRegion | default (.Values.awsRegion | default "us-east-1") -}}
{{- end -}}

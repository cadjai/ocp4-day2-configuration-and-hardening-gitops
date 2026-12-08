{{- define "day2.enabled" -}}
{{- $localEnabled := true -}}
{{- if hasKey .Values "enabled" -}}
  {{- $localEnabled = .Values.enabled -}}
{{- end -}}
{{- $globalEnabled := dig .Chart.Name "enabled" true .Values -}}
{{- if and $localEnabled $globalEnabled -}}
true
{{- end -}}
{{- end -}}

{{- define "day2.clusterName" -}}
{{- .Values.global.clusterName | default (.Values.clusterName | default "cluster-abcde") -}}
{{- end -}}

{{- define "day2.clusterBaseDomain" -}}
{{- .Values.global.clusterBaseDomain | default (.Values.clusterBaseDomain | default "example.com") -}}
{{- end -}}

{{- define "day2.infraLabel" -}}
{{- .Values.global.infraLabel | default (.Values.infraLabel | default "infra") -}}
{{- end -}}

{{- define "day2.infraTaintValue" -}}
{{- .Values.global.infraTaintValue | default (.Values.infraTaintValue | default "reserved") -}}
{{- end -}}

{{- define "day2.awsRegion" -}}
{{- .Values.global.awsRegion | default (.Values.awsRegion | default "us-east-1") -}}
{{- end -}}

{{- define "day2.defaultStorageClass" -}}
{{- .Values.global.defaultStorageClass | default (.Values.defaultStorageClass | default "gp3-csi") -}}
{{- end -}}

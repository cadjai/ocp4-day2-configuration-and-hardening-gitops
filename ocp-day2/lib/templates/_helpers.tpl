{{- define "chart.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "chart.labels" -}}
app.kubernetes.io/name: {{ include "chart.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version }}
{{- end -}}

{{- define "chart.syncWave" -}}
argocd.argoproj.io/sync-wave: {{ .Values.syncWave | default "0" | quote }}
{{- end -}}

{{/* Server-Side Apply for partial ownership of cluster singletons */}}
{{- define "chart.ssa" -}}
argocd.argoproj.io/sync-options: ServerSideApply=true
{{- end -}}

{{- define "chart.argoJobHooks" -}}
argocd.argoproj.io/hook: Sync
argocd.argoproj.io/hook-delete-policy: BeforeHookCreation,HookSucceeded
{{- end -}}

{{/*
Resolve scenario flags from subchart values or global.scenario passthrough.
*/}}
{{- define "scenario.runOperatorsOnInfra" -}}
{{- $s := .Values.scenario | default dict -}}
{{- $g := .Values.global | default dict -}}
{{- $gs := $g.scenario | default dict -}}
{{- if hasKey $s "runOperatorsOnInfra" -}}
{{- $s.runOperatorsOnInfra -}}
{{- else if hasKey $gs "runOperatorsOnInfra" -}}
{{- $gs.runOperatorsOnInfra -}}
{{- else -}}
false
{{- end -}}
{{- end -}}

{{- define "scenario.useStsCreds" -}}
{{- $s := .Values.scenario | default dict -}}
{{- $g := .Values.global | default dict -}}
{{- $gs := $g.scenario | default dict -}}
{{- if hasKey $s "useStsCreds" -}}
{{- $s.useStsCreds -}}
{{- else if hasKey $gs "useStsCreds" -}}
{{- $gs.useStsCreds -}}
{{- else -}}
false
{{- end -}}
{{- end -}}

{{- define "scenario.infraLabel" -}}
{{- $s := .Values.scenario | default dict -}}
{{- $g := .Values.global | default dict -}}
{{- $gs := index $g "scenario" | default dict -}}
{{- if hasKey $s "infraLabel" -}}{{ $s.infraLabel }}{{- else if hasKey $gs "infraLabel" -}}{{ $gs.infraLabel }}{{- else -}}infra{{- end -}}
{{- end -}}

{{- define "scenario.infraTaintValue" -}}
{{- $s := .Values.scenario | default dict -}}
{{- $g := .Values.global | default dict -}}
{{- $gs := index $g "scenario" | default dict -}}
{{- if hasKey $s "infraTaintValue" -}}{{ $s.infraTaintValue }}{{- else if hasKey $gs "infraTaintValue" -}}{{ $gs.infraTaintValue }}{{- else -}}reserved{{- end -}}
{{- end -}}

{{- define "scenario.deployInfraNodes" -}}
{{- $s := .Values.scenario | default dict -}}
{{- $g := .Values.global | default dict -}}
{{- $gs := index $g "scenario" | default dict -}}
{{- if hasKey $s "deployInfraNodes" -}}{{ $s.deployInfraNodes }}{{- else if hasKey $gs "deployInfraNodes" -}}{{ $gs.deployInfraNodes }}{{- else -}}true{{- end -}}
{{- end -}}

{{- define "scenario.enableAutoRemediate" -}}
{{- $s := .Values.scenario | default dict -}}
{{- $g := .Values.global | default dict -}}
{{- $gs := index $g "scenario" | default dict -}}
{{- if hasKey $s "enableAutoRemediate" -}}{{ $s.enableAutoRemediate }}{{- else if hasKey $gs "enableAutoRemediate" -}}{{ $gs.enableAutoRemediate }}{{- else -}}true{{- end -}}
{{- end -}}

{{- define "scenario.configureFileIntegrityAide" -}}
{{- $s := .Values.scenario | default dict -}}
{{- $g := .Values.global | default dict -}}
{{- $gs := index $g "scenario" | default dict -}}
{{- if hasKey $s "configureFileIntegrityAide" -}}{{ $s.configureFileIntegrityAide }}{{- else if hasKey $gs "configureFileIntegrityAide" -}}{{ $gs.configureFileIntegrityAide }}{{- else -}}true{{- end -}}
{{- end -}}

{{- define "scenario.clusterName" -}}
{{- $s := .Values.scenario | default dict -}}
{{- $g := .Values.global | default dict -}}
{{- $gs := index $g "scenario" | default dict -}}
{{- if hasKey $s "clusterName" -}}{{ $s.clusterName }}{{- else if hasKey $gs "clusterName" -}}{{ $gs.clusterName }}{{- else -}}{{ $g.cluster_name | default "example-cluster" }}{{- end -}}
{{- end -}}

{{- define "scenario.baseDomain" -}}
{{- $s := .Values.scenario | default dict -}}
{{- $g := .Values.global | default dict -}}
{{- $gs := index $g "scenario" | default dict -}}
{{- if hasKey $s "baseDomain" -}}{{ $s.baseDomain }}{{- else if hasKey $gs "baseDomain" -}}{{ $gs.baseDomain }}{{- else -}}example.invalid{{- end -}}
{{- end -}}

{{/*
Infra placement fragment for Subscription.spec.config (nodeSelector + tolerations).
Pass context with .root and optional .tolerationKey override.
*/}}
{{- define "subscription.infraConfig" -}}
{{- $root := .root -}}
{{- $tolKey := .tolerationKey | default (include "scenario.infraLabel" $root) -}}
{{- $label := include "scenario.infraLabel" $root -}}
{{- $taint := include "scenario.infraTaintValue" $root -}}
nodeSelector:
  node-role.kubernetes.io/{{ $label }}: ""
tolerations:
  - effect: NoSchedule
    key: {{ $tolKey | quote }}
    {{- if ne $tolKey (printf "node.ocs.openshift.io/storage") }}
    value: {{ $taint | quote }}
    {{- else }}
    operator: Exists
    {{- end }}
  - effect: NoExecute
    key: {{ $label | quote }}
    value: {{ $taint | quote }}
{{- end -}}

{{/*
Build Subscription.spec.config only when infra and/or STS ROLEARN apply.
Context: .root, .operator (map with optional sts.roleArn / tolerationKey)
*/}}
{{- define "subscription.config" -}}
{{- $root := .root -}}
{{- $op := .operator -}}
{{- $infra := eq (include "scenario.runOperatorsOnInfra" $root | toString) "true" -}}
{{- $sts := eq (include "scenario.useStsCreds" $root | toString) "true" -}}
{{- $stsMap := index $op "sts" | default dict -}}
{{- $roleArn := index $stsMap "roleArn" | default "" -}}
{{- $stsOn := and $sts (ne $roleArn "") -}}
{{- if or $infra $stsOn }}
config:
  {{- if $infra }}
  {{- include "subscription.infraConfig" (dict "root" $root "tolerationKey" ($op.tolerationKey | default "")) | nindent 2 }}
  {{- end }}
  {{- if $stsOn }}
  env:
    - name: ROLEARN
      value: {{ $roleArn | quote }}
  {{- end }}
{{- end -}}
{{- end -}}

{{- define "placement.infraNodeSelector" -}}
node-role.kubernetes.io/{{ include "scenario.infraLabel" . }}: ""
{{- end -}}

{{- define "placement.infraTolerations" -}}
- key: {{ include "scenario.infraLabel" . | quote }}
  value: {{ include "scenario.infraTaintValue" . | quote }}
  effect: NoSchedule
- key: {{ include "scenario.infraLabel" . | quote }}
  value: {{ include "scenario.infraTaintValue" . | quote }}
  effect: NoExecute
{{- end -}}

{{/* Pinned job image: job.image > global.jobImage > image_repo/openshift/cli:tag */}}
{{- define "job.image" -}}
{{- $g := .Values.global | default dict -}}
{{- $job := .Values.job | default dict -}}
{{- if $job.image -}}
{{- $job.image -}}
{{- else if $g.jobImage -}}
{{- $g.jobImage -}}
{{- else -}}
{{- $repo := $g.image_repo | default .Values.image_repo | default "registry.example.invalid" -}}
{{- $tag := $g.jobImageTag | default "4.16" -}}
{{- printf "%s/openshift/cli:%s" $repo $tag -}}
{{- end -}}
{{- end -}}

{{- define "job.imagePullSecrets" -}}
{{- $g := .Values.global | default dict -}}
{{- $job := .Values.job | default dict -}}
{{- $secrets := $job.imagePullSecrets | default $g.imagePullSecrets | default list -}}
{{- if $secrets }}
imagePullSecrets:
{{- range $secrets }}
  - name: {{ . | quote }}
{{- end }}
{{- end -}}
{{- end -}}


{{/* Job runtime namespace: prefer platform-infra / gitops over target namespaces */}}
{{- define "job.namespace" -}}
{{- $job := .Values.job | default dict -}}
{{- $g := .Values.global | default dict -}}
{{- if $job.namespace -}}
{{- $job.namespace -}}
{{- else if $g.jobNamespace -}}
{{- $g.jobNamespace -}}
{{- else -}}
openshift-platform-infra
{{- end -}}
{{- end -}}

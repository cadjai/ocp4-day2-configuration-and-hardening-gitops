{{- define "chronyd.conf" -}}
#  Time Sync Service
#
{{- range .Values.ntpServers }}
server {{ . }} iburst minpoll 4 maxpoll {{ $.Values.ntpMaxpoll | default "4" }}
{{- end }}
driftfile /var/lib/chrony/drift
makestep 1.0 3
rtcsync
logdir /var/log/chrony
{{- end -}}

{{/**
Copyright (C) 2017-2019 Dremio Corporation. This file is confidential and private property.
**/}}

{{/*
Telemetry - Pod Node Selectors
*/}}
{{- define "dremio.telemetry.nodeSelector" -}}
{{- $telemetryNodeSelector := coalesce $.Values.telemetry.nodeSelector $.Values.nodeSelector -}}
{{- if $telemetryNodeSelector -}}
nodeSelector:
  {{- toYaml $telemetryNodeSelector | nindent 2 }}
{{- end -}}
{{- end -}}

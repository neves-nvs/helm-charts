{{/**
Copyright (C) 2017-2019 Dremio Corporation. This file is confidential and private property.
**/}}

{{/*
Opensearch - PreInstall Job Pod Node Selectors
*/}}
{{- define "dremio.opensearch.preInstallJob.nodeSelector" -}}
{{- $opensearchNodeSelector := coalesce $.Values.opensearch.preInstallJob.nodeSelector $.Values.opensearch.nodeSelector $.Values.nodeSelector -}}
{{- if $opensearchNodeSelector -}}
nodeSelector:
  {{- toYaml $opensearchNodeSelector | nindent 2 }}
{{- end -}}
{{- end -}}

{{/*
Opensearch -  OIDC Pod Node Selectors
*/}}
{{- define "dremio.opensearch.oidcProxy.nodeSelector" -}}
{{- $opensearchNodeSelector := coalesce $.Values.opensearch.oidcProxy.nodeSelector $.Values.opensearch.nodeSelector $.Values.nodeSelector -}}
{{- if $opensearchNodeSelector -}}
nodeSelector:
  {{- toYaml $opensearchNodeSelector | nindent 2 }}
{{- end -}}
{{- end -}}

{{/*
Opensearch - Pod Node Selectors
*/}}
{{- define "dremio.opensearch.nodeSelector" -}}
{{- $opensearchNodeSelector := coalesce $.Values.opensearch.nodeSelector $.Values.nodeSelector -}}
{{- if $opensearchNodeSelector -}}
nodeSelector:
  {{- toYaml $opensearchNodeSelector | nindent 2 }}
{{- end -}}
{{- end -}}

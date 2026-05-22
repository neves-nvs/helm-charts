{{/**
Copyright (C) 2017-2019 Dremio Corporation. This file is confidential and private property.
**/}}

{{/*
Opensearch - Storage Class
*/}}
{{- define "dremio.opensearch.storageClass" -}}
{{- $opensearchStorageClass := coalesce $.Values.opensearch.storageClass $.Values.storageClass -}}
{{- if $opensearchStorageClass -}}
storageClass: {{ $opensearchStorageClass }}
{{- end -}}
{{- end -}}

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
Opensearch - PreInstall Job Pod PriorityClassName 
*/}}
{{- define "dremio.opensearch.preInstallJob.priorityClassName" -}}
{{- $priorityClassName := coalesce $.Values.opensearch.preInstallJob.priorityClassName $.Values.opensearch.priorityClassName -}}
{{- if $priorityClassName -}}
priorityClassName: {{ $priorityClassName }}
{{- end -}}
{{- end -}}

{{/*
Opensearch - PreInstall Job Pod Tolerations
*/}}
{{- define "dremio.opensearch.preInstallJob.tolerations" -}}
{{- $tolerations := coalesce $.Values.opensearch.preInstallJob.tolerations $.Values.opensearch.tolerations $.Values.tolerations -}}
{{- if $tolerations -}}
tolerations:
  {{- toYaml $tolerations | nindent 2 }}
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
Opensearch - OIDC Pod PriorityClassName
*/}}
{{- define "dremio.opensearch.oidcProxy.priorityClassName" -}}
{{- $priorityClassName := coalesce $.Values.opensearch.oidcProxy.priorityClassName $.Values.opensearch.priorityClassName -}}
{{- if $priorityClassName -}}
priorityClassName: {{ $priorityClassName }}
{{- end -}}
{{- end -}}

{{/*
Opensearch - OIDC Pod Tolerations
*/}}
{{- define "dremio.opensearch.oidcProxy.tolerations" -}}
{{- $tolerations := coalesce $.Values.opensearch.oidcProxy.tolerations $.Values.opensearch.tolerations $.Values.tolerations -}}
{{- if $tolerations -}}
tolerations:
  {{- toYaml $tolerations | nindent 2 }}
{{- end -}}
{{- end -}}

{{/*
Opensearch - OIDC Pod Labels
*/}}
{{- define "dremio.opensearch.oidcProxy.podLabels" -}}
{{- $podLabels := coalesce $.Values.opensearch.oidcProxy.podLabels $.Values.podLabels -}}
{{- if $podLabels -}}
{{ toYaml $podLabels }}
{{- end -}}
{{- end -}}

{{/*
Opensearch - Tolerations
*/}}
{{- define "dremio.opensearch.tolerations" -}}
{{- $tolerations := coalesce $.Values.opensearch.tolerations $.Values.tolerations -}}
{{- if $tolerations -}}
tolerations:
  {{- toYaml $tolerations | nindent 2 }}
{{- end -}}
{{- end -}}

{{/*
Opensearch - PriorityClassName
*/}}
{{- define "dremio.opensearch.priorityClassName" -}}
{{- if $.Values.opensearch.priorityClassName -}}
priorityClassName: {{ $.Values.opensearch.priorityClassName }}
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

{{/*
Opensearch - Labels
*/}}
{{- define "dremio.opensearch.podLabels" -}}
{{- $labels := coalesce $.Values.opensearch.podLabels $.Values.podLabels -}}
{{- if $labels -}}
labels:
  {{- toYaml $labels | nindent 2 }}
{{- end -}}
{{- end -}}


{{/*
Opensearch - SecurityContexts for OpenSearchCluster pods.
*/}}
{{- define "dremio.opensearchcluster.podSecurityContext" -}}
{{- $opensearchClusterPodSecurityContext := $.Values.opensearch.clusterPodSecurityContext -}}
{{- if $opensearchClusterPodSecurityContext -}}
podSecurityContext:
  {{- toYaml $opensearchClusterPodSecurityContext | nindent 2 }}
{{- end -}}
{{- end -}}

{{/*
Opensearch - SecurityContexts for OpenSearchCluster containers.
*/}}
{{- define "dremio.opensearchcluster.securityContext" -}}
{{- $opensearchClusterSecurityContext := $.Values.opensearch.containerSecurityContext -}}
{{- if $opensearchClusterSecurityContext -}}
securityContext:
  {{- toYaml $opensearchClusterSecurityContext | nindent 2 }}
{{- end -}}
{{- end -}}

{{/*
OpenSearch - Service Name
*/}}
{{- define "dremio.opensearch.serviceName" -}}
  {{- .Values.opensearch.serviceName | default "opensearch-cluster" -}}
{{- end -}}

{{/*
OpenSearch - Service Port
*/}}
{{- define "dremio.opensearch.servicePort" -}}
  {{- .Values.opensearch.servicePort | default 9200 -}}
{{- end -}}

{{/*
Opensearch - Bootstrap Pod Node Selectors
*/}}
{{- define "dremio.opensearch.bootstrap.nodeSelector" -}}
{{- $bootstrapNodeSelector := coalesce $.Values.opensearch.bootstrap.nodeSelector $.Values.opensearch.nodeSelector $.Values.nodeSelector -}}
{{- if $bootstrapNodeSelector -}}
nodeSelector:
  {{- toYaml $bootstrapNodeSelector | nindent 2 }}
{{- end -}}
{{- end -}}

{{/*
Opensearch - Bootstrap Pod PriorityClassName 
*/}}
{{- define "dremio.opensearch.bootstrap.priorityClassName" -}}
{{- $priorityClassName := coalesce $.Values.opensearch.bootstrap.priorityClassName $.Values.opensearch.priorityClassName -}}
{{- if $priorityClassName -}}
priorityClassName: {{ $priorityClassName }}
{{- end -}}
{{- end -}}

{{/*
Opensearch - Bootstrap Pod Tolerations
*/}}
{{- define "dremio.opensearch.bootstrap.tolerations" -}}
{{- $bootstrapTolerations := coalesce $.Values.opensearch.bootstrap.tolerations $.Values.opensearch.tolerations $.Values.tolerations -}}
{{- if $bootstrapTolerations -}}
tolerations:
  {{- toYaml $bootstrapTolerations | nindent 2 }}
{{- end -}}
{{- end -}}

{{/*
Opensearch - PreInstall Job Annotations
*/}}
{{- define "dremio.opensearch.preInstallJob.annotations" -}}
{{- $annotations := coalesce $.Values.opensearch.preInstallJob.annotations $.Values.opensearch.annotations $.Values.annotations }}
annotations:
  "helm.sh/hook": pre-install,pre-upgrade
  "helm.sh/hook-delete-policy": before-hook-creation,hook-succeeded,hook-failed
  "helm.sh/hook-weight": "0"
  {{- if $annotations }}
  {{- toYaml $annotations | nindent 2 }}
  {{- end -}}
{{- end -}}

{{/*
Opensearch - PreInstall Job Pod Annotations
*/}}
{{- define "dremio.opensearch.preInstallJob.podAnnotations" -}}
{{- $podAnnotations := coalesce $.Values.opensearch.preInstallJob.podAnnotations $.Values.opensearch.podAnnotations $.Values.podAnnotations }}
{{- if $podAnnotations }}
annotations:
  {{- toYaml $podAnnotations | nindent 2 }}
{{- end -}}
{{- end -}}

{{/*
Opensearch - Keystore Job Annotations
*/}}
{{- define "dremio.opensearch.keystoreJob.annotations" -}}
{{- $annotations := coalesce $.Values.opensearch.keystoreJob.annotations $.Values.opensearch.annotations $.Values.annotations }}
annotations:
  "helm.sh/hook": pre-install,pre-upgrade
  "helm.sh/hook-delete-policy": before-hook-creation,hook-succeeded,hook-failed
  "helm.sh/hook-weight": "-4"
  {{- if $annotations }}
  {{- toYaml $annotations | nindent 2 }}
  {{- end -}}
{{- end -}}

{{/*
Opensearch - Keystore Job Pod Annotations
*/}}
{{- define "dremio.opensearch.keystoreJob.podAnnotations" -}}
{{- $podAnnotations := coalesce $.Values.opensearch.keystoreJob.podAnnotations $.Values.opensearch.podAnnotations $.Values.podAnnotations }}
{{- if $podAnnotations }}
annotations:
  {{- toYaml $podAnnotations | nindent 2 }}
{{- end -}}
{{- end -}}

{{/*
Opensearch - PostInstall Job Annotations
*/}}
{{- define "dremio.opensearch.postInstallJob.annotations" -}}
{{- $annotations := coalesce $.Values.opensearch.postInstallJob.annotations $.Values.opensearch.annotations $.Values.annotations }}
annotations:
  "helm.sh/hook": post-install,post-upgrade
  "helm.sh/hook-weight": "10"
  "helm.sh/hook-delete-policy": before-hook-creation,hook-succeeded,hook-failed
  {{- if $annotations }}
  {{- toYaml $annotations | nindent 2 }}
  {{- end -}}
{{- end -}}

{{/*
Opensearch - PostInstall Job Pod Annotations
*/}}
{{- define "dremio.opensearch.postInstallJob.podAnnotations" -}}
{{- $podAnnotations := coalesce $.Values.opensearch.postInstallJob.podAnnotations $.Values.opensearch.podAnnotations $.Values.podAnnotations }}
{{- if $podAnnotations }}
annotations:
  {{- toYaml $podAnnotations | nindent 2 }}
{{- end -}}
{{- end -}}

{{/*
Opensearch - Cert Rotation CronJob Annotations
*/}}
{{- define "dremio.opensearch.certRotationCronJob.annotations" -}}
{{- $annotations := coalesce $.Values.opensearch.certRotationCronJob.annotations $.Values.opensearch.annotations $.Values.annotations }}
{{- if $annotations }}
annotations:
  {{- toYaml $annotations | nindent 2 }}
{{- end -}}
{{- end -}}

{{/*
Opensearch - Cert Rotation CronJob Pod Annotations
*/}}
{{- define "dremio.opensearch.certRotationCronJob.podAnnotations" -}}
{{- $podAnnotations := coalesce $.Values.opensearch.certRotationCronJob.podAnnotations $.Values.opensearch.podAnnotations $.Values.podAnnotations }}
{{- if $podAnnotations }}
annotations:
  {{- toYaml $podAnnotations | nindent 2 }}
{{- end -}}
{{- end -}}

{{/*
Opensearch - PreDelete Job Annotations
*/}}
{{- define "dremio.opensearch.preDeleteJob.annotations" -}}
{{- $annotations := coalesce $.Values.opensearch.preDeleteJob.annotations $.Values.opensearch.annotations $.Values.annotations }}
annotations:
  "helm.sh/hook": pre-delete
  "helm.sh/hook-delete-policy": before-hook-creation,hook-succeeded
  {{- if $annotations }}
  {{- toYaml $annotations | nindent 2 }}
  {{- end -}}
{{- end -}}

{{/*
Opensearch - PreDelete Job Pod Annotations
*/}}
{{- define "dremio.opensearch.preDeleteJob.podAnnotations" -}}
{{- $podAnnotations := coalesce $.Values.opensearch.preDeleteJob.podAnnotations $.Values.opensearch.podAnnotations $.Values.podAnnotations }}
{{- if $podAnnotations }}
annotations:
  {{- toYaml $podAnnotations | nindent 2 }}
{{- end -}}
{{- end -}}

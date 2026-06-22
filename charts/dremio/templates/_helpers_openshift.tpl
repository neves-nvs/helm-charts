#
# Copyright (C) 2017-2019 Dremio Corporation. This file is confidential and private property.
#

{{/*
OpenShift - resolved SCC name.
Returns the SCC name that bindings should target:
- openshift.scc.name (non-empty) wins.
- Else if openshift.scc.create is true, returns "dremio-scc" (the default rendered name).
- Else returns an empty string, signalling the legacy useOpenShiftRoles path
  (bind to built-in nonroot / nonroot-v2).
*/}}
{{- define "dremio.openshift.scc.name" -}}
{{- $sccName := .Values.openshift.scc.name | default "" -}}
{{- if ne $sccName "" -}}
{{ $sccName }}
{{- else if .Values.openshift.scc.create -}}
dremio-scc
{{- end -}}
{{- end -}}

{{/*
OpenShift - enumeration of every Dremio service account that should be bound
to the resolved SCC when openshift.scc.create=true OR openshift.scc.name is
set. Used by openshift-roles.yaml. Emitted as a YAML list so the consuming
template can parse it back with `fromYamlArray`.

When adding a new top-level Dremio workload that owns its own service account,
add an entry here.
*/}}
{{- define "dremio.openshift.serviceAccounts" -}}
- label: coordinator
  name: {{ .Values.coordinator.serviceAccount }}
- label: engine-executor
  name: {{ .Values.engine.executor.serviceAccount }}
- label: engine-operator
  name: {{ .Values.engine.operator.serviceAccount }}
- label: catalog-server
  name: {{ .Values.catalog.serviceAccount }}
- label: catalog-services
  name: {{ .Values.catalogservices.serviceAccount }}
- label: mongodb
  name: {{ .Values.mongodb.serviceAccount }}
- label: opensearch
  name: {{ .Values.opensearch.serviceAccount }}
- label: zookeeper
  name: {{ .Values.zookeeper.serviceAccount }}
- label: nats
  name: {{ .Values.nats.serviceAccount.name }}
{{- end -}}

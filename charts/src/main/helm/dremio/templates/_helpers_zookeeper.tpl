{{/**
Copyright (C) 2017-2019 Dremio Corporation

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
**/}}

{{/*
Zookeeper - Memory Calculation
*/}}
{{- define "dremio.zookeeper.memory" -}}
{{- $heapMemory := sub (int $.Values.zookeeper.memory) 100 -}}
{{- $heapMemory -}}
{{- end -}}

{{/*
Zookeeper - Storage Class
*/}}
{{- define "dremio.zookeeper.storageClass" -}}
{{- $zookeeperStorageClass := coalesce $.Values.zookeeper.storageClass $.Values.storageClass -}}
{{- if $zookeeperStorageClass -}}
storageClassName: {{ $zookeeperStorageClass }}
{{- end -}}
{{- end -}}

{{/*
Zookeeper - Service Account
*/}}
{{- define "dremio.zookeeper.serviceAccount" -}}
{{- $zookeeperServiceAccount := coalesce $.Values.zookeeper.serviceAccount $.Values.serviceAccount -}}
{{- if $zookeeperServiceAccount -}}
serviceAccountName: {{ $zookeeperServiceAccount }}
{{- end -}}
{{- end -}}

{{/*
Zookeeper - StatefulSet Annotations
*/}}
{{- define "dremio.zookeeper.annotations" -}}
{{- $zookeeperAnnotations := coalesce $.Values.zookeeper.annotations $.Values.annotations -}}
{{- if $zookeeperAnnotations -}}
annotations:
  {{- toYaml $zookeeperAnnotations | nindent 2 }}
{{- end -}}
{{- end -}}

{{/*
Zookeeper - StatefulSet Labels
*/}}
{{- define "dremio.zookeeper.labels" -}}
{{- $zookeeperLabels := coalesce $.Values.zookeeper.labels $.Values.labels -}}
{{- if $zookeeperLabels -}}
labels:
  {{- toYaml $zookeeperLabels | nindent 2 }}
{{- end -}}
{{- end -}}

{{/*
Zookeeper - Pod Annotations
*/}}
{{- define "dremio.zookeeper.podAnnotations" -}}
{{- $coordiantorAnnotations := coalesce $.Values.zookeeper.podAnnotations $.Values.podAnnotations -}}
{{- if $coordiantorAnnotations -}}
annotations:
  {{- toYaml $coordiantorAnnotations | nindent 2 }}
{{- end -}}
{{- end -}}

{{/*
Zookeeper - Pod Labels
*/}}
{{- define "dremio.zookeeper.podLabels" -}}
{{- $zookeeperLabels := coalesce $.Values.zookeeper.podLabels $.Values.podLabels -}}
{{- if $zookeeperLabels -}}
{{ toYaml $zookeeperLabels }}
{{- end -}}
{{- end -}}

{{/*
Zookeeper - Pod Node Selectors
*/}}
{{- define "dremio.zookeeper.nodeSelector" -}}
{{- $zookeeperNodeSelector := coalesce $.Values.zookeeper.nodeSelector $.Values.nodeSelector -}}
{{- if $zookeeperNodeSelector -}}
nodeSelector:
  {{- toYaml $zookeeperNodeSelector | nindent 2 }}
{{- end -}}
{{- end -}}

{{/*
Zookeeper - Pod Tolerations
*/}}
{{- define "dremio.zookeeper.tolerations" -}}
{{- $zookeeperTolerations := coalesce $.Values.zookeeper.tolerations $.Values.tolerations -}}
{{- if $zookeeperTolerations -}}
tolerations:
  {{- toYaml $zookeeperTolerations | nindent 2 }}
{{- end -}}
{{- end -}}
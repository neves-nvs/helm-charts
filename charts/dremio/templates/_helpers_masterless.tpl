{{/**
Copyright (C) 2017-2019 Dremio Corporation. This file is confidential and private property.
**/}}

{{/* Master Name - returns dremio-masterless if masterless mode is enabled, otherwise dremio-master */}}
{{- define "dremio.master.name" -}}
{{- if $.Values.coordinator.masterless.enabled -}}
dremio-masterless
{{- else -}}
dremio-master
{{- end -}}
{{- end -}}

{{/* Masterless Conduit Service Name */}}
{{- define "dremio.masterless.conduit.serviceName" -}}
dremio-masterless-conduit
{{- end -}}

{{/* Masterless Enabled - returns true if masterless mode is enabled, otherwise false */}}
{{- define "dremio.masterless.enabled" -}}
{{- if $.Values.coordinator.masterless.enabled -}}true{{- else -}}false{{- end -}}
{{- end -}}

{{/* Masterless Replicas - returns the number of replicas for masterless mode */}}
{{- define "dremio.masterless.replicas" -}}
{{- if not $.Values.coordinator.masterless.enabled -}}
1
{{- else -}}
{{ $.Values.coordinator.masterless.replicas | default 2 }}
{{- end -}}
{{- end -}}

{{/* Masterless Pod Anti-Affinity - returns the pod anti-affinity configuration for non-masterless mode */}}
{{- define "dremio.masterless.podAntiAffinity" -}}
{{- if not $.Values.coordinator.masterless.enabled -}}
affinity:
  podAntiAffinity:
    requiredDuringSchedulingIgnoredDuringExecution:
      - labelSelector:
          matchExpressions:
            - key: "app"
              operator: In
              values:
              - dremio-coordinator
        topologyKey: "kubernetes.io/hostname"
{{- end -}}
{{- end -}}

{{/* Masterless Java Options - returns the Java options for masterless mode */}}
{{- define "dremio.masterless.javaOptions" -}}
{{- if $.Values.coordinator.masterless.enabled -}}
-Dservices.coordinator.master.enabled=false
-Ddremio_masterless=true
-Dservices.conduit.service-name={{ include "dremio.masterless.conduit.serviceName" $ }}
{{- else -}}
-Dservices.coordinator.master.enabled=true
{{- end -}}
{{- end -}}

{{/* Masterless Client Ports - returns the client ports configuration for masterless mode */}}
{{- define "dremio.masterless.clientPorts" -}}
{{- if or (le (int $.Values.coordinator.count) 0) $.Values.coordinator.masterless.enabled -}}
- containerPort: 31010
  name: client
- containerPort: 32010
  name: flight
{{- end -}}
{{- end -}}

{{/* Masterless Start Only One - returns the init container for non-masterless mode */}}
{{- define "dremio.masterless.startOnlyOne" -}}
{{- if not $.Values.coordinator.masterless.enabled -}}
- name: start-only-one-{{ include "dremio.master.name" $ }}
  {{- include "dremio.coordinator.containerSecurityContext" $ | nindent 2 }}
  image: {{ include "dremio.image" (dict "repository" $.Values.busyBox.image.repository "tag" $.Values.busyBox.image.tag "context" $) }}
  imagePullPolicy: {{ $.Values.busyBox.image.pullPolicy }}
  command: ["sh",
            "-c",
            "INDEX=${HOSTNAME##*-}; if [ $INDEX -ne 0 ]; then echo Only one master should be running.; exit 1; fi; "]
{{- end -}}
{{- end -}}

{{/* Master Pod Name - returns dremio-masterless-0 if masterless mode is enabled, otherwise dremio-master-0 */}}
{{- define "dremio.master.podName" -}}
{{- if $.Values.coordinator.masterless.enabled -}}
dremio-masterless-0
{{- else -}}
dremio-master-0
{{- end -}}
{{- end -}}

{{/* Master Service Hostname - returns the service hostname for routing to coordinator pods
     In masterless mode, uses the conduit service for load balancing across all coordinator pods.
     In traditional mode, uses the specific master pod hostname. */}}
{{- define "dremio.master.serviceHostname" -}}
{{- if $.Values.coordinator.masterless.enabled -}}
{{ include "dremio.masterless.conduit.serviceName" $ }}
{{- else -}}
{{ include "dremio.master.podName" $ }}.dremio-cluster-pod
{{- end -}}
{{- end -}}

{{/* Master Volume Claim Name - returns the volume claim name for the master pod */}}
{{- define "dremio.master.volumeClaimName" -}}
{{ include "dremio.master.name" $ }}-volume-{{ include "dremio.master.podName" $ }}
{{- end -}}

{{/* Master Auth Server Hostname - returns the auth server hostname for catalog external access */}}
{{- define "dremio.master.authServerHostname" -}}
{{ include "dremio.master.podName" $ }}.dremio-cluster-pod.{{ .Release.Namespace }}.svc.cluster.local
{{- end -}}

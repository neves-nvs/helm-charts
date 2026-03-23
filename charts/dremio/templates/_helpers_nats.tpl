{{/**
Copyright (C) 2017-2019 Dremio Corporation. This file is confidential and private property.
**/}}

{{/* Nats Service Name */}}
{{- define "dremio.nats.serviceName" -}}
  {{- $defaultName := printf "%s-nats" .Release.Name -}}
  {{- .Values.nats.serviceName | default $defaultName -}}
{{- end -}}

{{/* Nats Service Port */}}
{{- define "dremio.nats.servicePort" -}}
  {{- $defaultPort := 4222 -}}
  {{- ((((.Values.nats).config).nats).port) | default $defaultPort -}}
{{- end -}}

{{/* NATS client TLS Java system properties (for coordinator/master -D flags) */}}
{{- define "dremio.nats.client.tls.javaOptions" -}}
{{- if (((.Values.nats).client).tls).enabled }}
-Dservices.nats.tls.enabled=true
-Dservices.nats.tls.ca-file=/opt/dremio/nats-tls/ca.crt
{{- if (((.Values.nats).client).tls).clientSecret }}
-Dservices.nats.tls.client-cert-file=/opt/dremio/nats-client-tls/tls.crt
-Dservices.nats.tls.client-key-file=/opt/dremio/nats-client-tls/tls.key
{{- end -}}
{{- end -}}
{{- end -}}

{{/* NATS client TLS env vars (for catalog-services) */}}
{{- define "dremio.nats.client.tls.envs" -}}
{{- if (((.Values.nats).client).tls).enabled }}
- name: "services.nats.tls.enabled"
  value: "true"
- name: "services.nats.tls.ca-file"
  value: "/opt/dremio/nats-tls/ca.crt"
{{- if (((.Values.nats).client).tls).clientSecret }}
- name: "services.nats.tls.client-cert-file"
  value: "/opt/dremio/nats-client-tls/tls.crt"
- name: "services.nats.tls.client-key-file"
  value: "/opt/dremio/nats-client-tls/tls.key"
{{- end -}}
{{- end -}}
{{- end -}}

{{/* NATS client auth token env var (sourced from K8s Secret) */}}
{{- define "dremio.nats.client.auth.env" -}}
{{- if (((.Values.nats).client).auth).tokenSecret }}
- name: "services.nats.auth.token"
  valueFrom:
    secretKeyRef:
      name: {{ .Values.nats.client.auth.tokenSecret }}
      key: {{ .Values.nats.client.auth.tokenSecretKey | default "token" }}
{{- end -}}
{{- end -}}

{{/* NATS client TLS volume mounts */}}
{{- define "dremio.nats.client.tls.volumeMount" -}}
{{- if (((.Values.nats).client).tls).enabled }}
- name: nats-tls-ca
  mountPath: /opt/dremio/nats-tls
  readOnly: true
{{- if (((.Values.nats).client).tls).clientSecret }}
- name: nats-client-tls
  mountPath: /opt/dremio/nats-client-tls
  readOnly: true
{{- end -}}
{{- end -}}
{{- end -}}

{{/* NATS client TLS volumes (from K8s Secrets) */}}
{{- define "dremio.nats.client.tls.volume" -}}
{{- if (((.Values.nats).client).tls).enabled }}
- name: nats-tls-ca
  secret:
    secretName: {{ required "nats.client.tls.caSecret is required when nats.client.tls.enabled is true" .Values.nats.client.tls.caSecret }}
    items:
    - key: {{ .Values.nats.client.tls.caSecretKey | default "ca.crt" }}
      path: ca.crt
{{- if (((.Values.nats).client).tls).clientSecret }}
- name: nats-client-tls
  secret:
    secretName: {{ .Values.nats.client.tls.clientSecret }}
    items:
    - key: {{ .Values.nats.client.tls.clientSecretCertKey | default "tls.crt" }}
      path: tls.crt
    - key: {{ .Values.nats.client.tls.clientSecretKeyKey | default "tls.key" }}
      path: tls.key
{{- end -}}
{{- end -}}
{{- end -}}

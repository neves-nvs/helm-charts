
{{/**
Copyright (C) 2017-2019 Dremio Corporation. This file is confidential and private property.
**/}}

{{/*
Catalog Server - Dremio Catalog - App Name
*/}}
{{- define "dremio.catalog.app.name" -}}
dremio-catalog-server
{{- end -}}

{{/*
Catalog Server - Dremio Catalog- HTTP Port - Internal
*/}}
{{- define "dremio.catalog.ports.http.internal" -}}
9181
{{- end -}}

{{/*
Catalog - Dremio Catalog - HTTP Port - External
*/}}
{{- define "dremio.catalog.ports.http.external" -}}
8181
{{- end -}}

{{/*
Catalog Server - Dremio Catalog - Management Port - Internal
*/}}
{{- define "dremio.catalog.ports.mgmt.internal" -}}
9182
{{- end -}}

{{/*
Catalog Server - Dremio Catalog - Management Port - External
*/}}
{{- define "dremio.catalog.ports.mgmt.external" -}}
8182
{{- end -}}

{{/*
Catalog Server - Dremio Catalog - GRPC Port
*/}}
{{- define "dremio.catalog.ports.grpc" -}}
9000
{{- end -}}

{{/*
Catalog Server - Dremio Catalog - Server JVM Options
*/}}
{{- define "dremio.catalog.java.options" -}}
-Ddremio.debug.sysopt.dremio.catalog.enabled=true
-Dservices.dremio.catalog.uri={{ include "dremio.catalog.app.name" $ }}
-Dservices.dremio.catalog.port={{ include "dremio.catalog.ports.http.internal" $ }}
-Dservices.dremio.catalog.grpc.uri={{ include "dremio.catalog.app.name" $ }}-grpc
-Dservices.dremio.catalog.grpc.port={{ include "dremio.catalog.ports.grpc" $ }}
{{- end -}}

{{/*
Catalog Server - Dremio Catalog - Secrets - Credentials - S3
*/}}
{{- define "dremio.catalog.storage.credentials.s3" -}}
catalog-server-s3-storage-creds
{{- end -}}

{{/*
Catalog Server - Dremio Catalog - Secrets - Credentials - S3 - AWS Access Key ID
*/}}
{{- define "dremio.catalog.storage.credentials.s3.awsAccessKeyId" -}}
awsAccessKeyId
{{- end -}}

{{/*
Catalog Server - Dremio Catalog - Secrets - Credentials - S3 - AWS Secret Access Key
*/}}
{{- define "dremio.catalog.storage.credentials.s3.awsSecretAccessKey" -}}
awsSecretAccessKey
{{- end -}}

{{/*
Catalog Server - Dremio Catalog - Storage - Environment variables
*/}}
{{- define "dremio.catalog.storage.env" -}}
{{- if eq .Values.catalog.storage.type "S3" }}
- name: dremio.catalog.storage.type
  value: "{{ .Values.catalog.storage.type }}"
- name: dremio.catalog.storage.base-location
  value: "{{ .Values.catalog.storage.location }}"
- name: dremio.catalog.storage.s3-role-arn
  value: "{{ .Values.catalog.storage.s3.roleArn }}"
{{- if .Values.catalog.storage.s3.userArn }}
- name: dremio.catalog.storage.s3-user-arn
  value: "{{ .Values.catalog.storage.s3.userArn }}"
{{- end }}
{{- if .Values.catalog.storage.s3.externalId }}
- name: dremio.catalog.storage.s3-external-id
  value: "{{ .Values.catalog.storage.s3.externalId }}"
{{- end }}
{{- if .Values.catalog.storage.s3.region }}
- name: dremio.catalog.storage.s3-region
  value: "{{ .Values.catalog.storage.s3.region }}"
{{- end }}
- name: AWS_REGION
  value: "{{ .Values.catalog.storage.s3.region }}"
{{- if .Values.catalog.storage.s3.useAccessKeys }}
- name: AWS_ACCESS_KEY_ID
  valueFrom:
    secretKeyRef:
      name: {{ include "dremio.catalog.storage.credentials.s3" $ }}
      key: {{ include "dremio.catalog.storage.credentials.s3.awsAccessKeyId" $ }}
- name: AWS_SECRET_ACCESS_KEY
  valueFrom:
    secretKeyRef:
      name: {{ include "dremio.catalog.storage.credentials.s3" $ }}
      key: {{ include "dremio.catalog.storage.credentials.s3.awsSecretAccessKey" $ }}
{{- end }}
{{- else if eq .Values.catalog.storage.type "AZURE" }}
- name: dremio.catalog.storage.type
  value: "{{ .Values.catalog.storage.type }}"
- name: dremio.catalog.storage.base-location
  value: "{{ .Values.catalog.storage.location }}"
- name: dremio.catalog.storage.azure-tenant-id
  value: "{{ .Values.catalog.storage.azure.tenantId }}"
{{- if .Values.catalog.storage.azure.consentUrl }}
- name: dremio.catalog.storage.azure-consent-url
  value: "{{ .Values.catalog.storage.azure.consentUrl }}"
{{- end }}
{{- if .Values.catalog.storage.azure.multiTenantAppName }}
- name: dremio.catalog.storage.azure-multi-tenant-app-name
  value: "{{ .Values.catalog.storage.azure.multiTenantAppName }}"
{{- end }}
{{- else if eq .Values.catalog.storage.type "GCS" }}
- name: dremio.catalog.storage.type
  value: "{{ .Values.catalog.storage.type }}"
- name: dremio.catalog.storage.base-location
  value: "{{ .Values.catalog.storage.location }}"
- name: dremio.catalog.storage.gcs-service-account
  value: "{{ .Values.catalog.storage.gcs.serviceAccount }}"
{{- end }}
{{- end -}}

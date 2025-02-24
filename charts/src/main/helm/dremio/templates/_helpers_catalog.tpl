
{{/**
Copyright (C) 2017-2019 Dremio Corporation. This file is confidential and private property.
**/}}

{{/*
Catalog - Dremio Catalog GRPC Port
*/}}
{{- define "dremio.catalog.ports.grpc" -}}
9000
{{- end -}}

{{/*
Catalog - Dremio Catalog Management Port
*/}}
{{- define "dremio.catalog.ports.mgmt" -}}
9001
{{- end -}}

{{/*
Catalog Services - Dremio Catalog Services JVM Options
*/}}
{{- define "dremio.catalogservices.java.options" -}}
{{- if $.Values.catalogservices.enabled }}
-Dservices.dremiocatalog.services-port={{ include "dremio.catalog.ports.grpc" $ }}
-Dservices.dremiocatalog.services-uri=dremio-catalog-services-server
{{- end -}}
{{- end -}}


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
Catalog - Dremio Catalog - Internal - HTTP Port
*/}}
{{- define "dremio.catalog.internal.ports.http" -}}
9181
{{- end -}}

{{/*
Catalog - Dremio Catalog - Internal - URI
*/}}
{{- define "dremio.catalog.internal.uri" -}}
dremio-catalog-server
{{- end -}}

{{/*
Catalog - Dremio Catalog - External - HTTP Port
*/}}
{{- define "dremio.catalog.external.ports.http" -}}
8181
{{- end -}}

{{/*
Catalog - Dremio Catalog - Internal - Management Port
*/}}
{{- define "dremio.catalog.internal.ports.mgmt" -}}
9001
{{- end -}}

{{/*
Catalog - Dremio Catalog - External - Management Port
*/}}
{{- define "dremio.catalog.external.ports.mgmt" -}}
9001
{{- end -}}

{{/*
Catalog - Dremio Catalog - Internal - GRPC URI
*/}}
{{- define "dremio.catalog.internal.uri.grpc" -}}
dremio-catalog-server-grpc
{{- end -}}

{{/*
Catalog - Dremio Catalog - Internal - GRPC Port
*/}}
{{- define "dremio.catalog.internal.ports.grpc" -}}
50051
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

{{/*
Catalog Server - Dremio Catalog - Internal - Server JVM Options
*/}}
{{- define "dremio.catalog.internal.java.options" -}}
-Dservices.dremio.catalog.port={{ include "dremio.catalog.internal.ports.http" $ }}
-Dservices.dremio.catalog.uri={{ include "dremio.catalog.internal.uri" $ }}
-Ddremio.debug.sysopt.dremio.catalog.enabled=true
-Dservices.dremio.catalog.grpc.uri={{ include "dremio.catalog.internal.uri.grpc" $ }}
-Dservices.dremio.catalog.grpc.port={{ include "dremio.catalog.internal.ports.grpc" $ }}
{{- end -}}

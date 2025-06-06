{{/**
Copyright (C) 2017-2019 Dremio Corporation. This file is confidential and private property.
**/}}

{{/* Conduit Port */}}
{{- define "dremio.conduit.port" -}}
{{- $defaultPort := 45679 -}}
{{- ((.Values.conduit).port) | default $defaultPort -}}
{{- end -}}

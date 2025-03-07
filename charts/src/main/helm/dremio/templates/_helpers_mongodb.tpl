{{/**
Copyright (C) 2017-2019 Dremio Corporation. This file is confidential and private property.
**/}}

{{/*
MongoDB - Wait for MongoDB Init Container
Note: a Volume named "temp-dir" must be declared in the parent Pod template.
Note: this template is tailored for Bitnami MongoDB Helm Chart.
*/}}
{{- define "dremio.mongodb.waitForMongoInitContainer" -}}
- name: wait-for-mongo
  image: "{{ .Values.mongodb.image.registry }}/{{ .Values.mongodb.image.repository }}:{{ .Values.mongodb.image.tag }}"
  imagePullPolicy: {{ tpl .Values.imagePullPolicy . }}
  env:
    - name: MONGODB_CONNECTION_STRING
      value: "mongodb+srv://mongodb-headless.{{ .Release.Namespace }}.svc.cluster.local/?tls=false"
  command:
    - "sh"
    - "-c"
    - |
      while : ; do
        echo "Waiting for MongoDB connectivity..."
        if mongosh --no-db --quiet "$(MONGODB_CONNECTION_STRING)" --eval '
          disableTelemetry()
          let hello = db.hello()
          if ((hello.isWritablePrimary || hello.secondary) && hello.hosts.length > 1) {
            print("MongoDB service looks ready")
          } else {
            throw new Error("MongoDB service not ready, retrying in 5 seconds...")
          }'; then
          break
        fi
        sleep 5
      done
  securityContext:
    allowPrivilegeEscalation: false
    capabilities:
      drop:
      - ALL
    privileged: false
    readOnlyRootFilesystem: true
    runAsNonRoot: true
    runAsGroup: 65534
    runAsUser: 65534
  resources:
    limits:
      cpu: 100m
      memory: 200Mi
    requests:
      cpu: 100m
      memory: 200Mi
  volumeMounts:
    - name: temp-dir
      mountPath: /.mongodb
{{- end -}}

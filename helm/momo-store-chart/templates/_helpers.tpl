{{/* Шаблон общего Deployment */}}
{{- define "common.deploymentTemplate" }}
{{- $helmObjName := printf "%s-%s" .Release.Name .Chart.Name }}
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}-{{ .Chart.Name }}
  labels:
    app: {{ .Chart.Name }}
    app.kubernetes.io/version: {{ .Values.global.appVersion }}
    helm.sh/chart: "{{ .Chart.Name }}-{{ .Chart.Version }}"
    app.kubernetes.io/component: {{ .Chart.Name }}
    app.kubernetes.io/part-of: {{ .Release.Name }}
    env: production
spec:
  replicas: {{ .Values.replicas }}
  strategy:
{{ toYaml .Values.strategy | indent 4 }}
  selector:
    matchLabels:
      app: {{ .Chart.Name }}
  revisionHistoryLimit: {{ .Values.global.revisionHistoryLimit }}
  template:
    metadata:
      {{- if .Values.annotations }}
      annotations:
{{ toYaml .Values.annotations | indent 8 }}
      {{- end }}
      labels:
        app: {{ .Chart.Name }}
    spec:
      {{- if .Values.affinity }}
      affinity:
{{ toYaml .Values.affinity | indent 8 }}
      {{- end }}
      containers:
        - name: {{ .Chart.Name }}
          image: "{{ .Values.global.imageRepoPath}}/momo-store-{{ .Chart.Name }}:latest"
          imagePullPolicy: {{ .Values.global.imagePullPolicy }}
          {{- if or (.Values.configs) (.Values.secrets) }}
          env:
            {{- range $name, $cm := .Values.configs }}
            - name: {{ $name }}
              valueFrom:
                configMapKeyRef:
                  name: {{ $helmObjName }}
                  key: {{ $name }}
            {{- end }}
            {{- range $name, $secret := .Values.secrets }}
            - name: {{ $name }}
              valueFrom:
                secretKeyRef:
                  name: {{ $helmObjName }}
                  key: {{ $name }}
            {{- end }}
          {{- end }}
          {{- if .Values.ports }}
          ports:
{{ toYaml .Values.ports | indent 12 }}
          {{- end }}
          resources:
{{ toYaml .Values.resources | indent 12 }}
          {{- if .Values.livenessProbe }}
          livenessProbe:
{{ toYaml .Values.livenessProbe | indent 12 }}
          {{- end }}
          {{- if .Values.readinessProbe }}
          readinessProbe:
{{ toYaml .Values.readinessProbe | indent 12 }}
          {{- end }}
          {{- if .Values.volumes }}
          volumeMounts:
            {{- range $name, $volume := .Values.volumes }}
            - name: {{ $name }}
              mountPath: {{ $volume.mountPath }}
            {{- end }}
          {{- end }}
      imagePullSecrets:
        - name: {{ .Values.global.ImagePullSecretsName }}
      {{- if .Values.volumes }}
      volumes:
        {{- range $name, $volume := .Values.volumes }}
        - name: {{ $name }}
          {{- if eq $volume.type "configMap" }}
          configMap:
            name: {{ $volume.configMapName }}
          {{- else if eq $volume.type "persistentVolumeClaim" }}
          persistentVolumeClaim:
            claimName: {{ $volume.claimName }}
          {{- else if eq $volume.type "secret" }}
          secret:
            secretName: {{ $volume.secretName }}
          {{- end }}
        {{- end }}
      {{- end }}
{{- end }}

{{/* Шаблон общего Secret */}}
{{- define "common.secretTemplate" }}
{{- if .Values.secrets }}
apiVersion: v1
kind: Secret
metadata:
  name: {{ .Release.Name }}-{{ .Chart.Name }}
data:
  {{- range $name, $secret := .Values.secrets }}
  {{ $name }}: {{ $secret.value }}
  {{- end }}
type: Opaque
{{- end }}
{{- end }}

{{/* Шаблон общего Service */}}
{{- define "common.serviceTemplate" }}
apiVersion: v1
kind: Service
metadata:
  name: {{ .Release.Name }}-{{ .Chart.Name }}
  labels:
    app: {{ .Chart.Name }}
    app.kubernetes.io/version: {{ .Values.global.appVersion }}
    helm.sh/chart: "{{ .Chart.Name }}-{{ .Chart.Version }}"
    app.kubernetes.io/component: {{ .Chart.Name }}
    app.kubernetes.io/part-of: {{ .Release.Name }}
    env: production
spec:
  type: ClusterIP
  ports:
  {{- range .Values.service.ports }}
    - port: {{ .port }}
      targetPort: {{ .targetPort }}
      protocol: {{ .protocol }}
  {{ end }}
  selector:
    app: {{ .Chart.Name }}
{{- end }}

{{/* Шаблон общего ConfigMap */}}
{{- define "common.configMapTemplate" }}
{{- if .Values.configs }}
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ .Release.Name }}-{{ .Chart.Name }}
data:
  {{- range $name, $cm := .Values.configs }}
  {{ $name }}: {{ quote $cm.value }}
  {{- end }}
{{- end }}
{{- end }}


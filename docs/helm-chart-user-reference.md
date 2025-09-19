# Пользовательская инструкция Momo Store Helm Chart

## Overview
Helm chart для развертывания приложения Momo Store (frontend + backend) в Kubernetes.

## Global Configuration

### Основные параметры
```yaml
appVersion: 0.0.0
ImagePullSecretsName: docker-config-secret
imageRepoPath: "gitlab.praktikum-services.ru:5050/std-int-006-16/momo-store"
revisionHistoryLimit: 12
imagePullPolicy: Always
```

## Backend Service

### Конфигурация
- **Replicas**: 1
- **Strategy**: RollingUpdate (maxUnavailable: 1, maxSuravailable: 20%)
- **Port**: 8081 (HTTP)

### Ресурсы
```yaml
requests:
  cpu: 250m
  memory: 500Mi
limits:
  cpu: 500m
  memory: 1000Mi
```

### Probes
- **Liveness**: `/metrics` на порту 8081
- **Readiness**: `/products` на порту 8081

### Мониторинг
Аннотации для Prometheus:
- scrape: true
- path: /metrics
- port: 8081

### VPA (Vertical Pod Autoscaler)
Режим обновления: Off (только рекомендации)

## Frontend Service

### Ingress
- **Host**: momo-store.denisereda.ru
- **TLS**: Сертификат из secret `momo-store-cert`
- **Path**: / → frontend service (port 8080)

### Конфигурация
- **Replicas**: 1
- **Strategy**: RollingUpdate (maxUnavailable: 1, maxSuravailable: 20%)
- **Port**: 8080 (HTTP)

### Ресурсы
```yaml
requests:
  cpu: 250m
  memory: 500Mi
limits:
  cpu: 500m
  memory: 1000Mi
```

### Probes
- **Liveness**: `/` на порту 8080
- **Readiness**: `/products` на порту 8080

### Volumes
Конфигурация Nginx через ConfigMap:
- **Name**: nginx-config
- **Mount Path**: /etc/nginx/conf.d

## Особенности
- Все образы загружаются с использованием `imagePullSecrets`
- Политика загрузки образов: Always
- Сохранение истории ревизий: 12 версий
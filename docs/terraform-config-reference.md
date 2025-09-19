# Описание конфигурации инфраструктуры для развертывания приложения

## Overview
Terraform конфигурация для развертывания инфраструктуры приложения Momo Store в Yandex Cloud.

## Backend Configuration
```hcl
backend "s3" {
  endpoints = { s3 = "https://storage.yandexcloud.net" }
  bucket = "denisereda-momo-store-tfstate"
  region = "ru-central1"
  key    = "terraform.tfstate"
  
  skip_region_validation      = true
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_s3_checksum            = true
}
```
**Хранение состояния:** Yandex Object Storage (S3-совместимый)

## Modules

### 1. Network Module
```hcl
module "network" {
  source = "./modules/network"
  yc_app_namespace = var.yc_app_namespace
  yc_zone          = var.yc_zone
}
```
Создает сетевую инфраструктуру.

### 2. Kubernetes Cluster Module
```hcl
module "k8s_cluster" {
  source = "./modules/k8s-cluster"
  yc_app_namespace  = var.yc_app_namespace
  yc_zone           = var.yc_zone
  yc_cloud_id       = var.yc_cloud_id
  yc_folder_id      = var.yc_folder_id
  yc_platform_id    = var.yc_platform_id
  network_id        = module.network.network_id
  network_subnet_id = module.network.network_subnet_id
}
```
Разворачивает Kubernetes кластер.

### 3. Loki Module
```hcl
module "loki" {
  source = "./modules/loki"
  yc_app_namespace = var.yc_app_namespace
  yc_folder_id     = var.yc_folder_id
}
```
Настраивает систему логирования Loki.

## Outputs
```hcl
output "cluster_name" {
  description = "Kubernetes cluster name"
  value       = module.k8s_cluster.cluster_name
}
```

## Variables

### Общие переменные
| Variable | Description | Default |
|----------|-------------|---------|
| `yc_token` | Токен для провайдера YC | - |
| `yc_app_namespace` | Имя неймспейса приложения | `"momo-store"` |
| `yc_zone` | Зона доступности | `"ru-central1-a"` |
| `yc_cloud_id` | Идентификатор облака | `"b1g2hu0i29l6mmkrjdim"` |
| `yc_folder_id` | Идентификатор фолдера | `"b1g6g0fo7u66ct8472mv"` |
| `yc_platform_id` | Идентификатор платформы | `"standard-v3"` |

### Сетевые переменные
| Variable | Description | Default |
|----------|-------------|---------|
| `network_name` | Наименование сети | `"default"` |
| `network_id` | Идентификатор сети | `"enps73nelgl4b25pa60j"` |
| `network_subnet_id` | Идентификатор подсети | `"e9bkj5rgn6ek27v3d9sl"` |

### Kubernetes переменные
| Variable | Description | Default |
|----------|-------------|---------|
| `k8s_version` | Версия Kubernetes | `"1.30"` |

## Архитектура
1. **Сеть** → **Kubernetes кластер** → **Loki logging**
2. Состояние хранится в Yandex Object Storage
3. Все ресурсы создаются в зоне `ru-central1-a`

## Зависимости
- Модуль k8s_cluster зависит от модуля network
- Все модули используют общие переменные Yandex Cloud
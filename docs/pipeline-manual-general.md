# Документация на основной пайплайн CI/CD

-[Документация на пайплайн сборки backend](./pipeline-manual-backend.md)
-[Документация на пайплайн сборки frontend](./pipeline-manual-frontend.md)

## Overview
CI/CD pipeline для проекта Momo Store, состоящий из двух стадий: сборки (build) и развертывания (deploy).

## Stages
1. **build** - сборка компонентов приложения
2. **deploy** - развертывание в Kubernetes кластере

## Key Variables
- `VERSION: 1.0.${CI_PIPELINE_ID}` - версия сборки
- `CHART_NAME: "momo-store"` - имя Helm chart
- `RELEASE_NAME: "momo-store"` - имя релиза в Kubernetes
- `LOCAL_REPO_NAME: "praktikum"` - имя локального Helm репозитория

## Jobs

### build-frontend
**Stage:** build  
Запускает дочерний пайплайн из `/frontend/.gitlab-ci.yml` при изменениях в папке `frontend/`. Использует стратегию `depend` для связи с родительским пайплайном.

### build-backend  
**Stage:** build
Запускает дочерний пайплайн из `/backend/.gitlab-ci.yml` при изменениях в папке `backend/`. Аналогично использует стратегию `depend`.

### upload-chart
**Stage:** deploy  
**Image:** alpine/helm:latest  
Запаковывает Helm chart и загружает его в Nexus репозиторий. Запускается при изменениях в:
- папке `helm/`
- файле `.gitlab-ci.yml`

### deploy
**Stage:** deploy  
**Image:** alpine/helm:latest  
Развертывает приложение в Kubernetes кластере Yandex Cloud. Выполняет:
- Настройку доступа к Yandex Cloud
- Получение kubeconfig
- Добавление Helm репозитория
- Установку/обновление релиза

**Dependencies:** Требует завершения upload-chart, build-backend и build-frontend

**Environment:**  
- Name: deploy  
- URL: https://std-int-006-16.k8s.praktikum-services.tech/

## Triggers
Пайплайн активируется изменениями в соответствующих директориях:
- `frontend/**/*` - запуск frontend сборки
- `backend/**/*` - запуск backend сборки  
- `helm/**/*` или `.gitlab-ci.yml` - запуск деплоя
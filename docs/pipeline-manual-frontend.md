# Документация на пайплайн сборки frontend

## Overview
Конвейер для сборки, публикации и тестирования frontend-части приложения Momo Store.

## Stages
1. **build** - сборка Docker-образа
2. **release** - публикация образа в registry  
3. **test** - статический анализ кода

## Key Variables
- `VERSION: 1.0.${CI_PIPELINE_ID}` - версия сборки

## Jobs

### build
**Stage:** build  
Собирает Docker-образ для frontend с использованием Kaniko:
- Контекст: `frontend/`
- Dockerfile из папки frontend
- Без кэширования (`--cache=false`)

**Rules:** Пропускается если `SKIP_PIPELINE_FRONTEND = "true"`

### upload-image  
**Stage:** release  
Добавляет теги к собранному frontend-образу:
- Тег с номером версии
- Тег `latest`

**Dependencies:** Требует успешного выполнения build

### check-sast
**Stage:** test  
Выполняет статический анализ frontend-кода через SonarQube

**Запуск:** Ручной (manual) для ускорения pipeline
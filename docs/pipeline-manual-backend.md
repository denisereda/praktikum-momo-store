# Документация на пайплайн сборки backend

## Overview
Конвейер для сборки, публикации и тестирования backend-части приложения Momo Store.

## Stages
1. **build** - сборка Docker-образа
2. **release** - публикация образа в registry
3. **test** - статический анализ кода

## Key Variables
- `VERSION: 1.0.${CI_PIPELINE_ID}` - версия сборки

## Jobs

### build
**Stage:** build  
Собирает Docker-образ с использованием Kaniko. Использует:
- Контекст из папки `backend/`
- Аргумент сборки `VERSION`
- Кэширование для ускорения сборки

**Rules:** Пропускается если `SKIP_PIPELINE_BACKEND = "true"`

### upload-image
**Stage:** release  
Добавляет теги к собранному образу:
- Тег с версией (`$VERSION`)
- Тег `latest`

**Dependencies:** Требует успешного выполнения build

### check-sast
**Stage:** test  
Выполняет статический анализ кода через SonarQube.  
**Запуск:** ручной (manual) для ускорения прогона pipeline
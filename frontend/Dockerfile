# Стадия сборки сервиса
FROM node:16.20.0-alpine3.18 as builder

WORKDIR /app
COPY . .
RUN npm install

ENV NODE_ENV=production
RUN npm run build

# Стадия подготовки образа сервиса
FROM nginx:latest

USER root

WORKDIR /app

# Устанавливаем для пользователя nginx права на требуемые директории
RUN chown -R nginx:nginx /var/cache/nginx

# Создаем директорию для pid-файла и даем ей владельца nginx
# (меняем путь к nginx.pid через переменную окружения, так как стандартный путь /var/run/nginx.pid
# невозможен при использовании сборщика kaniko)
ENV NGINX_PID=/run/nginx.pid
RUN touch /run/nginx.pid && \
    chown nginx:nginx /run/nginx.pid

# Копируем пользовательский конфиг    
COPY ./default.conf /etc/nginx/conf.d/default.conf

# Копируем файлы сайта
COPY --chown=nginx:nginx --from=builder /app/dist ./frontend

# Экспонируем порт и устанавливаем команду старта
EXPOSE 8080
USER nginx
CMD ["nginx", "-g", "daemon off;"]
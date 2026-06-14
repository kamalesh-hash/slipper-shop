FROM php:8.2-cli

RUN apt-get update && apt-get install -y libsqlite3-dev && rm -rf /var/lib/apt/lists/*

RUN docker-php-ext-install pdo_sqlite

WORKDIR /app

COPY . .

RUN mkdir -p /app/database /data && chmod 755 /app/database /data

ENV SQLITE_PATH=/data/store.db
ENV PORT=8080

EXPOSE 8080

CMD sh -c "php -S 0.0.0.0:${PORT} -t /app /app/router.php"

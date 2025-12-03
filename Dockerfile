# Build image from nginx
FROM nginx:stable-alpine

LABEL Maintainer="Julien SIMONCINI <julien@ixys.dev>" \
      Description="Container Nginx with default config."

# Set timezone (Europe/Paris) de façon robuste
RUN apk add --no-cache tzdata \
    && cp /usr/share/zoneinfo/Europe/Paris /etc/localtime \
    && echo "Europe/Paris" > /etc/timezone \
    && apk del tzdata

# Ajout groupe + utilisateur www-data (uid 1000)
RUN if ! grep -q '^www-data:' /etc/group; then addgroup -S www-data; fi \
 && if ! grep -q '^www-data:' /etc/passwd; then adduser -u 1000 -D -S -G www-data www-data; fi

# Nettoyage des conf Nginx et webroot
RUN rm -rf /var/www/* /etc/nginx/conf.d/*

# Scripts & configuration
COPY config/nginx-*         /usr/local/bin/
COPY config/conf.d/*.conf   /etc/nginx/conf.d/
COPY config/*.conf          /etc/nginx/

# Droits & exécution des scripts
RUN chown -R www-data /etc/nginx/ \
    && chmod +x /usr/local/bin/nginx-*

# The PHP-FPM Host
ENV PHP_FPM_HOST="localhost"
ENV PHP_FPM_PORT="9000"
ENV NGINX_LOG_FORMAT="json"

# On suppose que la conf écoute sur 8080
EXPOSE 8080

# Switch User (non-root)
USER www-data

# Healthcheck & Entrypoint
HEALTHCHECK CMD ["nginx-healthcheck"]
ENTRYPOINT ["nginx-entrypoint"]
# Build image from nginx
FROM nginx:stable-alpine

LABEL Maintainer="Julien SIMONCINI <julien@h0m3.cloud>" \
      Description="Container Nginx with default config."

# set timezone
RUN cp /usr/share/zoneinfo/Europe/Paris /etc/localtime

# Ajout utilisateur www-data
RUN adduser -u 1000 -D -S -G www-data www-data

RUN rm -rf /var/www/* /etc/nginx/conf.d/*

COPY config/nginx-*         /usr/local/bin/
COPY config/conf.d/*.conf   /etc/nginx/conf.d/
COPY config/*.conf          /etc/nginx/

RUN chown -R www-data /etc/nginx/ && \
    chmod +x /usr/local/bin/nginx-*

# The PHP-FPM Host
## Localhost is the sensible default assuming image run on a k8S Pod
ENV PHP_FPM_HOST "localhost"
ENV PHP_FPM_PORT "9000"
ENV NGINX_LOG_FORMAT "json"

# For Documentation
EXPOSE 8080

# Switch User
USER www-data

# Add Healthcheck
HEALTHCHECK CMD ["nginx-healthcheck"]

# Add Entrypoint
ENTRYPOINT ["nginx-entrypoint"]
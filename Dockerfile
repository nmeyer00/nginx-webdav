ARG BASEIMAGE="library/alpine:3.22.1"
FROM ${BASEIMAGE}

ARG IMAGE_VERSION="dev"
ARG NGINX_UID="100"
ARG NGINX_GID="101"
ARG APK_UPGRADE="false"

LABEL org.opencontainers.image.authors="nmeyer"
LABEL org.opencontainers.image.title="NGINX Webdav Container"
LABEL org.opencontainers.image.version=$IMAGE_VERSION
LABEL org.opencontainers.image.description="Flexibel Apache Minimal Container"
LABEL org.opencontainers.image.source="https://gitlab.com/container6552434/nginx-webdav"

# Pre-create apache user/group with desired UID/GID before package install
RUN addgroup -g ${NGINX_GID} -S nginx && \
    adduser -u ${NGINX_UID} -G nginx -S -D -H nginx

RUN set -eux; \
    if [ "$APK_UPGRADE" = "true" ]; then \
        apk update && apk --no-cache upgrade; \
    fi; \
    apk add --no-cache nginx nginx-mod-http-dav-ext apache2-utils

COPY webdav.conf /etc/nginx/http.d/default.conf

# Write image version for runtime inspection
RUN printf "%s\n" "$IMAGE_VERSION" > /etc/image-version

RUN mkdir -p "/app" && chown -R nginx:nginx "/app"

VOLUME /app
USER nginx
WORKDIR /app
CMD [ "nginx",  "-g", "daemon off;" ]

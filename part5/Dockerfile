FROM debian:bookworm-slim
COPY server/server.c /tmp/server.c
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends nginx spawn-fcgi libfcgi0ldbl curl gcc libc6-dev libfcgi-dev \
    && gcc -Wall -Wextra -O2 /tmp/server.c -o /usr/local/bin/server -lfcgi \
    && apt-get purge -y --auto-remove gcc libc6-dev libfcgi-dev \
    && rm -rf /var/lib/apt/lists/* /tmp/server.c \
    && useradd --system --no-create-home appuser \
    && find / -xdev -type f -perm /6000 -exec chmod a-s {} +
COPY server/nginx/nginx.conf /etc/nginx/nginx.conf
USER appuser
HEALTHCHECK --interval=30s --timeout=3s CMD curl -f http://127.0.0.1:81/status || exit 1
CMD ["sh", "-c", "spawn-fcgi -a 127.0.0.1 -p 8080 /usr/local/bin/server && exec nginx -e /dev/stderr -g 'daemon off;'"]

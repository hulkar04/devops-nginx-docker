FROM debian:bookworm-slim
COPY server/server.c /tmp/server.c
COPY server/nginx/nginx.conf /etc/nginx/nginx.conf
RUN apt-get update \
    && apt-get install -y --no-install-recommends nginx spawn-fcgi libfcgi0ldbl gcc libc6-dev libfcgi-dev \
    && gcc -Wall -Wextra -O2 /tmp/server.c -o /usr/local/bin/server -lfcgi \
    && apt-get purge -y --auto-remove gcc libc6-dev libfcgi-dev \
    && rm -rf /var/lib/apt/lists/* /tmp/server.c
CMD ["sh", "-c", "spawn-fcgi -a 127.0.0.1 -p 8080 /usr/local/bin/server && exec nginx -g 'daemon off;'"]

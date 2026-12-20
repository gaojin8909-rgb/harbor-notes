# Harbor — small multi-region relay service (Render free Docker web service).
FROM golang:1.23-alpine AS refresh-build
WORKDIR /src
COPY refresh/ ./
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -o /refresh .

FROM alpine:3.20
RUN apk add --no-cache ca-certificates wget \
 && wget -qO /tmp/core.gz https://github.com/MetaCubeX/mihomo/releases/download/v1.19.33/mihomo-linux-amd64-v1.19.33.gz \
 && gunzip -c /tmp/core.gz > /usr/local/bin/core \
 && wget -qO /tmp/edge.tgz https://github.com/caddyserver/caddy/releases/download/v2.10.2/caddy_2.10.2_linux_amd64.tar.gz \
 && tar -xzf /tmp/edge.tgz -C /tmp caddy && mv /tmp/caddy /usr/local/bin/edge \
 && rm -f /tmp/core.gz /tmp/edge.tgz \
 && chmod +x /usr/local/bin/core /usr/local/bin/edge
COPY --from=refresh-build /refresh /usr/local/bin/refresh
COPY etc/app/ /etc/app/
COPY start.sh /usr/local/bin/start.sh
RUN chmod +x /usr/local/bin/start.sh /usr/local/bin/refresh
EXPOSE 10000
CMD ["/bin/sh", "/usr/local/bin/start.sh"]

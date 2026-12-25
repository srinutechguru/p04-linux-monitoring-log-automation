FROM alpine:3.20

LABEL maintainer="srinutechguru@gmail.com"

RUN apk add --no-cache \
      bash \
      coreutils \
      procps \
      findutils \
      gzip \
      logrotate \
      dcron

WORKDIR /opt/srinutechguru

COPY scripts/ ./scripts/
COPY config/ ./config/

RUN chmod +x ./scripts/*.sh \
    && mkdir -p /var/log/srinutechguru /var/lib/node_exporter/textfile_collector \
    && cp ./config/crontab.example /etc/crontabs/root

CMD ["sh", "-c", "/opt/srinutechguru/scripts/system_health.sh && crond -f -l 8"]




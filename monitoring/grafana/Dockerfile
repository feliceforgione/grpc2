# Grafana with its data sources built in, so the server needs no files from the
# repo. CI builds this from the monitoring/grafana folder.
FROM grafana/grafana:13.2.7

# Close critical vulnerabilities that the base image still ships, so the Grype
# scan passes:
# - Upgrade the Alpine packages, for the zlib fix (CVE-2026-4738).
# - Remove the bundled MySQL data source, which is built with a vulnerable Go
#   version and x/net (GO-2026-6612). We only use Prometheus, Tempo and Loki.
USER root
RUN apk upgrade --no-cache \
    && rm -rf /usr/share/grafana/data/plugins-bundled/mysql
USER 472

COPY provisioning /etc/grafana/provisioning

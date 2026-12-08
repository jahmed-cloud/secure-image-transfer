# Serves the Secure Image Transfer portal as a static page.
# nginx-unprivileged runs as a non-root user and listens on 8080.
FROM nginxinc/nginx-unprivileged:1.27.3-alpine

LABEL org.opencontainers.image.title="secure-image-transfer" \
      org.opencontainers.image.description="Secure image transfer and migration into Tier 0: interactive portal and flow diagrams" \
      org.opencontainers.image.authors="Junaid Ahmed" \
      org.opencontainers.image.url="https://jahmed.cloud"

COPY --chown=nginx:nginx Secure-Image-Transfer-Portal.html /usr/share/nginx/html/index.html
COPY --chown=nginx:nginx flows/ /usr/share/nginx/html/flows/

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/ || exit 1

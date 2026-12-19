# syntax=docker/dockerfile:1

# Download my healthcheck utility
ARG TARGETARCH
FROM scratch AS healthcheck-amd64
ADD --checksum=sha256:b9fb202a98fe33648b2db6b5f9c1f4506cb59d692e0995a8e4ee7314cfe3ef2b \
	https://github.com/viral32111/healthcheck/releases/download/2.0.1/healthcheck-linux-amd64-glibc /healthcheck
FROM scratch AS healthcheck-arm64
ADD --checksum=sha256:c392d955e04750593a5873c86f389d27fec99e7e5307e8cc07f9752bca408ead \
	https://github.com/viral32111/healthcheck/releases/download/2.0.1/healthcheck-linux-arm64-glibc /healthcheck
FROM healthcheck-${TARGETARCH} AS healthcheck

####################################################################################################

# Start from NGINX (Debian-based)
FROM nginx:stable

COPY --from=healthcheck --chown=0:0 --chmod=755 /healthcheck /usr/local/bin/healthcheck

# Create a persistent downloads directory
ARG DOWNLOAD_DIRECTORY_PATH=/var/lib/download
RUN mkdir -v -p ${DOWNLOAD_DIRECTORY_PATH} && \
	chown nginx:nginx ${DOWNLOAD_DIRECTORY_PATH} && \
	chmod 755 ${DOWNLOAD_DIRECTORY_PATH}
VOLUME ${DOWNLOAD_DIRECTORY_PATH}

# Remove the stock welcome & 50x pages
RUN rm -v -f \
		/usr/share/nginx/html/index.html \
		/usr/share/nginx/html/50x.html

# Add the static site & NGINX configuration from context
ARG WEB_DIRECTORY=/usr/share/nginx/html
COPY --chown=0:0 --chmod=u=rwX,go=rX public ${WEB_DIRECTORY}
COPY --chown=0:0 --chmod=u=rwX,go=rX nginx /etc/nginx

# Pre-compress text assets
RUN find ${WEB_DIRECTORY} -type f -size +255c \
		\( -name '*.html' -o -name '*.css' -o -name '*.js' -o -name '*.mjs' -o -name '*.svg' -o -name '*.json' -o -name '*.xml' -o -name '*.txt' -o -name '*.webmanifest' \) \
		-exec gzip -9 -k -n -f {} +

# Periodically check health
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --start-interval=2s --retries=3 \
	CMD [ "healthcheck", "--expect", "200", "http://127.0.0.1:80/status" ]

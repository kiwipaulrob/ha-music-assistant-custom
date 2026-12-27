# syntax=docker/dockerfile:1
FROM ghcr.io/music-assistant/base:1.5.2

ENV VIRTUAL_ENV=/app/venv
ENV PATH="$VIRTUAL_ENV/bin:$PATH"
ENV MASS_APP_VAR_SPOTIFY_CLIENT_ID="f6003033c0194d80b8260c9c08fc8257"

RUN set -xe \
  && apt-get update \
  && apt-get install -y --no-install-recommends jq htop git curl build-essential ca-certificates gnupg \
  && mkdir -p /etc/apt/keyrings \
  && curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg \
  && echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_22.x nodistro main" | tee /etc/apt/sources.list.d/nodesource.list \
  && apt-get update \
  && apt-get install -y nodejs \
  && corepack enable \
  && apt-get clean \
  && rm -rf /var/lib/apt/lists/*

VOLUME [ "/data" ]
EXPOSE 8095

RUN mkdir -p /app \
  && chmod 777 -R /app \
  && chmod 777 -R /tmp

COPY entrypoint.sh /app/entrypoint.sh

ENTRYPOINT ["/app/entrypoint.sh"]

ARG STACK=26
FROM heroku/heroku:${STACK} AS build
ARG STACK
ARG TAILSCALE_VERSION
COPY bin/ /buildpack/bin/
USER 1000:1000
RUN /buildpack/bin/compile /tmp/app /tmp/cache /tmp/env \
    && mkdir /tmp/out \
    && tar -C /tmp/app/bin -czf "/tmp/out/heroku-${STACK}.tgz" tailscale tailscaled

FROM scratch
COPY --from=build /tmp/out/ /

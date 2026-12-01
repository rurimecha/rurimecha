FROM alpine:3.22 AS certificates

FROM debian:bookworm-slim
COPY --from=certificates /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
RUN apt-get update \
    && apt-get install -y --no-install-recommends libgomp1 libssl3 \
    && rm -rf /var/lib/apt/lists/*
COPY media-tools /usr/local/bin/media-tools
COPY third_party /usr/share/doc/rurimecha/third_party
COPY rurimecha-core /usr/local/bin/rurimecha-core
ENV RURI_DEPLOYMENT_TYPE=container
EXPOSE 8080
VOLUME ["/data"]
ENTRYPOINT ["/usr/local/bin/rurimecha-core"]
CMD ["-data-dir", "/data"]

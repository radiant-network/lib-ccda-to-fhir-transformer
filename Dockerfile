# Base images are pinned by digest (a multi-arch index), so a rebuild uses the same bases;
# Dependabot proposes new digests.

# Build
FROM rust:1-slim-bookworm@sha256:2894403668800b13e1f4fb1bc7ef3e24698c7521f25881f689eca511ee1a961e AS build
WORKDIR /src
COPY Cargo.toml Cargo.lock ./
COPY crates ./crates
RUN cargo build --release --locked -p ccda2fhir-server --features otel

# Run: small image, non-root, no shell
FROM gcr.io/distroless/cc-debian12:nonroot@sha256:9dac0a79194e45a7da0158a9c6da57b217585af0786db3845d1f0ec1a0dd182f
COPY --from=build /src/target/release/ccda2fhir /usr/local/bin/ccda2fhir
# The MIT license asks for its notice to go with every copy, so the image carries it.
COPY LICENSE /usr/share/doc/ccda2fhir/LICENSE
ENV BIND_ADDR=0.0.0.0:8080
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD ["/usr/local/bin/ccda2fhir", "healthcheck", "--addr", "127.0.0.1:8080"]
ENTRYPOINT ["/usr/local/bin/ccda2fhir"]
CMD ["serve"]

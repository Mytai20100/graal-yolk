ARG JAVA_VERSION=21
FROM ghcr.io/graalvm/jdk-community:${JAVA_VERSION}

LABEL author="Custom" maintainer="mytai20100"
LABEL org.opencontainers.image.source="https://github.com/graalvm/container"
LABEL org.opencontainers.image.licenses=GFTC

# jdk-community image is Oracle Linux based -> use microdnf, not apt
# NOTE: "tini" is not available in the ol9/ol10 baseos repos, so it's downloaded
# directly as a static binary from its GitHub release instead.
RUN microdnf update -y \
    && microdnf install -y \
        curl \
        lsof \
        ca-certificates \
        openssl \
        git \
        tar \
        sqlite \
        fontconfig \
        tzdata \
        iproute \
        freetype \
        zip \
        unzip \
        shadow-utils \
        numactl \
        numactl-libs \
        glibc-langpack-en \
        glibc-langpack-vi \
    && microdnf clean all \
    && ln -sf /usr/lib64/libnuma.so.1 /usr/lib64/libnuma.so \
    && ldconfig \
    && ARCH=$(uname -m) \
    && if [ "$ARCH" = "aarch64" ]; then TINI_ARCH="arm64"; else TINI_ARCH="amd64"; fi \
    && curl -fsSL -o /usr/bin/tini "https://github.com/krallin/tini/releases/download/v0.19.0/tini-${TINI_ARCH}" \
    && chmod +x /usr/bin/tini

# UTF-8 locale so plugin/console output (e.g. Vietnamese) doesn't render as mojibake
ENV LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8 \
    LANGUAGE=en_US:en

# Pterodactyl/FeatherPanel requires a user named "container" with home /home/container
RUN useradd -m -d /home/container -s /bin/bash container

USER container
ENV USER=container HOME=/home/container
WORKDIR /home/container

COPY --chown=container:container ./entrypoint.sh /entrypoint.sh
USER root
RUN chmod +x /entrypoint.sh
USER container

ENTRYPOINT ["/usr/bin/tini", "-g", "--"]
CMD ["/entrypoint.sh"]
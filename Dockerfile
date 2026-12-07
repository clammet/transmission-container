FROM debian:trixie-slim AS build

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential ca-certificates cmake curl libcurl4-openssl-dev \
        libpsl-dev libssl-dev ninja-build pkg-config xz-utils \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
ARG TRANSMISSION_TAG
ARG TRANSMISSION_SHA256
RUN archive="transmission-${TRANSMISSION_TAG#v}.tar.xz" \
    && curl --fail --silent --show-error --location --retry 3 \
        "https://github.com/transmission/transmission/releases/download/${TRANSMISSION_TAG}/${archive}" \
        --output "$archive" \
    && printf '%s  %s\n' "$TRANSMISSION_SHA256" "$archive" | sha256sum --check \
    && tar -xf "$archive" --strip-components=1 \
    && rm "$archive"

RUN cmake -S . -B build -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DENABLE_DAEMON=ON \
        -DENABLE_GTK=OFF \
        -DENABLE_QT=OFF \
        -DENABLE_TESTS=OFF \
        -DINSTALL_DOC=OFF \
        -DWITH_CRYPTO=openssl \
    && cmake --build build --parallel "$(nproc)" \
    && DESTDIR=/stage cmake --install build --strip \
    && install -D -m 0644 COPYING /stage/usr/local/share/doc/transmission/COPYING \
    && cp -r licenses /stage/usr/local/share/doc/transmission/

FROM debian:trixie-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates libcurl4t64 libpsl5t64 libssl3t64 libstdc++6 \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 1000 transmission \
    && useradd --uid 1000 --gid transmission --home-dir /config --no-create-home transmission \
    && install -d -o transmission -g transmission /config /downloads

COPY --from=build /stage/usr/local/ /usr/local/

ENV TRANSMISSION_HOME=/config
USER 1000:1000
EXPOSE 9091/tcp 51413/tcp 51413/udp
ENTRYPOINT ["transmission-daemon", "--foreground"]
CMD ["--download-dir", "/downloads"]

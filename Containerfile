ARG BASE="nickblah/luajit:2.1-luarocks-trixie"
FROM ${BASE} AS builder

RUN apt-get update && apt-get -y upgrade \
    && apt-get -y --no-install-recommends \
    install build-essential=12.12 git=1:2.47.3-0+deb13u1

COPY ./src-repo/ /src
WORKDIR /src

RUN luarocks --tree /pkgdir/usr/local --local install cmark \
    && luarocks --tree /pkgdir/usr/local --local install lunamark \
    && luarocks --tree /pkgdir/usr/local --local install lua-discount \
    && luarocks --tree /pkgdir/usr/local make \
    && find /pkgdir -type f -exec sed -i -e 's!/pkgdir!!g' {} \;

FROM ${BASE} AS final

LABEL org.opencontainers.image.title="ldoc-debian"
LABEL org.opencontainers.image.description="Debian-based container image for LDoc, the Lua Documentation Generator"
LABEL org.opencontainers.image.authors="Colin Loeffler <that1guycolin@gmail.com>"
LABEL org.opencontainers.image.licenses="MIT"
LABEL org.opencontainers.image.url="https://github.com/that1guycolin/container-ldoc-debian/pkgs/container/ldoc-debian"
LABEL org.opencontainers.image.source="https://github.com/that1guycolin/container-ldoc-debiann"

COPY --from=builder /pkgdir /
RUN ldoc --version

WORKDIR /data

ENTRYPOINT ["/usr/local/bin/ldoc"]

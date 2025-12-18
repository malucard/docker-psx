FROM alpine AS base

ENV CHOST=x86_64-alpine-linux-musl
ENV TARGET=mipsel-none-elf
ENV SYSROOT=/usr/lib/mipsel-none-elf
ENV BINUTILS_VER=2.45.1
ENV GCC_VER=15.2.0

FROM base AS build

COPY build.sh /build.sh
RUN sh /build.sh && rm /build.sh

FROM base AS squash

COPY setup.sh /setup.sh
RUN sh /setup.sh && rm /setup.sh
COPY --from=build --exclude=*lto-dump --parents /usr/bin/mipsel-none-elf-* /
COPY --from=build --parents /usr/lib/gcc/mipsel-none-elf /
COPY --from=build --parents /usr/mipsel-none-elf /

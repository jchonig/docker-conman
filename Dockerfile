FROM lsiobase/alpine:3.25@sha256:9cf9f19db4a616d51a55899584f19932464f5c9323b315041dea25427f2848cd AS build

ARG CONMAN_VERSION=0.3.1

WORKDIR /src

RUN \
	echo "**** install build packages ****" && \
	apk add --no-cache build-base freeipmi-dev && \
	echo "**** build conman ****" && \
	curl -fsSL "https://github.com/dun/conman/releases/download/conman-${CONMAN_VERSION}/conman-${CONMAN_VERSION}.tar.xz" | \
		tar xJf - && \
	cd "conman-${CONMAN_VERSION}" && \
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var \
		--with-freeipmi && \
	make && \
	make install DESTDIR=/out

FROM lsiobase/alpine:3.25@sha256:9cf9f19db4a616d51a55899584f19932464f5c9323b315041dea25427f2848cd

ENV \
	HOME=/config \
	TZ=UTC

RUN \
	echo "**** install packages ****" && \
	apk upgrade --no-cache && \
	apk add --no-cache \
		freeipmi \
		inotify-tools \
		logrotate

COPY --from=build /out /

COPY --chmod=u=rwX,go=rX root /

EXPOSE 7890

VOLUME ["/config", "/logs"]

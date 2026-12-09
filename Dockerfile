FROM lsiobase/alpine:3.24@sha256:a57dfeed7fa7f1c4ae4586fc6ec694bd8d05e5874ed6e8cb77cc245899e26b64 AS build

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

FROM lsiobase/alpine:3.24@sha256:a57dfeed7fa7f1c4ae4586fc6ec694bd8d05e5874ed6e8cb77cc245899e26b64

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

COPY root /

EXPOSE 7890

VOLUME ["/config", "/logs"]

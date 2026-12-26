FROM lsiobase/alpine:3.25@sha256:183f330711b9265b94394562317df6b0cf33a676277fce85c5e1b4d7d2a7c4ab AS build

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

FROM lsiobase/alpine:3.25@sha256:183f330711b9265b94394562317df6b0cf33a676277fce85c5e1b4d7d2a7c4ab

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

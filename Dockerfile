FROM lsiobase/ubuntu:noble@sha256:8cb4fc6cc689464cd3a5c9af009a55e39f36e003b5ca37387acda491edf8738b

ARG DEBIAN_FRONTEND=noninteractive

ENV \
	HOME=/config \
	TZ=UTC

RUN \
	echo "**** install packages ****" && \
	apt-get update && \
	apt-get upgrade -y && \
	apt-get install -y --no-install-recommends \
		conman \
		cron \
		inotify-tools \
		logrotate && \
	echo "**** clean up ****" && \
	apt-get clean && \
	apt-get autoremove && \
	rm -rf /var/lib/apt/lists/*

COPY root /

EXPOSE 7890

VOLUME ["/config", "/logs"]

# docker-conman

A docker container to run [dun/conman](https://github.com/dun/conman).

The image is based on Alpine. Alpine doesn't package conman, so the
image builds it from the upstream release, with FreeIPMI support.

Image hosted at: `ghcr.io/jchonig/conman`

## Usage

### docker-compose

Compatible with docker-compose

```yaml
---
services:
  conman:
    image: ghcr.io/jchonig/conman
    container_name: conman
    environment:
      - PUID=1000
      - PGID=1000
      - TZ=Europe/London
    privileged: true  # When mounting /dev
    volumes:
      - PATHTO/config:/config
      - PATHTO/logs:/logs
      - /dev:/dev  # Optional
      - /run/udev:/run/udev:ro  # Optional
      # With /dev mounted on a systemd host, see Syslog below
      - /run/systemd/journal/dev-log:/run/systemd/journal/dev-log
    expose:
      - 7890
    devices:
      - /dev/ttyUSB00:/dev/ttyUSB00
    restart: unless-stopped
```

## Parameters

### Environment Variables (-e)

| Env       | Function                                      |
| --------- | --------------------------------------------- |
| PUID=1000 | for UserID - Set to UID that will run conman  |
| PGID=1000 | for GroupID - Set to GID that will run conman |
| TZ=UTC    | Specify a timezone to use EG UTC              |

### Volume Mappings (-v)

| Volume    | Function                                          |
| --------- | ------------------------------------------------- |
| /config   | This directory will contain conman.conf           |
| /logs     | This directory is for storing logfiles            |
| /dev      | Direct access to devices that appear after start  |
| /run/udev | Same as /dev                                      |

## Application Setup

- If /config/conman.conf does not exist, the default configuration
  file will be installed
- Map any serial devices into the container or mount /dev into the
  container
- Console logs in /logs named `*.log` are rotated weekly, or when
  they reach 5MB, and four compressed copies are kept. Log to /logs,
  or mount the same directory at /logs and your conman.conf logdir,
  and give each console a log name ending in `.log`.
- conmand is restarted when /config/conman.conf changes, and when a
  console's serial device is present but conmand doesn't have it
  open. conmand gives up on a device that goes away, and drops a
  console whose device is missing when it starts, so this reconnects
  a USB serial adapter that is unplugged or re-enumerated. Devices are
  checked when they appear in /dev and every 60 seconds.

### Syslog

The base image's cron daemon (busybox crond, which runs logrotate)
logs to syslog through `/dev/log`, and the image runs no syslog
daemon. When the container mounts the host's /dev on a systemd host,
`/dev/log` is the host's symlink to `/run/systemd/journal/dev-log`,
which doesn't exist in the container. Syslog then falls back to
`/dev/console`, and in a privileged container that is the host's
console, which gets crond's messages every minute.

Mount the journal's socket at the same path, as in the example above,
so the symlink resolves and these messages go to the host's journal
instead. Don't run a syslog daemon in the container when /dev is
mounted: it would replace the host's `/dev/log` with its own socket.

## Updates and security

- [Renovate](https://docs.renovatebot.com) opens pull requests for new
  base images (the lsiobase image is pinned by digest, so each rebuild
  of it is a pull request), new conman releases (`CONMAN_VERSION` in
  the `Dockerfile`) and GitHub Actions versions. CI builds those pull
  requests but doesn't publish an image for Renovate's branches.
- The daily scheduled build only builds and pushes when the published
  image has Alpine package updates; the image runs `apk upgrade` when
  it is built. Run the Build and Push workflow by hand with `force` to
  push anyway.
- A scan runs [Trivy](https://trivy.dev) daily, and after each build
  from `main`, on the published image, and reports fixable HIGH and
  CRITICAL vulnerabilities in the repository's Security tab. The scan
  fails while any are found; a rebuild fixes them.

## TODO

- [ ] Pass logrotate parameters as ENV variables?

#!/bin/sh
# Repo setup for podman/Containerfile.kide, run as root before any
# apt-get install, by podman/apt-setup.sh (see podman/base.conf; the apt proxy,
# PROXY, is already set up when it runs). Replace it for another base:
# whatever the base image needs so that apt finds every package the
# Containerfile installs (e.g. write the company mirror's deb822 file to
# /etc/apt/sources.list.d/ubuntu.sources, add its signing key), or nothing if
# its repos are already set up.
#
# The sources are the lists from $CONF_DIR/apt/ (already in place when this
# runs; they replace the base image's ubuntu.sources). They must enable
# universe: checked here, since most of the toolchain is in universe.
set -eu
grep -qsE '^Components:.*\buniverse\b|^deb[[:space:]].*[[:space:]]universe\b' \
    /etc/apt/sources.list.d/*.sources /etc/apt/sources.list.d/*.list \
  || { echo "repos.sh: universe is not enabled in /etc/apt/sources.list.d/" >&2; exit 1; }

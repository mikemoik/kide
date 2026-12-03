#!/bin/sh
# apt-setup.sh — apt setup for podman/Containerfile.kide, run as root in both
# stages before any apt-get install (copied in with $CONF_DIR's files at
# /tmp/conf). The same setup as ibn-dev's Containerfile, so kide builds on the
# plain Ubuntu base and on top of ibn-dev alike:
#   - APT::Sandbox::User root: apt downloads as root, not as _apt (gid 65534
#     is not mapped under rootless podman with a small subgid range:
#     "setgroups 65534 failed").
#   - sources: the lists from $CONF_DIR/apt/*.list (the prod host's, copied
#     in after checkout; podman/conf/apt/README.md) replace the base image's
#     (ubuntu.sources and sources.list are removed: the standard
#     archive.ubuntu.com mirrors are never used). No *.list there: the base
#     must already have its lists in /etc/apt/sources.list.d/ (ibn-dev does)
#     and no ubuntu.sources/sources.list left; otherwise the build stops.
#   - PROXY (podman/base.conf): /etc/apt/apt.conf.d/90ibn-dev-proxy (the same
#     file as ibn-dev's); empty: left as the base has it.
#   - $CONF_DIR/repos.sh: whatever else the base needs (checks universe).
# Then apt-get update.
set -eu
conf=/tmp/conf
echo 'APT::Sandbox::User "root";' >/etc/apt/apt.conf.d/90ibn-dev-sandbox
if ls "$conf"/apt/*.list >/dev/null 2>&1; then
  rm -f /etc/apt/sources.list.d/ubuntu.sources /etc/apt/sources.list
  cp "$conf"/apt/*.list /etc/apt/sources.list.d/
  chmod 644 /etc/apt/sources.list.d/*.list
  echo "apt uses only these lists:"
  ls "$conf"/apt/*.list | sed 's|.*/|  |'
elif [ -e /etc/apt/sources.list.d/ubuntu.sources ] || [ -e /etc/apt/sources.list ] \
  || ! ls /etc/apt/sources.list.d/*.list >/dev/null 2>&1; then
  echo "no apt lists in CONF_DIR/apt/ and the base has none of its own: copy the prod host's in (cp /etc/apt/sources.list.d/*.list podman/conf/apt/)" >&2
  exit 1
else
  echo "apt uses the base image's lists:"
  ls /etc/apt/sources.list.d/*.list | sed 's|.*/|  |'
fi
if [ -n "${PROXY:-}" ]; then
  printf 'Acquire::http::Proxy "%s";\nAcquire::https::Proxy "%s";\n' "$PROXY" "$PROXY" \
    >/etc/apt/apt.conf.d/90ibn-dev-proxy
  echo "apt uses the proxy $PROXY"
fi
"$conf"/repos.sh
apt-get update

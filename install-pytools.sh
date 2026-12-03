#!/bin/sh
# install-pytools.sh PREFIX [pip args…] — ruff + ty (Python linter/formatter +
# type checker, LSP) from the pip repo into PREFIX (os/ubu244: not built by
# build-ide.sh; their sources need Rust 1.92, noble has 1.91). Versions pinned
# in manifest/pip-tools.txt. The only kide step besides the package install
# that needs the network: the pip repo from pip's own config (/etc/pip.conf,
# ~/.config/pip/pip.conf, PIP_INDEX_URL, …) or the pip args given (e.g.
# --index-url URL, --proxy URL).
#
# Installed with --target into PREFIX/lib/kreatos-ide/pytools (static
# binaries in its bin/), linked into PREFIX/bin; a rerun replaces them.
# Called by install.sh and podman/Containerfile.kide, after build-ide.sh.
set -eu
[ $# -ge 1 ] || { echo "usage: install-pytools.sh PREFIX [pip args…]" >&2; exit 1; }
root=$(cd "$(dirname "$0")" && pwd)
prefix=$1
shift
target=$prefix/lib/kreatos-ide/pytools
rm -rf "$target"
mkdir -p "$prefix/bin"
# /usr/bin/python3: Ubuntu's (a venv's python3 may come first on PATH).
# --break-system-packages: --target writes nowhere near the system packages,
# but Ubuntu's pip refuses any install outside a venv without it (PEP 668).
/usr/bin/python3 -m pip install --no-cache-dir --break-system-packages "$@" \
  --target "$target" -r "$root/manifest/pip-tools.txt"
for tool in ruff ty; do
  ln -sf "../lib/kreatos-ide/pytools/bin/$tool" "$prefix/bin/$tool"
  "$prefix/bin/$tool" --version
done

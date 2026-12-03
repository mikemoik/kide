#!/usr/bin/env bash
# install.sh [--no-build] [PREFIX] — the whole install in one call:
#
#   curl -fsSL <REPO>/install.sh | KIDE_TARBALL=<REPO tarball URL> bash
#   curl -fsSL …/install.sh | KIDE_TARBALL=… bash -s -- --no-build   # config only, see build-ide.sh
#   ./install.sh [--no-build] [PREFIX]          # from a checkout (no download, no KIDE_TARBALL)
#
# The script holds no repo URL: piped from curl it needs KIDE_TARBALL (the
# tarball of the branch to install, from wherever the repo is hosted).
#
#   1. installs the missing Ubuntu packages (apt-get; asks for the sudo password)
#   2. piped from curl: downloads the repo tarball $KIDE_TARBALL to a temp dir
#   3. builds kreatos-ide offline into PREFIX (build-ide.sh, default ~/.local/kreatos-ide);
#      with --no-build only refreshes plugins, config, launcher and bashrc
#   4. installs ruff + ty from the pip repo (install-pytools.sh; skipped with
#      --no-build)
#   5. starts a new shell in which `kide` is on PATH
set -euo pipefail

# Ubuntu 24.04 (noble) packages, main + universe: the build toolchain (Rust
# 1.91 and Go 1.26 from noble-updates; the defaults are too old), tar, git
# (gitsigns, lazygit), file (yazi), the C/C++ tools kide uses from Ubuntu
# (clangd, clang-format, clang-tidy, gdb, lldb), tmux, fd-find + ripgrep + bat
# (fd: snacks file pickers; rg: grepprg, snacks grep pickers; bat: yazi preview
# highlighting), shfmt (formatter), python3-debugpy (nvim-dap), python3-pip
# (ruff + ty).
# The libraries C/C++ projects build against are not kide's: they are the
# ibn-dev build environment (separate repo, a container).
# All come from the box's configured apt sources; install.sh adds none.
PKGS=(gcc g++ make cmake python3 python3-pip rustc-1.91 cargo-1.91 golang-1.26-go
      findutils diffutils tar git openssh-client file clangd clang-format clang-tidy gdb lldb
      tmux fd-find ripgrep bat shfmt python3-debugpy)

log() { printf '\033[1m==> %s\033[0m\n' "$*"; }

# everything runs inside main, so bash has read the whole script before any
# command (sudo, apt-get) can read from stdin when it is piped from curl
main() {
  local missing=() p src tmp= no_build=0 prefix=

  # piped from curl (no checkout next to the script): the tarball URL must be
  # given; checked before apt-get so nothing is installed for nothing
  src=$(dirname "${BASH_SOURCE[0]:-}")
  if [ ! -f "$src/build-ide.sh" ] && [ -z "${KIDE_TARBALL:-}" ]; then
    echo "install.sh: set KIDE_TARBALL to the repo tarball URL, e.g." >&2
    echo "  curl -fsSL <REPO>/install.sh | KIDE_TARBALL=<REPO>/…/main.tar.gz bash" >&2
    exit 1
  fi

  for p in "${PKGS[@]}"; do
    dpkg-query -W -f='${Status}' "$p" 2>/dev/null | grep -q 'install ok installed' || missing+=("$p")
  done
  if ((${#missing[@]})); then
    log "installing Ubuntu packages: ${missing[*]}"
    if ((EUID == 0)); then apt-get install -y "${missing[@]}"
    else sudo apt-get install -y "${missing[@]}" </dev/tty
    fi
  fi

  if [ ! -f "$src/build-ide.sh" ]; then
    tmp=$(mktemp -d)
    trap "rm -rf '$tmp'" EXIT
    log "downloading $KIDE_TARBALL"
    curl -fL "$KIDE_TARBALL" | tar -xz -C "$tmp" --strip-components=1
    src=$tmp
  fi

  "$src/build-ide.sh" "$@"

  # ruff + ty: the same PREFIX as build-ide.sh (its first non-option argument)
  for p in "$@"; do
    if [ "$p" = --no-build ]; then no_build=1; elif [ -z "$prefix" ]; then prefix=$p; fi
  done
  if ((!no_build)); then
    log "ruff + ty (pip)"
    "$src/install-pytools.sh" "$(realpath -m "${prefix:-$HOME/.local/kreatos-ide}")"
  fi

  # a script cannot change its caller's PATH: replace it with a new shell that
  # reads ~/.bashrc (interactive terminals only)
  if [ -t 1 ] && { : </dev/tty; } 2>/dev/null; then
    [ -n "$tmp" ] && rm -rf "$tmp"
    log "new shell: run kide (exit returns to the previous shell)"
    exec bash -i </dev/tty
  fi
}

main "$@"

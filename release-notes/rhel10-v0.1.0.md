kide for `rhel10` (RHEL10, branch `os/rhel10`). First release of the RHEL10
port; same IDE as the RHEL9 kide (nvim 0.12.5 with the kreatos config, fish
4.9.3, yazi 26.1.22, lazygit 0.65.1, fzf 0.74.4, neocmakelsp 0.11.0, ruff
0.15.11 + ty, all built offline from `vendor/`).

Differences from RHEL9:

- **Repos: EPEL only, no CRB** (as on the prod RHEL10 host). Nothing kide
  installs needs CRB; fd-find, ripgrep and bat come from EPEL.
- **Packages from RHEL10** (checked on Rocky 10.3): rust-toolset 1.97,
  golang 1.27, cmake 3.31, clang-tools-extra + lldb 22, gdb 17, tmux 3.3a.
  The package list itself is unchanged.
- **Container:** default base `rockylinux:10`, or on top of ibn-dev rhel10
  (`--build-arg BASE=localhost/ibn-dev`, ibn-dev `rhel10-v0.1.0` or later).

Not yet tested: no image build and no host install on RHEL10 so far (the
package set was checked on Rocky 10.3 + EPEL with dnf only).

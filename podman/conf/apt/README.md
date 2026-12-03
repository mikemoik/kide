# podman/conf/apt — apt source lists for the image build

Every `*.list` file here (one-line `deb …` format, as in
`/etc/apt/sources.list.d/` on the prod host) goes into the image's
`/etc/apt/sources.list.d/`, and the base image's own sources
(`ubuntu.sources`, `sources.list`) are removed: apt reads only these lists, at
build time and in the container; the standard `archive.ubuntu.com` mirrors are
never used. No `*.list` here: the base image must bring its own lists in
`/etc/apt/sources.list.d/` (ibn-dev does: kide on top of it needs none here);
otherwise the build stops (`podman/apt-setup.sh`).

On prod, after checkout:

    cp /etc/apt/sources.list.d/*.list podman/conf/apt/

The lists must enable main and universe for noble (`repos.sh` checks universe).
A `signed-by=` keyring a list names must exist in the image (base image or
`repos.sh`); a mirror of the Ubuntu archive is signed with Ubuntu's key, which
the base image has. `*.list` is git-ignored here: the lists stay local.

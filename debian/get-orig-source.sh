#!/bin/sh
#
# Creates ../pybricks-micropython_<version>.orig.tar.xz from the release tag.
# The build needs the submodules in their place, so they are all in one tarball.
# Files that are not needed are listed in Files-Excluded in debian/copyright.

set -e

version="2.0.0"
tag="v1.11+pybricks${version}"
name="pybricks-micropython-${version}"

here=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

git clone --quiet --depth 1 --branch "$tag" https://github.com/pybricks/micropython "$tmp/$name"
cd "$tmp/$name"
date=$(git log -1 --format=%cI)
git submodule --quiet update --init --depth 1 lib/axtls lib/berkeley-db-1.xx ports/pybricks
git -C ports/pybricks submodule --quiet update --init --depth 1 lib/libfixmath
cd ..

tar --create --exclude=.git --sort=name --mtime="$date" --owner=0 --group=0 \
    --numeric-owner --file "$name.tar" "$name"
mk-origtargz --package pybricks-micropython --version "$version" \
    --copyright-file "$here/debian/copyright" --repack --compression xz \
    --directory "$here/.." "$name.tar"

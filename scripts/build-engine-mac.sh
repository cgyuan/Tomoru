#!/bin/sh
set -e
platform=${1:-darwin-arm64}
case $platform in
darwin-arm64) arch=arm64 ;;
darwin-amd64) arch=x86_64 ;;
*)
	echo "unknown platform $platform" >&2
	exit 2 ;;
esac
cd "$(dirname "$0")/../engine/mac"
swift build -c release --arch "$arch"
dest=../../app/resources/$platform/bin
mkdir -p "$dest"
rm -f "$dest/tomoru-engine"
cp "$(swift build -c release --arch "$arch" --show-bin-path)/tomoru-engine" "$dest/"
../../scripts/package-licenses.sh "$platform"
echo "built $dest/tomoru-engine"

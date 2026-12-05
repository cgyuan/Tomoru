#!/bin/sh
set -e
platform=${1:-darwin-arm64}
case $platform in
darwin-arm64) arch=arm64 ccarch=arm64 vendored=aarch64-apple-darwin ;;
darwin-amd64) arch=amd64 ccarch=x86_64 vendored=x86_64-apple-darwin ;;
*)
	echo "unknown platform $platform" >&2
	exit 2 ;;
esac
cd "$(dirname "$0")/../engine/asr"
res=../../app/resources/$platform
mkdir -p "$res/bin" "$res/licenses"
export CGO_ENABLED=1 GOOS=darwin GOARCH=$arch
export CC="/usr/bin/clang -arch $ccarch"
go build -trimpath -o "$res/bin/tomoru-asr" .

mod=$(go list -m -f '{{.Dir}}' github.com/k2-fsa/sherpa-onnx-go-macos)
for lib in libsherpa-onnx-c-api.dylib libonnxruntime.dylib; do
	rm -f "$res/bin/$lib"
	cp "$mod/lib/$vendored/$lib" "$res/bin/"
	chmod 755 "$res/bin/$lib"
done
bin="$res/bin/tomoru-asr"
for p in $(otool -l "$bin" | awk '/LC_RPATH/{getline; getline; print $2}'); do
	install_name_tool -delete_rpath "$p" "$bin"
done
install_name_tool -add_rpath @executable_path "$bin" 2>/dev/null
codesign -f -s - "$bin" 2>/dev/null
../../scripts/package-licenses.sh "$platform"
echo "built $bin"

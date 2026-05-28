unset CGO_CFLAGS
unset CGO_LDFLAGS
export GOOS=linux
export CGO_ENABLED=1

# amd64
export GOARCH=amd64
export CC=x86_64-linux-gnu-gcc
go build -tags linux -ldflags="-s -w" -trimpath -v \
-o ../build/linux/amd64/libopenim_sdk_ffi.so -buildmode=c-shared
chmod +x ../build/linux/amd64/libopenim_sdk_ffi.so
upx --best ../build/linux/amd64/libopenim_sdk_ffi.so

# arm64
unset CC
export GOARCH=arm64
export CC=aarch64-linux-gnu-gcc
go build -tags linux -ldflags="-s -w" -trimpath -v \
-o ../build/linux/arm64/libopenim_sdk_ffi.so -buildmode=c-shared
chmod +x ../build/linux/arm64/libopenim_sdk_ffi.so
upx --best ../build/linux/arm64/libopenim_sdk_ffi.so

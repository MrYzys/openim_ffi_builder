NDK_PATH=/Users/fangqi/Library/Android/sdk/ndk/26.1.10909125/toolchains/llvm/prebuilt/darwin-x86_64/bin

unset CGO_CFLAGS
unset CGO_LDFLAGS
export GOOS=android
export CGO_ENABLED=1

# arm64-v8a
export GOARCH=arm64
export CC=${NDK_PATH}/aarch64-linux-android21-clang
go build -buildmode=c-shared -ldflags="-linkmode=external -s -w" -o ../build/android/arm64-v8a/libopenim_sdk_ffi.so

# x86_64
export GOARCH=amd64
export CC=${NDK_PATH}/x86_64-linux-android21-clang
go build -buildmode=c-shared -ldflags="-linkmode=external -s -w" -o ../build/android/x86_64/libopenim_sdk_ffi.so

chmod +x ../build/android/arm64-v8a/libopenim_sdk_ffi.so
chmod +x ../build/android/x86_64/libopenim_sdk_ffi.so

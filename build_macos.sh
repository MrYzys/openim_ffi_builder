SDK_PATH=$(xcrun -sdk macosx --show-sdk-path)

# arm64 (Apple Silicon)
export CFLAGS_ARM64="-Os -mmacosx-version-min=13.0 -arch arm64 -isysroot $SDK_PATH"
export CGO_LDFLAGS_ARM64="-Os -mmacosx-version-min=13.0 -arch arm64 -isysroot $SDK_PATH"
CGO_ENABLED=1 GOARCH=arm64 GOOS=darwin CC="clang $CFLAGS_ARM64 $CGO_LDFLAGS_ARM64" go build -tags macosx -ldflags="-linkmode=external -s -w" -trimpath -v -o ../build/macos/arm64/libopenim_sdk_ffi.dylib -buildmode c-shared
strip -S ../build/macos/arm64/libopenim_sdk_ffi.dylib

# x86_64 (Intel)
export CFLAGS_X86_64="-Os -mmacosx-version-min=13.0 -arch x86_64 -isysroot $SDK_PATH"
export CGO_LDFLAGS_X86_64="-Os -mmacosx-version-min=13.0 -arch x86_64 -isysroot $SDK_PATH"
CGO_ENABLED=1 GOARCH=amd64 GOOS=darwin CC="clang $CFLAGS_X86_64 $CGO_LDFLAGS_X86_64" go build -tags macosx -ldflags="-linkmode=external -s -w" -trimpath -v -o ../build/macos/x86_64/libopenim_sdk_ffi.dylib -buildmode c-shared
strip -S ../build/macos/x86_64/libopenim_sdk_ffi.dylib

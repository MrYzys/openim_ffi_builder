SDK_PATH=$(xcrun -sdk iphoneos --show-sdk-path)
SIMULATOR_SDK_PATH=$(xcrun -sdk iphonesimulator --show-sdk-path)

# arm64 (device)
export CFLAGS="-arch arm64 -miphoneos-version-min=12.0 -isysroot $SDK_PATH"
export CGO_LDFLAGS="-arch arm64 -miphoneos-version-min=12.0 -isysroot $SDK_PATH"
CGO_ENABLED=1 GOARCH=arm64 GOOS=ios CC="clang $CFLAGS $CGO_LDFLAGS" go build -tags ios -ldflags "-s -w" -trimpath -v -o ../build/ios/device/libopenim_sdk_ffi_arm64 -buildmode c-archive
xcrun -sdk iphoneos clang -arch arm64 -fpic -shared -Wl,-all_load ../build/ios/device/libopenim_sdk_ffi_arm64 -framework CoreFoundation -framework Security -lresolv -miphoneos-version-min=12.0 -compatibility_version 1.0.0 -o ../build/ios/device/libopenim_sdk_ffi.dylib
rm -rf ../build/ios/device/libopenim_sdk_ffi_arm64
strip -S ../build/ios/device/libopenim_sdk_ffi.dylib

# x86_64 (simulator)
export CFLAGS="-arch x86_64 -miphoneos-version-min=12.0 -isysroot $SIMULATOR_SDK_PATH"
export CGO_LDFLAGS="-arch x86_64 -miphoneos-version-min=12.0 -isysroot $SIMULATOR_SDK_PATH"
CGO_ENABLED=1 GOARCH=amd64 GOOS=ios CC="clang $CFLAGS $CGO_LDFLAGS" go build -tags ios -ldflags "-s -w" -trimpath -v -o ../build/ios/simulator/libopenim_sdk_ffi_x86_64 -buildmode c-archive
xcrun -sdk iphonesimulator clang -arch x86_64 -fpic -shared -Wl,-all_load ../build/ios/simulator/libopenim_sdk_ffi_x86_64 -framework CoreFoundation -framework Security -lresolv -miphonesimulator-version-min=12.0 -compatibility_version 1.0.0 -o ../build/ios/simulator/libopenim_sdk_ffi.dylib
rm -rf ../build/ios/simulator/libopenim_sdk_ffi_x86_64
strip -S ../build/ios/simulator/libopenim_sdk_ffi.dylib

# Create Universal Framework (device + simulator combined)
mkdir -p ../build/ios/openim_sdk_ffi.framework
lipo -create ../build/ios/device/libopenim_sdk_ffi.dylib ../build/ios/simulator/libopenim_sdk_ffi.dylib -output ../build/ios/openim_sdk_ffi.framework/openim_sdk_ffi
cp ../build/ios/device/libopenim_sdk_ffi_arm64.h ../build/ios/openim_sdk_ffi.framework/openim_sdk_ffi.h

# Create Info.plist
cat > ../build/ios/openim_sdk_ffi.framework/Info.plist << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleExecutable</key>
	<string>openim_sdk_ffi</string>
	<key>CFBundleIdentifier</key>
	<string>com.openim.sdk.ffi</string>
	<key>CFBundleInfoDictionaryVersion</key>
	<string>6.0</string>
	<key>CFBundleName</key>
	<string>openim_sdk_ffi</string>
	<key>CFBundlePackageType</key>
	<string>FMWK</string>
	<key>CFBundleShortVersionString</key>
	<string>1.0</string>
	<key>CFBundleVersion</key>
	<string>1</string>
	<key>NSPrincipalClass</key>
	<string></string>
</dict>
</plist>
EOF

# Create xcframework as well
mkdir -p ../build/ios/framework-ios/openim_sdk_ffi.framework
cp ../build/ios/device/libopenim_sdk_ffi.dylib ../build/ios/framework-ios/openim_sdk_ffi.framework/openim_sdk_ffi
cp ../build/ios/device/libopenim_sdk_ffi_arm64.h ../build/ios/framework-ios/openim_sdk_ffi.framework/openim_sdk_ffi.h
cp ../build/ios/openim_sdk_ffi.framework/Info.plist ../build/ios/framework-ios/openim_sdk_ffi.framework/Info.plist

mkdir -p ../build/ios/framework-simulator/openim_sdk_ffi.framework
cp ../build/ios/simulator/libopenim_sdk_ffi.dylib ../build/ios/framework-simulator/openim_sdk_ffi.framework/openim_sdk_ffi
cp ../build/ios/device/libopenim_sdk_ffi_arm64.h ../build/ios/framework-simulator/openim_sdk_ffi.framework/openim_sdk_ffi.h
cp ../build/ios/openim_sdk_ffi.framework/Info.plist ../build/ios/framework-simulator/openim_sdk_ffi.framework/Info.plist

xcodebuild -create-xcframework \
  -framework ../build/ios/framework-ios/openim_sdk_ffi.framework \
  -framework ../build/ios/framework-simulator/openim_sdk_ffi.framework \
  -output ../build/ios/openim_sdk_ffi.xcframework

rm -rf ../build/ios/framework-ios ../build/ios/framework-simulator

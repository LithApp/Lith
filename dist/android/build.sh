#!/bin/bash

set -e
set -x
set -o pipefail

mkdir build_android
pushd build_android

if [ -z "${ANDROID_OPENSSL_PATH}" ]; then
    ANDROID_OPENSSL_PATH="${ANDROID_SDK_ROOT}/android_openssl/ssl_3"
fi

export QT_HOST_PATH="${QT_HOST_PATH:-${QT_ROOT_DIR}/../gcc_64}"
export CMAKE_PREFIX_PATH=${QT_ROOT_DIR}/lib/cmake
cmake .. -DCMAKE_BUILD_TYPE=Release -DIMGUR_API_KEY=$IMGUR_API_KEY -DCMAKE_INSTALL_PREFIX=installed -DCMAKE_TOOLCHAIN_FILE=$QT_ROOT_DIR/lib/cmake/Qt6/qt.toolchain.cmake -DANDROID_OPENSSL_PATH="${ANDROID_OPENSSL_PATH}" -DQT_ANDROID_BUILD_ALL_ABIS=ON

cmake --build . --target Lith -- -j2
gradle_log=$(mktemp)
trap 'rm -f "$gradle_log"' EXIT
for attempt in 1 2 3 4; do
    if cmake --build . --target apk -- -j2 2>&1 | tee "$gradle_log"; then
        break
    else
        status=$?
        if [ "$attempt" -eq 4 ] || ! grep -q 'Received status code 429' "$gradle_log"; then
            exit "$status"
        fi
        sleep $((30 * 2 ** (attempt - 1)))
    fi
done

popd

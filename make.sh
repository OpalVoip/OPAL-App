#!/bin/bash

set -e

function usage() {
  echo "Usage: $(basename $0) { configure | build | clean }"
  exit 1
}

[ -n "$1" ] || usage

ROOT="$(cd "$(dirname "$0")" && pwd)"

if [ "$(uname)" = "Darwin" ]; then
  BUILD_DIR="${ROOT}/build/macos"
  NPROC=$(sysctl -n hw.ncpu)
else
  BUILD_DIR="${ROOT}/build/linux"
  NPROC=$(nproc)
fi

while [ -n "$1" ]; do
  case "$1" in
    configure)
      echo "Configuring ..."
      cmake -S "${ROOT}/ptlib" -B "${BUILD_DIR}/ptlib"
      echo "=========================================================================="
      cmake -S "${ROOT}/opal" -B "${BUILD_DIR}/opal" -DOPAL_PTLIB_DIR="${BUILD_DIR}/ptlib"
      echo "=========================================================================="
      [ -e "${ROOT}/CMakeLists.txt" ] || cmake -DOPAL_NEW_APP_SOURCES=src -P "${ROOT}/opal/cmake/OPALNewApp.cmake"
      cmake -S "${ROOT}" -B "${BUILD_DIR}/app" -DAPP_PTLIB_DIR="${BUILD_DIR}/ptlib" -DAPP_OPAL_DIR="${BUILD_DIR}/opal"
      echo "=========================================================================="
      ;;
    build)
      if [ ! -f "${BUILD_DIR}/ptlib/CMakeCache.txt" ] || \
         [ ! -f "${BUILD_DIR}/opal/CMakeCache.txt" ] || \
         [ ! -f "${BUILD_DIR}/app/CMakeCache.txt" ]
      then
        echo "CMakeCache.txt not found."
        $0 configure
      fi
      echo "Building the project..."
      cmake --build "${BUILD_DIR}/ptlib" -j $NPROC
      echo "=========================================================================="
      cmake --build "${BUILD_DIR}/opal" -j $NPROC
      echo "=========================================================================="
      cmake --build "${BUILD_DIR}/app" -j $NPROC
      echo "=========================================================================="
      ;;
    clean)
      echo "Cleaning the project..."
      rm -rf "${BUILD_DIR}"
      ;;
    *)
      echo "Unknown command: $1"
      usage
      ;;
  esac
  shift
done

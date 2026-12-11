#!/bin/bash
# Builds the trimmed ICU data package in/icudt79l.dat from this repository's sources with ICU's own build
# (configure + make, ICU_DATA_FILTER_FILE=dat-filter.json).
# Kept: transliteration rules (translit/), likely subtags and locale metadata, normalization. Not kept: break
# iterator data (only Thai-Latin needs it: without it, Thai words are not separated).
# Not needed for builds: they use the committed in/icudt79l.dat (one file for all little-endian platforms,
# Windows included). Runs on Linux and macOS (on Windows: in WSL).
# usage: bash icu4c/source/data/build-dat.sh [build dir]   (default: a temporary directory)
set -euo pipefail
case "$(uname -s)" in
  Darwin) PLATFORM=macOS; JOBS=$(sysctl -n hw.ncpu) ;;
  *) PLATFORM=Linux; JOBS=$(nproc) ;;
esac
DATA=$(cd "$(dirname "$0")" && pwd)
B=${1:-$(mktemp -d)}
mkdir -p "$B" && cd "$B"
# ICU's build uses a prebuilt package from in/ if present instead of building the data from source.
DAT="$DATA/in/icudt79l.dat"
mv "$DAT" "$B/icudt79l.prebuilt.dat"
trap '[ -e "$DAT" ] || mv "$B/icudt79l.prebuilt.dat" "$DAT"' EXIT
ICU_DATA_FILTER_FILE="$DATA/dat-filter.json" "$DATA/../runConfigureICU" "$PLATFORM" \
  --disable-tests --disable-samples --disable-extras --disable-layoutex --disable-icuio \
  --with-data-packaging=archive > configure.log 2>&1
make -j"$JOBS" > make.log 2>&1
cp data/out/icudt79l.dat "$DAT"
ls -l "$DAT"

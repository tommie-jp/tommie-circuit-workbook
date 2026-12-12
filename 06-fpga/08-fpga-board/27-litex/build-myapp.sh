#!/bin/sh
# 自分の C (main.c) を LiteX の SoC 向けに作る。
# 使い方: litex_sim を走らせたフォルダで  sh <このフォルダ>/build-myapp.sh [build/sim]
# LiteX の手本のアプリ (litex_bare_metal_demo) を写し、main.c だけを差し替えて make する。
set -eu

BUILD=${1:-build/sim}
HERE=$(cd "$(dirname "$0")" && pwd)

if [ ! -f "$BUILD/software/include/generated/variables.mak" ]; then
  echo "error: $BUILD に SoC のソフトの生成物がありません。先に litex_sim を走らせます" >&2
  exit 1
fi

litex_bare_metal_demo --build-path="$BUILD"
rm -rf myapp
cp -r demo myapp
cd myapp
rm -f ./*.o ./*.d donut.c helloc.c hellocpp.cpp main.c demo.elf demo.elf.map demo.bin
cp "$HERE/main.c" .
sed -i 's/^OBJECTS   = .*/OBJECTS   = crt0.o main.o/; s/demo\.bin/myapp.bin/g; s/demo\.elf/myapp.elf/g' Makefile

case "$BUILD" in
  /*) make BUILD_DIR="$BUILD" ;;
  *)  make BUILD_DIR="../$BUILD" ;;
esac
ls -l myapp.bin

#!/bin/sh
# fpga:sim の題が借りる外部の物を、決めたコミットで out/fpga-deps/ に取る (コミットしない)。
# 使い方: npm run fpga:deps   (git が要る。取ってあれば何もしない)
#   soft-fpga — 4 章・11 章の harness.cpp と 6502 の RTL (cpu_65c02.v)。https://github.com/tommie-jp/soft-fpga
#   picorv32  — 11-13・11-17 の RISC-V の CPU。https://github.com/YosysHQ/picorv32 (ISC ライセンス)
set -eu
cd "$(dirname "$0")/../.."
DEPS=out/fpga-deps
mkdir -p "$DEPS"

fetch() { # 名前 URL コミット
  dir="$DEPS/$1"
  if [ -d "$dir/.git" ] && [ "$(git -C "$dir" rev-parse HEAD)" = "$3" ]; then
    echo "fpga:deps: $1 は取ってある ($3)"
    return
  fi
  rm -rf "$dir"
  git init -q "$dir"
  git -C "$dir" fetch -q --depth 1 "$2" "$3"
  git -C "$dir" -c advice.detachedHead=false checkout -q FETCH_HEAD
  echo "fpga:deps: $1 を取った ($3)"
}

fetch soft-fpga https://github.com/tommie-jp/soft-fpga.git 5e2acd5676880b4dacf2f2a5d829bde99919e292
# 6502 (cpu_65c02.v・ALU.v) と 8080 (vm80a) の RTL は soft-fpga のサブモジュール
for sub in examples/04-6502/verilog/hoglet examples/06-8080/verilog/vm80a; do
  if [ -z "$(ls -A "$DEPS/soft-fpga/$sub" 2>/dev/null)" ]; then
    git -C "$DEPS/soft-fpga" submodule update -q --init --depth 1 "$sub"
    echo "fpga:deps: soft-fpga の $sub を取った"
  fi
done
# 11-9 の CP/M 2.2 の CCP+BDOS の像 (z80pack の cpm.bin)。中身の MD5 で確かめる
CPM="$DEPS/z80pack-cpm.bin"
if [ ! -f "$CPM" ]; then
  curl -fsSL -o "$CPM.tmp" https://raw.githubusercontent.com/udo-munk/z80pack/1cf2c6799c6ab31701fb49488da8dfa8400ac32e/cpmsim/srccpm2/cpm.bin
  echo "755f75da5bcd0581fc89e436881f02e2  $CPM.tmp" | md5sum -c --quiet -
  mv "$CPM.tmp" "$CPM"
  echo "fpga:deps: z80pack の cpm.bin を取った"
fi
fetch picorv32 https://github.com/YosysHQ/picorv32.git ef203c2b0a3fb793280f5114941416c425c5b461

#!/bin/bash
# 11-16 の確かめ (PC の側)。
#  1. blink.c を機械語にし (GCC があるとき)、PicoRV32 の枠で反転の間隔 (クロックと命令の数) を数える
#  2. 本文の rv116.cpp と 5-5 の board.h を Markdown から取り出し、替え玉の GPIO で PC で回す (16-rv-pico-pc.cpp)
# .uf2 のビルドと picoemu は本文の手順 (Docker) で別に行う
# 使い方: PICORV32=<picorv32.v の置き場> bash 16-rv-pico-run.sh   (Verilator 5.x・iverilog・g++・python3 が要る)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE"
CH5="$HERE/../../05-soft-fpga-pico"
B="${OUT:-${TMPDIR:-/tmp}/rv-11-16}"
CROSS=${CROSS:-riscv-none-elf-}
: "${PICORV32:?PICORV32 に picorv32.v の置き場を入れる}"
rm -rf "$B"; mkdir -p "$B"

# 1. 機械語と、反転の間隔
if command -v "${CROSS}gcc" > /dev/null; then
  "${CROSS}gcc" -march=rv32i -mabi=ilp32 -Os -ffreestanding -nostdlib -Wall -T 13-link.ld -o "$B/blink.elf" 13-start.S 16-blink.c
  "${CROSS}objcopy" -O binary "$B/blink.elf" "$B/blink.bin"
  od -An -tx4 -v -w4 "$B/blink.bin" | tr -d ' ' > "$B/blink.hex"
  if cmp -s "$B/blink.hex" 16-blink.hex; then echo "PASS 16-blink.hex は作り直した物と同じ ($(wc -c < "$B/blink.bin") バイト)"; else echo "FAIL 16-blink.hex と違う"; exit 1; fi
else
  echo "GCC (${CROSS}gcc) が無いので、置いてある 16-blink.hex を使う"
fi
SRC="13-rv-frame.v 13-rv-cpu-picorv32.v 12-apple1-fpga-uart-tx.v $PICORV32 13-rv-tb.v"
iverilog -g2012 -DRV_PICO -DRISCV_FORMAL -o "$B/iv" $SRC
vvp -n "$B/iv" +hex=16-blink.hex +pins=4 +max=400000 | grep -v -e 'finish called' -e 'Not enough words' | tee "$B/tb.txt"
grep -q 'ピン 0 の 4 回めの反転: 92933 クロックめ。前の反転から 15019 クロック、3004 命令' "$B/tb.txt" \
  && echo "PASS 反転の間隔は 15019 クロック・3004 命令" || { echo "FAIL 反転の間隔"; exit 1; }

# 2. 本文のプログラムを PC で回す
extract() {  # extract <md> <見出しの行> : その行のあとの最初のコードブロックを出す
  python3 -I - "$1" "$2" <<'PY'
import sys
lines = open(sys.argv[1], encoding='utf-8').read().split('\n')
i = lines.index(sys.argv[2])
while not lines[i].startswith('```'): i += 1
j = i + 1
while not lines[j].startswith('```'): j += 1
print('\n'.join(lines[i + 1:j]))
PY
}
extract "$CH5/05-clock-measure.md" '`board.h`:' > "$B/board.h"
extract "$HERE/../16-picorv32-soft-fpga.md" '`rv116.cpp`:' > "$B/rv116.cpp"
extract "$CH5/26-system-tasks.md" '## `$readmemh` を `initial` 文に置き換える' > "$B/hex2init.py"
sed -e 's/while (true)/while (g_run())/' -e 's/int main()/void target_main()/' "$B/rv116.cpp" > "$B/rv116_pc.cpp"
mkdir -p "$B/v"
cp 13-rv-frame.v "$B/v/rv_frame.v"; cp 13-rv-cpu-picorv32.v "$B/v/rv_cpu.v"; cp 12-apple1-fpga-uart-tx.v "$B/v/uart_tx.v"
cp "$PICORV32" "$B/v/picorv32.v"; cp 16-rv-pico.vlt "$B/v/lint.vlt"
python3 -I "$B/hex2init.py" 16-blink.hex ram > "$B/v/ram_init.vh"
( cd "$B/v" && verilator --cc --no-timing --no-trace -Wall --prefix Vrv_frame --top-module rv_frame \
    -DRV_RAM_INIT -GCLK_HZ=16 -GBAUD=1 -O3 --Mdir "$B/pc" lint.vlt rv_frame.v rv_cpu.v uart_tx.v picorv32.v > "$B/verilate.log" 2>&1 )
echo "PASS verilate.sh と同じ指定で C++ にできた (-Wall、警告 0 件)"
make -s -C "$B/pc" -f Vrv_frame.mk OPT_FAST=-O2 Vrv_frame__ALL.a
VR="$(verilator --getenv VERILATOR_ROOT)"
g++ -std=c++17 -O2 -I"$B" -I"$B/pc" -I"$CH5/sim/pcstub" -I"$VR/include" -I"$VR/include/vltstd" \
    "$HERE/16-rv-pico-pc.cpp" "$CH5/sim/pcstub/defs.cpp" "$B/pc/Vrv_frame__ALL.a" \
    "$VR/include/verilated.cpp" "$VR/include/verilated_threads.cpp" -o "$B/pc-tb" -pthread
"$B/pc-tb"

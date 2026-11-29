#!/bin/sh
# 11-13 の確かめ: hello.c を GCC で RV32I の機械語にし、枠 (rv_frame) に PicoRV32 を差して走らせる
# 使い方: PICORV32=<picorv32.v の置き場> sh 13-rv-run.sh
#   Verilator 5.x・iverilog が要る。RISC-V の GCC (riscv-none-elf-gcc など) が無ければ、置いてある 13-hello.hex を使う
#   PICORV32 は https://github.com/YosysHQ/picorv32 の picorv32.v。CROSS は GCC の名前の頭 (既定 riscv-none-elf-)
set -eu
cd "$(dirname "$0")"
OUT=${OUT:-${TMPDIR:-/tmp}/rv-11-13}
CROSS=${CROSS:-riscv-none-elf-}
: "${PICORV32:?PICORV32 に picorv32.v の置き場を入れる}"
mkdir -p "$OUT"

# 1. C を機械語にする (GCC があるとき)。できた .hex が置いてある物と同じかも見る
if command -v "${CROSS}gcc" > /dev/null; then
  "${CROSS}gcc" -march=rv32i -mabi=ilp32 -Os -ffreestanding -nostdlib -Wall \
    -T 13-link.ld -o "$OUT/hello.elf" 13-start.S 13-hello.c
  "${CROSS}objcopy" -O binary "$OUT/hello.elf" "$OUT/hello.bin"
  od -An -tx4 -v -w4 "$OUT/hello.bin" | tr -d ' ' > "$OUT/hello.hex"
  "${CROSS}objdump" -d -M no-aliases "$OUT/hello.elf" > "$OUT/hello.lst"
  echo "$("${CROSS}gcc" --version | head -1): hello.bin $(wc -c < "$OUT/hello.bin") バイト、$(wc -l < "$OUT/hello.hex") 語"
  echo "命令の種類: $(grep -E '^ +[0-9a-f]+:' "$OUT/hello.lst" | awk '{print $3}' | sort | uniq -c | awk '{printf "%s %s  ", $2, $1}')"
  if cmp -s "$OUT/hello.hex" 13-hello.hex; then echo "13-hello.hex と同じ"; else echo "FAIL: 13-hello.hex と違う"; exit 1; fi
else
  echo "GCC (${CROSS}gcc) が無いので、置いてある 13-hello.hex を使う"
fi

# 2. lint。自分で書いた枠と差し口は -Wall で 0 件にする。PicoRV32 の中の警告は数だけ出す
#    (picorv32.v だけが `timescale を持つので TIMESCALEMOD は外す)
verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-TIMESCALEMOD --quiet-stats --top-module rv_frame \
  13-rv-frame.v 13-rv-cpu-picorv32.v 12-apple1-fpga-uart-tx.v "$PICORV32" 2> "$OUT/lint.log" && true
n=$(grep -c '^%Warning' "$OUT/lint.log") || n=0
m=$(grep -c -E '^%Warning[^:]*: (13-rv-|12-apple1-)' "$OUT/lint.log") || m=0
echo "lint: 警告 $n 件のうち、枠と差し口のファイルは $m 件"
if [ "$m" -ne 0 ]; then grep -E '^%Warning[^:]*: (13-rv-|12-apple1-)' "$OUT/lint.log"; exit 1; fi

# 3. Verilator と iverilog で走らせる
SRC="13-rv-frame.v 13-rv-cpu-picorv32.v 12-apple1-fpga-uart-tx.v $PICORV32 13-rv-tb.v"
verilator --binary --timing --trace --quiet-stats -Wno-fatal -DRV_PICO -DRISCV_FORMAL \
  --top-module tb_rv --Mdir "$OUT/obj" -o Vtb $SRC > "$OUT/build.log" 2>&1
iverilog -g2012 -DRV_PICO -DRISCV_FORMAL -o "$OUT/iv" $SRC
"$OUT/obj/Vtb" +hex=13-hello.hex +trace="$OUT/pico-v" +vcd="$OUT/hello.vcd" | grep -v '^- ' > "$OUT/v.txt"
vvp -n "$OUT/iv" +hex=13-hello.hex +trace="$OUT/pico-i" | grep -v -e 'finish called' -e 'Not enough words' > "$OUT/i.txt"
cat "$OUT/v.txt"
if cmp -s "$OUT/v.txt" "$OUT/i.txt" && cmp -s "$OUT/pico-v.ret" "$OUT/pico-i.ret" && cmp -s "$OUT/pico-v.bus" "$OUT/pico-i.bus"; then
  echo "Verilator と iverilog で、出力も命令の記録 ($(wc -l < "$OUT/pico-v.ret") 行) も同じ"
else
  echo "FAIL: Verilator と iverilog で違う"; exit 1
fi
# 4. 参考: 最適化しない (-O0) と、命令の種類と数がどう変わるか (GCC があるとき)
if command -v "${CROSS}gcc" > /dev/null; then
  "${CROSS}gcc" -march=rv32i -mabi=ilp32 -O0 -ffreestanding -nostdlib -Wall \
    -T 13-link.ld -o "$OUT/hello-O0.elf" 13-start.S 13-hello.c
  "${CROSS}objcopy" -O binary "$OUT/hello-O0.elf" "$OUT/hello-O0.bin"
  od -An -tx4 -v -w4 "$OUT/hello-O0.bin" | tr -d ' ' > "$OUT/hello-O0.hex"
  echo "-O0: $(wc -c < "$OUT/hello-O0.bin") バイト。命令の種類: $("${CROSS}objdump" -d -M no-aliases "$OUT/hello-O0.elf" \
    | grep -E '^ +[0-9a-f]+:' | awk '{print $3}' | sort | uniq -c | awk '{printf "%s %s  ", $2, $1}')"
  echo "-O0: $("$OUT/obj/Vtb" +hex="$OUT/hello-O0.hex" | grep -e '^命令' -e '^halt' | tr '\n' ' ')"
fi

if grep -q 'UART: "Hello, RISC-V!\\n" (15 字、フレーミングの誤り 0)' "$OUT/v.txt" && grep -q 'halt: exit_code = 0' "$OUT/v.txt"; then
  echo "PASS"
else
  echo "FAIL"; exit 1
fi

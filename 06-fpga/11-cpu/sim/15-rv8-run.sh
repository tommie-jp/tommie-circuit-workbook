#!/bin/sh
# 11-15 の確かめ: 8 命令の自作の CPU を枠 (11-13) に差し、GCC の Hello (13-hello.hex) を PicoRV32 と同じに動かせるか突き合わせる
# 使い方: PICORV32=<picorv32.v の置き場> sh 15-rv8-run.sh
#   Verilator 5.x・iverilog・yosys・Python 3 が要る。RISC-V の GCC が無ければ、置いてある .hex を使う
set -eu
cd "$(dirname "$0")"
OUT=${OUT:-${TMPDIR:-/tmp}/rv-11-15}
CROSS=${CROSS:-riscv-none-elf-}
OSS=${OSS:-$HOME/tools/oss-cad-suite/bin}
NRAND=${NRAND:-200}
: "${PICORV32:?PICORV32 に picorv32.v の置き場を入れる}"
mkdir -p "$OUT"

# 1. 機械語にする (GCC があるとき)。置いてある .hex と同じかも見る
if command -v "${CROSS}gcc" > /dev/null; then
  "${CROSS}gcc" -march=rv32i -mabi=ilp32 -nostdlib -T 13-link.ld -o "$OUT/ops.elf" 15-ops.S
  "${CROSS}gcc" -march=rv32i -mabi=ilp32 -Os -ffreestanding -nostdlib -Wall -T 13-link.ld -o "$OUT/two.elf" 13-start.S 15-two.c
  for p in ops two; do
    "${CROSS}objcopy" -O binary "$OUT/$p.elf" "$OUT/$p.bin"
    od -An -tx4 -v -w4 "$OUT/$p.bin" | tr -d ' ' > "$OUT/$p.hex"
    kinds=$("${CROSS}objdump" -d -M no-aliases "$OUT/$p.elf" | grep -E '^ +[0-9a-f]+:' | awk '{print $3}' \
      | grep -v '^\.' | sort | uniq -c | awk '{printf "%s %s  ", $2, $1}')
    echo "$p: $(wc -c < "$OUT/$p.bin") バイト。命令の種類: $kinds"
    if cmp -s "$OUT/$p.hex" "15-$p.hex"; then echo "15-$p.hex と同じ"; else echo "FAIL: 15-$p.hex と違う"; exit 1; fi
  done
else
  echo "GCC (${CROSS}gcc) が無いので、置いてある 15-ops.hex・15-two.hex を使う"
fi

# 2. lint (枠と自作の CPU。-Wall で 0 件)
verilator --lint-only -Wall -Wno-DECLFILENAME --quiet-stats --top-module rv_frame \
  13-rv-frame.v 15-rv8-cpu.v 12-apple1-fpga-uart-tx.v
echo "lint rv_frame + rv_cpu (8 命令): 0 warnings"

# 3. 自作の CPU と PicoRV32 の 2 つの試験台を作る
OWN="13-rv-frame.v 15-rv8-cpu.v 12-apple1-fpga-uart-tx.v 13-rv-tb.v"
PICO="13-rv-frame.v 13-rv-cpu-picorv32.v 12-apple1-fpga-uart-tx.v $PICORV32 13-rv-tb.v"
verilator --binary --timing --trace --quiet-stats -Wno-fatal --top-module tb_rv \
  --Mdir "$OUT/obj-own" -o Vtb $OWN > "$OUT/build-own.log" 2>&1
verilator --binary --timing --quiet-stats -Wno-fatal -DRV_PICO -DRISCV_FORMAL --top-module tb_rv \
  --Mdir "$OUT/obj-pico" -o Vtb $PICO > "$OUT/build-pico.log" 2>&1
iverilog -g2012 -o "$OUT/iv-own" $OWN

fails=0
for p in 13-hello 14-hello 14-ops 15-ops; do
  "$OUT/obj-own/Vtb" +hex="$p.hex" +trace="$OUT/$p-own" +vcd="$OUT/$p.vcd" | grep -v '^- ' > "$OUT/$p-own.txt"
  vvp -n "$OUT/iv-own" +hex="$p.hex" +trace="$OUT/$p-iv" | grep -v -e 'finish called' -e 'Not enough words' > "$OUT/$p-iv.txt"
  "$OUT/obj-pico/Vtb" +hex="$p.hex" +trace="$OUT/$p-pico" | grep -v '^- ' > "$OUT/$p-pico.txt"
  echo "== $p.hex (自作の 8 命令)"; cat "$OUT/$p-own.txt"
  echo "== $p.hex (PicoRV32)";     grep -e '^halt' -e '^trap' "$OUT/$p-pico.txt"
  if cmp -s "$OUT/$p-own.txt" "$OUT/$p-iv.txt" && cmp -s "$OUT/$p-own.ret" "$OUT/$p-iv.ret"; then
    echo "Verilator と iverilog で同じ"
  else echo "FAIL: Verilator と iverilog で違う"; fails=$((fails + 1)); fi
  if cmp -s "$OUT/$p-own.ret" "$OUT/$p-pico.ret" && cmp -s "$OUT/$p-own.bus" "$OUT/$p-pico.bus"; then
    echo "PicoRV32 と、命令の記録 $(wc -l < "$OUT/$p-own.ret") 行・読み書きの記録 $(wc -l < "$OUT/$p-own.bus") 行が同じ"
  else echo "FAIL: PicoRV32 と記録が違う"; fails=$((fails + 1)); fi
done
grep -q 'UART: "Hello, RISC-V!\\n" (15 字' "$OUT/13-hello-own.txt" || fails=$((fails + 1))
grep -q 'UART: "ABCDEFGH\\n" (9 字' "$OUT/14-ops-own.txt" || fails=$((fails + 1))
grep -q 'UART: "ABCDEF\\n" (7 字' "$OUT/15-ops-own.txt" || fails=$((fails + 1))

# 4. put を 2 回呼ぶ C (15-two.hex) は、8 命令の CPU では LW で止まる。PicoRV32 では終わりまで動く
echo "== 15-two.hex (自作の 8 命令)"
"$OUT/obj-own/Vtb" +hex=15-two.hex | grep -v '^- ' | grep -e '^UART' -e '^trap' -e '^halt'
echo "== 15-two.hex (PicoRV32)"
"$OUT/obj-pico/Vtb" +hex=15-two.hex | grep -v '^- ' | grep -e '^UART' -e '^trap' -e '^halt'

# 5. 乱数のプログラム NRAND 本で、PicoRV32 と記録を突き合わせる
bad=0; total=0
i=1
while [ "$i" -le "$NRAND" ]; do
  python3 -I -B 14-rv-rand.py --isa rv8 --seed "$i" -o "$OUT/rand.hex"
  "$OUT/obj-own/Vtb"  +hex="$OUT/rand.hex" +trace="$OUT/rand-own"  +quiet > "$OUT/rand-own.txt"
  "$OUT/obj-pico/Vtb" +hex="$OUT/rand.hex" +trace="$OUT/rand-pico" +quiet > "$OUT/rand-pico.txt"
  n=$(wc -l < "$OUT/rand-own.ret"); total=$((total + n - 1))
  if cmp -s "$OUT/rand-own.ret" "$OUT/rand-pico.ret" && cmp -s "$OUT/rand-own.bus" "$OUT/rand-pico.bus" \
     && grep -q '^halt: exit_code = 0' "$OUT/rand-own.txt"; then :; else bad=$((bad + 1)); echo "  seed $i: 違う"; fi
  i=$((i + 1))
done
echo "乱数のプログラム $NRAND 本 (実行した命令は合わせて $total 個) で、PicoRV32 と違ったのは $bad 本"
[ "$bad" -eq 0 ] || fails=$((fails + 1))

# 6. 合成して大きさを数える (CPU だけ。枠の RAM は入れない)
echo "== yosys $(yosys -V | cut -d' ' -f2) synth_gowin rv_cpu (8 命令)"
yosys -q -p "read_verilog 15-rv8-cpu.v; synth_gowin -top rv_cpu; tee -o $OUT/stat-033.txt stat" > /dev/null
grep -E '^ +(ALU|DFF|LUT|MUX2|RAM)[A-Za-z0-9_]* ' "$OUT/stat-033.txt" | awk '{printf "%s %s  ", $1, $2}'; echo
if [ -x "$OSS/yosys" ]; then
  echo "== $("$OSS/yosys" -V | cut -d' ' -f1-2) synth_gowin rv_cpu (8 命令)"
  "$OSS/yosys" -q -p "read_verilog 15-rv8-cpu.v; synth_gowin -top rv_cpu; tee -o $OUT/stat-oss.txt stat" > /dev/null
  grep -E '^ +[0-9]+ +(ALU|DFF|LUT|MUX2|RAM)' "$OUT/stat-oss.txt" | awk '{printf "%s %s  ", $2, $1}'; echo
fi
if [ $fails -eq 0 ]; then echo "PASS (全部)"; else echo "FAIL: $fails 件"; exit 1; fi

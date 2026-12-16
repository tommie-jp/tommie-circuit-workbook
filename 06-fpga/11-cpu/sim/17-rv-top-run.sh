#!/bin/sh
# 11-17 の確かめ: 最上位 (top) を lint し、27 MHz の試験台で回し、Tang Nano 20K (top20k で包む) と 9K の合成・配置配線・ビットストリーム作りを通す
# 使い方: PICORV32=<picorv32.v の置き場> sh 17-rv-top-run.sh
#   Verilator 5.x・iverilog と、OSS CAD Suite の yosys・nextpnr-himbaechel・gowin_pack (OSS で置き場を指す) が要る
set -eu
cd "$(dirname "$0")"
OUT=${OUT:-${TMPDIR:-/tmp}/rv-11-17}
OSS=${OSS:-$HOME/tools/oss-cad-suite/bin}
# nextpnr と gowin_pack だけ 2026-12-15 の版を使う (8-3 の 2)。置き場は PNR で指す。無ければ OSS の物を使う
PNR=${PNR:-$HOME/tools/nextpnr-20261215/bin}
[ -x "$PNR/nextpnr-himbaechel" ] || PNR=$OSS
SEEDS=${SEEDS:-"1 2 3"}
: "${PICORV32:?PICORV32 に picorv32.v の置き場を入れる}"
mkdir -p "$OUT"
# 本文のファイル名で作業用のフォルダに並べる (blink.hex は 11-16 の物)
cp 17-rv-top.v "$OUT/top.v"; cp 13-rv-frame.v "$OUT/rv_frame.v"; cp 13-rv-cpu-picorv32.v "$OUT/rv_cpu.v"
cp 12-apple1-fpga-uart-tx.v "$OUT/uart_tx.v"; cp "$PICORV32" "$OUT/picorv32.v"
cp 16-blink.hex "$OUT/blink.hex"; cp 17-rv-top-20k.v "$OUT/top20k.v"; cp 17-rv-top-20k.cst "$OUT/rv-20k.cst"; cp 17-rv-top.cst "$OUT/rv.cst"; cp 16-rv-pico.vlt "$OUT/lint.vlt"; cp 17-rv-top-tb.v "$OUT/tb_top.v"
cd "$OUT"
V="top.v rv_frame.v rv_cpu.v uart_tx.v picorv32.v"

verilator --lint-only -Wall --quiet-stats --top-module top lint.vlt $V
echo "lint top (-Wall、PicoRV32 の中は lint.vlt で外す): 0 warnings"

iverilog -g2012 -o iv tb_top.v $V
vvp -n iv | grep -v -e 'finish called' -e 'Not enough words' | tee tb.txt
verilator --binary --timing --quiet-stats -Wno-fatal --top-module tb_top --Mdir obj -o Vtb tb_top.v $V > build.log 2>&1
obj/Vtb | grep -v '^- ' > tbv.txt
if cmp -s tb.txt tbv.txt; then echo "Verilator と iverilog で同じ"; else echo "FAIL: Verilator と iverilog で違う"; exit 1; fi
grep -q '^PASS' tb.txt

# Tang Nano 20K (GW2AR-18)
"$OSS/yosys" -q -l yosys20k.log -p "read_verilog -defer top20k.v $V; synth_gowin -family gw2a -top top20k -json rv20k.json; tee -o stat20k.txt stat"
echo "== $("$OSS/yosys" -V | cut -d' ' -f1-2) synth_gowin -family gw2a top20k"
grep -E '^ +[0-9]+ +(ALU|DFF|LUT|MUX2|RAM|SP|SDP|DP|IBUF|OBUF)' stat20k.txt | awk '{printf "%s %s  ", $2, $1}'; echo
for s in "" $SEEDS; do
  "$PNR/nextpnr-himbaechel" --json rv20k.json --write rv20k_pnr.json --device GW2AR-LV18QN88C8/I7 \
    --vopt family=GW2A-18C --vopt cst=rv-20k.cst --freq 27 ${s:+--seed $s} > "pnr20k$s.log" 2>&1
  echo "20K nextpnr --seed ${s:-なし}: $(grep 'Max frequency for clock' "pnr20k$s.log" | tail -1 | sed 's/.*: //')"
done
echo "== 20K の Device utilisation (--seed なし)"
grep -A16 'Device utilisation' pnr20k.log | grep -E ' (LUT4|DFF|ALU|BSRAM|RAM16SDP4|IOB|MUX2_LUT[5-8]):' | sed 's/^Info: *//'
"$PNR/nextpnr-himbaechel" --json rv20k.json --write rv20k_pnr.json --device GW2AR-LV18QN88C8/I7 \
  --vopt family=GW2A-18C --vopt cst=rv-20k.cst --freq 27 > pnr20k.log 2>&1
"$PNR/gowin_pack" -d GW2A-18C -o rv20k.fs rv20k_pnr.json 2> pack20k.log
echo "rv20k.fs: $(wc -c < rv20k.fs) バイト"

# Tang Nano 9K (GW1NR-9)
"$OSS/yosys" -q -l yosys.log -p "read_verilog -defer $V; synth_gowin -top top -json rv.json; tee -o stat.txt stat"
echo "== $("$OSS/yosys" -V | cut -d' ' -f1-2) synth_gowin top"
grep -E '^ +[0-9]+ +(ALU|DFF|LUT|MUX2|RAM|SP|SDP|DP|IBUF|OBUF)' stat.txt | awk '{printf "%s %s  ", $2, $1}'; echo
for s in "" $SEEDS; do
  "$PNR/nextpnr-himbaechel" --json rv.json --write rv_pnr.json --device GW1NR-LV9QN88PC6/I5 \
    --vopt family=GW1N-9C --vopt cst=rv.cst --freq 27 ${s:+--seed $s} > "pnr$s.log" 2>&1
  echo "nextpnr --seed ${s:-なし}: $(grep 'Max frequency for clock' "pnr$s.log" | tail -1 | sed 's/.*: //')"
done
echo "== $("$PNR/nextpnr-himbaechel" --version 2>&1 | head -1 | sed 's/.*(Version //; s/)//') の Device utilisation (--seed なし)"
grep -A16 'Device utilisation' pnr.log | grep -E ' (LUT4|DFF|ALU|BSRAM|RAM16SDP4|IOB|MUX2_LUT[5-8]):' | sed 's/^Info: *//'
"$PNR/nextpnr-himbaechel" --json rv.json --write rv_pnr.json --device GW1NR-LV9QN88PC6/I5 \
  --vopt family=GW1N-9C --vopt cst=rv.cst --freq 27 > pnr.log 2>&1
"$PNR/gowin_pack" -d GW1N-9C -o rv.fs rv_pnr.json 2> pack.log
echo "rv.fs: $(wc -c < rv.fs) バイト"
echo "PASS (全部)"

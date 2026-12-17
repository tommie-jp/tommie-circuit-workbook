#!/bin/sh
# 11-17 のおまけ: 測る回路を作る。シミュレーションで答えを確かめてから、種 0 (指定なし)〜3 の配置配線をする
# 使い方: PICORV32=<picorv32.v の置き場> sh rv-build.sh
#   iverilog・yosys・nextpnr-himbaechel が要る。できた物は $OUT/<プログラム><種>/pnr.json
set -eu
cd "$(dirname "$0")"
HERE=$(pwd)
SIM=$(cd .. && pwd)
OUT=${OUT:-${TMPDIR:-/tmp}/rv-11-17-fmax}
: "${PICORV32:?PICORV32 に picorv32.v の置き場を入れる}"
PICORV32=$(realpath "$PICORV32")
mkdir -p "$OUT"

# 11-13 の枠のうち、答えを受ける幅だけを 8 → 32 ビットに広げる
sed -e 's/output reg  \[7:0\] exit_code/output reg [31:0] exit_code/' -e "s/exit_code <= 8'd0/exit_code <= 32'd0/" \
    -e 's/exit_code <= mem_wdata\[7:0\]/exit_code <= mem_wdata/' ../13-rv-frame.v > "$OUT/frame.v"
[ "$(grep -c 'exit_code <= mem_wdata;\|reg \[31:0\] exit_code' "$OUT/frame.v")" -eq 2 ]
for p in sum mix; do     # RAM の残りは 0 で埋める
  awk '{print} END {for (i = NR; i < 1024; i++) print "00000000"}' "rv-$p.hex" > "$OUT/$p.hex"
done
cp "$OUT/sum.hex" "$OUT/hello.hex"     # 枠の HEX の既定値。合成の道具が先に探すので置いておく
cd "$OUT"
SRC="$HERE/rv-top.v $OUT/frame.v $SIM/13-rv-cpu-picorv32.v $SIM/12-apple1-fpga-uart-tx.v $PICORV32"

build() {                # プログラム 答え クロック数
  printf '`define HEX "%s.hex"\n`define WANT 32'"'"'h%s\n`define CYC 20'"'"'d%s\n' "$1" "$2" "$3" > "$1.vh"
  # shellcheck disable=SC2086
  iverilog -g2012 -o "$1.vvp" "$1.vh" "$HERE/rv-tb.v" $SRC
  vvp -n "$1.vvp" | grep '^回数' | tee "$1.txt"
  grep -q '不一致 0 時間切れ 0 クロック違い 0 ' "$1.txt" || { echo "FAIL: $1"; exit 1; }
  for s in 0 1 2 3; do
    d="$1$s"; mkdir -p "$d"
    yosys -q -p "read_verilog -sv $1.vh $SRC $SIM/../../../tests/fpga-hw/rtl/hw-jtag.v; synth_gowin -family gw2a -top hw_top -json $d/top.json" > "$d/yosys.log" 2>&1
    seed=""; [ "$s" = 0 ] || seed="--seed $s"
    # shellcheck disable=SC2086
    nextpnr-himbaechel --json "$d/top.json" --write "$d/pnr.json" --sdf "$d/pnr.sdf" --report "$d/r.json" --detailed-timing-report \
      --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst="$HERE/top.cst" --freq 27 $seed > "$d/pnr.log" 2>&1
    echo "$d $(grep "Max frequency for clock  *'fast'" "$d/pnr.log" | tail -1 | sed 's/.*: //')"
  done
}
build sum 60a5f579 19236
build mix 2a2678cc 55224
for s in 0 1 2 3; do cmp "sum$s/pnr.sdf" "mix$s/pnr.sdf"; done
echo "PASS: 2 本のプログラムで、配置配線の遅れの一覧が同じ"

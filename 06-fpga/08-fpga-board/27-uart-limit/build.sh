#!/bin/sh
# 8-27 のおまけ (README.md): 試験の回路を作り、Tang Nano 20K の SRAM に書き込む
# 使い方: sh build.sh NAME BPS
#   NAME は sink (PC → FPGA)・source (FPGA → PC)・frame (区切り 251 字 + 答え 1 字)・wire (txd = rxd)
#   BPS は 115200〜3000000。27 MHz を半クロック単位で割るので、2000000 (1 ビット 13.5 クロック) も作れる
#   作った物は OUT (既定 /tmp/build-8-27-uart) に置く。NOLOAD=1 を付けると書き込まない
#   SRAM に書くので、電源を入れ直すと出荷時の LiteX に戻る
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
NAME=$1
BPS=${2:-115200}
OUT=${OUT:-${TMPDIR:-/tmp}/build-8-27-uart}
DIV2=$(( (54000000 + BPS / 2) / BPS ))   # 1 ビットの長さ (半クロック単位、四捨五入)
mkdir -p "$OUT"
cd "$OUT"
if [ "$NAME" = wire ]; then SET=""; else SET="chparam -set DIV2 $DIV2 top;"; fi
yosys -q -p "read_verilog $HERE/$NAME.v; $SET synth_gowin -family gw2a -top top -json $NAME.json"
nextpnr-himbaechel -q --json "$NAME.json" --write "$NAME-pnr.json" \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst="$HERE/top.cst" --freq 27
gowin_pack -d GW2A-18C -o "$NAME-$BPS.fs" "$NAME-pnr.json"
echo "$OUT/$NAME-$BPS.fs (DIV2 = $DIV2)"
[ "${NOLOAD:-0}" = 1 ] || openFPGALoader -b tangnano20k "$NAME-$BPS.fs"

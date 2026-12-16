#!/bin/sh
# 15-8 の確かめ: 同じ 4 つの設計を Tang Nano 9K と 20K に合成・配置配線して、使った量と最高の周波数を並べる
# 使い方: PICORV32=<picorv32.v の置き場> sh 08-size-run.sh
#   OSS CAD Suite の yosys・nextpnr-himbaechel・gowin_pack (OSS で置き場を指す) と verilator が要る
set -eu
cd "$(dirname "$0")"
HERE=$(pwd)
OUT=${OUT:-${TMPDIR:-/tmp}/size-15-8}
OSS=${OSS:-$HOME/tools/oss-cad-suite/bin}
# nextpnr と gowin_pack だけ 2026-12-15 の版を使う (8-3 の 2)。置き場は PNR で指す。無ければ OSS の物を使う
PNR=${PNR:-$HOME/tools/nextpnr-20261215/bin}
[ -x "$PNR/nextpnr-himbaechel" ] || PNR=$OSS
SEEDS=${SEEDS:-"1 2 3"}
: "${PICORV32:?PICORV32 に picorv32.v の置き場を入れる}"
B=$HERE/../../08-fpga-board/sim
S=$HERE/../../07-serial/sim
C=$HERE/../../11-cpu/sim
mkdir -p "$OUT"
cp "$C/16-blink.hex" "$OUT/blink.hex"
cd "$OUT"

# 名前 / 9K の最上位 / 9K の制約 / 20K の最上位 / 20K の制約 / 20K の包みの印 / 読み方の指定 / ファイル
build() {
  name=$1; top9=$2; cst9=$3; top20=$4; cst20=$5; def=$6; opt=$7; shift 7
  for board in 9k 20k; do
    if [ "$board" = 9k ]; then
      fam=""; dev="GW1NR-LV9QN88PC6/I5"; pfam="GW1N-9C"; top=$top9; cst=$cst9; src="$*"; d=""
    else
      fam="-family gw2a"; dev="GW2AR-LV18QN88C8/I7"; pfam="GW2A-18C"; top=$top20; cst=$cst20; d=$def
      if [ -n "$def" ]; then src="$* $HERE/08-size-wrap20k.v"; else src="$*"; fi
      if [ -n "${SRC20:-}" ]; then src=$SRC20; fi
    fi
    j=$name-$board
    "$OSS/yosys" -q -l "$j-yosys.log" -p "read_verilog $opt ${d:+-D$d} $src; synth_gowin $fam -top $top -json $j.json; tee -o $j-stat.txt stat"
    best=0; all=""
    for s in "" $SEEDS; do
      "$PNR/nextpnr-himbaechel" --json "$j.json" --write "$j-pnr.json" --device "$dev" \
        --vopt family=$pfam --vopt cst="$cst" --freq 27 ${s:+--seed $s} > "$j-pnr$s.log" 2>&1
      f=$(grep 'Max frequency for clock' "$j-pnr$s.log" | tail -1 | sed 's/.*: //; s/ MHz.*//')
      all="$all $f"
    done
    "$PNR/nextpnr-himbaechel" --json "$j.json" --write "$j-pnr.json" --device "$dev" \
      --vopt family=$pfam --vopt cst="$cst" --freq 27 > "$j-pnr.log" 2>&1
    "$PNR/gowin_pack" -d $pfam -o "$j.fs" "$j-pnr.json" 2> "$j-pack.log"
    echo "== $name $board  最高の周波数 (seed なし・$SEEDS):$all MHz  .fs $(wc -c < "$j.fs") バイト"
    grep -A20 'Device utilisation' "$j-pnr.log" | grep -E ' (LUT4|DFF|ALU|BSRAM|RAM16SDP4|IOB|rPLL|IOLOGICO):' | sed 's/^Info: *//' | awk '{printf "   %s %s %s", $1, $2, $3}'; echo
  done
}

# blink だけは 20K の最上位が 8-25 の別のファイル (SRC20 で渡す)。ほかは 9K の最上位を 08-size-wrap20k.v で包む
SRC20="$B/04-blink-flow-blink.v $B/25-port-to-9k-20k.v"
build blink top "$B/04-blink-flow.cst" top "$B/25-port-to-9k-20k.cst" "" "" "$B/04-blink-flow-blink.v" "$B/04-blink-flow.v"
SRC20=""
build echo top "$B/26-usb-uart.cst" top20k "$HERE/08-size-echo-20k.cst" WRAP_ECHO "" \
  "$B/26-usb-uart-top.v" "$S/07-echo.v" "$S/01-uart-tx.v" "$S/02-uart-rx.v"
# HDMI の差動の出力は、9K が ELVDS_OBUF (抵抗で真似る差動)、20K が TLVDS_OBUF (本物の差動)。20K の側だけ部品の名前を替える
sed 's/ELVDS_OBUF/TLVDS_OBUF/g' "$B/19-hdmi-top.v" > hdmi-top-tlvds.v
SRC20="hdmi-top-tlvds.v $B/19-hdmi-video.v $B/19-hdmi-timing.v $B/19-hdmi-tmds.v $HERE/08-size-wrap20k.v"
build hdmi top_hdmi "$B/19-hdmi.cst" top20k "$HERE/08-size-hdmi-20k.cst" WRAP_HDMI "" \
  "$B/19-hdmi-top.v" "$B/19-hdmi-video.v" "$B/19-hdmi-timing.v" "$B/19-hdmi-tmds.v"
SRC20=""
build rv top "$C/17-rv-top.cst" top20k "$HERE/08-size-rv-20k.cst" WRAP_RV "-defer" \
  "$C/17-rv-top.v" "$C/13-rv-frame.v" "$C/13-rv-cpu-picorv32.v" "$C/12-apple1-fpga-uart-tx.v" "$PICORV32"
echo "$("$OSS/yosys" -V | cut -d' ' -f1-2) / $("$PNR/nextpnr-himbaechel" --version 2>&1 | head -1 | sed 's/.*(Version //; s/)//')"

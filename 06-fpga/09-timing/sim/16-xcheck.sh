#!/bin/bash
# 9-16 の突き合わせ: 16-ev-sim と、Yosys のモデルで組んだ網 (iverilog) を同じ周期で回し、
# 網が変わった時刻と値の記録を比べる。
# 使い方: bash 16-xcheck.sh <配置配線の置き場 (pnr.json と pnr.sdf)> <周期 ps> <クロック数> [typ|max]
# ブロック RAM (SP) のある配置は、Gowin のシミュレーション用ライブラリの場所を GOWIN_PRIM_SIM に入れる
# (Gowin IDE の IDE/simlib/gw2a/prim_sim.v)。作業の置き場は $OUT (既定は /tmp/xcheck)。
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
DIR=$(cd "$1" && pwd); PERIOD=$2; CYCLES=$3; CORNER=${4:-typ}
WORK=${OUT:-/tmp/xcheck}/$(basename "$(dirname "$DIR")")-$(basename "$DIR")-$PERIOD-$CORNER
mkdir -p "$WORK"; cd "$WORK"
if [ -f "$DIR/def.v" ]; then export FASTRE='cyc_DFF' SIGRE='^(code|cyc|u\.halt)_DFF'; fi

[ -x ev-sim ] || g++ -O2 -std=c++17 -o ev-sim "$HERE/16-ev-sim.cpp"
NETMAP=netmap python3 "$HERE/16-ev-net.py" "$DIR/pnr.json" "$DIR/pnr.sdf" "$CORNER" ev.net go=8 2> /dev/null
TRACE=ev.trace ./ev-sim ev.net "$PERIOD" "$CYCLES" > ev.out

python3 "$HERE/16-xcheck-net.py" "$DIR/pnr.json" "$DIR/pnr.sdf" "$CORNER" "$PERIOD" "$CYCLES" x.v go=8
LIBS=("$(yosys-config --datdir)/gowin/cells_sim.v")
if grep -q GW_SPX9 x.v; then
    : "${GOWIN_PRIM_SIM:?ブロック RAM がある。GOWIN_PRIM_SIM に Gowin の prim_sim.v の場所を入れる}"
    awk '/^module SPX9 /,/endmodule/' "$GOWIN_PRIM_SIM" | sed '1s/^module SPX9 /module GW_SPX9 /' > gw_spx9.v
    LIBS+=(gw_spx9.v)
fi
iverilog -g2012 -s tb -o x.vvp x.v "${LIBS[@]}"
vvp -n x.vvp > /dev/null
python3 "$HERE/16-xcheck-cmp.py" ev.trace netmap trace.txt

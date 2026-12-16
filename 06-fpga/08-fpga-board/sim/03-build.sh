#!/bin/sh
# 8-3 の 4: 自己テストを合成・配置配線し、ビットストリームにして Tang Nano 20K の SRAM に書き込む
# 使い方: sh 03-build.sh [top.v top.cst]
#   引数を省くと、この台本の隣の 03-tang-nano-20k-first-test-top.v と 03-tang-nano-20k-first-test.cst を使う (本文と同じ中身)
#   作った物 (top.json・pnr.json・top.fs) は OUT (既定 /tmp/build-8-3) に置く
#   NOLOAD=1 を付けると書き込まない (ボードが無くても top.fs まで作れる)
#   OSS CAD Suite の yosys・nextpnr-himbaechel・gowin_pack・openFPGALoader が PATH に要る (8-3 の 2)
#   SRAM に書くので、電源を入れ直すと出荷時の LiteX に戻る (8-12)
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
TOP_V=$(realpath "${1:-$HERE/03-tang-nano-20k-first-test-top.v}")
TOP_CST=$(realpath "${2:-$HERE/03-tang-nano-20k-first-test.cst}")
OUT=${OUT:-${TMPDIR:-/tmp}/build-8-3}
NOLOAD=${NOLOAD:-0}

for t in yosys nextpnr-himbaechel gowin_pack openFPGALoader; do
  if ! command -v "$t" >/dev/null 2>&1; then
    echo "$t が見つからない。OSS CAD Suite の bin を PATH に足す (8-3 の 2)" >&2
    exit 1
  fi
done

# 走らせた道具の版を残す (本文に結果を書くときに版も書く)
echo "== 道具の版"
yosys --version
nextpnr-himbaechel --version 2>&1 | head -n 1
# gowin_pack が 8-3 の 2 段目で作った「呼ぶだけのスクリプト」なら、exec の先の本物を探す
GP=$(command -v gowin_pack)
REAL=$(sed -n 's/^exec "\(.*\/gowin_pack\)" .*/\1/p' "$GP" | head -n 1)
[ -x "$REAL" ] && GP=$REAL
# gowin_pack は OSS CAD Suite の中の Python で動く。版はその site-packages の apycula-<版>.dist-info の名前から読む
APICULA=$(find "$(dirname "$GP")/../lib" -maxdepth 3 -type d -name 'apycula-*.dist-info' 2>/dev/null \
  | sed -n 's/.*apycula-\(.*\)\.dist-info$/\1/p' | head -n 1)
echo "gowin_pack (Apicula ${APICULA:-版が分からない})"
openFPGALoader --Version 2>&1 | head -n 1

mkdir -p "$OUT"
cd "$OUT"

echo "== 1. 合成 (yosys)"
yosys -q -p "read_verilog $TOP_V; synth_gowin -family gw2a -top top -json top.json; stat"

echo "== 2. 配置配線 (nextpnr-himbaechel)"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst="$TOP_CST" --freq 27

echo "== 3. ビットストリーム (gowin_pack)"
gowin_pack -d GW2A-18C -o top.fs pnr.json
echo "$OUT/top.fs ($(wc -c < top.fs) バイト)"

if [ "$NOLOAD" = 1 ]; then
  echo "NOLOAD=1 なので書き込まない"
  exit 0
fi

echo "== 4. 書き込み (openFPGALoader、SRAM)"
openFPGALoader -b tangnano20k top.fs

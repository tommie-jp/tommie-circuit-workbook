#!/bin/sh
# 02-native-run.sh : 14-2 の数を取る。端末版 (pdp11_sim) を --v6-script で回し、段ごとのクロックと秒を出す。
#
#   sh 02-native-run.sh <soft-fpga の場所> <ディスクイメージ>
#
# 先に <soft-fpga>/scripts/build-host-09.sh で pdp11_sim を作っておく。
# 起動するとディスクイメージが書き換わるので、段ごとに写しを作って回す (渡したファイルは書き換えない)。
# t は reset からのクロック。wait / expect は、字が出てから 40 万クロック空回しして次へ進むので、
# 最後の段の t にもその 40 万が入っている。
set -eu
ROOT=${1:?使い方: sh 02-native-run.sh <soft-fpga の場所> <ディスクイメージ>}
DISK=${2:?ディスクイメージを渡す}
SIM="$ROOT/examples/09-pdp11/build/pdp11_sim"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

stage() {   # stage <名前> <スクリプトの中身>
  printf '%b' "$2" > "$TMP/s.v6"
  cp "$DISK" "$TMP/run.dsk"
  start=$(date +%s.%N)
  IDEIMAGE="$TMP/run.dsk" "$SIM" --v6-script "$TMP/s.v6" 2>/dev/null | tr -d '\r' > "$TMP/out.txt" || true
  end=$(date +%s.%N)
  t=$(sed -n 's/.*PASS.*t=\([0-9]*\).*/\1/p' "$TMP/out.txt")
  [ -n "$t" ] || { echo "$1: FAIL"; tail -3 "$TMP/out.txt"; return; }
  awk -v n="$1" -v t="$t" -v s="$start" -v e="$end" \
    'BEGIN { d = e - s; printf "%-24s t=%10d  %5.2f 秒  %.2f M クロック/秒\n", n, t, d, t / d / 1e6 }'
}

BOOT='wait @\nsend rkunix\\r\nexpect login:\n'
LOGIN="${BOOT}send root\\\\r\nexpect #\n"
stage 'ブート ROM の @'      'wait @\n'
stage 'login:'               "$BOOT"
stage 'root で最初の #'      "$LOGIN"
stage 'ls / の後の #'        "${LOGIN}send ls /\\\\r\nexpect usr\nexpect #\n"
stage 'date の後の #'        "${LOGIN}send ls /\\\\r\nexpect usr\nexpect #\nsend date\\\\r\nexpect 19\nexpect #\n"
echo '---- 最後の段の端末の字 ----'
sed -n '3,$p' "$TMP/out.txt"

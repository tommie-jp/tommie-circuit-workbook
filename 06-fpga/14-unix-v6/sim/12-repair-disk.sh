#!/bin/sh
# 12-repair-disk.sh : 14-12 の確かめ。V6 の icheck -s で、ディスクイメージの空きリストを作り直す。
#
#   sh 12-repair-disk.sh <soft-fpga の場所> <元のディスクイメージ> <直した写しの置き場>
#
# 端末版 (pdp11_sim、14-2) を --v6-script で回す。login して icheck -s /dev/rk0 と打ち、# が戻ったら
# sync せずにそのまま止める (icheck はディスクに直接書くので、sync するとカーネルの持つ古いリストで上書きされる)。
# 元のファイルは書き換えない。PC で 1 分ほどかかる (約 1.5 億クロック)。
set -eu
ROOT=${1:?使い方: sh 12-repair-disk.sh <soft-fpga の場所> <元のディスクイメージ> <直した写しの置き場>}
SRC=${2:?元のディスクイメージを渡す}
DST=${3:?直した写しの置き場を渡す}
HERE=$(cd "$(dirname "$0")" && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

cp "$SRC" "$DST"
cat > "$TMP/s.v6" <<'V6'
wait @
send rkunix\r
expect login:
send root\r
expect #
timeout 400000000
send icheck -s /dev/rk0\r
expect /dev/rk0:
expect #
V6
IDEIMAGE="$DST" "$ROOT/examples/09-pdp11/build/pdp11_sim" --v6-script "$TMP/s.v6" 2>/dev/null | tr -d '\r' > "$TMP/out.txt" || true
printf 'bad の行 %s、dup の行 %s\n' "$(grep -c 'bad;' "$TMP/out.txt")" "$(grep -c 'dup;' "$TMP/out.txt")"
tail -1 "$TMP/out.txt"
echo '---- 元 ----'
python3 -I "$HERE/12-freelist.py" "$SRC" | sed -n '1p;4p'
echo '---- 直した写し ----'
python3 -I "$HERE/12-freelist.py" "$DST" | sed -n '1p;3,4p'

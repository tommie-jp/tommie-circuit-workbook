#!/usr/bin/env bash
# 13-halt-pc.sh : 14-13 の数を取る。コア付属の命令の試験 (tests/basic の 18 本) を、RTL のモデルと SIMH の両方で
# 0500 番地から走らせ、HALT で止まった PC を比べる。止まらないプログラム (br .) も 1 本足して、
# 「止まれば合格」の判定が本当にプログラムを走らせているかを見る
#
#   bash 13-halt-pc.sh <soft-fpga の場所> [pdp11_sim の場所]
#
# 要る物: scripts/build-host-09.sh で作った pdp11_sim (既定は <soft-fpga>/examples/09-pdp11/build/pdp11_sim) と、
# SIMH の PDP-11 (pdp11。Debian / Ubuntu なら apt install simh)。
set -euo pipefail

ROOT="$(realpath "${1:?使い方: bash 13-halt-pc.sh <soft-fpga の場所> [pdp11_sim の場所]}")"
SIM="$(realpath "${2:-$ROOT/examples/09-pdp11/build/pdp11_sim}")"
BASIC="$ROOT/vendor/cpus-pdp11/tests/basic"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

printf '000500 0000777\n' > "$WORK/loop.mem"        # br . : 止まらない

rtl_pc() {      # RTL のモデル: HALT の PC か TIMEOUT
    local out
    out="$(cd "$WORK" && timeout "${RTL_TIMEOUT:-60}" "$SIM" --run-test "$1" 2>/dev/null | tr -d '\r' || true)"
    if   grep -aq 'HALT at pc=' <<<"$out"; then grep -ao 'HALT at pc=[0-7]*' <<<"$out" | head -1 | cut -d= -f2
    else echo TIMEOUT; fi
}

simh_pc() {     # SIMH: 同じ語を deposit して 0500 から走らせる
    {
        echo 'set cpu 11/34'
        awk '{ printf "d %s %s\n", $1, $2 }' "$1"
        echo 'g 500'
        echo 'q'
    } > "$WORK/t.simh"
    local out
    out="$(cd "$WORK" && timeout 10 pdp11 t.simh 2>&1 || true)"
    if   grep -aq 'HALT instruction, PC:' <<<"$out"; then grep -ao 'PC: [0-7]*' <<<"$out" | head -1 | cut -d' ' -f2
    else echo TIMEOUT; fi
}

same=0; diff=0
printf '%-8s %5s  %-8s %-8s %s\n' test words RTL SIMH result
for t in test0 test1 test2 test3 test4 test5 test6 test7 test8 test9 \
         test10 test11 test12 test13 test14 test15 test16 test17 loop; do
    if [[ "$t" == loop ]]; then mem="$WORK/loop.mem"; else mem="$BASIC/$t.mem"; fi
    r="$(rtl_pc "$(realpath "$mem")")"
    s="$(simh_pc "$mem")"
    if [[ "$r" == "$s" ]]; then res=same; same=$((same + 1)); else res=DIFFERENT; diff=$((diff + 1)); fi
    printf '%-8s %5d  %-8s %-8s %s\n' "$t" "$(wc -l < "$mem")" "$r" "$s" "$res"
done
echo "same=$same different=$diff"

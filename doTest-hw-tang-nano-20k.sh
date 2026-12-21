#!/bin/sh
# Tang Nano 20K の中の部品 (DSP・BSRAM・PLL など) を、Apicula の HIL 試験で確かめる (npm run fpga:apicula -- --all)
# 使い方: sh doTest-hw-tang-nano-20k.sh [OSS CAD Suite の置き場] [apicula_hil.py に渡す引数 ...]
#   置き場を省くと、PATH の道具のまま回す。置き場を書くと、その bin を PATH の頭に置いて作り直す
#   例: sh doTest-hw-tang-nano-20k.sh
#       sh doTest-hw-tang-nano-20k.sh ~/tools/oss-cad-suite-20261220
#       sh doTest-hw-tang-nano-20k.sh ~/tools/oss-cad-suite-20261220 --no-build
#   前もって Apicula を ~/tools/apicula に clone しておく。詳しくは tests/fpga-hw/README.md の「Apicula の HIL」
#   終了コード: 0 = 全部合格、1 = 不合格あり、2 = 測れない物あり
set -eu
cd "$(dirname "$0")"

if [ $# -gt 0 ] && [ -d "$1" ]; then
  TOOLS=$1
  shift
  exec python3 -I tests/fpga-hw/apicula_hil.py --all --tools "$TOOLS" "$@"
fi
exec python3 -I tests/fpga-hw/apicula_hil.py --all "$@"

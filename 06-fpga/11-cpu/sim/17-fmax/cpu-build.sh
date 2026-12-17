#!/bin/sh
# 11-17 のおまけ: いろいろな CPU の測る回路を作る。シミュレーションで指紋を決めてから、種 0 (指定なし)〜2 の配置配線をする
# 使い方: SOFT_FPGA=<tommie-jp/soft-fpga の置き場> PICORV32=<picorv32.v> sh cpu-build.sh [td4 td4x ...]
#   6502 (hoglet)・8080 (vm80a)・PDP-11 (cpus-pdp11) の Verilog は、soft-fpga のサブモジュールを使う。このリポジトリには置かない
#   iverilog・yosys・nextpnr-himbaechel と、RV32I の GCC 無し (機械語は .hex で置いた) で動く
set -eu
cd "$(dirname "$0")"
HERE=$(pwd)
SIM=$(cd .. && pwd)
OUT=${OUT:-${TMPDIR:-/tmp}/cpu-11-17-fmax}
: "${SOFT_FPGA:?SOFT_FPGA に soft-fpga の置き場を入れる}" "${PICORV32:?PICORV32 に picorv32.v の置き場を入れる}"
PICORV32=$(realpath "$PICORV32")
C65=$SOFT_FPGA/examples/04-6502/verilog/hoglet
C80=$SOFT_FPGA/examples/06-8080/verilog/vm80a/org/rtl/vm80a.v
P11=$SOFT_FPGA/vendor/cpus-pdp11/rtl
mkdir -p "$OUT"

# プログラム
python3 -I -B ../06-asm.py --isa cpu8 cpu8.s -o "$OUT/cpu8.hex"
python3 -I -B ../06-asm.py --isa cpu8i cpu8i.s -o "$OUT/cpu8i.hex"
python3 -I -B asm.py "$OUT"
for p in rv4 rv8; do awk '{print} END {for (i = NR; i < 1024; i++) print "00000000"}' $p.hex > "$OUT/$p.hex"; done
cp "$OUT/rv4.hex" "$OUT/hello.hex"     # 枠の HEX の既定値。合成の道具が先に探すので置いておく

# 11-13 の枠に、CPU と枠の間の番地とデータを外へ出す口を足す
sed -e 's/output reg *bad_addr *\/\/.*/output reg bad_addr, output [31:0] m_addr, m_wdata, output m_ok/' \
    -e "s/^    assign mem_rdata =/    assign m_addr = mem_addr, m_wdata = (mem_wstrb != 0) ? mem_wdata : 32'd0, m_ok = mem_valid \&\& mem_ready;\n    assign mem_rdata =/" \
    ../13-rv-frame.v > "$OUT/frame.v"
[ "$(grep -c 'm_ok' "$OUT/frame.v")" -eq 2 ]
# 6502 の中の ALU という名前は、Gowin の部品の ALU とぶつかるので変える
sed 's/^ALU \(.*\)(/alu65 \1(/' "$C65/cpu_65c02.v" > "$OUT/cpu65.v"
sed 's/^module ALU/module alu65/' "$C65/ALU.v" > "$OUT/alu65.v"
cd "$OUT"
FRAME="frame.v $SIM/12-apple1-fpga-uart-tx.v"

sources() {
  case $1 in
    td4) echo "$SIM/04-td4-xrom.v" ;;
    td4x) echo "$SIM/05-td4x.v" ;;
    cpu8) echo "$SIM/11-cpu8.v" ;;
    cpu8i) echo "$SIM/10-cpu8i.v" ;;
    6502) echo "cpu65.v alu65.v" ;;
    8080) echo "$C80" ;;
    pdp11) for f in pdp11 execute mul1616 div3216 shift32 add8 ipl_below; do echo "$P11/$f.v"; done ;;
    rv4) echo "$FRAME $SIM/14-rv4-cpu.v" ;;
    rv8 | rv8o) echo "$FRAME $SIM/15-rv8-cpu.v" ;;
    pico) echo "$FRAME $SIM/13-rv-cpu-picorv32.v $PICORV32" ;;
    *) echo "知らない CPU: $1" >&2; exit 1 ;;
  esac
}

for n in ${*:-td4 td4x cpu8 cpu8i 6502 8080 pdp11 rv4 rv8 rv8o pico}; do
  src=$(sources "$n"); dut=$n; hex=rv4.hex
  case $n in rv8o) hex=rv8.hex; dut=rv ;; rv4 | rv8 | pico) dut=rv ;; esac
  mkdir -p "$n"
  def() { printf '`define WANT 32'"'"'h%s\n`define HEX "%s"\n' "$1" "$hex" > "$n/def.vh"; }
  def 0
  # shellcheck disable=SC2086
  iverilog -g2012 -I"$P11" -o "$n/tb.vvp" "$n/def.vh" "$HERE/cpu-tb.v" "$HERE/cpu-top.v" "$HERE/dut-$dut.v" $src
  vvp -n "$n/tb.vvp" | awk '/^#/ {print $2}' | sort -u > "$n/sig.txt"
  # 指紋は毎回同じで、決まらない値 (x) が混ざらないこと
  [ "$(wc -l < "$n/sig.txt")" -eq 1 ] && ! grep -q '[xz]' "$n/sig.txt" || { echo "FAIL: $n の指紋が決まらない"; exit 1; }
  def "$(cat "$n/sig.txt")"
  # shellcheck disable=SC2086
  yosys -q -p "read_verilog -sv -I$P11 $n/def.vh $HERE/cpu-top.v $HERE/dut-$dut.v $(echo $src) $SIM/../../../tests/fpga-hw/rtl/hw-jtag.v; synth_gowin -family gw2a -top hw_top -json $n/top.json" > "$n/yosys.log" 2>&1
  for s in 0 1 2; do
    mkdir -p "$n/s$s"; seed=""; [ "$s" = 0 ] || seed="--seed $s"
    # shellcheck disable=SC2086
    nextpnr-himbaechel --json "$n/top.json" --write "$n/s$s/pnr.json" --sdf "$n/s$s/pnr.sdf" --report "$n/s$s/r.json" --detailed-timing-report \
      --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst="$HERE/top.cst" --freq 27 --timing-allow-fail $seed > "$n/s$s/pnr.log" 2>&1
  done
  echo "$n 指紋 $(cat "$n/sig.txt")"
done

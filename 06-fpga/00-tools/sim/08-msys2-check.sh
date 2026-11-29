#!/bin/sh
# check-tools.sh  道具が入ったかを、この本の回路で確かめる。教科書のリポジトリの 06-fpga で打つ
# (MSYS2 の UCRT64 の端末でも、Linux でも同じに打てる。sim のファイル名は番号付きなので DECLFILENAME は黙らせる)
set -eu
B=$(mktemp -d)
echo "== 1 版"
verilator --version
iverilog -V 2>&1 | head -n 1
yosys -V
echo "== 2 lint (0-7 の good.v)"
verilator --lint-only -Wall -Wno-DECLFILENAME 00-tools/sim/07-verilator-lint-good.v
echo "lint ok"
echo "== 3 Verilator で組んで回す (1-6 の全加算器)"
verilator -Wall -Wno-DECLFILENAME --cc --exe --build -j 2 --Mdir "$B/obj" --top-module full_adder \
    "$PWD/01-combinational/sim/06-adders.v" "$PWD/01-combinational/sim/06-adders-tb.cpp" > "$B/build.log"
"$B/obj/Vfull_adder"
echo "== 4 Icarus Verilog (1-6 のテストベンチ)"
iverilog -o "$B/a.vvp" 01-combinational/sim/06-adders.v 01-combinational/sim/06-adders-tb.v
vvp -n "$B/a.vvp"
echo "== 5 Yosys で Tang Nano 9K 向けに合成 (1-6 の全加算器)"
yosys -p "read_verilog 01-combinational/sim/06-adders.v; synth_gowin -top full_adder; tee -q -o $B/stat.txt stat" > "$B/yosys.log"
grep -E "Number of cells|LUT" "$B/stat.txt"
rm -rf "$B"
echo "all ok"

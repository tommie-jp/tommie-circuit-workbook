#!/bin/sh
# run-tests.sh  lint と試験を順に回す。どれか 1 つでも落ちたら、0 以外の終了コードで止まる
set -eu
verilator --version
verilator --lint-only -Wall rtl/adder4.v
mkdir -p build
verilator -Wall --cc --exe --build -j 2 --Mdir build/obj rtl/adder4.v "$PWD/tb/tb_adder4.cpp"
./build/obj/Vadder4
echo "all tests passed"

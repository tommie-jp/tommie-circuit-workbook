# Makefile  合成 → 配置配線 → ビットストリームを 1 本で回す (書き込みはしない)
# 使い方: OSS CAD Suite の environment を読んでから make
TOP    = fa_top
SRC    = fa_top.v full_adder.v half_adder.v
DEVICE = GW1NR-LV9QN88PC6/I5
FAMILY = GW1N-9C

all: $(TOP).fs

$(TOP).json: $(SRC)
	yosys -p "read_verilog $(SRC); synth_gowin -top $(TOP) -json $@" -l synth.log

pnr.json: $(TOP).json $(TOP).cst
	nextpnr-himbaechel --json $< --write $@ --device $(DEVICE) \
	    --vopt family=$(FAMILY) --vopt cst=$(TOP).cst -l pnr.log

$(TOP).fs: pnr.json
	gowin_pack -d $(FAMILY) -o $@ $<

clean:
	rm -f $(TOP).json pnr.json $(TOP).fs synth.log pnr.log

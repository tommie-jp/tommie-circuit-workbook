"""9-16 の突き合わせ: 配置配線後の JSON と SDF を、Yosys の Gowin の部品のモデル (cells_sim.v) と遅れの部品で
組んだ Verilog の網に書き出す (iverilog で回す)。16-ev-net.py・16-ev-sim.cpp とは別に一から書いた。
ブロック RAM (SP) は Gowin のシミュレーション用ライブラリの SPX9 を GW_SPX9 と名を替えて使う。

使い方: python3 16-xcheck-net.py pnr.json pnr.sdf <min|typ|max> 周期ps クロック数 出力.v [網の名前=クロック数 ...]
遅れの決め方は 16-ev-sim と同じ (ピンごとに 配線 + ピン→出力、FF はセットアップの分だけ前を取り込む)。
出力の Verilog は、回すと trace.txt に初めの値 (init 網 値) と変化 (時刻ps 網 値) を書く。
"""
import collections
import json
import os
import re
import sys

FASTRE = os.environ.get("FASTRE", r"(sig|s)_DFF")
K = {"min": 0, "typ": 1, "max": 2}
T0 = 200000                     # 初めに落ち着かせる時間 (ps)。クロックの 0 番はここ

FF_CTL = {"DFF": [], "DFFE": ["CE"], "DFFR": ["RESET"], "DFFRE": ["CE", "RESET"], "DFFS": ["SET"],
          "DFFSE": ["CE", "SET"], "DFFC": ["CLEAR"], "DFFCE": ["CE", "CLEAR"], "DFFP": ["PRESET"],
          "DFFPE": ["CE", "PRESET"]}
ASYNC = {"CLEAR", "PRESET"}
# nextpnr が片方の入力を定数にした ADDSUB を詰めた値 → (定数のピン, 値, 足し算か)。pack_luts.cc の表
RAW = {0x303f: ("I0", 1, 1), 0xc0cf: ("I0", 1, 0), 0xc0c0: ("I0", 0, 1), 0x3030: ("I0", 0, 0),
       0x505a: ("I1", 1, 1), 0xa0aa: ("I1", 0, 1)}


def read_sdf(path, k):
    text = open(path).read()
    plain = lambda s: re.sub(r"\\(.)", r"\1", s)
    tri = lambda s: int(s.split(":")[k])
    wire = {(plain(a), plain(b)): tri(d) for a, b, d in
            re.findall(r"\(INTERCONNECT (\S+) (\S+) \(([\d:]+)\)", text)}
    io, setup = collections.defaultdict(dict), collections.defaultdict(dict)
    for cell in re.split(r"\(CELL\b", text)[1:]:
        inst = re.search(r"\(INSTANCE ((?:\\.|[^)])*)\)", cell)
        if not inst:
            continue
        name = plain(inst[1].strip())
        for a, b, d in re.findall(r"\(IOPATH (\S+) (\S+) \(([\d:]+)\)", cell):
            io[name][plain(a), plain(b)] = tri(d)
        for a, d in re.findall(r"\(SETUPHOLD \(posedge (\S+)\) \(posedge CLK\) \(([\d:]+)\)", cell):
            setup[name][plain(a)] = tri(d)
    return wire, io, setup


def pins(cell, port):
    bits = cell["connections"].get(port, [])
    return [(port, bits[0])] if len(bits) == 1 else [(f"{port}[{i}]", b) for i, b in enumerate(bits)]


class Gen:
    def __init__(self, jpath, spath, corner):
        self.m = next(iter(json.load(open(jpath))["modules"].values()))
        self.cells = self.m["cells"]
        self.wire, self.io, self.setup = read_sdf(spath, K[corner])
        self.drv = {}
        for name, c in self.cells.items():
            for port, d in c["port_directions"].items():
                if d == "output":
                    for pin, b in pins(c, port):
                        if isinstance(b, int):
                            self.drv[b] = (name, pin)
        self.lines, self.dly, self.mon, self.nram = [], {}, set(), 0

    def src(self, b):
        """網の Verilog の式"""
        if isinstance(b, str):
            return "1'b1" if b == "1" else "1'b0"
        return f"n{b}"

    def delayed(self, b, d):
        """網 b を d ps 遅らせた信号 (輸送遅れ: 細いパルスも通す)"""
        if isinstance(b, str) or d == 0:
            return self.src(b)
        key = (b, d)
        if key not in self.dly:
            w = f"d{b}_{d}"
            self.dly[key] = w
            self.lines.append(f"reg {w}; always @(n{b} or kick) {w} <= #{d} n{b};")
        return self.dly[key]

    def ic(self, b, name, pin):
        s = self.drv.get(b) if isinstance(b, int) else None
        return self.wire.get((f"{s[0]}/{s[1]}", f"{name}/{pin}"), 0) if s else 0

    def run(self, period, cycles, force, out):
        cells, L = self.cells, self.lines
        fast = next(c["connections"]["CLK"][0] for n, c in cells.items()
                    if c["type"].startswith("DFF") and re.match(FASTRE, n))
        consts, frozen = {}, {}
        for n, c in cells.items():
            t = c["type"]
            if t in ("GOWIN_VCC", "VCC"):
                consts[c["connections"]["V"][0]] = 1
            elif t in ("GOWIN_GND", "GND"):
                consts[c["connections"]["G"][0]] = 0
            elif t == "rPLL":
                consts[c["connections"]["LOCK"][0]] = 1
            elif (t in FF_CTL or t.startswith("DFF")) and c["connections"]["CLK"][0] != fast:
                frozen[c["connections"]["Q"][0]] = int(c["parameters"].get("INIT", "0"), 2)
        seq = [n for n, c in cells.items() if c["connections"].get("CLK", [None])[0] == fast
               and c["type"] in (*FF_CTL, "RAM16SDP4", "SP")]
        bad = [cells[n]["type"] for n, c in cells.items() if c["connections"].get("CLK", [None])[0] == fast
               and cells[n]["type"] not in (*FF_CTL, "RAM16SDP4", "SP")]
        if bad:
            raise SystemExit(f"この道具では扱えない順序の部品: {collections.Counter(bad)}")
        # 速い側の入力から逆にたどる
        need, todo, combs = set(), [], set()
        seq_out = {b for n in seq for p, d in cells[n]["port_directions"].items() if d == "output"
                   for _, b in pins(cells[n], p)}
        for n in seq:
            for p, d in cells[n]["port_directions"].items():
                if d == "input" and p != "CLK":
                    todo += [b for _, b in pins(cells[n], p)]
        while todo:
            b = todo.pop()
            if not isinstance(b, int) or b in need or b in consts or b in frozen or b in seq_out:
                continue
            need.add(b)
            n, _ = self.drv[b]
            if not re.fullmatch(r"LUT[1-4]|MUX2_LUT[5-8]|ALU|BUFG|IBUF", cells[n]["type"]):
                raise SystemExit(f"組み合わせでない部品を通る: {n} {cells[n]['type']}")
            combs.add(n)
            for p, d in cells[n]["port_directions"].items():
                if d == "input":
                    todo += [x for _, x in pins(cells[n], p)]
        nets = need | seq_out | set(consts) | set(frozen)
        L.append("reg kick = 0;")
        for b in sorted(nets):
            if b in consts:
                L.append(f"wire n{b} = 1'b{consts[b]};")
            elif b in frozen:
                L.append(f"reg n{b} = 1'b{frozen[b]};")
            else:
                L.append(f"wire n{b};")
        for n in sorted(combs):
            self.comb(n, need)
        clkd = {}
        for n in sorted(seq):
            self.seqcell(n, clkd)
        L[1:1] = [f"reg {w} = 0; always @(clk) {w} <= #{d} clk;" for d, w in clkd.items()]
        self.mon = sorted(need | seq_out)
        forces = []
        for f in force:
            nm, cyc = f.split("=")
            forces.append((self.m["netnames"][nm]["bits"][0], int(cyc)))
        self.write(out, period, cycles, forces)

    def comb(self, n, need):
        c, L = self.cells[n], self.lines
        t, p, io = c["type"], c["parameters"], self.io[n]
        con = c["connections"]
        outs = [(pin, b) for port, d in c["port_directions"].items() if d == "output"
                for pin, b in pins(c, port) if b in need]
        for opin, ob in outs:
            def arg(pin):
                if not con.get(pin):
                    return "1'b0"
                b = con[pin][0]
                if isinstance(b, int) and (pin, opin) not in io:
                    raise SystemExit(f"遅れが無い {n} {pin}->{opin}")
                return self.delayed(b, self.ic(b, n, pin) + io.get((pin, opin), 0))
            u = f"u{len(L)}"
            if t.startswith("LUT"):
                w = int(t[3])
                ports = ", ".join(f".I{i}({arg(f'I{i}')})" for i in range(w))
                L.append(f"{t} #(.INIT({len(p['INIT'])}'b{p['INIT']})) {u} (.F(n{ob}), {ports});")
            elif t.startswith("MUX2"):
                L.append(f"{t} {u} (.O(n{ob}), .I0({arg('I0')}), .I1({arg('I1')}), .S0({arg('S0')}));")
            elif t in ("BUFG", "IBUF"):
                L.append(f"assign n{ob} = {arg('I')};")
            else:
                self.alu(n, u, opin, ob, arg)

    def alu(self, n, u, opin, ob, arg):
        c, L = self.cells[n], self.lines
        p, con = c["parameters"], c["connections"]
        mode = p.get("ALU_MODE", "0")
        if "RAW_ALU_LUT" in p:
            raw = int(p["RAW_ALU_LUT"], 2) & 0xffff
            if raw == 0x000a:                    # 論理から CIN へ: COUT = I0
                L.append(f"assign n{ob} = {arg('I0')};")
                return
            cp, cv, add = RAW[raw]
            i0 = f"1'b{cv}" if cp == "I0" else arg("I0")
            i1 = f"1'b{cv}" if cp == "I1" else arg("I1")
            L.append(f"ALU #(.ALU_MODE(2)) {u} (.{opin}(n{ob}), .I0({i0}), .I1({i1}), .I3(1'b{add}), .CIN({arg('CIN')}));")
        elif mode == "C2L":
            L.append(f"assign n{ob} = {arg('CIN')};")      # 尻: SUM = CIN、頭 (CIN 無し): COUT = 0
        elif mode == "ONE2C":
            L.append(f"assign n{ob} = 1'b1;")
        else:
            mode = int(mode, 2) if len(mode) > 1 else int(mode)
            L.append(f"ALU #(.ALU_MODE({mode})) "
                     f"{u} (.{opin}(n{ob}), .I0({arg('I0')}), .I1({arg('I1')}), .I3({arg('I3')}), .CIN({arg('CIN')}));")

    def seqcell(self, n, clkd):
        c, L = self.cells[n], self.lines
        t, con, io, st = c["type"], c["connections"], self.io[n], self.setup[n]
        # 時計を出力の遅れだけ遅らせ、同じだけ入力も遅らせる (出力が端から CLK→Q の後に変わる)
        if t in FF_CTL:
            c2q = io[("CLK", "Q")]
            ports = []
            for pin in ["D", *FF_CTL[t]]:
                b = con[pin][0]
                if pin in ASYNC:
                    d = self.ic(b, n, pin) + io.get((pin, "Q"), c2q)
                else:
                    d = self.ic(b, n, pin) + st.get(pin, 0) + c2q
                ports.append(f".{pin}({self.delayed(b, d)})")
            ck = clkd.setdefault(c2q, f"clk_{c2q}")
            init = c["parameters"].get("INIT", "1" if t in ("DFFS", "DFFSE", "DFFP", "DFFPE") else "0")
            L.append(f"{t} #(.INIT(1'b{int(init, 2)})) u{len(L)} (.Q(n{con['Q'][0]}), .CLK({ck}), {', '.join(ports)});")
            return
        if t == "SP":
            self.sp(n)
            return
        # RAM16SDP4: 読み出しは RAD→DO の遅れが出力のビットごとに違うので、ビットごとに 1 つ置く
        c2 = io[("CLK", "DO[0]")]
        ck = clkd.setdefault(c2, f"clk_{c2}")
        w = lambda port: "{" + ", ".join(self.delayed(b, self.ic(b, n, pin) + st.get(pin, 0) + c2)
                                         for pin, b in reversed(pins(c, port))) + "}"
        wre = f"({w('WRE')} & {w('CE')})"
        par = ", ".join(f".INIT_{i}(16'b{c['parameters'][f'INIT_{i}']})" for i in range(4))
        for i, (_, ob) in enumerate(pins(c, "DO")):
            rad = "{" + ", ".join(self.delayed(b, self.ic(b, n, pin) + io[(pin, f"DO[{i}]")])
                                  for pin, b in reversed(pins(c, "RAD"))) + "}"
            di, wad = w("DI"), w("WAD")
            self.nram += 1
            o = f"o{self.nram}"
            L.append(f"wire [3:0] {o}; RAM16SDP4 #({par}) u_{o} (.DO({o}), .DI({di}), "
                     f".WAD({wad}), .RAD({rad}), .WRE({wre}), .CLK({ck})); assign n{ob} = {o}[{i}];")

    def sp(self, n):
        """ブロック RAM (幅 9・18)。Gowin の SPX9 のモデルで回す。出力はクロックの端でしか変わらないので、
        入力を配線 + セットアップだけ遅らせ、出力にビットごとの CLK→DO の遅れを足す"""
        c, L = self.cells[n], self.lines
        con, io, st, p = c["connections"], self.io[n], self.setup[n], c["parameters"]
        g = lambda pin: self.delayed(con[pin][0], self.ic(con[pin][0], n, pin) + st.get(pin, 0)) if con.get(pin) else "1'b0"
        bus = lambda stem, w: "{" + ", ".join(g(f"{stem}{i}") for i in reversed(range(w))) + "}"
        self.nram += 1
        o = f"so{self.nram}"
        init = ", ".join(f".INIT_RAM_{r:02X}(288'b{p[f'INIT_RAM_{r:02X}']})" for r in range(64))
        L.append(f"wire [35:0] {o}; GW_SPX9 #(.READ_MODE(1'b{int(p['READ_MODE'], 2)}), .WRITE_MODE(2'b{int(p['WRITE_MODE'], 2):02b}), "
                 f".BIT_WIDTH({int(p['BIT_WIDTH'], 2)}), .BLK_SEL(3'b{int(p['BLK_SEL'], 2):03b}), .RESET_MODE(\"{p.get('RESET_MODE', 'SYNC')}\"), {init}) "
                 f"u_{o} (.DO({o}), .DI({bus('DI', 36)}), .BLKSEL({bus('BLKSEL', 3)}), .AD({bus('AD', 14)}), .WRE({g('WRE')}), "
                 f".CLK(clk), .CE({g('CE')}), .OCE({g('OCE')}), .RESET({g('RESET')}));")
        for i in range(36):
            b = con.get(f"DO{i}", ["x"])[0]
            if isinstance(b, int):
                d = io.get(("CLK", f"DO{i}"), 0)
                L.append(f"reg {o}_{i}; always @({o}[{i}] or kick) {o}_{i} <= #{d} {o}[{i}]; assign n{b} = {o}_{i};")

    def write(self, out, period, cycles, forces):
        with open(out, "w") as f:
            f.write("`timescale 1ps/1ps\nmodule tb;\nreg clk = 0; integer fd;\n")
            f.write("\n".join(self.lines) + "\n")
            for b in self.mon:
                f.write(f"always @(n{b}) if ($time >= {T0}) $fdisplay(fd, \"%0d {b} %b\", $time - {T0}, n{b});\n")
            f.write(f"initial begin fd = $fopen(\"trace.txt\"); #1 kick = 1; #{T0 - 2};\n")
            for b in self.mon:
                f.write(f"  $fdisplay(fd, \"init {b} %b\", n{b});\n")
            f.write(f"end\ninitial begin #{T0};\n  repeat ({cycles}) begin #{period // 2} clk = 0; #{period - period // 2} clk = 1; end\n"
                    "  #1 $fclose(fd); $finish;\nend\n")
            for b, cyc in forces:
                f.write(f"initial begin #{T0 + cyc * period + 1} n{b} = 1; end\n")
            f.write("endmodule\n")


if __name__ == "__main__":
    j, s, corner, period, cycles, out, *force = sys.argv[1:]
    Gen(j, s, corner).run(int(period), int(cycles), force, out)

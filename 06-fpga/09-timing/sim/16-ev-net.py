"""9-16: nextpnr の JSON と SDF から、速いクロックの側の回路を 16-ev-sim が読む表に書き出す。

使い方: python3 16-ev-net.py <pnr.json> <pnr.sdf> <min|typ|max> <出力> [力を入れる網の名前=クロック数 ...]
環境変数 NETMAP=<ファイル> なら、表の網の番号ごとに JSON の網の番号を 1 行ずつ書き出す (突き合わせ用)。
遅いクロックの FF の出力は、初期値のまま止まっているとみなす。go のように速い側へ入る物だけ、決めたクロックで 1 にする。"""
import json, os, re, sys, collections

BUS = os.environ.get("BUS", "s")
FASTRE = os.environ.get("FASTRE", r"(sig|s)_DFF")
SIGRE = os.environ.get("SIGRE", r"sig_DFF")
CORNER = {"min": 0, "typ": 1, "max": 2}


def triple(text, k):
    v = [int(x) for x in text.split(":")]
    return (v if len(v) == 3 else v * 3)[k]


def load(jpath, spath, corner):
    k = CORNER[corner]
    m = next(iter(json.load(open(jpath))["modules"].values()))
    sdf = open(spath).read()
    plain = lambda s: re.sub(r"\\(.)", r"\1", s)
    wire = {(plain(a), plain(b)): triple(d, k) for a, b, d in re.findall(r"\(INTERCONNECT (\S+) (\S+) \(([\d:]+)\)", sdf)}
    io, setup = collections.defaultdict(dict), collections.defaultdict(dict)
    for block in sdf.split("(INSTANCE ")[1:]:
        name = plain(block[:re.search(r"(?<!\\)\)", block).start()].strip())
        for a, b, d in re.findall(r"\(IOPATH (\S+) (\S+) \(([\d:]+)\)", block):
            io[name][plain(a), plain(b)] = triple(d, k)
        for a, d in re.findall(r"\(SETUPHOLD \(posedge (\S+)\) \(posedge CLK\) \(([\d:]+)\)", block):
            setup[name][plain(a)] = triple(d, k)
    return m, wire, io, setup


def pins_of(cell, port):
    """ポート名 → [(ピン名, ビット)]。SDF のピン名は、幅が 1 なら port、それ以上なら port[i]"""
    bits = cell["connections"].get(port, [])
    if len(bits) == 1:
        return [(port, bits[0])]
    return [(f"{port}[{i}]", b) for i, b in enumerate(bits)]


SEQ = {"DFF": "", "DFFE": "CE", "DFFR": "RESET", "DFFRE": "CE RESET", "DFFS": "SET", "DFFSE": "CE SET",
       "DFFC": "CLEAR", "DFFCE": "CE CLEAR", "DFFP": "PRESET", "DFFPE": "CE PRESET"}


def main():
    jpath, spath, corner, out, *force = sys.argv[1:]
    m, wire, io, setup = load(jpath, spath, corner)
    cells = m["cells"]
    driver = {}
    for name, c in cells.items():
        for port, d in c["port_directions"].items():
            if d == "output":
                for pin, b in pins_of(c, port):
                    if isinstance(b, int):
                        driver[b] = (name, pin)
    # 速いクロック = sig の FF のクロック
    fast = next(c["connections"]["CLK"][0] for n, c in cells.items() if c["type"].startswith("DFF") and re.match(FASTRE, n))
    const = {}
    for name, c in cells.items():
        if c["type"] in ("GOWIN_VCC", "VCC"):
            const[c["connections"]["V"][0]] = 1
        if c["type"] in ("GOWIN_GND", "GND"):
            const[c["connections"]["G"][0]] = 0
        if c["type"] == "rPLL":
            const[c["connections"]["LOCK"][0]] = 1
    netname = {}
    for n, v in m["netnames"].items():
        for i, b in enumerate(v["bits"]):
            if isinstance(b, int):
                netname.setdefault(b, n if len(v["bits"]) == 1 else f"{n}[{i}]")
    forced = {}
    for f in force:
        n, cyc = f.split("=")
        forced[m["netnames"][n]["bits"][0]] = int(cyc)

    def bit(b):
        return ("c", int(b)) if isinstance(b, str) else ("n", b)

    net_id, nets = {}, []

    def nid(b):
        if isinstance(b, str):
            b = "const" + b
        if b not in net_id:
            net_id[b] = len(nets)
            nets.append(b)
        return net_id[b]

    seqs, combs, srcs = [], [], {}
    for name, c in cells.items():
        t = c["type"]
        if t in SEQ or t in ("RAM16SDP4", "SP"):
            if c["connections"]["CLK"][0] != fast:
                if t in SEQ:          # 遅いクロックの FF: 出力は初期値のまま (力を入れる物を除く)
                    q = c["connections"]["Q"][0]
                    init = int(c["parameters"].get("INIT", "1" if t[-1] in "SP" or t.endswith("SE") or t.endswith("PE") else "0"), 2)
                    srcs[q] = init
                continue
            seqs.append((name, t))
        elif re.fullmatch(r"LUT[1-4]|MUX2_LUT[5-8]|ALU|BUFG|IBUF|OBUF", t):
            combs.append((name, t))
    # 速い側の入力から逆にたどり、要る組み合わせの回路だけを残す
    need, stack = set(), []

    def want(b):
        if isinstance(b, int) and b not in const and b not in srcs and b in driver and b not in need:
            need.add(b)
            stack.append(b)
    for name, t in seqs:
        c = cells[name]
        for port, d in c["port_directions"].items():
            if d == "input" and port != "CLK":
                for _, b in pins_of(c, port):
                    want(b)
    seq_out = set()
    for name, t in seqs:
        for port, d in cells[name]["port_directions"].items():
            if d == "output":
                for _, b in pins_of(cells[name], port):
                    seq_out.add(b)
    while stack:
        b = stack.pop()
        name, pin = driver[b]
        c = cells[name]
        if b in seq_out:
            continue
        if c["type"] in SEQ:
            raise SystemExit(f"速い側が別のクロックの FF {name} を読む (力の指定が要る)")
        for port, d in c["port_directions"].items():
            if d == "input":
                for _, x in pins_of(c, port):
                    want(x)
    lines = []
    W = lambda *a: lines.append(" ".join(str(x) for x in a))

    def delay_to(src_bit, name, pin):
        s = driver.get(src_bit)
        return wire.get((f"{s[0]}/{s[1]}", f"{name}/{pin}"), 0) if s else 0

    # 組み合わせの節: 出力 1 本ごと
    nodes = 0
    for name, t in combs:
        c = cells[name]
        p = c["parameters"]
        outs = [(pin, b) for port, d in c["port_directions"].items() if d == "output" for pin, b in pins_of(c, port) if b in need]
        for opin, ob in outs:
            if t.startswith("LUT"):
                ins = [x for x in ("I0", "I1", "I2", "I3") if c["connections"].get(x)]
                kind, arg = "lut", int(p["INIT"], 2)
                order = ins
                # 表は I0 が最下位。使わないピンは 0 とみなす
                idx = [int(x[1]) for x in ins]
            elif t.startswith("MUX2"):
                order, kind, arg, idx = ["I0", "I1", "S0"], "mux", 0, []
            elif t in ("BUFG", "IBUF", "OBUF"):
                order, kind, arg, idx = ["I"], "buf", 0, []
            else:   # ALU
                mode = p.get("ALU_MODE", "0")
                used = [x for x in ("I0", "I1", "I3", "CIN") if c["connections"].get(x)]
                if "RAW_ALU_LUT" in p:
                    table = int(p["RAW_ALU_LUT"], 2)
                    li = [x for x in ("I0", "I1") if c["connections"].get(x)]
                    order = li + (["CIN"] if c["connections"].get("CIN") else [])
                    kind, arg, idx = ("rsum" if opin == "SUM" else "rcout"), table, [int(x[1]) for x in li]
                elif mode in ("C2L", "ONE2C"):
                    if opin == "COUT" and not c["connections"].get("CIN"):
                        W("const", nid(ob), 1 if mode == "ONE2C" else 0)
                        continue
                    order, kind, arg, idx = ["CIN"], "buf", 0, []
                else:
                    mode = int(mode, 2)
                    if mode != 2:
                        raise SystemExit(f"未対応の ALU {name} {p}")
                    order, kind, arg, idx = ["I0", "I1", "I3", "CIN"], ("asum" if opin == "SUM" else "acout"), 0, []
            ins = []
            for x in order:
                b = c["connections"][x][0]
                d = delay_to(b, name, x) + io[name].get((x, opin), 0)
                if t.startswith("LUT") or t.startswith("MUX") or t == "ALU":
                    if (x, opin) not in io[name] and not isinstance(b, str) and b not in const:
                        raise SystemExit(f"遅れが無い {name} {x}->{opin}")
                ins.append(f"{nid(b)}:{d}")
            W("comb", nid(ob), kind, arg, len(ins), *ins, *([len(idx), *idx] if kind in ("lut", "rsum", "rcout") else [0]))
            nodes += 1
    for b, v in const.items():
        W("const", nid(b), v)
    for b, v in srcs.items():
        if b in forced:
            W("force", nid(b), v, forced[b])
        else:
            W("const", nid(b), v)
    W("const", nid("0"), 0)
    W("const", nid("1"), 1)
    W("const", nid("x"), 0)
    for name, t in seqs:
        c = cells[name]
        st = setup[name]
        clk2 = io[name]
        if t in SEQ:
            ctl = SEQ[t].split()
            init = int(c["parameters"].get("INIT", "1" if t[-1] in "SP" or t[-2:] in ("SE", "PE") else "0"), 2)
            ins = []
            for x in ["D", *ctl]:
                b = c["connections"][x][0]
                ins.append(f"{x}:{nid(b)}:{delay_to(b, name, x)}:{st.get(x, 0)}")
            asyncd = clk2.get(("CLEAR", "Q"), clk2.get(("PRESET", "Q"), 0))
            W("ff", t, nid(c["connections"]["Q"][0]), init, clk2[("CLK", "Q")], asyncd, len(ins), *ins, "#", name)
        elif t == "RAM16SDP4":
            ins = []
            for port in ("DI", "WAD", "WRE", "CE"):
                for pin, b in pins_of(c, port):
                    ins.append(f"{nid(b)}:{delay_to(b, name, pin)}:{st.get(pin, 0)}")
            rad = []
            dos = [b for _, b in pins_of(c, "DO")]
            for i in range(4):
                for j, (pin, b) in enumerate(pins_of(c, "RAD")):
                    rad.append(f"{nid(b)}:{delay_to(b, name, pin) + io[name][(pin, f'DO[{i}]')]}")
            initv = [int(c["parameters"][f"INIT_{i}"], 2) for i in range(4)]
            W("lram", *[nid(b) for b in dos], *initv, io[name].get(("CLK", "DO[0]"), 0), len(ins), *ins, *rad, "#", name)
        else:  # SP
            p = c["parameters"]
            width = int(p["BIT_WIDTH"], 2)
            if p["READ_MODE"] not in ("0", "00000000000000000000000000000000"):
                raise SystemExit(f"未対応の SP {name}")
            mem = "".join(p[f"INIT_RAM_{r:02X}"][::-1] for r in range(64))       # 先頭が 0 番のビット
            ins = []
            for port in ["CE", "WRE", *[f"AD{i}" for i in range(14)], *[f"DI{i}" for i in range(width)], "BLKSEL0", "BLKSEL1", "BLKSEL2"]:
                bb = c["connections"].get(port) or ["0"]
                ins.append(f"{nid(bb[0])}:{delay_to(bb[0], name, port)}:{st.get(port, 0)}")
            dos = [c["connections"][f"DO{i}"][0] if c["connections"].get(f"DO{i}") else "x" for i in range(width)]
            dly = [io[name].get(("CLK", f"DO{i}"), 0) for i in range(width)]
            W("sp", width, int(p["WRITE_MODE"], 2), int(p["BLK_SEL"], 2), len(ins), *ins, *[nid(b) for b in dos], *dly, mem, "#", name)
    # 指紋と観測の FF の並びは、網の名前 (sig[3] など) で引く
    def bus(stem):
        bits = {}
        for n, v in m["netnames"].items():
            r = re.fullmatch(re.escape(stem) + r"(?:\[(\d+)\])?", n)
            if r:
                for i, b in enumerate(v["bits"]):
                    bits[int(r[1]) if r[1] else i] = b
        return [bits.get(i, "0") for i in range(max(bits) + 1)] if bits else []
    W("watch", len(bus(BUS)), *[nid(b) for b in bus(BUS)])
    sig = sorted(n for n, c in cells.items() if re.match(SIGRE, n) and c["connections"].get("CLK", [None])[0] == fast)
    W("sig", len(sig), *[nid(cells[n]["connections"]["Q"][0]) for n in sig])
    if os.environ.get("NETMAP"):
        with open(os.environ["NETMAP"], "w") as f:
            f.write("\n".join(str(x) for x in nets) + "\n")
    with open(out, "w") as f:
        f.write(f"nets {len(nets)}\n" + "\n".join(lines) + "\n")
    print(f"節 {nodes}、FF と RAM {len(seqs)}、網 {len(nets)}、指紋 {len(sig)} ビット", file=sys.stderr)


if __name__ == "__main__":
    main()

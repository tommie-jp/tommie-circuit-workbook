"""9-16 の突き合わせ: 16-ev-sim の変化の記録と iverilog の変化の記録を、網ごと・時刻ごとに比べる。

使い方: python3 16-xcheck-cmp.py <16-ev-sim の TRACE> <16-ev-net の NETMAP> <iverilog の trace.txt>
同じ時刻に何度も変わった網は、その時刻の最後の値だけを見る (幅 0 のパルスは数えない)。
"""
import collections
import sys


def changes(init, events):
    """(時刻, 網) ごとの最後の値から、前と違う物だけを残した変化の集合"""
    last = {}
    for t, n, v in events:
        last[t, n] = v
    cur, out = dict(init), set()
    for (t, n), v in sorted(last.items()):
        if cur.get(n) != v:
            out.add((t, n, v))
            cur[n] = v
    return out


def main():
    ftr, nmap, vtr = sys.argv[1:4]
    bits = open(nmap).read().split()
    f_init, f_ev = {}, []
    for line in open(ftr):
        a = line.split()
        if int(a[1]) >= len(bits):
            continue
        if a[0] == "init":
            f_init[bits[int(a[1])]] = int(a[2])
        else:
            f_ev.append((int(a[0]), bits[int(a[1])], int(a[2])))
    v_init, v_ev = {}, []
    for line in open(vtr):
        a = line.split()
        if a[2] not in "01":
            v_ev.append((int(a[0]) if a[0] != "init" else -1, a[1], 9))
            continue
        if a[0] == "init":
            v_init[a[1]] = int(a[2])
        else:
            v_ev.append((int(a[0]), a[1], int(a[2])))
    nets = set(v_init)
    bad_init = [n for n in nets if f_init.get(n) != v_init[n]]
    end = max(t for t, _, _ in v_ev) if v_ev else 0
    fc = changes({n: f_init.get(n) for n in nets}, [e for e in f_ev if e[1] in nets and e[0] <= end])
    vc = changes(v_init, v_ev)
    only_f, only_v = sorted(fc - vc), sorted(vc - fc)
    print(f"網 {len(nets)} 本、変化 ev-sim {len(fc)} / iverilog {len(vc)}、一致 {len(fc & vc)}、"
          f"ev-sim だけ {len(only_f)}、iverilog だけ {len(only_v)}、初めの値の違い {len(bad_init)}、"
          f"ev-sim の記録に無い網 {len(nets - set(f_init))}")
    for name, xs in (("ev-sim だけ", only_f), ("iverilog だけ", only_v)):
        for x in xs[:8]:
            print(" ", name, x)
    by = collections.Counter(n for _, n, _ in fc)
    print("よく変わる網 (上位 3):", by.most_common(3))


if __name__ == "__main__":
    main()

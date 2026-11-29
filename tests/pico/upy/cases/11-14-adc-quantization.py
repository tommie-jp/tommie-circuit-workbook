PROGRAM = '04-denken/11-applications/14-adc-quantization-1.py'
BUDGET_US = 6_000_000
T0 = []


def setup(S):
    def fn(t):
        if not T0:
            T0.append(t)
        ph = (t % 1_000_000) / 1e6
        tri = 2 * ph if ph < 0.5 else 2 - 2 * ph
        return round(tri * 4095) << 4
    S.adc_fn[0] = fn


def check(S, out, ok):
    rows = {}
    for line in out.splitlines():
        w = line.split()
        if len(w) == 8 and w[0] == 'bits':
            rows[int(w[1])] = (float(w[3]), float(w[6]))
    ok(T0 and 3_000_000 <= T0[0] < 3_000_200, f'3 s 待ってから読む: {T0}')
    ok(rows.get(4, (0,))[0] == 206.25 and rows.get(6, (0,))[0] == 51.56 and rows.get(8, (0,))[0] == 12.89, f'1 LSB: {rows}')
    ok(abs(rows.get(4, (0, 0))[1] - 59.5) < 0.6, f'4 ビット 59.5 mV: {rows.get(4)}')
    ok(abs(rows.get(6, (0, 0))[1] - 14.9) < 0.2, f'6 ビット 14.9 mV: {rows.get(6)}')
    ok(abs(rows.get(8, (0, 0))[1] - 3.74) < 0.06, f'8 ビット 3.74 mV: {rows.get(8)}')
    print(out)

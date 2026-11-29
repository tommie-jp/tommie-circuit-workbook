PROGRAM = '04-denken/11-applications/10-pid-motor-1.py'
BUDGET_US = 3_000_000
ST = {'N': 0.0, 't': 0, 'N19': None, 'N29': None}


def _duty(S):
    p = S.pwm.get(15)
    return p['duty'] / 65535 if p else 0.0


def _step(S, t):
    # 前の時刻から t まで、いまのデューティ比でモータを進める (1 ms 刻み)
    while ST['t'] < t:
        h = min(1000, t - ST['t'])
        load = 0.1 if ST['t'] >= 2_000_000 else 0.0
        nss = max((_duty(S) * 4.5 - (0.015 + load) * 3.0) / 0.00067, 0.0)
        ST['N'] += (nss - ST['N']) * h * 1e-6 / 0.05
        ST['t'] += h


def setup(S):
    def drain(t):
        _step(S, t)
        # 測った瞬間の速さ (プログラムが読む速さ) を残す
        if ST['N19'] is None and t >= 1_900_000:
            ST['N19'] = ST['N']
        if ST['N29'] is None and t >= 2_900_000:
            ST['N29'] = ST['N']
        return int((4.5 - 0.00067 * ST['N']) / 2 / 3.3 * 65536)

    def batt(t):
        _step(S, t)
        return int(4.5 / 2 / 3.3 * 65536)
    S.adc_fn[0] = drain
    S.adc_fn[1] = batt


def check(S, out, ok):
    ok(S.pwm[15]['freq'] == 20000, f"PWM 20 kHz: {S.pwm[15]['freq']}")
    ok(ST['N19'] is not None and abs(ST['N19'] - 3000) < 30, f"1.9 s で 3000 rpm: {ST['N19']}")
    ok(ST['N29'] is not None and abs(ST['N29'] - 3000) < 30, f"2.9 s で 3000 rpm: {ST['N29']}")
    ok('rpm' in out, f'出力: {out[:80]}')
    print(out)

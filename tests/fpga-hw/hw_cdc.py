"""2 つのクロックの記録 (rtl/hw-wave2.v) を読む部品。位相が毎回違うので、シミュレーションとの 1 クロックずつの照合はしない"""
import hw
import hw_wave as wave

CLK_HZ = 27_000_000
STAMP_SLACK = 1       # 相手のクロックの番号と、題の信号は、別々の FF で受ける。変わり目で 1 クロックずれてよい
RATE_SLACK = 4        # 800 クロックの間の数え違い (rclk)
START_SLACK = 8       # 始まりを渡す遅れと、番号を渡す遅れの合計 (rclk)。シミュレーションでは 3〜5


def from_gray(value):
    out = value
    while value := value >> 1:
        out ^= value
    return out


def to_fields(probes, signals):
    """信号の名前ごとの整数。名前が _gray で終わる物は 2 進に直し、_gray を取る"""
    rows = [{k: int(v, 2) for k, v in wave.split(row, signals).items()} for row in wave.to_rows(probes, signals)]
    return [{k.removesuffix("_gray"): from_gray(v) if k.endswith("_gray") else v for k, v in row.items()} for row in rows]


def read_side(rows):
    """readout の行は 1 つ遅れて出るので、頭の 1 行を捨てる。番号 (rcyc) が続いていなければ「測れない」"""
    rows = rows[1:]
    for n, row in enumerate(rows):
        if row["rcyc"] != n & 0xFF:
            raise hw.CannotMeasure(f"読む側の記録の番号が続いていない ({n} 番が {row['rcyc']})。rclk が来ていないか、治具の不具合")
    return rows


def write_side(rows):
    """試験の回の記録なら、全部の行で active が 1。違えば、試験と読み出しの回を取り違えている"""
    if not all(row["active"] for row in rows):
        raise hw.CannotMeasure("試験の回の記録でない。偶数回めと奇数回めの組がずれた。治具の不具合")
    return rows


def check_clocks(write, read, rclk_hz):
    """両方の側が見た相手の番号が、頼んだ周波数と合うか。前の回の古い記録や、止まったクロックを見分ける"""
    ratio = rclk_hz / CLK_HZ
    clocks = read[900]["wnow"] - read[100]["wnow"]
    if abs(clocks * ratio - 800) > RATE_SLACK:
        raise hw.CannotMeasure(f"rclk が {rclk_hz} Hz でない (800 クロックの間に clk が {clocks})")
    if abs(write[-1]["rnow"] - len(write) * ratio) > START_SLACK:
        raise hw.CannotMeasure(f"clk の側から見た rclk の数が合わない ({write[-1]['rnow']}、見込み {len(write) * ratio:.0f})")


def running_count(flags):
    """[n] が、行 0〜n-1 で立った回数"""
    total = [0]
    for flag in flags:
        total.append(total[-1] + bool(flag))
    return total


def flag_errors(rows, flag, stamp, want):
    """flag が、相手の番号 stamp (±1) から決まる値 want(行, 番号) のどれでもない行。2 つめは、値が 1 つに決まっていた行の数"""
    errors, decided = [], 0
    for n, row in enumerate(rows):
        allowed = {want(n, max(0, row[stamp] + d)) for d in range(-STAMP_SLACK, STAMP_SLACK + 1)}
        decided += len(allowed) == 1
        if row[flag] not in allowed:
            errors.append(n)
    return errors, decided

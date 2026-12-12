# PC → FPGA の片道。使い方: python3 -I sink.py PORT BAUD N
import os, sys, time, serial
port, baud, n = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
s = serial.Serial(port, 115200, timeout=0.1)
def report():
    for _ in range(10):
        s.reset_input_buffer(); time.sleep(0.45); d = s.read(1000)
        fr = [d[p:p+7] for p in range(len(d) - 13) if d[p] == 0xA5 and d[p+7] == 0xA5]
        if len(fr) >= 2 and fr[-1] == fr[-2]:
            f = fr[-1]; return f[1] | f[2] << 8 | f[3] << 16, f[4] | f[5] << 8, f[6]
    raise SystemExit(f"{baud} bps: 知らせが読めない")
c0, s0, f0 = report()
data = os.urandom(n)
s.baudrate = baud; time.sleep(0.05)
t0 = time.time(); s.write(data); s.flush(); dt = time.time() - t0
time.sleep(0.3); s.baudrate = 115200; time.sleep(0.2)
c1, s1, f1 = report()
dc, ds, df = (c1 - c0) % (1 << 24), (s1 - s0) % 65536, (f1 - f0) % 256
ok = dc == n and ds == sum(data) % 65536 and df == 0
print(f"{baud:>8} bps PC→FPGA: 送 {n} 数えた {dc} 合計 {'合う' if ds == sum(data) % 65536 else '違う'} フレームエラー {df} 送りの時間 {dt:.2f}s ({n/dt/1000:.1f} KB/s、理論 {baud/10000:.1f})", "OK" if ok else "NG")

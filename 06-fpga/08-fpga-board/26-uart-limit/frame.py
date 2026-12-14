# serialboot の形。使い方: python3 -I frame.py PORT BAUD FRAMES
import os, sys, time, serial
port, baud, k = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
s = serial.Serial(port, baud, timeout=0.5)
time.sleep(0.1); s.reset_input_buffer()
bad = 0; t0 = time.time()
for _ in range(k):
    blk = os.urandom(251); s.write(blk); a = s.read(1)
    if a != bytes([sum(blk) & 0xff]): bad += 1; time.sleep(0.1); s.reset_input_buffer()
dt = time.time() - t0
print(f"{baud:>8} bps 区切り 251 字 + 答え 1 字: {k} 区切りで違い {bad} 時間 {dt:.2f}s 実効 {k*251/dt/1000:.1f} KB/s (線の上限 {baud/10000:.1f})", "OK" if bad == 0 else "NG")

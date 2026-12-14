# FPGA → PC の片道。使い方: python3 -I source.py PORT BAUD  (FPGA は 100000 字送る)
import sys, time, serial
port, baud, n = sys.argv[1], int(sys.argv[2]), 100000
s = serial.Serial(port, 115200, timeout=0.2)
if hasattr(s, 'set_buffer_size'): s.set_buffer_size(rx_size=1 << 21)   # Windows の受けの置き場は既定で 4096 字
s.reset_input_buffer(); s.write(b'G'); s.flush(); time.sleep(0.1)
s.baudrate = baud; s.reset_input_buffer()
got = bytearray(); end = time.time() + 0.6 + n * 10.1 / baud + 1.5
while len(got) < n and time.time() < end: got += s.read(s.in_waiting or 1)
exp = bytes((3 + 7 * i) % 251 for i in range(n))
first = next((i for i, (a, b) in enumerate(zip(exp, got)) if a != b), None)
ok = len(got) == n and first is None
print(f"{baud:>8} bps FPGA→PC: 受 {len(got)} / {n} 最初の違い {first}", "OK" if ok else "NG")
time.sleep(0.3); s.baudrate = 115200

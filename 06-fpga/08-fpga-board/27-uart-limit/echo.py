# 8-27 のおまけの試験: 線 1 本 (wire) のエコー。1 回の書き込みの大きさごとに、返りが何字で、どこから欠けるかを見る。使い方: python3 -I echo.py PORT BAUD
import sys, time, serial, difflib
port, baud = sys.argv[1], int(sys.argv[2])
s = serial.Serial(port, baud, timeout=0.3)
for n in [64, 65, 80, 96, 128, 129, 192, 256]:
    s.reset_input_buffer()
    data = bytes((i * 7 + 3) % 251 for i in range(n))
    s.write(data); time.sleep(n * 10 / baud + 0.3); got = s.read(10000)
    sm = difflib.SequenceMatcher(None, data, got, autojunk=False)
    blocks = [(a, b, k) for a, b, k in sm.get_matching_blocks() if k]
    print(f"{n:>4} 字を 1 回で: 返り {len(got):>4} 字  一致の塊 (送の位置, 返の位置, 長さ) {blocks[:6]}")

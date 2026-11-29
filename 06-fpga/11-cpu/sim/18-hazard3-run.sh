#!/bin/sh
# 11-18 の確かめ (PC の側): 本文の hazard118.c の blink_code の 6 語が、11-16 の blink の機械語 (16-blink.hex の 6〜11 語め) と同じかを見る
# .uf2 のビルドと picoemu (18-hazard3-picoemu.py) は本文の手順 (Docker) で別に行う
# 使い方: sh 18-hazard3-run.sh
set -eu
cd "$(dirname "$0")"
python3 -I - <<'PY'
import re, sys
md = open('../18-hazard3-same-code.md', encoding='utf-8').read()
body = md[md.index('static uint32_t blink_code[6] = {'):]
body = body[:body.index('};')]
words = [w.lower() for w in re.findall(r'0x([0-9A-Fa-f]{8}),', body)]
hexw = open('16-blink.hex').read().split()
ok = len(words) == 6 and words == hexw[5:11]
print('%s blink_code の 6 語は 16-blink.hex の 6〜11 語めと同じ' % ('PASS' if ok else 'FAIL'), '' if ok else (words, hexw[5:11]))
sys.exit(0 if ok else 1)
PY

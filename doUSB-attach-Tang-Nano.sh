#!/bin/sh
# 8-3 の補助: Tang Nano 20K (書き込み器 BL616) と 9K (BL702) を WSL2 につなぎ続ける。どちらも FT2232 (0403:6010) として見える
# 使い方: sh doUSB-attach-Tang-Nano.sh [BUSID]
#   BUSID を省くと usbipd list の 0403:6010 の行から探す (挿す口で変わる。例: 2-4)
#   --auto-attach なので、挿し直しても自動でつなぎ直す。止めるときは Ctrl+C
#   前もって管理者の PowerShell で usbipd bind --busid <BUSID> を 1 度打っておく (8-3 の 3)
set -eu
VIDPID=0403:6010

if ! command -v usbipd.exe >/dev/null 2>&1; then
  echo "usbipd.exe が見つからない。Windows に usbipd-win を入れる (8-3 の 3)" >&2
  exit 1
fi

BUSID=${1:-$(usbipd.exe list | tr -d '\r' | awk -v id="$VIDPID" '$2 == id { print $1; exit }')}
if [ -z "$BUSID" ]; then
  echo "usbipd list に $VIDPID の行が無い。ボードとケーブル (データの通る物) を確かめる" >&2
  exit 1
fi

echo "BUSID $BUSID ($VIDPID) を WSL2 につなぐ。止めるときは Ctrl+C"
exec usbipd.exe attach --wsl --busid "$BUSID" --auto-attach

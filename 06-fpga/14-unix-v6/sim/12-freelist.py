#!/usr/bin/env python3
"""12-freelist.py : 14-12 の数を取る。V6 のディスクイメージのスーパーブロックを PC から読み、空きリストの重なりを出す。

  python3 12-freelist.py <ディスクイメージ>

スーパーブロックはブロック 1 (512 バイトめから) にある。先頭から、inode の領域の大きさ・ファイルシステムの大きさ・
空きリストの個数 (s_nfree)・空きリスト 100 語 (s_free) と並ぶ。412 バイトめの 2 語が時刻 (s_time)。
alloc() は s_free[--s_nfree] を渡すので、リストの後ろから順に使われる。
"""
import collections
import datetime
import struct
import sys

BLOCK = 512
S_TIME = 412


def main() -> int:
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    with open(sys.argv[1], "rb") as f:
        disk = f.read()
    isize, fsize, nfree = struct.unpack_from("<3H", disk, BLOCK)
    free = struct.unpack_from("<100H", disk, BLOCK + 6)[:nfree]
    high, low = struct.unpack_from("<2H", disk, BLOCK + S_TIME)
    when = datetime.datetime.fromtimestamp((high << 16) | low, datetime.timezone.utc)
    print(f"s_isize {isize} ブロック、s_fsize {fsize} ブロック、s_nfree {nfree}")
    print(f"s_time {when:%Y-%m-%d %H:%M:%S} UTC (EDT では {when - datetime.timedelta(hours=4):%H:%M:%S})")
    print("次に渡される順 (先頭の 12 個):", " ".join(str(b) for b in free[::-1][:12]))
    dup = {b: n for b, n in collections.Counter(free).items() if n > 1}
    print(f"空きリストに 2 回以上ある番号: {len(dup)} 個")
    for block, count in sorted(dup.items()):
        order = [i + 1 for i, b in enumerate(free[::-1]) if b == block]
        print(f"  ブロック {block:5d}: {count} 回 (渡される順で {order})")
    return 0


if __name__ == "__main__":
    sys.exit(main())

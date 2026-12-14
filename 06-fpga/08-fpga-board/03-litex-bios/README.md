# おまけ: 出荷時の LiteX の端末でボードを試す — `mem_list`・`mem_test`・`mem_speed`

[8-3 Tang Nano 20K が届いたら](../03-tang-nano-20k-first-test.md) のおまけ。題ではないので、目次と進み具合の表には出ない。

端末の開き方は 8-3 の手順 3 の「例: VS Code の Serial Monitor で出荷時の LiteX の端末を開く」。

出荷時の LiteX の BIOS は、メモリを書いて読み返す試験と、速さを測るコマンドを持っている。
自分の回路を書き込む前に、FPGA・その包みの中の SDRAM・USB シリアルがそろって動くことをここで確かめておける。
下の出力はどれも、出荷時のままの 20K で打った物 (2026-12-12)。

## 1. 何が載っているかを見る

```text
litex> ident
Ident: LiteX SoC on Tang Nano 20K 2023-03-13 17:09:34
litex> mem_list
Available memory regions:
ROM       0x00000000 0x20000
SRAM      0x10000000 0x2000
MAIN_RAM  0x40000000 0x800000
CSR       0xf0000000 0x10000
```

| 領域 | 番地 | 大きさ | 中身 |
| --- | --- | --- | --- |
| ROM | `0x00000000` | 128 KiB | BIOS のプログラム |
| SRAM | `0x10000000` | 8 KiB | FPGA の中のブロック RAM。BIOS が変数とスタックに使う |
| MAIN_RAM | `0x40000000` | 8 MiB | 包みの中の SDRAM (64 Mbit) |
| CSR | `0xf0000000` | 64 KiB | LED・UART・タイマーなどのレジスタ |

- `ident` の日付は、この LiteX の回路を作った日。ボードの出荷の時期で違うかもしれない
- **試験は MAIN_RAM (`0x40000000`) で行う。** SRAM を `mem_test` で書くと、BIOS の変数とスタックを壊して端末が止まる (LiteX のソースの注)。止まったら USB を挿し直す

## 2. 書いて読み返す — `mem_test` と `sdram_test`

使い方は、引数を付けずに打つと出る。

```text
litex> mem_test
mem_test <addr> [<maxsize>]
```

`<addr>` から `<maxsize>` バイトに疑似乱数の列を書き、読み返して比べる。大きさは省かずに書く (省いたときの大きさは LiteX の版で違う)。

```text
litex> mem_test 0x40000000 0x100000
Memtest at 0x40000000 (1.0MiB)...
  Write: 0x40000000-0x40100000 1.0MiB
   Read: 0x40000000-0x40100000 1.0MiB
Memtest OK
```

- `Write:` と `Read:` の行は、進むにつれて同じ行に書き直される (128 KiB ごと)。上は終わったときの字
- 最後が `Memtest OK` ならよい。データ線・番地線・中身のどれかが合わないと、`memtest_data error @ …` のような行と誤りの数 (`bus errors`・`addr errors`・`data errors`) が出て、最後が `Memtest KO` になる
- `sdram_test` は MAIN_RAM の頭から、大きさの 1/32 (8 MiB なら 256 KiB) を同じように試す近道

```text
litex> sdram_test
Memtest at 0x40000000 (256.0KiB)...
  Write: 0x40000000-0x40040000 256.0KiB
   Read: 0x40000000-0x40040000 256.0KiB
Memtest OK
```

- **出荷時の BIOS の `sdram_test` は大きさを受け付けない。** 今の LiteX は `sdram_test [size]` で大きさを選べるが、`sdram_test 0x800000` と打っても `Memtest at 0x40000000 (256.0KiB)...` と出て、256 KiB しか試さなかった (エラーも出ない)
- SDRAM の 8 MiB を全部試すときは `mem_test` に大きさを書く。手元では 9 秒ほどで終わった (BIOS の札が戻るまで)

```text
litex> mem_test 0x40000000 0x800000
Memtest at 0x40000000 (8.0MiB)...
  Write: 0x40000000-0x40800000 8.0MiB
   Read: 0x40000000-0x40800000 8.0MiB
Memtest OK
```

## 3. 速さを測る — `mem_speed`

```text
litex> mem_speed
mem_speed <addr> <size> [<readonly>] [<random>]
```

`<readonly>` を `1` にすると読むだけ、`<random>` を `1` にすると順番でなくばらばらの番地を読み書きする。

| 打ったコマンド | 何を測るか | 書く | 読む |
| --- | --- | --- | --- |
| `mem_speed 0x40000000 0x100000` | SDRAM を 1 MiB、順番に | 12.9 MiB/s | 16.1 MiB/s |
| `mem_speed 0x40000000 0x100000 1` | 同じ所を読むだけ | — | 16.1 MiB/s |
| `mem_speed 0x40000000 0x100000 0 1` | 同じ所をばらばらの番地で | 12.9 MiB/s | 67.3 KiB/s |
| `mem_speed 0x10000000 0x1000 1` | SRAM を 4 KiB、読むだけ | — | 20.8 MiB/s |

```text
litex> mem_speed 0x40000000 0x100000
Memspeed at 0x40000000 (Sequential, 1.0MiB)...
  Write speed: 12.9MiB/s
   Read speed: 16.1MiB/s
```

- 速さは BIOS の CPU (1 語ずつ読み書きする小さな RISC-V) が回す繰り返しの速さで、SDRAM そのものの限界ではない。自分の回路で SDRAM を使うときの目安にはならない
- ばらばらの番地で読むと 1/250 ほどに落ちる。順番に読むときと違って、読むたびに別の所を開き直す手間がかかるためと見られる (中身までは確かめていない)
- SRAM は読むだけなら試してよい (`1` を付けて読むだけにする)

## 4. 1 語ずつ書いて読む — `mem_write`・`mem_read`・`mem_cmp`

```text
litex> mem_write 0x40000000 0x12345678 4
litex> mem_read 0x40000000 32
Memory dump:
0x40000000  78 56 34 12 78 56 34 12 78 56 34 12 78 56 34 12  xV4.xV4.xV4.xV4.
0x40000010  ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff  ................
litex> mem_cmp 0x40000000 0x40000004 3
mem_cmp finished, same content.
```

- `mem_write <番地> <値> [個数] [大きさ]` は、32 ビットの値を個数だけ並べて書く。`mem_read <番地> [バイト数]` は 16 バイトずつ並べて見せる
- `78 56 34 12` と逆に並ぶのは、RISC-V が小さい桁を先の番地に置く (リトルエンディアン) から
- `mem_cmp <番地1> <番地2> <語数>` は 2 か所を比べる。同じ値を 4 語書いたので、1 語ずらして比べても同じになる
- `buttons` は何も押さずに `Buttons value: 0x3` だった。押したときの値は見ていない

## 出典

自作。

- `mem_test`・`mem_speed`・`mem_write`・`mem_read`・`mem_cmp` と `sdram_test` の使い方と出力: LiteX の [`bios/cmds/cmd_mem.c`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/software/bios/cmds/cmd_mem.c)・[`bios/cmds/cmd_litedram.c`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/software/bios/cmds/cmd_litedram.c)・[`libbase/memtest.c`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/software/libbase/memtest.c)。出力は出荷時の 20K (2023-03-13 版の BIOS) で打って取った

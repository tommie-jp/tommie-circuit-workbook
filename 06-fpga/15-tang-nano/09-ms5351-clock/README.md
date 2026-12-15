# おまけ: BL616 の端末の記録 — 入り方と `pll` の読み方

[15-9 20K のクロック生成 IC (MS5351) で周波数を変え、FPGA の中で数える](../09-ms5351-clock.md) のおまけ。
手元の Tang Nano 20K (出荷時の LiteX のまま) に、VS Code の Serial Monitor からつないで打った記録 (2026-12-15) と、その読み方をまとめる。
ここは周波数を変える前の表示。変えた記録は本文の「LED・シリアル・AD3 で確かめる」にある。

## 1. VS Code の Serial Monitor から入る

ポートは `/dev/ttyUSB1`、115 200 bps、Line ending は CRLF (8-3)。
BL616 の端末に入る合図は `Ctrl+x`、`Ctrl+c` で、これは `x` や `c` の字ではなく 1 バイトの制御文字である。

| 合図 | 送るバイト (16 進) |
| --- | --- |
| `Ctrl+x` | `18` |
| `Ctrl+c` | `03` |

- メッセージの欄に `^x` と打つと、`^` と `x` の 2 文字が LiteX に届き、`Command not found` が返った。**送る形を 16 進 (hex) に替えて送る**
- `18`、`03`、`03` と続けて送ると、`^C` のあとに `TangNano20K />` が出た。2 つめの `03` が要るのかは確かめていない
- `18` のあとに改行をはさんだときは、`litex>` のままで入れなかった
- 入ったら送る形を文字に戻し、`help` を送る

```text
TangNano20K />
help
shell commands list:
pll_clk
pll
pll_init
chip_id
free
memtrace
help
reboot
uart_info
choose
```

`litex>` は FPGA の中の LiteX、`TangNano20K />` は BL616 の端末。どちらに打っているかは、この札で見分ける。LiteX へ戻るのは `choose uart` (wiki による)。

## 2. `pll` の表示を読む

何も付けずに `pll` と打つと、書き方と今の設定が出る。

```text
pll <
        Px[:mult[,num,denom]]
        Dx[@Px:div[,num,denom]]
        Ox[@Dx:rdiv[,inv]]>

Which:
        Px: P<0,1>
        Dx: D<0,1,2>
        Ox: O<0,1,2>

Curr States:
        P0: 32,0,1
        P1: 32,0,1
        [ ON]D0@P0: 29,660213,1048575
        [ ON]D1@P0: 29,660213,1048575
        [ ON]D2@P1: 29,660213,1048575
        [DIS]O0@D0: 0,0
        [DIS]O1@D1: 0,0
        [DIS]O2@D2: 0,0
```

MS5351 の中は 3 段になっていて、`@` の右が 1 つ前の段を指す。

| 段 | すること | 数の読み方 |
| --- | --- | --- |
| `P0`・`P1` | 基準の周波数を**掛ける** (PLL) | `mult,num,denom` → mult + num/denom 倍 |
| `D0`〜`D2` | PLL の周波数を**割る** | `div,num,denom` → div + num/denom で割る |
| `O0`〜`O2` | 出力。さらに割り、向きを反転できる | `rdiv,inv`。`0,0` は、割らず反転もしない |

- `D1@P0` は「D1 は P0 から取る」、`O1@D1` は「O1 は D1 から取る」
- **D は 3 本とも `[ ON]` だが、O は 3 本とも `[DIS]`。** 中では作っていて、ピンへは出していない状態と読める
- `rdiv` は「2 の何乗で割るか」。実機で `1` は 2 分の 1、`2` は 4 分の 1 になった

## 3. 基準は 25 MHz

表示の数をそのまま計算する。掛けるほうは 32 倍、割るほうは 29 + 660213/1048575 = 29.629 629。

| 基準をこう置くと | PLL | 出力 |
| --- | --- | --- |
| 25 MHz | 800 MHz | **27.000 000 MHz** |
| 27 MHz | 864 MHz | 29.160 001 MHz |

25 MHz と置いたときだけ、ボードの水晶と同じ 27 MHz ちょうどになる。たまたまとは考えにくいので、**MS5351 の基準は 25 MHz** と推定した。
その後、周波数を変えて本文の回路で数え、推定が正しいと確かめた (2026-12-15)。P = 32・D = 32 で 24.999 874 MHz と読めたので、
基準は 25 MHz (27 MHz なら 27 MHz と読める)。ずれの −5 ppm は、2 つの発振のずれの差。

50 MHz は P を 32、D を 16 にすれば端数なしで作れる (25 × 32 ÷ 16 = 50)。`pll_clk O1=50M` と打つと、端末も D を 16 に選んだ。

## 出典

自作。端末の記録は手元のボードの物。

- 端末への入り方と `pll_clk`・`choose`: Sipeed の [Tang Nano 20K の Unbox の頁](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/example/unbox.html)。`pll` の説明はこの頁に無い

---
book: fpga
chapter: 9
id: 9-9
title: タイミングの制約を書く
tier: 200
source: 自作
board: —
device: FPGA
---

# 9-9 タイミングの制約を書く

> [!WARNING]
> **この題の数は、すべて PC の配置配線 (nextpnr) の出力である。実機では動かしていない。**
> Gowin の純正の道具 (Gowin EDA) は手元に無く、その制約の書き方は走らせていない。

9-3 では `--freq 27` で「このクロックは 27 MHz」と道具に教えた。9-7・9-8 のようにクロックが 2 つになると、これでは足りない。
9-7 の報告では、PLL で作った 10.125 MHz のクロック `clk_b` まで **27 MHz で判定されていた** (`PASS at 27.00 MHz`)。
遅いほうを速いと見るので誤りは安全な側だが、逆 (速いクロックを遅いと見る) なら、窓を破る経路を PASS と言ってしまう。

道具に「どのクロックが何 MHz か」「どの経路は調べなくてよいか」を教える書き物が**タイミングの制約**である。
書き方は SDC (Synopsys Design Constraints) という形が広く使われる。この題では 9-7 の回路に SDC を書き、nextpnr が
何を受け付け、何を受け付けないかを確かめる。

組まない題 (配置配線の報告を読む題) なので、実体配線図・Analog Discovery 3・`logic` の図は入れない。

## 説明

- ピンの番号と電圧を決める `.cst` (8-5) と、タイミングの制約は別の書き物である。`.cst` は「どこに出すか」、制約は「どれだけ速いか」
- 一番大事なのは **`create_clock`**。クロックの線に周期 (ns) を付ける。周期の分かっている全部のクロックに書く
- PLL の出力は、本来は入力から計算できる (`create_generated_clock`)。この道具では受け付けないので、出力の線に `create_clock` を直に書く
- クロックをまたぐ経路は、2 段で受けるので窓を守らなくてよい。これを道具に言うのが **`set_false_path`** (調べなくてよい経路) や
  `set_clock_groups -asynchronous` (互いに無関係なクロック) である
- ピンから入る・ピンへ出す経路の遅れ (`set_input_delay` `set_output_delay`) も制約で書く。外の IC との話は 9-13

## 書いた制約

`sim/09-timing-constraints.sdc`。回路は 9-7 の `top_cdc1` のまま (`sim/07-cdc-bit-top.v` ほか)。

```text
create_clock -period 37.037 -name clk_a [get_nets {pll.clock_in}]
create_clock -period 98.765 -name clk_b [get_nets {clk_b}]
```

- 周期は 1 ÷ 27 MHz = 37.037 ns と 1 ÷ 10.125 MHz = 98.765 ns
- 線の名前は**合成した後の名前**で書く。9-7 の報告に出た `'pll.clock_in'` と `'clk_b'` を写した

```bash
# WSL2 の bash
nextpnr-himbaechel --json t.json --write p.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=cdc1.cst --sdc timing.sdc
```

`--freq` は書かない。制約の無いクロックは `--freq` の値、それも無ければ 12 MHz で判定される (8-4)。

```text
Info: constraining clock net 'pll.clock_in' to 27.00 MHz
Info: constraining clock net 'clk_b' to 10.13 MHz
...
Info: Max frequency for clock        'clk_b': 266.45 MHz (PASS at 10.13 MHz)
Info: Max frequency for clock 'pll.clock_in': 248.69 MHz (PASS at 27.00 MHz)
```

`clk_b` が 10.13 MHz で判定されるようになった。最高の周波数の見積り (266.45・248.69 MHz) は 9-7 と同じで、
**制約は回路を速くも遅くもしない。合否の基準を変えるだけ**である (9-3 の `--freq` と同じ)。

## 名前を間違えると黙って外れる

`sim/09-timing-constraints-port.sdc` は、1 行目をピンの名前で書いた。

```text
create_clock -period 37.037 -name clk [get_ports {clk}]
```

```text
Info: constraining clock net 'clk' to 27.00 MHz
...
Info: Max frequency for clock 'pll.clock_in': 248.69 MHz (PASS at 12.00 MHz)
```

「`clk` を 27 MHz に」と受け付けたのに、判定は 12 MHz (既定) で行われた。合成した後、クロックの線の名前が
`pll.clock_in` になっていて、`clk` という名前のクロックは調べる対象に無かったからだ。**エラーにならない**ので、
制約を書いたら、報告の `PASS at …` の周波数が書いた値になっているかを毎回見る。

## 書けない制約

nextpnr-himbaechel 0.11.1-179 に、よく使う SDC の命令を 1 行ずつ渡した結果。

| 命令 | 結果 |
| --- | --- |
| `create_clock … [get_nets {…}]` | 受け付けた |
| `create_clock … [get_ports {…}]` | 受け付けた (上のとおり、名前が合わないと効かない) |
| `set_false_path -from [get_nets {u_tog.tog_a}] -to [get_nets {u_tog.s_b[0]}]` | 受け付けたが `Warning: … does not do anything(yet).` |
| `set_false_path -from [get_clocks …]` | `ERROR: Unsupported SDC command 'get_clocks'` |
| `create_generated_clock` | `ERROR: Unsupported SDC command` |
| `set_clock_groups -asynchronous` | 同上 |
| `set_max_delay` `set_multicycle_path` | 同上 |
| `set_input_delay` `set_output_delay` | 同上 |

- この道具で効く制約は、実質 **`create_clock` だけ**だった。またぐ経路は、もともと 9-7 のとおり合否を付けない
- Gowin EDA などの純正の道具がどの命令を読むかは、この本では確かめていない (走らせていない)。
  使うときは、その道具の版の文書で命令と書き方を確かめ、報告で効いたことを見る

## 目標に届かないと

`sim/09-timing-constraints-fail.sdc` は `clk_a` の周期を 2.5 ns (400 MHz) にした。

```text
Info: constraining clock net 'pll.clock_in' to 400.00 MHz
...
ERROR: Max frequency for clock 'pll.clock_in': 248.69 MHz (FAIL at 400.00 MHz)
```

終了コードは 1。9-3 の `--freq 300` と同じく、FAIL は「この目標では窓を守れない見込み」の意味である。
届かせるには回路を変える (9-10 のパイプライン)。

## 見るべき値

| 制約 | `clk_b` の判定 | `pll.clock_in` の判定 | 終了コード |
| --- | --- | --- | --- |
| なし (`--freq 27`、9-7) | PASS at 27.00 MHz | PASS at 27.00 MHz | 0 |
| なし (`--freq` も無し) | PASS at 12.00 MHz | PASS at 12.00 MHz | 0 |
| `create_clock` 2 行 (線の名前) | PASS at 10.13 MHz | PASS at 27.00 MHz | 0 |
| 1 行目をピンの名前 `clk` で | PASS at 10.13 MHz | **PASS at 12.00 MHz** (外れた) | 0 |
| `clk_a` を 2.5 ns に | PASS at 10.13 MHz | FAIL at 400.00 MHz | 1 |

最高の周波数の見積りは、どの行も `clk_b` 266.45 MHz・`pll.clock_in` 248.69 MHz で変わらなかった。

## シミュレーションでの確かめ

9-7 の Verilog (`sim/07-cdc-bit-top.v`・`sim/07-cdc-bit.v`・`sim/07-cdc-bit-pll10.v`) を OSS CAD Suite の Yosys 0.70+16 で合成し直し、
nextpnr-himbaechel 0.11.1-179 に `sim/09-timing-constraints.sdc`・`-port.sdc`・`-false.sdc`・`-fail.sdc` を 1 つずつ渡して走らせた。
命令の表の残りの行は、`create_clock` 1 行の後にその命令を 1 行足した SDC を渡した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| 制約 2 行 | `constraining` の 2 行、PASS at 10.13・27.00 MHz | 同じ (終了コード 0) | 合った |
| ピンの名前 | PASS at 12.00 MHz | 同じ | 合った |
| `set_false_path` (線) | `does not do anything(yet)` | 同じ。報告は変わらない | 合った |
| 2.5 ns | FAIL at 400.00 MHz、終了コード 1 | 同じ | 合った |
| 受け付けない命令 6 つ | `Unsupported SDC command` | 6 つとも同じ文 (終了コード 125) | 合った |
| 制約なし・`--freq` なし | PASS at 12.00 MHz (2 つとも) | 同じ | 合った |

この題に新しい Verilog は無いので、シミュレーションは走らせていない (9-7 で走らせた)。

## 出典

自作。

- SDC の命令の名前と意味: SDC (Synopsys Design Constraints) の一般的な書き方。受け付けた・受け付けなかったの区別は、上の nextpnr の出力による
- nextpnr の `--sdc` の選択肢: `nextpnr-himbaechel --help` (0.11.1-179)

参考: [nextpnr](https://github.com/YosysHQ/nextpnr)、[Static timing analysis (Wikipedia)](https://en.wikipedia.org/wiki/Static_timing_analysis)

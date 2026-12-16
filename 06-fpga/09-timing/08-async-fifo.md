---
book: fpga
chapter: 9
id: 9-8
title: クロックをまたぐバス — グレイコードと非同期 FIFO
tier: 200
source: 自作
board: —
device: FPGA
hwtest: 2026-12-17
---

# 9-8 クロックをまたぐバス — グレイコードと非同期 FIFO

> [!WARNING]
> **本文の表と図の数は、シミュレーションと PC の配置配線 (nextpnr) の値である。**
> Tang Nano 20K の実機では、本文の `async_fifo` が順番どおりに渡すことと、空・満杯の出方を確かめた (2026-12-16、下の「実機での結果」)。
> 下の `top_afifo` は、PLL の設定だけを 20K 用に替えて動かした。Tang Nano 9K の実機は動かしていない。

9-7 では 1 ビットをまたいだ。何ビットもの値 (バス) は、**1 ビットずつ 2 段で受けても壊れる**。
ビットごとに配線の長さが違い、受ける側の立ち上がりの瞬間に、変わり終えたビットとまだのビットが混ざるからだ。
たとえば 4 ビットの 0111 (7) が 1000 (8) に変わる途中は、0000〜1111 のどの値にも読めてしまう。

この題では、2 つの道具でバスをまたぐ。

- **グレイコード**: 1 つ進むたびに 1 ビットしか変わらない数え方。途中で読んでも、前の値か次の値のどちらかにしかならない
- **非同期 FIFO**: 書く側と読む側が別のクロックで動く待ち行列 (10-3 の FIFO の 2 クロック版)。
  データはメモリに置いたままにし、**またぐのは書く位置と読む位置 (グレイコード) だけ**にする

組まない題 (シミュレーションと合成の報告を読む題) なので、実体配線図・Analog Discovery 3・AD3 の `logic` の図は入れない。

## 説明

- 2 進をグレイにするのは `g = b ^ (b >> 1)` の 1 行 (2-14 のグレイコードのカウンタと同じ)。
  0〜8 は 0000・0001・0011・0010・0110・0111・0101・0100・1100 と、隣どうしで 1 ビットだけ違う
- 4 ビットの位置が 1 つ進むとき、変わるビットが k 本なら、途中で読める値は 2<sup>k</sup> 通り。
  2 進は 7 → 8 と 15 → 0 で 4 本変わり 16 通り、グレイはいつも 1 本で 2 通り (前か次) になる (下のテストベンチで数えた)
- FIFO は深さ 8 (番地 3 ビット) で、位置は 1 ビット広い 4 ビットで数える。最上位は「何周目か」の印
- **空** (読む側で判定): 読む位置 = 書く位置 (読む側へ 2 段で受けた物)
- **満杯** (書く側で判定): 書く位置が読む位置のちょうど 1 周先。グレイでは「上の 2 ビットが逆で、残りが同じ」になる
- 受けた位置は 2 クロック古い。古い位置で判定すると、**空・満杯は早めに出て、遅れて消える**。読みすぎ・書きすぎは起きない (損するのは待ち時間だけ)

## ブロック図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/plantuml/08-async-fifo.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 またぐのはグレイの位置 2 本だけ。データはメモリを通る

rectangle "書く側 (wclk 27 MHz)\nwbin → wgray\n満杯の判定" as W #E8F0FE
rectangle "メモリ 8 × 8 ビット\n書くのは wclk\n読むのは番地だけ" as M #FFF8E1
rectangle "読む側 (rclk 10.125 MHz)\nrbin → rgray\n空の判定" as R #E6F4EA
rectangle "FF 2 段\n(rclk)" as S1 #F3E5F5
rectangle "FF 2 段\n(wclk)" as S2 #F3E5F5

W --> M : wdata・番地
M --> R : rdata
W --> S1 : wgray
S1 --> R : rq2_wgray
R --> S2 : rgray
S2 --> W : wq2_rgray
@enduml
```

</details>

## Verilog

全文は `sim/08-async-fifo.v`。書く側の半分を抜き出す (読む側は同じ形で、`wclk` を `rclk` に、満杯を空に替えた物)。

```verilog
// async_fifo.v (抜き出し)  書く側。位置は 1 ビット広く、相手へはグレイで渡す
    wire [AW:0] wbin_next  = wbin + {{AW{1'b0}}, winc & ~wfull};
    wire [AW:0] wgray_next = (wbin_next >> 1) ^ wbin_next;          // 2 進 → グレイ
    always @(posedge wclk) begin
        if (winc && !wfull) mem[wbin[AW-1:0]] <= wdata;
        wbin  <= wbin_next;
        wgray <= wgray_next;
        {wq2_rgray, wq1_rgray} <= {wq1_rgray, rgray};               // またぐのはグレイの位置だけ
    end
    // 満杯: 書く位置が、読む位置のちょうど一周先 (グレイでは上の 2 ビットが逆、残りが同じ)
    assign wfull = (wgray == {~wq2_rgray[AW:AW-1], wq2_rgray[AW-2:0]});
```

- `wgray` は FF の出力そのものを渡す。2 進から作った組み合わせの出力を直に渡すと、9-5 のグリッチがまたいでしまう
- メモリの中身は、書いてから位置がまたぐまで 2 クロック以上たってから読まれるので、データの線は 2 段で受けなくてよい

## テストベンチ

`sim/08-async-fifo-tb.v`。書く側 (27 MHz) は満杯でなければ毎クロック 0, 1, 2, … を書き、40 個で止める。
読む側 (10.125 MHz、位相は 5 ns ずらした仮の値) は空でなければ毎クロック読み、値が順番どおりかを見る。
後半では、4 ビットの位置が 1 つ進むときに途中で読める値の数を、2 進とグレイで数える。

```bash
# WSL2 の bash
iverilog -g2012 -Wall -o afifo.out async_fifo.v tb_afifo.v
vvp -n afifo.out
```

```text
   350.7 ns: 1 個目を読んだ (値 0)
   449.4 ns: 2 個目を読んだ (値 1)
   548.2 ns: 3 個目を読んだ (値 2)
  4103.8 ns: 39 個目を読んだ (値 38)
  4202.6 ns: 40 個目を読んだ (値 39)
書いた 40 個、読んだ 40 個、順番の違い 0 個
中にあった数の最大 8 個 (深さ 8)
満杯で待った書くクロック 54 回、空で待った読むクロック 5 回
位置 7 → 8: 2 進なら 16 通り、グレイなら 2 通りの値を読みうる
位置 15 → 0: 2 進なら 16 通り、グレイなら 2 通りの値を読みうる
16 回の進みで一番多いのは 2 進 16 通り、グレイ 2 通り
```

## シミュレーションの波形

VCD を読んで描いた (シミュレーションの値)。W は書く位置 `wgray`、R は読む側で 2 段で受けた `rq2_wgray` (どちらも 2 進の字で書いたグレイ)。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/logic/08-async-fifo.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 書く位置 (W) はグレイで 1 ビットずつ変わる。読む側 (R) は飛ばして見るが、どれも本物の位置
device: generic
time: 70ns/div
signals:
  WCLK:   pattern 01 bit 18.5185ns repeat
  RCLK:   pattern 01 bit 49.3827ns from 5ns repeat
  WFULL:  edges 0s=0 314.823ns=1 388.899ns=0 425.937ns=1 500.013ns=0 537.051ns=1 611.127ns=0 648.165ns=1 685.203ns=0
  REMPTY: edges 0s=1 251.915ns=0
  W3: edges 0s=0 314.823ns=1
  W2: edges 0s=0 166.671ns=1
  W1: edges 0s=0 92.595ns=1 240.747ns=0 537.051ns=1
  W0: edges 0s=0 55.557ns=1 129.633ns=0 203.709ns=1 277.785ns=0 425.937ns=1 648.165ns=0
  R3: edges 0s=0 449.447ns=1
  R2: edges 0s=0 350.681ns=1
  R1: edges 0s=0 251.915ns=1 350.681ns=0 646.979ns=1
  R0: edges 0s=0 350.681ns=1 449.447ns=0 548.213ns=1
buses:
  W: W3..W0 bin
  R: R3..R0 bin
cursors: [300ns, 380ns]
```

</details>

## 見るべき値 (シミュレーションを実行して得た値)

| 項目 | 値 |
| --- | --- |
| 届いた数と順番 | 40 個、順番の違い 0 |
| 中にあった数の最大 | 8 個 (深さと同じ。あふれていない) |
| 最初の 1 個の遅れ | 55.6 ns に書き、350.7 ns に読んだ (295 ns。読むクロックの約 3 周期) |
| W が変わる | 1 回に 1 ビットだけ (0000 → 0001 → 0011 → 0010 → 0110 → 0111 → 0101 → 0100 → 1100) |
| R が変わる | 0000 → 0010 → 0101 → 1100 → 1101 → 1111。**位置を飛ばして見る**が、どれも W がとったことのある値 |
| 満杯 (WFULL) | 314.8 ns に 1。W = 1100 (8 個目) と、R の写し 0000 から「一周先」と判定 |

- 図2のカーソル X1 = 300 ns では W = 0b0100 (7 個書いた)・R = 0b0010 (読む側が知っているのは 3 個)。
  X2 = 380 ns では W = 0b1100・R = 0b0101 (6 個)。読む側は書いた数を少なめに知るので、空は早めに出て遅れて消える。
  書く側も読んだ数を少なめに知るので、満杯も早めに出て遅れて消える。どちらも安全な側にずれる
- 読む側のクロックは書く側より遅いので、満杯で 54 回待った。読む側を速くすれば待ちは減る

## 合成と配置配線

最上位 `top_afifo` (`sim/08-async-fifo-top.v`) は、27 MHz で 0, 1, 2, … を書き、9-7 と同じ PLL の 10.125 MHz で読んで、
順番が違えば `err` (38 番ピン) を 1 にする。OSS CAD Suite の Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack (Apicula 0.37.dev29) で通した
(`--freq 27`、制約は `sim/08-async-fifo.cst`)。

```text
(配置の直後の見積り)
Info: Estimated post-place max delay posedge pll.clock_in -> posedge rclk        : 4.08 ns
Info: Estimated post-place max delay posedge rclk         -> posedge pll.clock_in: 1.26 ns
(配線の後の、最後の見積り)
Info: Max frequency for clock 'pll.clock_in': 123.69 MHz (PASS at 27.00 MHz)
Info: Max frequency for clock         'rclk': 125.33 MHz (PASS at 27.00 MHz)
Info: Max delay posedge pll.clock_in -> posedge rclk        : 6.64 ns
Info: Max delay posedge rclk         -> posedge pll.clock_in: 2.46 ns
```

- 8 × 8 ビットのメモリは `RAM16SDP4` 2 個 (LUT で作る小さな RAM) になった。ブロック RAM (8-11) は使わなかった
- 配置配線の後は LUT4 95・ALU 32・DFF 59・RAM16SDP4 2・rPLL 1。`gowin_pack` でビットストリームができた (この 9K 用のビットストリームの書き込みは未実行)
- 2 方向のまたぐ経路 (書く位置 → 読む側、読む位置 → 書く側) は 9-7 と同じく遅れだけが出て、合否は付かない。
  `rclk` が 27 MHz で判定されている (本当は 10.125 MHz) のも 9-7 と同じ。目標の書き方は 9-9

## シミュレーションでの確かめ

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (Verilator 5.042、`-Wall`、`sim/08-async-fifo.v`) | 警告 0 件 | 0 件 (`-Wno-DECLFILENAME` を足した) | 合った |
| テストベンチ (Icarus Verilog 12.0) | 本文の `text` | 同じ | 合った |
| 図2 の時刻と値 | W・R・WFULL・REMPTY | VCD の `wgray`・`rq2_wgray`・`wfull`・`rempty` (1 ps 刻み) | 合った |
| 合成と配置配線 | 本文の 6 行、LUT4 95・ALU 32・DFF 59・RAM16SDP4 2・rPLL 1 | 同じ | 合った |
| `gowin_pack` | ビットストリームができる | `.fs` ができた | 合った |

テストベンチは 2 値のまま位置をまたがせた (ビットごとのずれは「読みうる値の数」として数えただけで、ずれを入れたモデルは動かしていない)。

## 実機での結果

2026-12-16 に、Tang Nano 20K で自動の実機テスト ([`tests/fpga-hw/`](../../tests/fpga-hw/README.md)、`npm run fpga:hw -- 9-8`) を走らせた。
書く側は 27 MHz の水晶、読む側は**別の水晶**から作ったクロック (ボードの MS5351、15-9)。2 つの位相の関係は決まっておらず、試すたびに変わる。
**1 クロックずつの照合。** 書く割合と読む割合を変えながら、読む側 10.125 MHz と 25 MHz で 5 回ずつ試した。

| 見る所 | 期待 | 実機 |
| --- | --- | --- |
| 読んだ列 | 書いた列と同じ | 10 回とも同じ (欠け・重なり・入れ替わり無し) |
| 空 (`rempty`) | 2 段で受けた書く位置から決まる値 | 食い違い 0 クロック |
| 満杯 (`wfull`) | 2 段で受けた読む位置から決まる値 | 食い違い 0 クロック |
| わざと壊す: 満杯を出さない | 列が合わない | 不合格になった |

- 相手のクロックの番号には ±1 クロックの幅があるので、空と満杯は、その幅のどれとも合わないときだけを食い違いと数えた

**長く流して、グレイコードと 2 進を比べる** (2026-12-17、`npm run fpga:hw -- 9-8-long`)。書く側は休まず 27 MHz、読む側は 3 通りの周波数で 20 秒ずつ流した。

| 見る所 | 10.125 MHz | 25 MHz | 33 MHz |
| --- | --- | --- | --- |
| 本文の FIFO を通った語 | 約 2.0 億 | 約 5.0 億 | 5.4 億 |
| 順番の食い違い | 0 | 0 | 0 |
| 8 ビットの数え上げを**グレイ**で渡し、2 段で受けた値の飛び | 0 | 0 | 0 |
| 同じ数え上げを **2 進**で渡した値の飛び | 654,963 回 | 1,630,528 回 | 2,386,344 回 |

- **2 進の値は、2 段で受けても飛んだ。** 初めの説明のとおり、変わり終えたビットとまだのビットが混ざる。飛ぶ回数は配置で変わり、作り直すたびに違った
- **位置を 2 進のまま渡す FIFO も 8 個作ったが、順番は 1 度も狂わなかった。** 値が飛ぶのは相手が進んだ直後だけで、満杯と空は「等しいか」だけで決めるので、
  そのとき 1 語ぶんの空き (か中身) は本当にできているためと考えられる。ただし、位置の引き算で出した**中身の数**は、深さの 8 を超えるあり得ない値を、60 秒で約 800 万回出した。
  「あと何語入るか」を使う回路では誤りになる。数回の試験で動いたことを、2 進でよい理由にしない
- `top_afifo` は PLL の 10.125 MHz で読み、60 秒ほど流して `err` は 0 のまま

確かめていない物: メタステーブル (9-6) の起きる割合、`async_fifo` の中のグレイコードの位置そのもの (FPGA の外へ読み出していない)、Tang Nano 9K での動作。

## 出典

自作。グレイコードの位置を 2 段で受け、1 ビット広い位置で空と満杯を見分ける非同期 FIFO の形は、
Clifford E. Cummings の論文「Simulation and Synthesis Techniques for Asynchronous FIFO Design」(SNUG 2002) で広く知られた作り方である。

参考: [Gray code (Wikipedia)](https://en.wikipedia.org/wiki/Gray_code)、[Clock domain crossing (Wikipedia)](https://en.wikipedia.org/wiki/Clock_domain_crossing)、[Icarus Verilog](https://steveicarus.github.io/iverilog/)

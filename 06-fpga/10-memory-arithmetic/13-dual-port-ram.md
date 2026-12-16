---
book: fpga
chapter: 10
id: 10-13
title: 読み口と書き口が別の RAM
tier: 200
source: 自作
board: —
device: FPGA
hwtest: 2026-12-17
---

# 10-13 読み口と書き口が別の RAM

> [!WARNING]
> **この題は実機が要らない。** 「見るべき値」と合成の表は、Verilator のシミュレーションと、合成 (yosys)・配置配線 (nextpnr) の結果である。
> 実物の RAM が同じ語を返すことは、Tang Nano 20K で確かめた (2026-12-16、下の「実機での結果」)。Tang Nano 9K の実機は確かめていない。

10-2 と 8-11 の RAM は、番地の入口が 1 つだった。書くときも読むときも同じ `addr` を使うので、書いている間に別の番地は読めない。
FPGA のブロック RAM は、**書く番地と読む番地を別々に持つ**使い方ができる。書き口と読み口が 1 つずつのこの形を、simple dual port (SDP) の RAM と呼ぶ。

書き手と読み手が別の回路のとき、この形が役に立つ。ロジックアナライザ (12-6) は標本を書き続けながら、貯めた標本を UART で読み出す。
FIFO (10-3) や、クロックの違う 2 つの回路の間の受け渡し (9-8) も、この RAM の上に作る。
この題では、書き口と読み口が別の RAM を Verilog で書き、同じクロックで「書きながら別の番地を読む」「書きながら同じ番地を読む」を確かめ、
合成の道具が Tang Nano 9K のブロック RAM のどの部品にするかを読む。

実体配線図・Analog Discovery 3 は入れない (**組まない題**。メモリの割り当ての話で、ピンを使う回路は作らない)。

## 説明

- **書き口**: `we` が 1 の立ち上がりで、`waddr` の番地に `wdata` を書く (10-2 と同じ)
- **読み口**: 立ち上がりで、`raddr` の番地の語を `rdata` に入れる。番地を入れてから 1 クロック後に語が出る (10-2・8-11 と同じ)
- **2 つは同時に働く**: 同じ立ち上がりで、0 番地に書きながら 5 番地を読める。1 つの口の RAM では、2 クロックかかる
- **同じ番地を書きながら読むと**: この書き方では**書く前の語**が読める (`<=` は立ち上がりの時点の値を読むため。2-2・10-2)。書いた語が読めるのは次のクロックである。
  実物のブロック RAM には、書いた語をそのまま読み口へ通す設定もある。どちらになるかは、合成の道具が Verilog の書き方から決める
- **クロックを分けられる**: 書き口と読み口の `always` を別のクロック (`wclk`・`rclk`) にしてもよい。ブロック RAM は 2 つの口が別のクロックで動けるように作られている。
  クロックの違う 2 つの回路の間でデータを渡す土台になる (9-8)。ただし、どこまで書いたかを相手に知らせる番地 (ポインタ) は、別に安全に渡す工夫が要る
- **別のクロックでは、書いている番地を読まない**: 書きと読みが同じ番地で重なると、書く前の語でも書いた語でもない、ビットの混ざった語が読めることがある (実機で見た。下の「実機での結果」)。
  9-8 の FIFO は、書き終わったと分かった番地だけを読むので重ならない

## ブロック図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/plantuml/13-dual-port-ram.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 書き口 (waddr・wdata・we) と読み口 (raddr → rdata) が別々に同じ配列につながる

rectangle "書き口\nwclk・we\nwaddr・wdata" as W #E8F0FE
rectangle "mem\n2^ABITS 語 × WIDTH ビット" as M #FFF8E1
rectangle "読み口\nrclk・raddr" as R #E8F0FE
rectangle "rdata\n(rclk の立ち上がりで更新)" as Q #F3E5F5

W --> M
R --> M
M --> Q
@enduml
```

</details>

## Verilog

```verilog
// sdpram.v  読み口と書き口が別の RAM (simple dual port)。書くのは waddr、読むのは raddr で、同じクロックの中で両方が働く
//   読みもクロックに合わせる (ブロック RAM に入る形。8-11)。書き口と読み口のクロックは別にもできる (wclk・rclk)
module sdpram #(
    parameter ABITS = 4,
    parameter WIDTH = 8
) (
    input                  wclk,
    input                  we,
    input      [ABITS-1:0] waddr,
    input      [WIDTH-1:0] wdata,
    input                  rclk,
    input      [ABITS-1:0] raddr,
    output reg [WIDTH-1:0] rdata
);
    reg [WIDTH-1:0] mem [0:(1 << ABITS) - 1];

    always @(posedge wclk)
        if (we) mem[waddr] <= wdata;     // 書き口

    always @(posedge rclk)
        rdata <= mem[raddr];             // 読み口 (1 クロック遅れて出る)
endmodule
```

- 10-2 の `ram16x8` との違いは、番地が `waddr` と `raddr` の 2 つに分かれ、`always` が 2 つになった所だけ
- 2 つの `always` がどちらも同じ `mem` を触るが、書くのは片方だけなので、取り合いにはならない
- この題のテストベンチでは `wclk` と `rclk` に同じ `clk` をつないだ

## テストベンチ

立ち上がりごとに、書く番地・書く値・読む番地を 1 組ずつ与え、立ち上がりの後の `rdata` を期待値と比べる。全体は `sim/13-dual-port-ram-tb.v` にある。

```verilog
step(1, 4'd0, 8'h11, 4'd0, 8'h00);      // 0 番地に 11 を書く。同じ番地を読むと書く前の 00
step(1, 4'd1, 8'h22, 4'd0, 8'h11);      // 1 番地に 22 を書きながら、0 番地を読む → 11
step(1, 4'd2, 8'h33, 4'd2, 8'h00);      // 2 番地に 33 を書きながら、同じ 2 番地を読む → 書く前の 00
step(0, 4'd0, 8'h00, 4'd2, 8'h33);      // 書かずに 2 番地を読む → 33
step(0, 4'd0, 8'h00, 4'd1, 8'h22);      // 1 番地を読む → 22
```

## 動かす

```bash
# WSL2 の bash
verilator --lint-only -Wall sdpram.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_sdp sdpram.v tb_sdp.v
./obj_dir/Vtb_sdp
```

lint は警告 0 件で通った (Verilator 5.042)。実行した結果は次のとおり。

```text
 15 us の立ち上がり: we=1 waddr=0 wdata=11 raddr=0 → rdata=00
 25 us の立ち上がり: we=1 waddr=1 wdata=22 raddr=0 → rdata=11
 35 us の立ち上がり: we=1 waddr=2 wdata=33 raddr=2 → rdata=00
 45 us の立ち上がり: we=0 waddr=0 wdata=00 raddr=2 → rdata=33
 55 us の立ち上がり: we=0 waddr=0 wdata=00 raddr=1 → rdata=22
PASS
```

## シミュレーションの波形

VCD を読んで、ロジックアナライザの画面と同じ形に描いた。実機で測った波形ではなく、シミュレーションの値だ。
番地は上の 2 ビット (3〜2) が常に 0 なので下の 2 ビットだけを出した。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/logic/13-dual-port-ram.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 25 us は 1 番地に書きながら 0 番地の 11 を読み 35 us は同じ 2 番地で書く前の 00
device: generic
time: 6us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0
  WE: edges 0s=0 6us=1 36us=0
  WA1: edges 0s=0 26us=1 36us=0
  WA0: edges 0s=0 16us=1 26us=0
  WD7: edges 0s=0
  WD6: edges 0s=0
  WD5: edges 0s=0 16us=1 36us=0
  WD4: edges 0s=0 6us=1 16us=0 26us=1 36us=0
  WD3: edges 0s=0
  WD2: edges 0s=0
  WD1: edges 0s=0 16us=1 36us=0
  WD0: edges 0s=0 6us=1 16us=0 26us=1 36us=0
  RA1: edges 0s=0 26us=1 46us=0
  RA0: edges 0s=0 46us=1
  RD7: edges 0s=0
  RD6: edges 0s=0
  RD5: edges 0s=0 45us=1
  RD4: edges 0s=0 25us=1 35us=0 45us=1 55us=0
  RD3: edges 0s=0
  RD2: edges 0s=0
  RD1: edges 0s=0 45us=1
  RD0: edges 0s=0 25us=1 35us=0 45us=1 55us=0
buses:
  WADDR: WA1 WA0 hex
  WDATA: WD7..WD0 hex
  RADDR: RA1 RA0 hex
  RDATA: RD7..RD0 hex
cursors: [30us, 40us]
```

</details>

## 見るべき値 (シミュレーションを実行して得た値)

| 立ち上がり | WE | WADDR | WDATA | RADDR | 立ち上がりの後の RDATA | 起きたこと |
| --- | --- | --- | --- | --- | --- | --- |
| 15 µs (マイクロ秒) | 1 | 0 | 11 | 0 | 00 | 0 番地に書く。同じ番地を読むと書く前の 00 |
| 25 µs | 1 | 1 | 22 | 0 | 11 | 書きながら、別の番地 (0) を読めた |
| 35 µs | 1 | 2 | 33 | 2 | 00 | 同じ番地を書きながら読むと、書く前の 00 |
| 45 µs | 0 | — | — | 2 | 33 | 次のクロックで読むと 33 |
| 55 µs | 0 | — | — | 1 | 22 | 25 µs に書いた 22 |

- 図2のカーソル X1 = 30 µs では RDATA = 11 (25 µs の読み)。X2 = 40 µs では RDATA = 00 (35 µs に同じ番地を読んだ)
- 25 µs の 1 回の立ち上がりで、書く (1 番地に 22) と読む (0 番地の 11) が両方済んだ。1 つの口の RAM なら 2 クロックかかる

## 合成して、何に入ったかを読む

```bash
# WSL2 の bash
yosys -p "read_verilog sdpram.v; chparam -set ABITS 8 -set WIDTH 8 sdpram; synth_gowin -top sdpram -json s.json; stat"
```

配置配線は、8-11 と同じ考えの包み (`sim/13-dual-port-ram-wrap.v` の `sdpwrap`。番地・値・`we` を 1 本のシフトレジスタで入れ、読んだ値の排他的論理和を 1 本で出す) で通した。制約は `sim/13-dual-port-ram-wrap.cst`。

| 番地 × 幅 | yosys 0.70+16 | nextpnr の BSRAM |
| --- | --- | --- |
| 16 語 × 8 | RAM16SDP4 × 2 + DFF × 8 | 0 / 26 |
| 256 語 × 8 | **DPX9B × 1** | 1 / 26 |
| 1,024 語 × 16 | DPX9B × 1 | 1 / 26 |
| 4,096 語 × 8 | DPB × 2 | 2 / 26 |
| 32,768 語 × 8 | DPB × 16 + LUT 10 + DFF 1 | 16 / 26 |

- 256 語以上が**ブロック RAM の 2 つの口の部品** (DPX9B・DPB) になった。読み口を書き口と別に持つ形は、ブロック RAM の 2 つの口のうち 1 つを書き専用、もう 1 つを読み専用に使う
- 16 語は、8-11 の 1 つの口の RAM と同じく LUT で作る RAM (`RAM16SDP4`) になった。`RAM16SDP4` の名前の SDP は simple dual port で、LUT の RAM ももとから口が 2 つある
- 4,096 語 × 8 (12-6 のロジックアナライザの大きさ) は 2 個。1 個 18 kbit (8-11) なので、32 kbit に 2 個要る
- nextpnr の最高の周波数の見積りは、包みを含めて 16 語 273 MHz・256 語 146 MHz・4,096 語 126 MHz・32,768 語 107 MHz (どれも 27 MHz で PASS。`--seed` は振っていない)

## シミュレーションでの確かめ

Verilator 5.042・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179 で、`sim/13-dual-port-ram.v` (`sdpram`)・`sim/13-dual-port-ram-tb.v` (`tb_sdp`)・
`sim/13-dual-port-ram-wrap.v` (`sdpwrap`)・`sim/13-dual-port-ram-wrap.cst` を走らせた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`) | 警告 0 件 | 0 件 | 合った |
| 5 回の立ち上がりの RDATA | 00・11・00・33・22、PASS | 同じ | 合った |
| 図2のバスの値 | 上の表 | VCD と同じ | 合った |
| 合成 (0.70+16、`-json` の有無とも) | 上の表 | 同じ | 合った |
| nextpnr の BSRAM と最高の周波数 | 上の表 | 同じ | 合った |

32,768 語 × 8 は nextpnr の行だけを確かめた (合成の部品の数は表に書いていない)。
「実物のブロック RAM には書いた語をそのまま読み口へ通す設定もある」は、この題では確かめていない (Gowin の資料で読む)。

## 実機での結果

2026-12-16 に、Tang Nano 20K で自動の実機テスト ([`tests/fpga-hw/`](../../tests/fpga-hw/README.md)、`npm run fpga:hw -- 10-13`) を走らせた。
書き口は 27 MHz。読み口は、同じ 27 MHz と、別の水晶から作ったクロック (ボードの MS5351、15-9) の両方で試した。

| RAM | 読み口のクロック | 実機 |
| --- | --- | --- |
| 16 語 (RAM16SDP4) | 書き口と同じ | 「見るべき値」の 00・11・00・33・22 と同じ |
| 256 語 (DPX9B) | 書き口と同じ | 同じ。同じ番地を書きながら読むと、**ブロック RAM でも書く前の語**が出た |
| 256 語 (DPX9B) | 10.125 MHz・25 MHz (MS5351) | 書きと重ならない読みは全部正しい |

**別のクロックで書きと読みが同じ番地に重なると、ビットの混ざった語が読めた。** 130 回の試験で重なった読みは 3,343 回あり、そのうち 2 回で起きた。
中身を見た 1 回は、`01101000` を `10010000` に書き換える瞬間の読みで、出てきたのは `00010000` だった。どちらの語でもない。

- めったに起きないので、数回試して正しく読めても安心できない。重ならないように回路で防ぐ
- 同じクロックなら、重なっても書く前の語に決まる (上の表)

## 出典

自作。部品名 (RAM16SDP4・DPX9B・DPB) は yosys の `synth_gowin` が出した名前で、実行して確かめた (上の表)。

参考: [Dual-ported RAM (Wikipedia)](https://en.wikipedia.org/wiki/Dual-ported_RAM)、[Yosys のドキュメント](https://yosyshq.readthedocs.io/projects/yosys/en/latest/)

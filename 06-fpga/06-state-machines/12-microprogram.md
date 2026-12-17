---
book: fpga
chapter: 6
id: 6-12
title: ROM で状態機械を作る — マイクロプログラム
tier: 200
source: 自作
board: —
device: SIM
hwtest: 2026-12-17
---

# 6-12 ROM で状態機械を作る — マイクロプログラム

この題は実体配線図と Analog Discovery 3 の図を付けない。PC のシミュレーションと合成だけで確かめる題で、組む物が無いから。

6-1 からの状態機械は、次の状態を `case` の文で書いた。合成すると、`case` はゲートの組み合わせ回路になる。
同じ働きは、**表を引くだけ**でもできる。「今の状態と入力」を番地にして ROM を引き、そこに「次の状態と出力」を書いておけばよい。
回路は ROM とレジスタだけになり、振る舞いを変えるには ROM の中身を書き換える。

この題では 2 段で進める。

| 形 | 番地 | ROM の 1 語 | 題材 |
| --- | --- | --- | --- |
| 表 1 枚の状態機械 (`seq_rom`) | {今の状態, 入力} | {次の状態, 次の出力} | 6-4 の 1011 の検出 (ムーア型) |
| マイクロプログラム (`mul_uctl`) | マイクロプログラムカウンタ `upc` | {制御信号, 分かれ方, 飛び先} | 6-8 の掛け算の制御器 |

表 1 枚の形は、入力が 1 ビット増えるたびに ROM が 2 倍になる。マイクロプログラムは、番地を「次の番地へ進む」カウンタにし、
入力は「飛ぶか飛ばないか」を決めるのにだけ使う。入力が増えても ROM は増えない。昔の大きな計算機の制御器 (IBM System/360 の多くの機種など) はこの形で作られた。

## 表 1 枚の状態機械 — 1011 の検出

6-4 の図1 の矢印を、そのまま表にする。番地は {状態 3 ビット, `din`} の 4 ビットで 16 語。1 語は {次の状態 3 ビット, 次の状態での `detect`} の 4 ビット。

| 状態 | `din` = 0 の番地 → 語 | `din` = 1 の番地 → 語 |
| --- | --- | --- |
| S0 | 0 → `0` (S0) | 1 → `2` (S1) |
| S1 | 2 → `4` (S2) | 3 → `2` (S1) |
| S2 | 4 → `0` (S0) | 5 → `6` (S3) |
| S3 | 6 → `4` (S2) | 7 → `9` (S4、`detect` = 1) |
| S4 | 8 → `4` (S2) | 9 → `2` (S1) |
| 5・6・7 | 10〜15 → `0` (S0) | |

`detect` も ROM に入れ、状態と一緒にレジスタへ取り込む。6-4 の `seq_moore` は `detect` を `st` から組み合わせで作ったが、ここでは取り込む前に「次の状態が S4 か」を表に書いておく。
出力が 1 クロック遅れることは無く、`seq_moore` と同じクロックで 1 になる。フリップフロップから直に出るので、ひげ (6-4) も出ない。

```verilog
module seq_rom (
    input        clk,
    input        rst,
    input        din,
    output reg   detect,
    output [2:0] state
);
    reg [3:0] rom [0:15];            // 語 = {次の状態 (3 ビット), 次の状態での detect}
    reg [2:0] st;

    initial begin                    // 番地 = {今の状態, din}
        rom[ 0] = 4'h0;  rom[ 1] = 4'h2;   // S0: 0 → S0, 1 → S1
        rom[ 2] = 4'h4;  rom[ 3] = 4'h2;   // S1: 0 → S2, 1 → S1
        rom[ 4] = 4'h0;  rom[ 5] = 4'h6;   // S2: 0 → S0, 1 → S3
        rom[ 6] = 4'h4;  rom[ 7] = 4'h9;   // S3: 0 → S2, 1 → S4 (detect = 1)
        rom[ 8] = 4'h4;  rom[ 9] = 4'h2;   // S4: 0 → S2, 1 → S1
        rom[10] = 4'h0;  rom[11] = 4'h0;   // 5・6・7 は使わない。S0 へ戻す
        rom[12] = 4'h0;  rom[13] = 4'h0;
        rom[14] = 4'h0;  rom[15] = 4'h0;
    end

    wire [3:0] word = rom[{st, din}];

    always @(posedge clk)
        if (rst) begin st <= 3'd0;       detect <= 1'b0;    end
        else     begin st <= word[3:1];  detect <= word[0]; end

    assign state = st;
endmodule
```

- 定義していない 5・6・7 の番地にも S0 を書いた。表の形なら「書き忘れた行」は無く、16 語を全部埋めるしかない (6-11)
- ROM の中身は `initial` で埋めた。FPGA では、電源を入れたときの中身として合成される (5-26 の ROM と同じ書き方)

## マイクロプログラム — 掛け算の制御器

6-8 の制御器 `mul_ctl` は、IDLE → LOAD → TEST →(ADD → TEST の繰り返し)→ DONE と進む。
ほとんどの矢印は「次へ」で、分かれるのは IDLE (`start` を待つ) と TEST (`zero` を見る) の 2 か所だけである。
そこで、状態の番号をそのまま ROM の番地 (`upc`) にし、1 語 (マイクロ命令) に「出す制御信号」と「次の番地の決め方」を書く。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/06-state-machines/plantuml/12-microprogram.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 マイクロプログラムで動く制御器。番地を数えるカウンタと ROM だけ

rectangle "upc\n(3 ビットのレジスタ)" as UPC #E6F4EA
rectangle "マイクロ命令の ROM\n8 語 × 8 ビット" as ROM #FFF8E1
rectangle "飛ぶか決める\nNEXT / JUMP / WAIT / IFZ" as SEL #E6F4EA
rectangle "次の番地\n飛ぶなら飛び先、\nでなければ upc + 1" as NXT #E6F4EA
rectangle "データパス (6-8 の mul_dp)" as DP #F3E5F5
rectangle "外からの start" as GO #FDECEA

UPC --> ROM : 番地
ROM --> DP : ld・add・done
ROM --> SEL : 分かれ方
ROM --> NXT : 飛び先
SEL --> NXT : 飛ぶ / 飛ばない
NXT --> UPC
DP --> SEL : zero
GO --> SEL : start
@enduml
```

</details>

| 番地 | 名前 | `ld` `add` `done` | 分かれ方 | 飛び先 | 意味 |
| --- | --- | --- | --- | --- | --- |
| 0 | IDLE | 0 0 0 | WAIT | 0 | `start` が 0 なら 0 に留まり、1 なら次へ |
| 1 | LOAD | 1 0 0 | NEXT | — | a と b を取り込み、次へ |
| 2 | TEST | 0 0 0 | IFZ | 4 | 残りが 0 なら 4 へ、でなければ次へ |
| 3 | ADD | 0 1 0 | JUMP | 2 | 1 回足して 2 へ |
| 4 | DONE | 0 0 1 | JUMP | 0 | 0 へ |

```verilog
module mul_uctl (
    input      clk,
    input      rst,
    input      start,
    input      zero,
    output     ld,
    output     add,
    output     done
);
    // マイクロ命令 = {ld, add, done, 分かれ方 (2 ビット), 飛び先 (3 ビット)}
    localparam [1:0] NEXT  = 2'd0,   // 次の番地へ
                     JUMP  = 2'd1,   // 飛び先へ
                     WAIT  = 2'd2,   // start が 0 なら飛び先へ、1 なら次へ
                     IFZ   = 2'd3;   // zero が 1 なら飛び先へ、0 なら次へ

    reg [7:0] urom [0:7];
    reg [2:0] upc;                   // マイクロプログラムカウンタ

    initial begin                    // ld add done | 分かれ方 | 飛び先
        urom[0] = 8'b000_10_000;     // IDLE: WAIT。start が 0 なら 0 に留まる
        urom[1] = 8'b100_00_000;     // LOAD: ld。NEXT
        urom[2] = 8'b000_11_100;     // TEST: IFZ。残りが 0 なら 4 (DONE) へ
        urom[3] = 8'b010_01_010;     // ADD:  add。JUMP で 2 (TEST) へ
        urom[4] = 8'b001_01_000;     // DONE: done。JUMP で 0 (IDLE) へ
        urom[5] = 8'b000_01_000;     // 5・6・7 は使わない。0 へ
        urom[6] = 8'b000_01_000;
        urom[7] = 8'b000_01_000;
    end

    wire [7:0] ui   = urom[upc];
    wire [1:0] how  = ui[4:3];
    wire [2:0] dest = ui[2:0];
    reg        take;                 // 飛ぶか

    always @(*)
        case (how)
            NEXT:    take = 1'b0;
            JUMP:    take = 1'b1;
            WAIT:    take = !start;
            IFZ:     take = zero;
        endcase

    always @(posedge clk)
        if (rst) upc <= 3'd0;
        else     upc <= take ? dest : upc + 3'd1;

    assign ld   = ui[7];
    assign add  = ui[6];
    assign done = ui[5];
endmodule
```

- ポートは 6-8 の `mul_ctl` と同じ。`mul_ctl` を抜いてこれを挿せば、データパス `mul_dp` はそのまま動く
- 手順を変えるときに書き換えるのは `urom` の中身だけで、`upc` と飛ぶかを決める回路は変わらない。第 11 章の CPU の命令も、この「番地を進め、条件で飛ぶ」形をしている

## 試験 — 元の回路と比べる

試験 `sim/12-microprogram-tb.v` は 3 つを調べる。比べる相手は 6-4 と 6-8 の `sim/` にある元の回路である。

1. `seq_rom` と 6-4 の `seq_moore` に同じでたらめな 10 万ビットを入れ、毎クロックの `detect` と状態を比べる
2. `mul_uctl` と 6-8 の `mul_ctl` に同じでたらめな `start` と `zero` を 10 万クロック入れ、`ld` `add` `done` を比べる
3. `mul_uctl` と `mul_dp` で 8 ビット × 8 ビットの全 65 536 組を掛け、積と、`start` から `done` までのクロック数 (2b + 2、6-8) を調べる

```bash
# WSL2 の bash
iverilog -g2012 -o tb sim/12-microprogram.v sim/04-sequence-detector-moore.v \
  sim/08-datapath-multiplier-ctl.v sim/08-datapath-multiplier-dp.v sim/12-microprogram-tb.v && vvp -n tb
```

```text
seq_rom vs seq_moore: 100000 bits, detections 6299, mismatches 0
mul_uctl vs mul_ctl: 100000 clocks, mismatches 0
mul_uctl + mul_dp: 65536 products, wrong 0, clocks != 2b+2 0
PASS
```

どれも食い違いは 0 だった。ROM の 2 つは、元の `case` の回路と毎クロック同じに動く。

## シミュレーションの波形

`mul_uctl` と `mul_dp` で 5 × 3 を掛けた (`sim/12-microprogram-wave-tb.v`)。1 クロックを 1 ms と置いた仮の目盛。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/06-state-machines/logic/12-microprogram.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 upc は 0 → 1 → 2 → 3 → 2 → … と進み、zero で 4 へ飛ぶ。積は 15
device: generic
window: 15ms
signals:
  CLK: clock 1kHz
  START: edges 0s=0 1ms=1 2ms=0
  U: counter bits 3 on CLK rising sequence 0 0 1 2 3 2 3 2 3 2 4 0 0 0 0
  LD: edges 0s=0 2ms=1 3ms=0
  ADD: edges 0s=0 4ms=1 5ms=0 6ms=1 7ms=0 8ms=1 9ms=0
  ZERO: edges 0s=1 3ms=0 9ms=1
  DONE: edges 0s=0 10ms=1 11ms=0
  P: counter bits 4 on CLK rising sequence 0 0 0 0 0 5 5 10 10 15 15 15 15 15 15
buses:
  upc: U2 U1 U0 dec
  Product: P3..P0 dec
cursors: [2.5ms, 10.5ms]
trigger: CLK rising at 0s
```

</details>

- 1 ms の `START` を受けて、`upc` が 0 から 1 (LOAD) に進む。X1 (2.5 ms) は LOAD で `LD` が 1
- 3 ms からは 2 (TEST) と 3 (ADD) を 3 回行き来し、`ADD` のたびに積が 5 ずつ増える
- 9 ms の TEST で `ZERO` が 1 なので、`upc` は 3 でなく 4 (DONE) へ飛ぶ。X2 (10.5 ms) で `DONE` が 1、積は 15
- ΔX = 8 ms は 8 クロックで、6-8 の 2b + 2 (b = 3) と同じ

## 合成すると

Tang Nano 9K 向けの `synth_gowin` (yosys 0.70+16) で数えた。FF は DFFR・DFFS・DFF の合計、LUT は LUT1〜LUT4 の合計。

| 回路 | FF | LUT | そのほか |
| --- | --- | --- | --- |
| `seq_rom` (表 1 枚) | 3 | 3 | — |
| 6-4 の `seq_moore` (`case`) | 3 | 5 | — |
| `mul_uctl` (マイクロプログラム) | 9 | 69 | MUX2_LUT5 31・MUX2_LUT6 15・MUX2_LUT7 7・MUX2_LUT8 3 |
| 6-8 の `mul_ctl` (`case`) | 5 | 5 | — |

- `seq_rom` の FF が 4 でなく 3 なのは、`detect` の列が「次の状態の最上位ビット」と同じ値だから。yosys が同じ値の FF を 1 つにまとめた
- `mul_uctl` は `case` の版より大きい。yosys は ROM の読み出しの後ろに FF を移し、マイクロ命令のうち 6 ビットを FF に持つ形に変えた (`upc` の 3 個と合わせて 9 個)。状態が 5 つしかない制御器では、ROM の形は得にならない
- ROM の形が得になるのは、状態が多く、手順をあとで書き換えたいとき (CPU の命令ごとの手順など) である。FPGA の中の RAM のブロック (Tang Nano 9K の BSRAM) に入れれば LUT を使わずに済むが、この大きさでは yosys は LUT で作った

## 見るべき値

PC の Icarus Verilog (12.0)・Verilator (5.042)・yosys (0.70+16) で実際に動かして得た値。

| 見る所 | 値 |
| --- | --- |
| lint (`-Wall`) | `seq_rom`・`mul_uctl` とも警告 0 件 |
| `seq_rom` と `seq_moore` の食い違い (10 万ビット) | 0 (検出 6299 回) |
| `mul_uctl` と `mul_ctl` の食い違い (10 万クロック) | 0 |
| 全 65 536 組の積 | 誤り 0、クロック数が 2b + 2 でない組 0 |
| 5 × 3 の `start` から `done` まで (図2 の ΔX) | 8 クロック |
| FF / LUT | `seq_rom` 3 / 3、`mul_uctl` 9 / 69 |

## シミュレーションでの確かめ

本文の `seq_rom` と `mul_uctl` は `sim/12-microprogram.v` の写しで、本文に出した数は `sim/` のファイルを走らせた出力である。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`verilator --lint-only -Wall -Wno-MULTITOP`) | 警告なし | 0 件 | 合った |
| 試験 (Icarus Verilog 12.0) | 本文の 4 行 | 同じ 4 行 | 合った |
| 同じ試験 (Verilator 5.042) | `PASS` | `PASS` | 合った |
| 図2 の 15 クロック | レーンと 2 本のバスの値 | 全クロックで同じ | 合った |
| FF / LUT (`yosys -p "read_verilog 12-microprogram.v; synth_gowin -top seq_rom; stat"` ほか 3 つ) | 表のとおり | 同じ | 合った |

Verilator では `$random` の並びが違うので、検出の回数は 6252 になる。

## 出典

自作。マイクロプログラムで制御器を作る方法は M. V. Wilkes (ウィルクス) が示し、IBM System/360 の多くの機種がこの方法で命令を実行した。
参考: [マイクロプログラム方式 (Wikipedia)](https://ja.wikipedia.org/wiki/マイクロプログラム方式)

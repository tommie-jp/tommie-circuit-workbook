---
book: fpga
chapter: 6
id: 6-9
title: 自動販売機
tier: 200
source: 自作
board: —
device: WEB
hwtest: 2026-12-17
---

# 6-9 自動販売機

この題は実体配線図と Analog Discovery 3 の図を付けない。ブラウザの soft-fpga で動かす題で、組む物が無いから。

150 円の飲み物を 1 種類だけ売る自動販売機の制御を、状態機械で書く。
10 円・50 円・100 円の硬貨を受け、合計が 150 円に達したら 1 本出し、おつりを 50 円と 10 円で返す。返却ボタンを押せば、入れたお金を全部返す。

6-1〜6-7 の状態機械と違うのは、**状態の数より、覚える金額のほうが多い**所である。
入っている金額は 0〜240 円の 25 通りあり、これを全部状態にすると、状態遷移図は矢印だらけになる。
そこで 6-8 と同じく、手順 (いま何をする段か) を 3 つの状態に、金額を 5 ビットのレジスタに分ける。

| 状態 | すること | 出ていく先 |
| --- | --- | --- |
| COLLECT | 硬貨を受けて金額に足す。投入口を開ける (`accept` = 1) | 150 円以上で VEND、返却ボタンで CHANGE |
| VEND | 商品を 1 本出し (`vend` = 1)、金額から 150 円を引く。1 クロックだけ | CHANGE |
| CHANGE | 1 クロックに 1 枚ずつおつりを返す。50 円以上残れば 50 円、それより少なければ 10 円 | 0 円になったら COLLECT |

- 金額は 10 円を 1 とする単位で持つ。150 円は 15、一番多いのは 140 円の所に 100 円を入れた 240 円 (24) で、5 ビットに入る
- 硬貨は 1 クロックのパルスで来るとする (硬貨の選別器の出力をそうそろえたと置く。仮定)。COLLECT 以外では投入口を閉じるので、そのあいだの硬貨は受けない
- おつりは多い金種から返すと枚数が一番少ない。50 円と 10 円しか無いので、50 円は多くて 1 枚 (返却ボタンのときは 2 枚)、10 円は多くて 4 枚

## 状態遷移図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/06-state-machines/plantuml/09-vending.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title 図1 状態は 3 つ。金額はレジスタに持ち、矢印の条件に使う

[*] --> COLLECT : リセット (金額 0)
COLLECT : accept = 1
COLLECT : 金額 += 硬貨
VEND : vend = 1
VEND : 金額 -= 150
CHANGE : 50 円以上なら out50、10 円以上なら out10
COLLECT --> VEND : 金額 >= 150
COLLECT --> CHANGE : 返却ボタン
VEND --> CHANGE
CHANGE --> CHANGE : 金額 > 0
CHANGE --> COLLECT : 金額 = 0
@enduml
```

</details>

- COLLECT で 150 円に達した次のクロックに VEND へ移る。足した結果を確かめてから移るので、足すクロックと出すクロックが分かれる
- CHANGE の自分へ戻る矢印は、1 回通るたびに金額を 50 か 10 減らす。返す枚数だけ回る
- VEND の後はいつも CHANGE を通る。おつりが無いときは CHANGE を 1 クロックで抜ける

## Verilog

`sim/09-vending.v` の中身。6-1 の 3 つの部分 (状態のレジスタ、次の状態の `case`、出力) に、金額のレジスタ `amt` と次の金額 `amt_next` を並べた。

```verilog
// 自動販売機 (150 円の 1 品)。10・50・100 円を受け、150 円に達したら 1 本出し、
// おつりを 50 円と 10 円で 1 クロックに 1 枚ずつ返す。金額は 10 円単位で持つ
module vending (
    input        clk,
    input        rst,
    input        c10,          // 10 円が入った (1 クロックのパルス)
    input        c50,          // 50 円
    input        c100,         // 100 円
    input        cancel,       // 返却ボタン
    output       accept,       // 1 = 投入口が開いている
    output       vend,         // 1 = 商品を 1 本出す (1 クロック)
    output       out50,        // 1 = 50 円を 1 枚返す
    output       out10,        // 1 = 10 円を 1 枚返す
    output [4:0] amount,       // 入っている金額 (10 円単位、0〜24)
    output [1:0] state
);
    localparam [4:0] PRICE = 5'd15;                 // 150 円
    localparam [1:0] COLLECT = 2'd0,                // お金を受ける
                     VEND    = 2'd1,                // 1 本出す
                     CHANGE  = 2'd2;                // おつりを返す

    reg [1:0] st, next;
    reg [4:0] amt, amt_next;

    wire [4:0] coin = (c10 ? 5'd1 : 5'd0) + (c50 ? 5'd5 : 5'd0) + (c100 ? 5'd10 : 5'd0);

    always @(posedge clk)
        if (rst) begin st <= COLLECT; amt <= 5'd0; end
        else     begin st <= next;    amt <= amt_next; end

    always @(*) begin
        next = st;
        amt_next = amt;
        case (st)
            COLLECT:
                if (amt >= PRICE)  next = VEND;            // 足りた
                else if (cancel)   next = CHANGE;          // 全部返す
                else               amt_next = amt + coin;
            VEND: begin
                amt_next = amt - PRICE;
                next = CHANGE;
            end
            CHANGE:
                if (amt >= 5'd5)      amt_next = amt - 5'd5;
                else if (amt != 5'd0) amt_next = amt - 5'd1;
                else                  next = COLLECT;
            default: begin next = COLLECT; amt_next = 5'd0; end
        endcase
    end

    assign accept = (st == COLLECT) && (amt < PRICE);
    assign vend   = (st == VEND);
    assign out50  = (st == CHANGE) && (amt >= 5'd5);
    assign out10  = (st == CHANGE) && (amt <  5'd5) && (amt != 5'd0);
    assign amount = amt;
    assign state  = st;
endmodule
```

- 出力は状態と金額のレジスタだけで決まり、入力の硬貨を見ない。硬貨が入ったクロックに商品が出ることは無い (ムーア型、6-4)
- `accept` は COLLECT でも 150 円に達したクロックには 0 にする。そのクロックの硬貨は足さないので、受けたのに金額に入らない (お金が消える) ことが無いように閉じる
- `out50` と `out10` は、CHANGE で金額を減らす条件と同じ式にした。返した枚数と減らした金額が食い違わない
- 2 ビットの状態のうち `2'd3` は使わない。`default` で COLLECT に戻し、金額も 0 にする (定義していない状態からの戻りは 6-11)

## 試験 — お金の出入りが合うか

でたらめな投入を 20 万クロック入れ、次の 3 つを調べる (`sim/09-vending-tb.v`)。

1. 受けたお金 = 150 円 × 出した本数 + 返したおつり + 残っている金額 (お金が消えも増えもしない)
2. 商品を出したクロックの金額は 150 円以上
3. 1 回のおつりで 10 円を 5 枚以上返さない (50 円で返せる分を 10 円で返していない)

各クロックで 1/16 ずつの確率で 10・50・100 円を入れ、1/128 の確率で返却ボタンを押す。

```bash
# WSL2 の bash
iverilog -o tb sim/09-vending-tb.v sim/09-vending.v && vvp -n tb
```

```text
clocks 200000, paid 1597370 yen, vends 8623, change 50x4269 10x9047, left 0 yen
cancels 1263, coins refused while closed 7650, max amount 240 yen
paid - (150*vends + change + left) = 0, rule errors 0
PASS
```

- 受けた 1 597 370 円は、150 円 × 8623 本 + 50 円 × 4269 枚 + 10 円 × 9047 枚 + 残り 0 円にちょうど等しい
- 金額の一番大きい値は 240 円で、5 ビットの幅で足りた
- 投入口が閉じているときに入れた硬貨が 7650 回あった。受けていないので、お金の出入りに入らない

## ブラウザの soft-fpga で見る

4-3 の手順で、soft-fpga の `01-counter` の `counter.v` を次に差し替える (`sim/09-vending-counter.v`)。
出力の幅 8 ビットと `clk` `rst` `count` の名前は元のままなので、ハーネスと画面はそのまま使える。
32 クロックで一回りする投入の列を中に持ち、自動販売機の出力を `count` に並べる。

```verilog
// soft-fpga の 01-counter に差し替える用。ポートは元の counter と同じ (clk, rst, count[7:0])。
// 32 クロックで一回りする決まった投入の列を自動販売機に入れ、出力を count に並べる
module counter (
    input        clk,
    input        rst,
    output [7:0] count
);
    reg  [4:0] phase;
    reg        c10, c50, c100, cancel;

    always @(posedge clk)
        if (rst) phase <= 5'd0;
        else     phase <= phase + 5'd1;

    // 100 + 10 + 50 = 160 円 (おつり 10 円)、100 + 100 = 200 円 (おつり 50 円)、50 円を入れて返却
    always @(*) begin
        {c10, c50, c100, cancel} = 4'b0000;
        case (phase)
            5'd2, 5'd12, 5'd14: c100   = 1'b1;
            5'd4:               c10    = 1'b1;
            5'd6, 5'd22:        c50    = 1'b1;
            5'd24:              cancel = 1'b1;
            default: ;
        endcase
    end

    wire       accept, vend, out50, out10;
    wire [4:0] amount;
    wire [1:0] state;
    wire       unused = &{1'b0, accept, state};   // 画面に出さない出力 (lint に使わないと伝える)

    vending u_vm (.clk(clk), .rst(rst), .c10(c10), .c50(c50), .c100(c100), .cancel(cancel),
                  .accept(accept), .vend(vend), .out50(out50), .out10(out10),
                  .amount(amount), .state(state));

    // b0 = 商品, b1 = 50 円, b2 = 10 円, b7:b3 = 金額 (10 円単位)
    assign count = {amount, out10, out50, vend};
endmodule
```

- 画面のレーンは、`b0` が商品、`b1` が 50 円、`b2` が 10 円、`b7`〜`b3` が金額 (10 円単位)
- `vending.v` は `verilog/` に一緒に置く。soft-fpga の `scripts/build-wasm.sh` の `verilator --cc` の行は `counter.v` しか指していないので、
  `vending.v` も並べて書き足す (PC の CMake の `SOURCES` も同じ)

Verilator の lint は警告なしで通る (`verilator --lint-only -Wall --top-module counter counter.v vending.v`、確かめた)。
ブラウザ用のビルド (emsdk が要る) と画面の表示は、この題では確かめていない。
soft-fpga の PC 用ハーネス (`cxx/main_linux.cpp`) は元のカウンタの値を確かめる自己検査なので、差し替えると検査が合わない。波形は次の試験で読んだ。

## シミュレーションの波形

`sim/09-vending-counter-tb.v` で `counter` を回し、クロックごとの値を書き出した。1 クロックを 1 ms と置いた仮の目盛で描く。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/06-state-machines/logic/09-vending.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 160 円で 1 本と 10 円、200 円で 1 本と 50 円、50 円は返却で 50 円
device: generic
window: 30ms
signals:
  CLK: clock 1kHz
  C100: edges 0s=0 2ms=1 3ms=0 12ms=1 13ms=0 14ms=1 15ms=0
  C50: edges 0s=0 6ms=1 7ms=0 22ms=1 23ms=0
  C10: edges 0s=0 4ms=1 5ms=0
  CANCEL: edges 0s=0 24ms=1 25ms=0
  VEND: edges 0s=0 8ms=1 9ms=0 16ms=1 17ms=0
  OUT50: edges 0s=0 17ms=1 18ms=0 25ms=1 26ms=0
  OUT10: edges 0s=0 9ms=1 10ms=0
  ST: counter bits 2 on CLK rising sequence 0 0 0 0 0 0 0 0 1 2 2 0 0 0 0 0 1 2 2 0 0 0 0 0 0 2 2 0 0 0 0 0
  AMT: counter bits 5 on CLK rising sequence 0 0 0 10 10 11 11 16 16 1 0 0 0 10 10 20 20 5 0 0 0 0 0 5 5 5 0 0 0 0 0 0
buses:
  State: ST1 ST0 dec
  Amount_x10yen: AMT4..AMT0 dec
cursors: [7.5ms, 9.5ms]
trigger: CLK rising at 0s
```

</details>

- 2・4・6 ms に 100・10・50 円が入り、金額は 10 → 11 → 16 (160 円) と増える。X1 (7.5 ms) は 160 円に達したクロックで、まだ COLLECT (0)
- 8 ms に VEND (1) へ移って `VEND` が 1。9 ms は CHANGE (2) で 10 円を 1 枚返す (X2 = 9.5 ms、金額 1 = 10 円)。ΔX = 2 ms は、達してから 10 円を返すまでの 2 クロック
- 2 回目は 200 円で、17 ms に 50 円を 1 枚。3 回目は 50 円を入れて 24 ms に返却ボタン、25 ms に 50 円が戻る
- CHANGE は、返し終えて金額が 0 になったクロック (10・18・26 ms) にもう 1 クロックいて、COLLECT へ戻る

## 見るべき値

PC の Icarus Verilog (12.0) と Verilator (5.042) で実際に動かして得た値。

| 見る所 | 値 |
| --- | --- |
| lint (`-Wall`) | `vending`・`counter` とも警告 0 件 |
| 20 万クロックの試験 | お金の出入りの差 0 円、規則の破れ 0 回 (`PASS`) |
| 金額の一番大きい値 | 240 円 (5 ビットの 24) |
| 160 円を入れてから 10 円が戻るまで (図2) | 達したクロックから 2 クロック (VEND・CHANGE) |
| 1 本を売る 1 回りの長さ (図2 の 1 回目) | 100 円を入れた 2 ms から COLLECT に戻る 11 ms まで |

## シミュレーションでの確かめ (対象外を含む)

本文の `vending`・試験・soft-fpga 用の `counter` は `sim/09-vending.v`・`sim/09-vending-tb.v`・`sim/09-vending-counter.v` の写しで、これを走らせた。
図2 の値は、説明どおりに書いた `sim/09-vending-counter-tb.v` (リセットを 1 クロック掛けてから回す) の出力から写した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`verilator --lint-only -Wall`) | 警告なし | `vending`・`counter` とも 0 件 | 合った |
| 20 万クロックの試験 (Icarus Verilog 12.0) | 本文の 4 行 | 同じ 4 行 | 合った |
| 同じ試験 (Verilator 5.042、`--binary --timing`) | `PASS` | `PASS`。`$random` の並びが Icarus と違うので数は違う (8549 本) | 合った |
| 図2 の 32 クロック | レーンと 2 本のバスの値 | 全クロックで同じ | 合った |

確かめられなかったもの。

- ブラウザの soft-fpga での表示 (emsdk と soft-fpga のビルドが要る)
- soft-fpga の PC 用ハーネスでの実行 (自己検査が元のカウンタ用)

## 出典

自作。自動販売機は状態機械の定番の題で、ここでは状態を手順の 3 つに絞り、金額をレジスタに分けた (6-8 の分け方)。
差し替え先は [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) の `examples/01-counter`。
参考: [有限オートマトン (Wikipedia)](https://ja.wikipedia.org/wiki/有限オートマトン)

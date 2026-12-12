---
book: fpga
chapter: 3
id: 3-11
title: X と Z — 2 値のシミュレータと 4 値のシミュレータ
tier: 200
source: 自作
board: —
device: SIM
---

# 3-11 X と Z — 2 値のシミュレータと 4 値のシミュレータ

実物の信号線は、0 か 1 のどちらかの電圧にある (あるいは、どちらとも言えない中途の電圧に浮いている)。
Verilog は、この「どちらとも言えない」をシミュレーションで表すために、0 と 1 のほかに **X** と **Z** の 2 つの値を持つ。
Icarus Verilog はこの 4 つの値 (4 値) をそのまま計算する。Verilator は速さのために 0 と 1 (2 値) だけで計算する。

同じ回路を 2 つのシミュレータで動かすと、答えが違うことがある。この題では、リセットを付け忘れたカウンタと、
2 つの送り手が 1 本の線を分け合うバスと、X で選ぶ 2 択の 3 つを、同じテストベンチで両方に掛けて比べる。

この題は組まない題で、実体配線図と Analog Discovery 3 は付けない。PC の中だけで動かす (`device: SIM`)。

## 説明

- **X** は「0 か 1 か分からない」。まだ値を入れていない `reg` の始めの値や、0 と 1 がぶつかった線が X になる
- **Z** は「誰も駆動していない」(ハイインピーダンス)。3 ステートの出力を切った線が Z になる。
  Z の線を論理回路の入力に入れると、その答えは X になる
- 4 値のシミュレータは X を計算に通す。`X + 1` は X だ。リセットを忘れた回路は、いつまでも X のままになり、波形で目に付く
- 2 値のシミュレータ (Verilator) は X と Z を持たない。決まっていない値は、既定で 0 にする。
  `--x-initial unique` で作り、走らせるときに `+verilator+rand+reset+2` を付けると、始めの値を乱数で選ぶ (種は `+verilator+seed+N`)
- 実物の FPGA は、電源を入れたときのフリップフロップの値を、ビットストリームに書いた初期値で決める (何が入るかは道具と書き方で変わる)。
  どちらのシミュレータとも違うことがあるので、**始めの値に頼らず、リセットで決める**

## 論理図

図 1 は、テストベンチ `tb_xz` が並べた 3 つの回路だ。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/03-simulation/plantuml/11-x-and-z.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 3 つの回路を同じテストベンチで Icarus Verilog と Verilator に掛ける

rectangle "テストベンチ\ntb_xz" as TB #FFF8E1
rectangle "counter_norst\nリセットの無いカウンタ" as CNT #E6F4EA
rectangle "bus2\n2 つの送り手が 1 本のバスを分け合う" as BUS #E6F4EA
rectangle "mux_if / mux_q\nsel が X の 2 択" as MUX #E6F4EA
rectangle "$display\n(2 進で表示)" as OUT

TB --> CNT : clk
TB --> BUS : oe_a, oe_b, da, db
TB --> MUX : sel (値を入れない)
CNT --> OUT : q
BUS --> OUT : bus
MUX --> OUT : y_if, y_q
@enduml
```

</details>

## Verilog

3 つの回路は `sim/11-xz.v` に入れた。本文ではポートの宣言を 1 行に詰めて載せる。

```verilog
// リセットを付け忘れたカウンタ
module counter_norst (input wire clk, output reg [3:0] q);
    always @(posedge clk) q <= q + 4'd1;
endmodule

// 2 つの送り手が 1 本のバスを分け合う (3 ステート)
module bus2 (input wire oe_a, input wire oe_b,
             input wire [3:0] da, input wire [3:0] db, output wire [3:0] bus);
    assign bus = oe_a ? da : 4'bzzzz;
    assign bus = oe_b ? db : 4'bzzzz;
endmodule

// 同じ 2 択を if と ? : で書く
module mux_if (input wire sel, input wire [3:0] a, input wire [3:0] b, output reg [3:0] y);
    always @* begin
        if (sel) y = a;
        else     y = b;
    end
endmodule

module mux_q (input wire sel, input wire [3:0] a, input wire [3:0] b, output wire [3:0] y);
    assign y = sel ? a : b;
endmodule
```

4 つとも、Verilator の lint (`-Wall`、module ごとに `--top-module`) は警告を出さなかった (ファイル名の `DECLFILENAME` は除く)。
**リセットの付け忘れも、文法としては正しい回路**なので、lint では見つからない。

## テストベンチ

全体は `sim/11-xz-tb.v`。mux の a は 0x5、b は 0x3 につなぎ、`sel` には何も入れない。

```verilog
// tb_xz.v (抜き出し)
always @(negedge clk) begin                      // 立ち下がりで q を表示
    $display("%0d ns  q=%b (%0d)", $time, q, q);
    n = n + 1;
    if (n == 4) $finish;
end

initial begin
    da = 4'h5; db = 4'h3;
    oe_a = 1'b0; oe_b = 1'b0; #1 $display("oe_a=0 oe_b=0  bus=%b", bus);
    oe_a = 1'b1; oe_b = 1'b0; #1 $display("oe_a=1 oe_b=0  bus=%b", bus);
    oe_a = 1'b0; oe_b = 1'b1; #1 $display("oe_a=0 oe_b=1  bus=%b", bus);
    oe_a = 1'b1; oe_b = 1'b1; #1 $display("oe_a=1 oe_b=1  bus=%b", bus);
    oe_a = 1'b0; oe_b = 1'b0;
    #1 $display("sel=%b  y_if=%b  y_q=%b", sel, y_if, y_q);   // sel は X のまま
end
```

## 動かす

```bash
# WSL2 の bash
iverilog -g2012 -Wall -o a.vvp 11-xz.v tb_xz.v && vvp -n a.vvp
verilator --binary --timing --top-module tb_xz 11-xz.v tb_xz.v && ./obj_dir/Vtb_xz
verilator --binary --timing --x-initial unique --top-module tb_xz -Mdir objx 11-xz.v tb_xz.v
./objx/Vtb_xz +verilator+rand+reset+2 +verilator+seed+1
```

Icarus Verilog 12.0 (4 値) と Verilator 5.042 (2 値) の出力を並べる。

| 表示 | Icarus Verilog | Verilator (既定) |
| --- | --- | --- |
| `oe_a=0 oe_b=0  bus=` | `zzzz` | `0000` |
| `oe_a=1 oe_b=0  bus=` | `0101` | `0101` |
| `oe_a=0 oe_b=1  bus=` | `0011` | `0011` |
| `oe_a=1 oe_b=1  bus=` | `0xx1` | `0111` |
| `sel=  y_if=  y_q=` | `x`・`0011`・`0xx1` | `0`・`0011`・`0011` |
| `10 ns q=` 〜 `40 ns q=` | `xxxx` が 4 回 | `0001`・`0010`・`0011`・`0100` |

読み方を 3 つに分ける。

1. **リセットの無いカウンタ**。Icarus では `q` が最後まで `xxxx` で、間違いがすぐ見える。
   Verilator では始めの値が 0 になり、**1, 2, 3, 4 ときれいに数える**。2 値のシミュレータだけで試すと、リセットの付け忘れが隠れる
2. **バス**。誰も駆動しないと、Icarus は `zzzz` (浮いている)、Verilator は `0000`。
   2 つが同時に駆動すると、0101 と 0011 が違うビット (真ん中の 2 ビット) を Icarus は `x` (ぶつかっている) にし、
   Verilator は `0111` を出した。実物なら 2 つの出力が電流を流し合う所で、Verilator の答えは、実物で起きることを表していない
3. **X で選ぶ 2 択**。Icarus でも、`if (sel)` は X を「真でない」と見なして `else` を選び、`y_if` は b (`0011`) になった。
   `? :` は a と b が同じビットだけを残し、違うビットを `x` にした (`0xx1`)。**`if` で書くと、4 値のシミュレータでも X が消える**
   (X を楽観的に扱う、と言う)。X を追うなら `? :` か、`sel` を表示して確かめる

### 始めの値を乱数にする

Verilator を `--x-initial unique` で作り直し、種を変えて走らせた。`q` の始めの値 (VCD で読んだ 0 ns の値) と、
40 ns までの表示は次のとおりだった。

| 走らせ方 | 0 ns の q | 10・20・30・40 ns の q |
| --- | --- | --- |
| 既定 (乱数なし) | 0 | 1・2・3・4 |
| `+verilator+rand+reset+2 +verilator+seed+1` | 5 | 6・7・8・9 |
| `+verilator+rand+reset+2 +verilator+seed+3` | 7 | 8・9・10・11 |

- 種で数え始めが変わるので、「q が 4 になるはず」のような試験は落ちる。**2 値のシミュレータで、リセットの付け忘れを見つける方法**だ
- 乱数はテストベンチの `reg` にも入る。種 2 では `clk` の始めが 1 になり、0 ns に立ち下がりの表示が 1 行増えた。
  `sel` も種によって 0 か 1 になった (種 1 は 0、種 2 は 1)
- 両方を使い分ける。速く大量に回すのは Verilator、X と Z を見たいときや、リセットを確かめるときは Icarus

## 計器の設定

組まない題なので、計器は使わない。Verilator で走らせたリセットの無いカウンタの `q` を、既定・種 1・種 3 の 3 回ぶん、
ロジックアナライザの画面と同じ形の図 2 に重ねる。VCD の変化の時刻から作った計算の図で、実機で測った波形ではない。
4 値の X はロジックアナライザの画面に描けないので、Icarus の `xxxx` は図に無い。レーン `d` は既定、`s` は種 1、`t` は種 3 の `q` のビットだ。カーソル X1 は 10 ns の表示の時刻に置いた。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/03-simulation/logic/11-x-and-z.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 リセットの無いカウンタ (Verilator)。始めの値が 0・5・7 と違う
device: generic
window: 40ns
axis: ns
signals:
  clk: edges 0ns=0 5ns=1 10ns=0 15ns=1 20ns=0 25ns=1 30ns=0 35ns=1 40ns=0
  d0: edges 0ns=0 5ns=1 15ns=0 25ns=1 35ns=0
  d1: edges 0ns=0 15ns=1 35ns=0
  d2: edges 0ns=0 35ns=1
  d3: edges 0ns=0
  s0: edges 0ns=1 5ns=0 15ns=1 25ns=0 35ns=1
  s1: edges 0ns=0 5ns=1 25ns=0
  s2: edges 0ns=1 25ns=0
  s3: edges 0ns=0 25ns=1
  t0: edges 0ns=1 5ns=0 15ns=1 25ns=0 35ns=1
  t1: edges 0ns=1 5ns=0 25ns=1
  t2: edges 0ns=1 5ns=0
  t3: edges 0ns=0 5ns=1
buses:
  q_default: d3..d0 dec
  q_seed1: s3..s0 dec
  q_seed3: t3..t0 dec
cursors: [10ns]
```

</details>

## 見るべき値

| 見る所 | q_default | q_seed1 | q_seed3 | Icarus |
| --- | --- | --- | --- | --- |
| 0 ns (始めの値) | 0 | 5 | 7 | x |
| 10 ns (X1) | 1 | 6 | 8 | x |
| 40 ns | 4 | 9 | 11 | x |

- 3 本とも 1 クロックに 1 ずつ増えるので、波形の形だけでは間違いに見えない。始めの値だけが違う
- リセットを足せば (`if (!rst_n) q <= 4'd0;`)、どの走らせ方でも、リセットを外したあとは同じ値になる (3-8 の `dec_counter`)

## シミュレーションでの確かめ

Icarus Verilog 12.0 と Verilator 5.042 で、`sim/11-xz.v` と `sim/11-xz-tb.v` を走らせ直した。
Verilator は既定と `--x-initial unique` の 2 通りに作り、後者は種 1・2・3 で走らせた。図 2 は `+vcd` を付けて書いた VCD から読んだ。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| バスの 4 通り (Icarus) | `zzzz`・`0101`・`0011`・`0xx1` | 同じ | 合った |
| バスの 4 通り (Verilator) | `0000`・`0101`・`0011`・`0111` | 同じ | 合った |
| sel が X の 2 択 (Icarus) | `y_if=0011`・`y_q=0xx1` | 同じ | 合った |
| リセットの無いカウンタ (Icarus) | `xxxx` が 4 回 | 同じ | 合った |
| 同 (Verilator 既定) | 1・2・3・4 | 同じ (VCD で 0 ns は 0) | 合った |
| 同 (種 1・種 3) | 0 ns が 5・7、40 ns の表示が 9・11 | 同じ | 合った |
| 種 2 | 0 ns に表示が 1 行増える、sel=1 | 同じ (`0 ns  q=0110 (6)`) | 合った |
| lint (4 つの module) | 警告なし | `DECLFILENAME` だけ | 合った |

## 出典

自作。4 つの値の意味は IEEE 1364-2005 の 3.1 節 (値の集合)、Verilator の 2 値の扱いと `--x-initial`・`+verilator+rand+reset` は
Verilator のマニュアルによる。

参考: [Verilator のマニュアル](https://www.verilator.org/guide/latest/)、[Icarus Verilog のドキュメント](https://steveicarus.github.io/iverilog/)、[Three-state logic (Wikipedia 英語版)](https://en.wikipedia.org/wiki/Three-state_logic)

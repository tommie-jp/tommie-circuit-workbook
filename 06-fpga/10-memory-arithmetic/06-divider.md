---
book: fpga
chapter: 10
id: 10-6
title: 割り算
tier: 200
source: 自作
board: —
device: SIM
---

# 10-6 割り算

割り算も、掛け算 (10-4) と同じく 2 つの書き方がある。演算子 `/` と `%` を書くか、筆算と同じ手順を**1 クロックに 1 桁ずつ**進める回路を自分で書くかである。

掛け算は「足すか足さないか」を桁ごとに決めた。割り算は「**引けるか引けないか**」を桁ごとに決める。
引けるかどうかは引いてみないと分からないので、引き算の結果の符号を見て、引けなければ引く前の値に戻す。
この形を**引き戻し法** (restoring division) という。

この題では 8 ビット ÷ 8 ビット (符号なし) の 2 通りを作り、割る数が 0 でない 65 280 通りの全部で答えが同じになることを確かめる。
0 で割ったときの振る舞いも決める。

この題は PC の Verilator だけで動かす。組まない題なので、実体配線図と Analog Discovery 3 は入れない。

## 説明

200 ÷ 7 を 2 進の筆算で解く。200 は 11001000、7 は 111 である。割られる数の上の桁から 1 桁ずつ下ろし、そこまでの余りから 7 が引けるかを見る。

| 回 | 下ろした桁 | 余りを 2 倍して桁を足した t | t ≥ 7 か | 商の桁 | 新しい余り |
| --- | --- | --- | --- | --- | --- |
| 1 | 1 | 1 | いいえ | 0 | 1 |
| 2 | 1 | 3 | いいえ | 0 | 3 |
| 3 | 0 | 6 | いいえ | 0 | 6 |
| 4 | 0 | 12 | はい | 1 | 12 − 7 = 5 |
| 5 | 1 | 11 | はい | 1 | 11 − 7 = 4 |
| 6 | 0 | 8 | はい | 1 | 8 − 7 = 1 |
| 7 | 0 | 2 | いいえ | 0 | 2 |
| 8 | 0 | 4 | いいえ | 0 | 4 |

商の桁を上から並べると 00011100 = 28、最後の余りが 4 で、200 = 7 × 28 + 4 になる。

- **1 回でする事**: 余り `r` を 1 桁左へずらし、割られる数の次の桁を下に入れる (これが t)。t から割る数を引いてみて、**借り (いちばん上のビット) が出なければ**引いた値を新しい余りにし、商の桁を 1 にする。借りが出たら t をそのまま余りにし、商の桁を 0 にする
- **レジスタを使い回す**: 割られる数を `q` に入れておき、毎回 1 ビット左へずらして上の桁を `r` へ渡す。空いた下の桁に商の桁を入れる。8 回たつと、`q` は割られる数の桁が全部出て、商だけが残る
- **8 ビットなら 8 回**で終わる。割る数が大きくても小さくても回数は同じ
- **0 で割る**: 0 は何回でも引けるので、手順のまま回すと商は全部の桁が 1 (FF)、余りは割られる数になる。この題では、その値を 1 クロックで返し、印 `dz` を 1 にする。
  演算子 `/` で 0 で割った値は、Verilog では x (不定) と決まっていて、回路に頼れる値は無い
- **引き換え**: 演算子の `/` は 1 クロック分の組み合わせ回路で、引き算を 8 段つないだ大きな回路になる。引き戻し法は 8 クロックかかるかわりに、引き算 1 つで済む

## ブロック図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/plantuml/06-divider.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 8 回のあいだ、{r, q の最上位} から割る数を引いてみて、借りが無ければ引いた値を r に、q の下に 1 を入れる

rectangle "a (8 ビット)" as A #E8F0FE
rectangle "b (8 ビット)" as B #E8F0FE
rectangle "q (8 ビット)\n割られる数 → 商\n毎回 1 ビット左へ" as Q #FFF8E1
rectangle "dv (8 ビット)\n割る数" as DV #FFF8E1
rectangle "t = {r, q[7]}\nd = t − dv" as SUB #E6F4EA
rectangle "r (8 ビット)\n余り" as R #F3E5F5

A --> Q : start で取り込む
B --> DV : start で取り込む
Q --> SUB : 上の桁
DV --> SUB
SUB --> R : 引けたら d、引けなければ t
SUB --> Q : 商の桁 (借りが無ければ 1)
R --> SUB
@enduml
```

</details>

## Verilog

演算子で書く方。

```verilog
// div8_op.v  演算子 / と % で書く。8 ビット ÷ 8 ビット (符号なし)。0 で割ったときの値は決めない
module div8_op (
    input  wire [7:0] a,
    input  wire [7:0] b,
    output wire [7:0] q,
    output wire [7:0] r
);
    assign q = a / b;
    assign r = a % b;
endmodule
```

引き戻し法で書く方。`start` を 1 クロックだけ 1 にすると、a と b を取り込んで 8 クロックで計算する。

```verilog
// div8_seq.v  引き戻し法 (筆算と同じ) で 1 クロックに 1 桁ずつ。8 ビット ÷ 8 ビット (符号なし)
module div8_seq (
    input  wire       clk,
    input  wire       rst,
    input  wire       start,    // 1 クロックだけ 1 にする。そのとき a と b を取り込む
    input  wire [7:0] a,        // 割られる数
    input  wire [7:0] b,        // 割る数
    output reg  [7:0] q,        // 商。done のときに正しい
    output reg  [7:0] r,        // 余り
    output reg        busy,
    output reg        done,     // 1 クロックだけ 1
    output reg        dz        // 0 で割った (q = FF、r = a にして 1 クロックで終える)
);
    reg  [7:0] dv;              // 割る数を持っておく
    reg  [3:0] n;               // 残りの桁の数
    wire [8:0] t = {r, q[7]};             // 余りを 1 桁左へずらし、割られる数の次の桁を下ろす
    wire [8:0] d = t - {1'b0, dv};        // 引いてみる
    wire       ge = ~d[8];                // 借りが無ければ、引ける (t >= dv)

    always @(posedge clk) begin
        done <= 1'b0;
        if (rst) begin
            q <= 8'd0; r <= 8'd0; dv <= 8'd0; n <= 4'd0;
            busy <= 1'b0; dz <= 1'b0;
        end else if (start && !busy) begin
            dz <= (b == 8'd0);
            if (b == 8'd0) begin
                q <= 8'hFF; r <= a; done <= 1'b1;
            end else begin
                q <= a; r <= 8'd0; dv <= b; n <= 4'd8; busy <= 1'b1;
            end
        end else if (busy) begin
            r <= ge ? d[7:0] : t[7:0];            // 引けたら引いた残り、引けなければそのまま
            q <= {q[6:0], ge};                    // 商の桁を下から入れる (q は割られる数の桁と入れ替わる)
            n <= n - 4'd1;
            if (n == 4'd1) begin
                busy <= 1'b0;
                done <= 1'b1;
            end
        end
    end
endmodule
```

- `t` は 9 ビットにした。余りは割る数より小さい (255 以下) が、2 倍して桁を足すと 9 ビット目まで届くことがある
- 引けるかどうかは、`d` の 9 ビット目 (借り) で決める。比べる回路 (`t >= dv`) と引き算を別に置かず、引き算 1 つで両方を済ませた
- 「引き戻す」と言っても、引いた値を足して戻す回路は無い。引く前の `t` を選び直すだけである (マルチプレクサ 1 つ)
- 符号付きの割り算は扱わない。符号を外して割り、商と余りの符号を後で付ける形が多いが、余りの符号の決め方が言語や CPU で違う

## テストベンチ

200 ÷ 7 と 200 ÷ 0 を 1 回ずつ計算して波形に残す。`+full` を付けると、0〜255 ÷ 1〜255 の 65 280 通りを全部、演算子で書いた `div8_op` と突き合わせ、
どれも 8 クロックで終わることも確かめる。形は 10-4 のテストベンチと同じで、全体は `sim/06-divider-tb.v` にある。

```verilog
run(8'd200, 8'd7);       // 波形に残す 1 回
...
run(8'd200, 8'd0);       // 0 で割る
...
for (i = 0; i < 256; i = i + 1)
    for (j = 1; j < 256; j = j + 1) begin
        run(i[7:0], j[7:0]);
        if (q !== q_op || r !== r_op || dz || clocks != 8) ng = ng + 1;
    end
```

## 動かす

```bash
# WSL2 の bash
verilator --lint-only -Wall div8_op.v
verilator --lint-only -Wall div8_seq.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_div div8_op.v div8_seq.v tb_div.v
./obj_dir/Vtb_div          # 200 / 7 と 200 / 0。波形 (div.vcd) が残る
./obj_dir/Vtb_div +full    # 65 280 通りの全部
```

2 つの lint は警告 0 件で通った (Verilator 5.042)。実行した結果は次のとおり。

```text
200 / 7: seq q=28 r=4  op q=28 r=4 (start の次の立ち上がりから done まで 8 クロック)
200 / 0: q=ff r=200 dz=1 (0 クロック)
PASS: 200 / 7 と 200 / 0
```

`+full` では `PASS: 65280 通りとも / % と同じ、どれも 8 クロック` と出た。

## シミュレーションの波形

VCD を読んで、ロジックアナライザの画面と同じ形に描いた。実機で測った波形ではなく、シミュレーションの値だ。
A = 200 (C8)・B = 7 は 16 µs (マイクロ秒) から置いたまま変えないので、レーンを省いた。R は上の 5 ビット (7〜3) が常に 0 なので下の 3 ビットだけを出した。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/logic/06-divider.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 8 回で Q は C8 (200) から 1C (28) に入れ替わり R = 4 が残る
device: generic
time: 12us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0 105us=1 110us=0 115us=1 120us=0
  START: edges 0s=0 16us=1 26us=0
  BUSY: edges 0s=0 25us=1 105us=0
  DONE: edges 0s=0 105us=1 115us=0
  Q7: edges 0s=0 25us=1 45us=0 65us=1 75us=0
  Q6: edges 0s=0 25us=1 35us=0 55us=1 65us=0
  Q5: edges 0s=0 45us=1 55us=0
  Q4: edges 0s=0 35us=1 45us=0 105us=1
  Q3: edges 0s=0 25us=1 35us=0 95us=1
  Q2: edges 0s=0 85us=1
  Q1: edges 0s=0 75us=1 105us=0
  Q0: edges 0s=0 65us=1 95us=0
  R2: edges 0s=0 55us=1 85us=0 105us=1
  R1: edges 0s=0 45us=1 65us=0 95us=1 105us=0
  R0: edges 0s=0 35us=1 55us=0 65us=1 75us=0 85us=1 95us=0
buses:
  Q: Q7..Q0 hex
  R: R2..R0 dec
cursors: [70us, 110us]
```

</details>

## 見るべき値 (シミュレーションを実行して得た値)

| 立ち上がり | 起きたこと | Q (2 進) | Q | R |
| --- | --- | --- | --- | --- |
| 25 µs | a・b を取り込む。BUSY = 1 | 11001000 | C8 | 0 |
| 35 µs | 1 回目。t = 1、引けない | 10010000 | 90 | 1 |
| 45 µs | 2 回目。t = 3、引けない | 00100000 | 20 | 3 |
| 55 µs | 3 回目。t = 6、引けない | 01000000 | 40 | 6 |
| 65 µs | 4 回目。t = 12、引ける | 10000001 | 81 | 5 |
| 75 µs | 5 回目。t = 11、引ける | 00000011 | 03 | 4 |
| 85 µs | 6 回目。t = 8、引ける | 00000111 | 07 | 1 |
| 95 µs | 7 回目。t = 2、引けない | 00001110 | 0E | 2 |
| 105 µs | 8 回目。t = 4、引けない。DONE = 1、BUSY = 0 | 00011100 | 1C (28) | 4 |

- Q の上の桁は割られる数の残り、下の桁は出来た商の桁である。65 µs の 10000001 は、上の 4 桁 1000 が 200 のまだ下ろしていない桁、下の 1 が最初に立った商の桁
- 図2のカーソル X1 = 70 µs では Q = 81・R = 5 (4 回目まで)。X2 = 110 µs では DONE = 1・Q = 1C (28)・R = 4 で、200 = 7 × 28 + 4 と合う
- 200 ÷ 0 は、START の次の立ち上がりで DONE = 1・DZ = 1・Q = FF・R = 200 になった (図には入れていない)
- 演算子の `div8_op` は、A と B を置いた 16 µs に 28 と 4 を出している (クロックを待たない)

## FPGA に載せるとき

```bash
# WSL2 の bash
yosys -p "read_verilog div8_op.v; synth_gowin -top div8_op -json d.json; stat"
yosys -p "read_verilog div8_seq.v; synth_gowin -top div8_seq -json d.json; stat"
```

| 回路 | yosys 0.33 (`/usr/bin/yosys`) | yosys 0.70+16 (OSS CAD Suite) |
| --- | --- | --- |
| `div8_op` (`/` と `%`) | ALU 304、LUT 1 255、MUX2_LUT 1 014 | ALU 92、LUT 51、MUX2_LUT 13 |
| `div8_seq` (引き戻し法) | DFF 31、ALU 13、LUT 64、MUX2_LUT 25 | DFF 31、ALU 13、LUT 83、MUX2_LUT 53 |

- 割り算には、掛け算の MULT9X9 のような専用の部品が無い。どちらの版でも、`/` は ALU (加算器の部品) を並べた回路になった
- 0.33 の `/` は 2 千を超える部品になった。`/` と `%` を別々の回路にしたうえ、桁ごとの引き算を全部並べたからと見られる (中は追っていない)。0.70+16 では ALU 92 個にまとまった
- 引き戻し法は、ALU 13 個 (9 ビットの引き算と 4 ビットの数え) でどちらの版も同じ。DFF 31 個は q 8・r 8・dv 8・n 4・busy・done・dz
- **0.70+16 では、`div8_seq` の LUT が `div8_op` より多くなった。** 1 回の割り算に 8 クロックかけて、回路が小さくなるとは限らない。
  速さの要らない所に順序回路を使う、という選び方は、道具の版と合わせて合成の報告で確かめる
- 数は合成の結果である。実機で動かしたものではない

## シミュレーションでの確かめ

Verilator 5.042・Yosys 0.33・Yosys 0.70+16 で、`sim/06-divider-op.v` (`div8_op`)・`sim/06-divider-seq.v` (`div8_seq`)・`sim/06-divider-tb.v` (`tb_div`) を走らせた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`、2 つの回路) | 警告 0 件 | 0 件 | 合った |
| 200 ÷ 7 | q = 28、r = 4、8 クロック | 同じ | 合った |
| 200 ÷ 0 | q = FF、r = 200、dz = 1 | 同じ | 合った |
| `+full` | 65 280 通りとも同じ、どれも 8 クロック | 同じ、PASS | 合った |
| 25〜105 µs の Q と R | C8/0、90/1、20/3、40/6、81/5、03/4、07/1、0E/2、1C/4 | VCD と同じ。上の筆算の表とも同じ | 合った |
| 合成 (0.33 / 0.70+16) | 上の表 | 同じ | 合った |

実機は無いので、実機で出る数は確かめていない。

## 出典

自作。引き戻し法の割り算は、ディジタル回路の教科書にある定番の作り方である。0 で割った値が x になることは、Verilog の言語の決まり (IEEE 1364-2005 の 5.1.5) による。

参考: [Division algorithm (Wikipedia)](https://en.wikipedia.org/wiki/Division_algorithm)、[除算 (Wikipedia)](https://ja.wikipedia.org/wiki/除算)、[Yosys のドキュメント](https://yosyshq.readthedocs.io/projects/yosys/en/latest/)

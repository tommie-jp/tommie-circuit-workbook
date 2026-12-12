---
book: fpga
chapter: 10
id: 10-11
title: CORDIC
tier: 200
source: 自作
board: —
device: SIM
---

# 10-11 CORDIC

**CORDIC** (コーディック) は、掛け算を使わずに、**ずらしと足し算だけ**で cos・sin などを計算する方法である。
点 (x, y) を少しずつ回して、目的の角度まで持っていく。回す角度を「tan が 2 の累乗の逆数 (1・1/2・1/4・…) になる角度」に限ると、
回転の掛け算が右へのずらしで済む。乗算器の無い小さな CPU や電卓で使われてきた。

この題では、1 クロックに 1 段ずつ 14 段回して、角度 (ラジアン) から cos と sin を出す回路を書く。30° で段ごとの値を追い、
−90°〜+90° の 361 通りで実数の `$cos`・`$sin` と突き合わせる。

この題は PC の Verilator だけで動かす。組まない題なので、実体配線図と Analog Discovery 3 は入れない。

## 説明

- **回転の式**: 点 (x, y) を角度 θ (シータ) 回すと、x' = cos θ × (x − y tan θ)、y' = cos θ × (y + x tan θ)。
  tan θ = 2<sup>−i</sup> の角度 θ<sub>i</sub> = atan(2<sup>−i</sup>) (45°・26.57°・14.04°・…) だけを使えば、y tan θ は y を i ビット右へずらすだけになる
- **向きだけを選ぶ**: 段 i では θ<sub>i</sub> を必ず回し、向き (反時計回りか時計回りか) だけを選ぶ。まだ回し足りない角度 z が 0 以上なら反時計回り、負なら時計回り。
  回したぶんを z から引く (時計回りなら足す) と、z は 0 に近づいていく
- **伸びを前もって割っておく**: 式の cos θ を省いたので、1 段ごとに長さが 1/cos θ<sub>i</sub> 倍に伸びる。14 段の伸びは合わせて 1.6468 倍で、向きによらない定数である。
  そこで、始めの点を (1, 0) ではなく (0.60725, 0) にしておく (0.60725 = 1 ÷ 1.6468)。回し終わると、x が cos、y が sin になる
- **数の形**: 角度は Q2.14 (16 384 で 1 rad (ラジアン)。10-5 の固定小数点)、x・y は Q1.14 (16 384 で 1.0)。始めの x は 0.60725 × 16 384 = 9 949。
  角度の範囲は ±π/2 (±25 736)。atan の表も Q2.14 で 12 868・7 596・4 014・2 037・1 023・512・…・2 (i = 0〜13)
- **精度**: 1 段で、角度は θ<sub>i</sub> まで細かく合わせられ、14 段目の θ<sub>13</sub> は約 0.007°。ずらしで落ちる端数が積もるので、最後の数 LSB は合わない (下の確かめ)

## ブロック図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/plantuml/11-cordic.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 段 i ごとに z の符号で向きを決め、x・y を i ビットずらして足し引きし、z から atan(2^-i) を引く

rectangle "angle\n(Q2.14)" as A #E8F0FE
rectangle "z\n残りの角度" as Z #FFF8E1
rectangle "x, y\n始めは (9949, 0)" as XY #FFF8E1
rectangle "atan(2^-i) の表\n14 語" as T #E6F4EA
rectangle "x ∓ (y >>> i)\ny ± (x >>> i)" as ROT #E6F4EA
rectangle "cos_o, sin_o\n(Q1.14)" as OUT #F3E5F5

A --> Z : start で取り込む
Z --> ROT : 符号 (向き)
XY --> ROT
ROT --> XY
T --> Z
XY --> OUT : 14 段目
@enduml
```

</details>

## Verilog

```verilog
// cordic.v  CORDIC の回転で cos と sin を出す。1 クロックに 1 段、14 段。
//   角度 angle はラジアンの Q2.14 (16384 = 1.0 rad)、範囲は −π/2〜+π/2 (−25736〜+25736)
//   出力 cos・sin は Q1.14 (16384 = 1.0)
module cordic (
    input  wire               clk,
    input  wire               rst,
    input  wire               start,     // 1 クロックだけ 1。そのとき angle を取り込む
    input  wire signed [15:0] angle,
    output reg  signed [15:0] cos_o,     // done のときに正しい
    output reg  signed [15:0] sin_o,
    output reg                busy,
    output reg                done,
    output wire               dir,       // いまの段で回す向き (1 = 時計回り。z が負)
    output reg         [3:0]  i          // いまの段の番号
);
    localparam signed [16:0] K = 17'sd9949;   // 1 / (14 段の伸び 1.6468) = 0.60725 を前もって掛けておく

    // atan(2^-i) を Q2.14 で
    function signed [16:0] atan_t(input [3:0] k);
        case (k)
            4'd0: atan_t = 17'sd12868;  4'd1: atan_t = 17'sd7596;  4'd2:  atan_t = 17'sd4014;
            4'd3: atan_t = 17'sd2037;   4'd4: atan_t = 17'sd1023;  4'd5:  atan_t = 17'sd512;
            4'd6: atan_t = 17'sd256;    4'd7: atan_t = 17'sd128;   4'd8:  atan_t = 17'sd64;
            4'd9: atan_t = 17'sd32;     4'd10: atan_t = 17'sd16;   4'd11: atan_t = 17'sd8;
            4'd12: atan_t = 17'sd4;     default: atan_t = 17'sd2;
        endcase
    endfunction

    reg signed [16:0] x, y, z;         // 1 ビット多く持ち、途中のあふれを防ぐ
    assign dir = z[16];
    wire signed [16:0] xs = x >>> i;   // 2^-i を掛ける = i ビット右へずらす
    wire signed [16:0] ys = y >>> i;
    wire signed [16:0] xn = dir ? x + ys : x - ys;            // z ≥ 0 なら反時計回り、z < 0 なら時計回りに回す
    wire signed [16:0] yn = dir ? y - xs : y + xs;
    wire signed [16:0] zn = dir ? z + atan_t(i) : z - atan_t(i);  // 回した角度を z から引いて、残りの角度にする

    always @(posedge clk) begin
        done <= 1'b0;
        if (rst) begin
            x <= 17'sd0; y <= 17'sd0; z <= 17'sd0; i <= 4'd0;
            busy <= 1'b0; cos_o <= 16'sd0; sin_o <= 16'sd0;
        end else if (start && !busy) begin
            x <= K; y <= 17'sd0; z <= {angle[15], angle}; i <= 4'd0; busy <= 1'b1;
        end else if (busy) begin
            x <= xn;  y <= yn;  z <= zn;
            i <= i + 4'd1;
            if (i == 4'd13) begin                  // 14 段目を回し終えた値を出す
                busy  <= 1'b0;
                done  <= 1'b1;
                cos_o <= xn[15:0];
                sin_o <= yn[15:0];
            end
        end
    end
endmodule
```

- `x`・`y`・`z` は 17 ビットにした。z は、+π/2 (25 736) から始めて最初の段で 45° (12 868) を足す向きに振れると 16 ビットの範囲 (32 767) を超え得るため。x・y は 1 ビット余る
- `>>>` は符号を残すずらし (10-5)。y が負のとき `>>` では正の大きな数になる
- 掛け算は始めの定数 K を入れる所にも無い。回路は加算器 3 つ (x・y・z) と、i ビットずらす切り替え (バレルシフタ) 2 つと、14 語の表である
- 1 段 1 クロックの順序回路にした (10-4 の掛け算と同じ形)。14 段を組み合わせ回路で並べれば 1 クロックで出るが、加算器が 42 個になる

## テストベンチ

30° (0.5236 rad → 8 579) を 1 回計算し、段ごとの x・y・z を出して波形に残す。続けて −90°〜+90° を 0.5° 刻みで 361 通り計算し、
`$cos`・`$sin` (実数) の値を Q1.14 に丸めた数との差の最大を出す。全体は `sim/11-cordic-tb.v` にある。

```verilog
a = $itor(k) * 0.5 * 3.14159265358979 / 180.0;      // 0.5° 刻み
ia = $rtoi(a * 16384.0 + (a >= 0 ? 0.5 : -0.5));
run(ia[15:0]);
a = $itor(angle) / 16384.0;                          // 丸めた角度で比べる
ci = {{16{c[15]}}, c}; si = {{16{s[15]}}, s};   // 符号を伸ばして 32 ビットに
e = ci - $rtoi($cos(a) * 16384.0 + 0.5); ...
```

## 動かす

```bash
# WSL2 の bash
verilator --lint-only -Wall cordic.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_cordic cordic.v tb_cordic.v
./obj_dir/Vtb_cordic
```

lint は警告 0 件で通った (Verilator 5.042)。実行した結果は次のとおり。

```text
段  0  向き +  x=  9949 y=     0 z=  8579
段  1  向き -  x=  9949 y=  9949 z= -4289
段  2  向き +  x= 14923 y=  4975 z=  3307
段  3  向き -  x= 13680 y=  8705 z=  -707
段  4  向き +  x= 14768 y=  6995 z=  1330
段  5  向き +  x= 14331 y=  7918 z=   307
段  6  向き -  x= 14084 y=  8365 z=  -205
段  7  向き +  x= 14214 y=  8145 z=    51
段  8  向き -  x= 14151 y=  8256 z=   -77
段  9  向き -  x= 14183 y=  8201 z=   -13
段 10  向き +  x= 14199 y=  8174 z=    19
段 11  向き +  x= 14192 y=  8187 z=     3
段 12  向き -  x= 14189 y=  8193 z=    -5
段 13  向き -  x= 14191 y=  8190 z=    -1
30 度: cos=14191 (0.86615) sin=8189 (0.49982)、start の次の立ち上がりから done まで 14 クロック
-90〜+90 度を 0.5 度刻みで 361 通り: 誤差の最大 7 LSB (-49.5 度のとき)
```

各行は、その段を回す前の値と、その段で回す向き (+ が反時計回り) である。

## シミュレーションの波形

VCD を読んで、ロジックアナライザの画面と同じ形に描いた。実機で測った波形ではなく、シミュレーションの値だ。
x・y・z は 17 ビットあって画面に収まらないので、段の番号 I と向き DIR だけを出した (値は上の表)。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/logic/11-cordic.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 14 段のあいだ DIR が z の符号で切り替わり 165 us に DONE
device: generic
window: 170us
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0 105us=1 110us=0 115us=1 120us=0 125us=1 130us=0 135us=1 140us=0 145us=1 150us=0 155us=1 160us=0 165us=1 170us=0
  START: edges 0s=0 16us=1 26us=0
  BUSY: edges 0s=0 25us=1 165us=0
  DONE: edges 0s=0 165us=1
  DIR: edges 0s=0 35us=1 45us=0 55us=1 65us=0 85us=1 95us=0 105us=1 125us=0 145us=1 165us=0
  I3: edges 0s=0 105us=1
  I2: edges 0s=0 65us=1 105us=0 145us=1
  I1: edges 0s=0 45us=1 65us=0 85us=1 105us=0 125us=1 145us=0 165us=1
  I0: edges 0s=0 35us=1 45us=0 55us=1 65us=0 75us=1 85us=0 95us=1 105us=0 115us=1 125us=0 135us=1 145us=0 155us=1 165us=0
buses:
  I: I3..I0 dec
cursors: [50us, 168us]
```

</details>

## 見るべき値 (シミュレーションを実行して得た値)

| 項目 | 値 | 正しい値 (実数) |
| --- | --- | --- |
| 30° の cos | 14 191 (0.86615) | 14 189 (0.86603) |
| 30° の sin | 8 189 (0.49982) | 8 192 (0.50000) |
| 30° の向きの並び (段 0〜13) | + − + − + + − + − − + + − − | — |
| start の次から done まで | 14 クロック | — |
| −90°〜+90° (361 通り) の誤差の最大 | 7 LSB (−49.5° のとき) | — |

- 正しい値は、角度を Q2.14 に丸めた 8 579 (30.0013°) の cos・sin。30° ちょうどではない
- z は 8 579 → −4 289 → 3 307 → −707 → … → −1 と、符号を変えながら 0 に近づく。図2の DIR はこの符号である (段 1・3・6・8・9・12・13 で 1)
- 誤差の 7 LSB は 0.00043 で、x・y の 14 ビットの細かさ (0.00006) より大きい。各段のずらしで捨てる端数が積もった分である。減らすなら、x・y を中で 2〜3 ビット長く持つ
- 図2のカーソル X1 = 50 µs は段 2 (I = 2、DIR = 0)、X2 = 168 µs は終わった後 (DONE = 1、I = 14)

## FPGA に載せるとき

```bash
# WSL2 の bash
yosys -p "read_verilog cordic.v; synth_gowin -top cordic -json c.json; stat"
```

| 部品 | yosys 0.33 (`/usr/bin/yosys`) | yosys 0.70+16 (OSS CAD Suite) |
| --- | --- | --- |
| ALU | 106 | 106 |
| DFF | 103 | 103 |
| LUT (LUT1〜LUT4) | 312 | 257 |
| MUX2_LUT | 163 | 82 |
| 乗算器 (MULT9X9 など) | 0 | 0 |

- 乗算器は使っていない。ALU 106 個は、17 ビットの加算器 3 つ (x・y・z) と、出力・数えの分
- DFF 103 個の大半は x・y・z の 51 個と cos_o・sin_o の 32 個
- LUT の多くは、i ビットずらす切り替え (17 ビット × 14 通り) である
- 数は合成の結果である。実機で動かしたものではない

## シミュレーションでの確かめ

Verilator 5.042・Yosys 0.33・Yosys 0.70+16 で、`sim/11-cordic.v` (`cordic`) と `sim/11-cordic-tb.v` (`tb_cordic`) を走らせた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`) | 警告 0 件 | 0 件 | 合った |
| 30° の段ごとの x・y・z と向き | 上の表 | 同じ | 合った |
| 30° の cos・sin | 14 191・8 189、14 クロック | 同じ | 合った |
| 361 通りの誤差の最大 | 7 LSB (−49.5°) | 同じ | 合った |
| 図2の DIR と I | 上の表の向き | VCD と同じ | 合った |
| 合成 (0.33 / 0.70+16) | 上の表 | 同じ | 合った |

atan の表・K = 9 949・1.6468 は Python の `math` で計算した値で、正しい値の列 (14 189・8 192) も同じ。実機は無いので、実機で出る数は確かめていない。

## 出典

自作。CORDIC は J. E. Volder が 1959 年に発表した方法で、回転モードで cos・sin を出す形は広く知られている。

参考: [CORDIC (Wikipedia)](https://en.wikipedia.org/wiki/CORDIC)

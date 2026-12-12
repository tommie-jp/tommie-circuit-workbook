---
book: fpga
chapter: 10
id: 10-5
title: 固定小数点
tier: 200
source: 自作
board: —
device: SIM
---

# 10-5 固定小数点

FPGA の回路は整数しか扱わない。1.5 や −2.25 のような小数を計算したいときは、**整数を決まった数で割った値**と約束して扱う。
これを**固定小数点**という。小数点の位置 (何ビット目より下を小数と見るか) を、設計する人が決めて固定する。

この題では、8 ビットのうち下 4 ビットを小数にした数 (Q4.4) の掛け算を作る。
掛けたあとの**ずらし**・**丸め**・**あふれ**の 3 つを回路に書き、65 536 通りの全部で誤差を数える。

この題は PC の Verilator だけで動かす。組まない題なので、実体配線図と Analog Discovery 3 は入れない。

## 説明

- **Q 形式**: Q4.4 は「整数 4 ビット (符号を含む)・小数 4 ビット」。8 ビットの 2 の補数 (1-11) を **16 で割った値**と読む。
  1 LSB (いちばん下のビット) は 1/16 = 0.0625 で、表せる範囲は −8.0〜+7.9375 である
- 同じ 8 ビットでも、Q8.0 (ふつうの整数) なら −128〜127、Q1.7 なら −1.0〜0.9921875。**範囲と細かさの取り合い**で、ビットを足さない限り両方は得られない

| 値 | Q4.4 の整数 | 16 進 | 読み直した値 | ずれ |
| --- | --- | --- | --- | --- |
| 1.5 | 24 | 18 | 1.5 | 0 |
| −2.25 | −36 | DC | −2.25 | 0 |
| 0.1 | 1.6 → 2 | 02 | 0.125 | +0.025 |
| π (パイ) ≈ 3.14159 | 50.27 → 50 | 32 | 3.125 | −0.0166 |
| 10 | 160 | (8 ビットに入らない) | — | — |

0.1 や π は 1/16 の倍数ではないので、**入れた時点でずれる**。2 進の固定小数点で正しく表せるのは、2 の累乗の分母の数だけである。

- **足し算**: 小数点の位置が同じなら、整数の `+` のままでよい (Q4.4 + Q4.4 = Q4.4)。位置が違えば、先にずらしてそろえる
- **掛け算**: 整数どうしを掛けると、小数のビットも足し算になる。Q4.4 × Q4.4 は 16 ビットの Q8.8 になる (16 × 16 = 256 で割った値)。
  Q4.4 に戻すには、**右へ 4 ビットずらす** (16 で割る)
- **丸め**: ずらすと下の 4 ビットが落ちる。そのまま落とすと**切り捨て**で、誤差は −1 LSB〜0 (いつも小さい側に偏る)。
  落とす前に 0.5 LSB (Q8.8 で 8 = 2^3) を足すと**四捨五入**になり、誤差は −0.5〜+0.5 LSB に収まる
- **あふれ**: 戻した値が 8 ビットに入らないとき、上のビットを捨てると符号が反転し、4.0 × 2.5 が負の数になる。
  そうさせないために、表せる最大 (7F) か最小 (80) に**張り付ける** (飽和)。張り付けたときは `sat` を 1 にして知らせる
- **符号付きのずらし**: 負の数を右へずらすときは、上に符号のビットを詰める `>>>` を使う。`>>` だと 0 が詰まって正の数になる。
  `>>>` が符号を詰めるのは、値が `signed` で宣言されているときだけ (1-11)

## ブロック図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/plantuml/05-fixed-point.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 8 ビット × 8 ビットを 16 ビットで掛け、0.5 LSB を足してから 4 ビット右へずらし、8 ビットに張り付ける

rectangle "a (Q4.4)\n8 ビット" as A #E8F0FE
rectangle "b (Q4.4)\n8 ビット" as B #E8F0FE
rectangle "full = a × b\n16 ビット (Q8.8)" as M #FFF8E1
rectangle "+ HALF (8)\n>>> 4" as R #FFF8E1
rectangle "比べて張り付ける\n7F か 80" as S #E6F4EA
rectangle "p (Q4.4)\n8 ビット" as P #F3E5F5
rectangle "sat" as SAT #F3E5F5

A --> M
B --> M
M --> R
R --> S
S --> P
S --> SAT
@enduml
```

</details>

## Verilog

```verilog
// qmul.v  符号付きの固定小数点の掛け算。W ビットのうち下の F ビットが小数 (Q(W-F).F)
//   ROUND = 1: 四捨五入 (半分は大きい側へ)。ROUND = 0: 切り捨て (小さい側へ)
//   収まらない積は、表せる最大か最小に張り付ける (sat が 1)
module qmul #(
    parameter W     = 8,
    parameter F     = 4,
    parameter ROUND = 1
) (
    input  wire signed [W-1:0] a,
    input  wire signed [W-1:0] b,
    output wire signed [W-1:0] p,
    output wire                sat
);
    localparam signed [2*W-1:0] ONE  = 1;
    localparam signed [2*W-1:0] HALF = ROUND ? (ONE <<< (F - 1)) : 0;   // 0.5 LSB (積の小数は 2F ビット)
    localparam signed [2*W-1:0] MAXV = (ONE <<< (W - 1)) - ONE;          // W ビットの最大
    localparam signed [2*W-1:0] MINV = -(ONE <<< (W - 1));               // W ビットの最小

    wire signed [2*W-1:0] full = a * b;                // 積は 2W ビット。小数は 2F ビット
    wire signed [2*W-1:0] r    = (full + HALF) >>> F;  // 小数を F ビットに戻す

    assign sat = (r > MAXV) || (r < MINV);
    assign p   = (r > MAXV) ? MAXV[W-1:0] :
                 (r < MINV) ? MINV[W-1:0] : r[W-1:0];
endmodule
```

- `W` と `F` を変えれば、同じ回路で Q8.8 (`W` = 16、`F` = 8) なども作れる (1-12 の `parameter`)
- `full` を 2W ビットにしたので、−8.0 × −8.0 = 64.0 (Q8.8 で 4000) もあふれずに入る。張り付けるかどうかは、ずらした `r` を 8 ビットの範囲と比べて決める
- `a` `b` `full` `r` を全部 `signed` にした。1 つでも `signed` でないと、式全体が符号なしで計算される (1-11)
- 入力も出力も組み合わせ回路で、クロックは無い

## テストベンチ

5 通りを 10 µs (マイクロ秒) ずつ置いて波形に残す。続けて Q4.4 の 256 × 256 = 65 536 通りの全部で、
四捨五入 (`ROUND` = 1) と切り捨て (`ROUND` = 0) の 2 つの回路の誤差を、`real` で計算した正しい積と比べる。
Q8.8 (`W` = 16) は −8〜+8 の乱数で 100 万通りを試す。全体は `sim/05-fixed-point-tb.v` にある。中心は次の所である。

```verilog
// 1 通りを置いて、値を 10 進で出す (Q4.4 は 16 で割ると値になる)
task show(input signed [7:0] ta, input signed [7:0] tb);
    begin
        a = ta; b = tb; #10;
        $display("%8.4f x %8.4f = %8.4f (切り捨て %8.4f) p=%h sat=%0d  正しい積 %8.4f",
                 $itor(a) / 16.0, $itor(b) / 16.0, $itor(p) / 16.0, $itor(pt) / 16.0,
                 p, sat, $itor(a) * $itor(b) / 256.0);
    end
endtask
...
show(8'sh18, 8'shDC);   //  1.5    × −2.25
show(8'sh02, 8'sh50);   //  0.125  ×  5.0  (0.1 は 0.125 になる)
show(8'sh32, 8'sh20);   //  3.125  ×  2.0  (π は 3.125 になる)
show(8'sh13, 8'sh13);   //  1.1875 × 1.1875 (四捨五入と切り捨てで違う)
show(8'sh40, 8'sh28);   //  4.0    ×  2.5  (10 は表せない)
...
// 全部の組で、四捨五入しても収まらない積は張り付いているか、収まる積は誤差が ±0.5 LSB の中か
exact = $itor(i) * $itor(j) / 16.0;           // 正しい積 (LSB の数)
if (exact >= 127.5 || exact < -128.5) begin   // 四捨五入しても収まらない
    nsat = nsat + 1;
    if (!sat || p !== (exact > 0.0 ? 8'sd127 : -8'sd128)) ng = ng + 1;
end else begin
    er = $itor(p) - exact;
    ...
```

## 動かす

```bash
# WSL2 の bash
verilator --lint-only -Wall qmul.v
verilator --lint-only -Wall -GW=16 -GF=8 qmul.v
verilator --lint-only -Wall -GROUND=0 qmul.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_qmul qmul.v tb_qmul.v
./obj_dir/Vtb_qmul
```

3 つの lint は警告 0 件で通った (Verilator 5.042)。実行した結果は次のとおり。

```text
  1.5000 x  -2.2500 =  -3.3750 (切り捨て  -3.3750) p=ca sat=0  正しい積  -3.3750
  0.1250 x   5.0000 =   0.6250 (切り捨て   0.6250) p=0a sat=0  正しい積   0.6250
  3.1250 x   2.0000 =   6.2500 (切り捨て   6.2500) p=64 sat=0  正しい積   6.2500
  1.1875 x   1.1875 =   1.4375 (切り捨て   1.3750) p=17 sat=0  正しい積   1.4102
  4.0000 x   2.5000 =   7.9375 (切り捨て   7.9375) p=7f sat=1  正しい積  10.0000
Q4.4 全 65536 通り: 張り付き 40319 通り、四捨五入の誤差 -0.4375..0.5000 LSB、切り捨て -0.9375..0.0000 LSB
Q8.8 乱数 1000000 通り (-8..+8): 四捨五入の誤差 -0.4961..0.5000 LSB
PASS
```

## シミュレーションの波形

VCD を読んで、ロジックアナライザの画面と同じ形に描いた。実機で測った波形ではなく、シミュレーションの値だ。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/logic/05-fixed-point.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 4.0 × 2.5 = 10 は入らず P = 7F に張り付き SAT = 1
device: generic
time: 5us/div
signals:
  A7: edges 0s=0
  A6: edges 0s=0 40us=1
  A5: edges 0s=0 20us=1 30us=0
  A4: edges 0s=1 10us=0 20us=1 40us=0
  A3: edges 0s=1 10us=0
  A2: edges 0s=0
  A1: edges 0s=0 10us=1 40us=0
  A0: edges 0s=0 30us=1 40us=0
  B7: edges 0s=1 10us=0
  B6: edges 0s=1 20us=0
  B5: edges 0s=0 20us=1 30us=0 40us=1
  B4: edges 0s=1 20us=0 30us=1 40us=0
  B3: edges 0s=1 10us=0 40us=1
  B2: edges 0s=1 10us=0
  B1: edges 0s=0 30us=1 40us=0
  B0: edges 0s=0 30us=1 40us=0
  P7: edges 0s=1 10us=0
  P6: edges 0s=1 10us=0 20us=1 30us=0 40us=1
  P5: edges 0s=0 20us=1 30us=0 40us=1
  P4: edges 0s=0 30us=1
  P3: edges 0s=1 20us=0 40us=1
  P2: edges 0s=0 20us=1
  P1: edges 0s=1 20us=0 30us=1
  P0: edges 0s=0 30us=1
  SAT: edges 0s=0 40us=1
buses:
  A: A7..A0 hex
  B: B7..B0 hex
  P: P7..P0 hex
cursors: [35us, 45us]
```

</details>

## 見るべき値 (シミュレーションを実行して得た値)

| 時刻 | A | B | P (四捨五入) | 値 | 切り捨てなら | 正しい積 | SAT |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 0〜10 µs | 18 (1.5) | DC (−2.25) | CA | −3.375 | 同じ | −3.375 | 0 |
| 10〜20 µs | 02 (0.125) | 50 (5.0) | 0A | 0.625 | 同じ | 0.625 | 0 |
| 20〜30 µs | 32 (3.125) | 20 (2.0) | 64 | 6.25 | 同じ | 6.25 | 0 |
| 30〜40 µs | 13 (1.1875) | 13 (1.1875) | 17 | 1.4375 | 16 (1.375) | 1.41015625 | 0 |
| 40〜50 µs | 40 (4.0) | 28 (2.5) | 7F | 7.9375 | 7F | 10 | 1 |

- 図2のカーソル X1 = 35 µs では P = 17。Q8.8 の積は 0169 (361 ÷ 256 = 1.41015625) で、4 ビット落とすと 22.5625 LSB になる。
  四捨五入で 23 (17)、切り捨てなら 22 (16)。四捨五入の誤差は +0.4375 LSB、切り捨ては −0.5625 LSB
- X2 = 45 µs では P = 7F・SAT = 1。上のビットを捨てていたら 10 × 16 = 160 = A0 で、−6.0 と読めてしまう
- 10〜20 µs の 0.125 × 5.0 = 0.625 は計算としては正しい。ずれたのは 0.1 を 0.125 で入れた所で、**入れたときの誤差が積で 5 倍になった** (0.5 のはずが 0.625)
- 65 536 通りのうち 40 319 通りが張り付いた。Q4.4 どうしの積は −64〜+64 になり得るのに、Q4.4 は ±8 までしか持てない。
  掛け算の後も同じ形式で持つなら、入れる値の範囲を小さく決めておくか、整数のビットを増やす
- 張り付かなかった組の誤差は、四捨五入で −0.4375〜+0.5 LSB、切り捨てで −0.9375〜0 LSB。
  切り捨ての誤差の真ん中は −0.5 LSB で、掛け算を何段も重ねると、この偏りが積もる

## FPGA に載せるとき

```bash
# WSL2 の bash
yosys -p "read_verilog qmul.v; chparam -set W 8 -set F 4 qmul; synth_gowin -top qmul -json q.json; stat"
```

| 回路 | yosys 0.33 (`/usr/bin/yosys`) | yosys 0.70+16 (OSS CAD Suite) |
| --- | --- | --- |
| Q4.4 (`W` = 8) | ALU 33、LUT 369、MUX2_LUT 227 | **MULT9X9 1 個**、ALU 29、LUT 9 |
| Q8.8 (`W` = 16) | ALU 65、LUT 2 206、MUX2_LUT 1 682 | **MULT18X18 1 個**、ALU 57、LUT 22、MUX2_LUT 3 |

- 新しい版では、掛け算は乗算器の部品 1 個になった (10-4 と同じ)。**残った ALU は、0.5 LSB を足す加算と、張り付けるかを決める 2 つの比べ**である
- 丸めと張り付けの回路は、ビット数に比例して増える。精度を上げるために `W` を倍にすると、乗算器も大きい部品 (MULT18X18) に変わった
- 数は合成の結果である。実機で動かしたものではない

## シミュレーションでの確かめ

Verilator 5.042・Yosys 0.33・Yosys 0.70+16 で、`sim/05-fixed-point.v` (`qmul`) と `sim/05-fixed-point-tb.v` (`tb_qmul`) を走らせた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`。既定・`W` = 16・`ROUND` = 0 の 3 通り) | 警告 0 件 | 0 件 | 合った |
| 5 通りの P と SAT | CA・0A・64・17・7F、SAT は最後だけ 1 | 同じ | 合った |
| 30〜40 µs の切り捨て | 16 | 16 | 合った |
| Q4.4 の 65 536 通り | 張り付き 40 319、四捨五入 −0.4375〜+0.5 LSB、切り捨て −0.9375〜0 LSB | 同じ、PASS | 合った |
| Q8.8 の乱数 100 万通り | −0.4961〜+0.5 LSB | 同じ | 合った |
| 図2の変わり目 | 0・10・20・30・40 µs | VCD と同じ (`--until 49.9` で取り出した) | 合った |
| 合成 (0.33 / 0.70+16) | 上の表 | 同じ | 合った |

正しい積は `real` (倍精度の浮動小数点) で計算した。Q4.4 と Q8.8 の積はどれも 2^−16 の倍数で、倍精度で誤差なく表せる。
実機は無いので、実機で出る数は確かめていない。

## 出典

自作。Q 形式の書き方 (Q4.4 など) は、ディジタル信号処理で広く使われる呼び方である。

参考: [固定小数点数 (Wikipedia)](https://ja.wikipedia.org/wiki/固定小数点数)、[Q (number format) (Wikipedia)](https://en.wikipedia.org/wiki/Q_(number_format))

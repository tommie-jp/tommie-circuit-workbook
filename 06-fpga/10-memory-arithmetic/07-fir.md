---
book: fpga
chapter: 10
id: 10-7
title: FIR フィルタ
tier: 200
source: 自作
board: BB
device: FPGA
---

# 10-7 FIR フィルタ

**FIR フィルタ** (有限インパルス応答のフィルタ) は、今の標本と少し前の標本に**決まった重みを掛けて足す**だけの計算である。
重み (係数) の選び方で、遅い変化を通して速い変化を消す (低域通過) フィルタにも、その逆にもなる。
アナログの RC のフィルタ (回路の教科書の 1-5) を、数の列の上で行う物と考えてよい。

この題で書くのは、係数が 1・4・6・4・1 の 5 タップの **低域通過フィルタ (LPF、ローパスフィルタ)** である。
直流と遅い変化はそのまま通し、標本化の周波数 f<sub>s</sub> の半分に近い速い変化ほど小さくする。
f<sub>s</sub> = 40 kHz で動かすと、利得が −3 dB に下がるのは約 5 kHz、f<sub>s</sub> ÷ 2 = 20 kHz で 0 になる。
なぜ 1・4・6・4・1 で低域通過になるかは、説明の「なぜ低域通過になるか」に書く。

前半は PC の Verilator で回路を確かめる。
インパルス (1 標本だけの値) を入れると係数がそのまま出てくること、ステップの立ち上がりがなだらかになること、
一番速い振動 (255 と 0 の交互) が消えることを波形で確かめ、乱数 10 000 標本で参照のモデルと突き合わせる。

後半は Tang Nano 20K に載せる。A/D 変換器 MCP3008 で読んだ電圧を `fir5` に通し、R-2R の抵抗網で電圧に戻して、
Analog Discovery 3 (AD3) の Network Analyzer で利得の周波数特性 (横軸が周波数、縦軸が利得) を描く。
`fir5` は乗算器を使わない (ALU 22・DFF 48) ので、Tang Nano 9K にも収まる。9K で組むときは、後半の「Tang Nano 9K で組むとき」を開く (8-2)。
**実機ではまだ組んでいない。** 図の数は計算と、ADC の模型をつないだシミュレーションの値である。

## 説明

出力 y は、今の標本 x<sub>0</sub> から 4 標本前の x<sub>4</sub> までの重み付きの和である。

y = (1·x<sub>0</sub> + 4·x<sub>1</sub> + 6·x<sub>2</sub> + 4·x<sub>3</sub> + 1·x<sub>4</sub>) ÷ 16

- **タップ**: 掛けて足す標本の数。この題は 5 タップで、5 つの標本をレジスタの列 (遅延の列) に並べておく。毎クロック 1 つずつ奥へ送る (2-6 のシフトレジスタと同じ形)
- **係数の合計で割る**: 係数の合計は 16。16 で割ると、一定の入力 (直流) はそのまま出る (160 を入れ続ければ 160)。16 は 2 の累乗なので、割り算は 4 ビットのずらしで済む (10-6 の割り算の回路は要らない)
- **係数の掛け算もずらしと足し算**: 4x は 2 ビット左へずらすだけ、6x は 4x + 2x。定数の掛け算は乗算器を使わずに書ける
- **インパルス応答**: 1 標本だけ 160 を入れ、あとは 0 を入れると、出力は 160 × (1, 4, 6, 4, 1) ÷ 16 = 10, 40, 60, 40, 10 と係数の形になって、5 標本で 0 に戻る。
  応答が有限の長さで終わるので「有限インパルス応答」と呼ぶ
- **周波数の特性**: この係数は (1 + z<sup>−1</sup>)<sup>4</sup> を広げた二項係数で、通す割合 (利得) は |H| = cos<sup>4</sup>(π f ÷ f<sub>s</sub>) になる (f<sub>s</sub> は標本化の周波数)

| 入力の周波数 | 0 (直流) | f<sub>s</sub> ÷ 8 | f<sub>s</sub> ÷ 4 | 3 f<sub>s</sub> ÷ 8 | f<sub>s</sub> ÷ 2 |
| --- | --- | --- | --- | --- | --- |
| 利得 \|H\| (計算値) | 1 | 0.729 | 0.25 | 0.021 | 0 |

f<sub>s</sub> ÷ 2 は 1 標本ごとに上下する一番速い振動で、利得は 0。255 と 0 を交互に入れると、出力は振れずに真ん中の 127.5 (四捨五入で 128) になる。

### なぜ低域通過になるか

係数 1・4・6・4・1 は、**隣どうしの平均を 4 回重ねた形**である。1 回ずつ見ると分かりやすい。

1. **隣どうしの平均 (1, 1) ÷ 2**: 今の標本と 1 つ前の標本を足して 2 で割る。
   一定の入力 (直流) は平均しても変わらない。255 と 0 の交互は、隣と足すと必ず 255 になるので、平均は 127.5 で振れが消える。
   その間の周波数では、2 つの標本の位相が 2π f ÷ f<sub>s</sub> だけずれているので、足すと一部が打ち消し合い、振幅は cos(π f ÷ f<sub>s</sub>) 倍になる
   (sin θ + sin(θ − φ) = 2 cos(φ ÷ 2) sin(θ − φ ÷ 2) で、φ = 2π f ÷ f<sub>s</sub>)。
   ずれの小さい遅い変化はほとんど打ち消されず、ずれが半周期に近い速い変化ほど打ち消される。これが低域通過の元である
2. **平均を重ねると係数が二項係数になる**: (1, 1) の平均の出力に、もう一度 (1, 1) の平均を掛けると、係数は (1, 2, 1) になる。
   3 回で (1, 3, 3, 1)、4 回で (1, 4, 6, 4, 1)。パスカルの三角形の段を 1 つずつ下りるのと同じである
3. **4 回重ねたので利得は cos の 4 乗**: 1 回で cos(π f ÷ f<sub>s</sub>) 倍だから、4 回では cos<sup>4</sup>(π f ÷ f<sub>s</sub>) 倍。
   f<sub>s</sub> ÷ 4 では 1 回で 0.707 倍、4 回で 0.25 倍。直流の近くは 4 回重ねてもほぼ 1 のまま残り、速い変化だけが早く小さくなる

| 重ねた回数 | 係数 | 合計 | f<sub>s</sub> ÷ 4 の利得 |
| --- | --- | --- | --- |
| 1 | 1 1 | 2 | 0.707 |
| 2 | 1 2 1 | 4 | 0.5 |
| 3 | 1 3 3 1 | 8 | 0.354 |
| 4 (この題) | 1 4 6 4 1 | 16 | 0.25 |

覚え方: **係数が全部正で山の形なら、重みを付けた平均なので低域通過**になる。
反対に隣との差 (1, −1) を取ると、直流が 0 になり、速い振動ほど大きく出る (高域通過)。

- **丸め**: 和に 8 (16 の半分) を足してから 16 で割る。切り捨てると出力が平均で 0.5 小さく偏る (10-5)
- **ビット数**: 和の最大は 255 × 16 = 4 080 で 12 ビットに入る。16 で割ると 8 ビットに戻る。係数を変えるときは、和の最大で幅を決める

## ブロック図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/plantuml/07-fir.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 遅延の列 d0〜d4 の標本に 1 4 6 4 1 を掛けて足し、8 を足して 4 ビット右へずらす

rectangle "x (8 ビット)" as X #E8F0FE
rectangle "d0" as D0 #FFF8E1
rectangle "d1" as D1 #FFF8E1
rectangle "d2" as D2 #FFF8E1
rectangle "d3" as D3 #FFF8E1
rectangle "d4" as D4 #FFF8E1
rectangle "× 1, × 4, × 6, × 4, × 1\n(ずらしと足し算)\n+ 8" as SUM #E6F4EA
rectangle "÷ 16\n(4 ビット右へ)" as DIV #E6F4EA
rectangle "y (8 ビット)" as Y #F3E5F5

X --> D0
D0 --> D1
D1 --> D2
D2 --> D3
D3 --> D4
D0 --> SUM
D1 --> SUM
D2 --> SUM
D3 --> SUM
D4 --> SUM
SUM --> DIV
DIV --> Y
@enduml
```

</details>

## Verilog

```verilog
// fir5.v  5 タップの FIR フィルタ。係数は 1 4 6 4 1 (合計 16)。8 ビット符号なしの入力を、ce が 1 のクロックごとに 1 標本
//   y = (x0 + 4 x1 + 6 x2 + 4 x3 + x4 + 8) / 16   (x0 が今の標本、x4 が 4 標本前。+8 は四捨五入)
module fir5 (
    input  wire       clk,
    input  wire       rst,
    input  wire       ce,       // 1 の立ち上がりで 1 標本を進める (毎クロックなら 1 に固定)
    input  wire [7:0] x,        // 入力の標本。ce が 1 の立ち上がりで取り込む
    output reg  [7:0] y         // 出力。取り込んだ標本を含む和を、次の ce の立ち上がりで出す
);
    reg  [7:0]  d0, d1, d2, d3, d4;          // 遅延の列 (d0 が今の標本)

    // 書き込んだ直後の値。リセット (S1) を押さなくてもここから始まる (2-18)
    initial begin {d0, d1, d2, d3, d4} = 40'd0; y = 8'd0; end

    // 係数の掛け算は、ずらしと足し算で書く: 4x = x << 2、6x = (x << 2) + (x << 1)
    wire [11:0] e0 = {4'd0, d0};
    wire [11:0] e1 = {2'd0, d1, 2'd0};
    wire [11:0] e2 = {2'd0, d2, 2'd0} + {3'd0, d2, 1'd0};
    wire [11:0] e3 = {2'd0, d3, 2'd0};
    wire [11:0] e4 = {4'd0, d4};
    /* verilator lint_off UNUSEDSIGNAL */
    wire [11:0] sum = e0 + e1 + e2 + e3 + e4 + 12'd8;   // 最大 255 × 16 + 8 = 4088。下の 4 ビットは 16 で割って捨てる
    /* verilator lint_on UNUSEDSIGNAL */

    always @(posedge clk) begin
        if (rst) begin
            {d0, d1, d2, d3, d4} <= 40'd0;
            y <= 8'd0;
        end else if (ce) begin
            {d0, d1, d2, d3, d4} <= {x, d0, d1, d2, d3};   // 1 つずつ奥へ送る
            y <= sum[11:4];                                // 16 で割る (+8 を足してあるので四捨五入)
        end
    end
endmodule
```

- `{d0, d1, d2, d3, d4} <= {x, d0, d1, d2, d3};` の 1 行で、5 つのレジスタを 1 つずつ奥へ送る。`<=` なので、右辺は全部、立ち上がりの前の値である (2-2)
- `{2'd0, d1, 2'd0}` は d1 の下に 0 を 2 つ付けた数で、4 × d1 と同じ。掛け算の記号を書かずに済む
- `sum` の下の 4 ビットは使わない。lint (`-Wall`) が「使っていないビット」と言うので、その行だけ黙らせた
- `y` もレジスタにした。x を取り込んだ立ち上がりの次の (ce が 1 の) 立ち上がりで、その標本を含む和が y に出る (**1 標本の遅れ**)
- `ce` (クロックイネーブル) が 1 のクロックだけ標本を進める。PC で回すテストベンチは `ce` を 1 に固めて、毎クロック 1 標本にする。20K では 27 MHz のクロックのまま、40 kHz ごとに 1 クロックだけ `ce` を 1 にする (下の「Tang Nano 20K で組む」)。クロックを分けずにイネーブルで遅くするのは 2-5 と同じ考え (分けたクロックを使わない理由は 2-17)

## テストベンチ

インパルス (160 を 1 標本)・ステップ (0 から 160 へ)・255 と 0 の交互を続けて入れて、波形に残す。
次に乱数を 10 000 標本入れ、テストベンチの中で整数で計算した (x<sub>0</sub> + 4x<sub>1</sub> + 6x<sub>2</sub> + 4x<sub>3</sub> + x<sub>4</sub> + 8) ÷ 16 と、1 クロック遅らせて比べる。全体は `sim/07-fir-tb.v` にある。`fir5` の `ce` は 1 に固める (`.ce(1'b1)`)。

```verilog
put(8'd160);                                  // インパルス (1 標本だけ 160)
for (k = 0; k < 5; k = k + 1) put(8'd0);
for (k = 0; k < 6; k = k + 1) put(8'd160);    // ステップ (0 から 160 へ)
for (k = 0; k < 8; k = k + 1) put(k[0] ? 8'd0 : 8'd255);   // 255 と 0 の交互
...
h[4] = h[3]; h[3] = h[2]; h[2] = h[1]; h[1] = h[0]; h[0] = {24'd0, x};
@(posedge clk); #1;
if (k > 0 && y !== want[7:0]) ng = ng + 1;      // y は 1 つ前の標本までの和 (1 クロック遅れる)
want = (h[0] + 4 * h[1] + 6 * h[2] + 4 * h[3] + h[4] + 8) / 16;
```

## 動かす

```bash
# WSL2 の bash
verilator --lint-only -Wall fir5.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_fir fir5.v tb_fir.v
./obj_dir/Vtb_fir
```

lint は警告 0 件で通った (Verilator 5.042)。実行した結果は次のとおり (乱数の行は最後の 1 行だけ)。

```text
  15 us の立ち上がりの後  x=160  y=  0
  25 us の立ち上がりの後  x=  0  y= 10
  35 us の立ち上がりの後  x=  0  y= 40
  45 us の立ち上がりの後  x=  0  y= 60
  55 us の立ち上がりの後  x=  0  y= 40
  65 us の立ち上がりの後  x=  0  y= 10
  75 us の立ち上がりの後  x=160  y=  0
  85 us の立ち上がりの後  x=160  y= 10
  95 us の立ち上がりの後  x=160  y= 50
 105 us の立ち上がりの後  x=160  y=110
 115 us の立ち上がりの後  x=160  y=150
 125 us の立ち上がりの後  x=160  y=160
 135 us の立ち上がりの後  x=255  y=160
 145 us の立ち上がりの後  x=  0  y=166
 155 us の立ち上がりの後  x=255  y=174
 165 us の立ち上がりの後  x=  0  y=162
 175 us の立ち上がりの後  x=255  y=138
 185 us の立ち上がりの後  x=  0  y=128
 195 us の立ち上がりの後  x=255  y=128
 205 us の立ち上がりの後  x=  0  y=128
PASS: 乱数 10000 標本とも参照のモデルと同じ
```

各行の x は、その立ち上がりで取り込んだ標本。y は、その立ち上がりの後の出力 (1 つ前の立ち上がりまでの標本の和) である。

## シミュレーションの波形

VCD を読んで、ロジックアナライザの画面と同じ形に描いた。実機で測った波形ではなく、シミュレーションの値だ。
1 クロックが 1 標本で、立ち上がりは 10 µs (マイクロ秒) ごと。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/logic/07-fir.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 インパルスは 10 40 60 40 10 に、255 と 0 の交互は 128 一定になる
device: generic
window: 210us
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0 105us=1 110us=0 115us=1 120us=0 125us=1 130us=0 135us=1 140us=0 145us=1 150us=0 155us=1 160us=0 165us=1 170us=0 175us=1 180us=0 185us=1 190us=0 195us=1 200us=0 205us=1 210us=0
  X7: edges 0s=0 6us=1 16us=0 66us=1 136us=0 146us=1 156us=0 166us=1 176us=0 186us=1 196us=0
  X6: edges 0s=0 126us=1 136us=0 146us=1 156us=0 166us=1 176us=0 186us=1 196us=0
  X5: edges 0s=0 6us=1 16us=0 66us=1 136us=0 146us=1 156us=0 166us=1 176us=0 186us=1 196us=0
  X4: edges 0s=0 126us=1 136us=0 146us=1 156us=0 166us=1 176us=0 186us=1 196us=0
  X3: edges 0s=0 126us=1 136us=0 146us=1 156us=0 166us=1 176us=0 186us=1 196us=0
  X2: edges 0s=0 126us=1 136us=0 146us=1 156us=0 166us=1 176us=0 186us=1 196us=0
  X1: edges 0s=0 126us=1 136us=0 146us=1 156us=0 166us=1 176us=0 186us=1 196us=0
  X0: edges 0s=0 126us=1 136us=0 146us=1 156us=0 166us=1 176us=0 186us=1 196us=0
  Y7: edges 0s=0 115us=1
  Y6: edges 0s=0 105us=1 115us=0
  Y5: edges 0s=0 35us=1 65us=0 95us=1 115us=0 125us=1 175us=0
  Y4: edges 0s=0 45us=1 55us=0 95us=1 105us=0 115us=1 125us=0
  Y3: edges 0s=0 25us=1 75us=0 85us=1 95us=0 105us=1 115us=0 155us=1 165us=0 175us=1 185us=0
  Y2: edges 0s=0 45us=1 55us=0 105us=1 125us=0 145us=1 165us=0
  Y1: edges 0s=0 25us=1 35us=0 65us=1 75us=0 85us=1 125us=0 145us=1 185us=0
  Y0: edges 0s=0
buses:
  X: X7..X0 dec
  Y: Y7..Y0 dec
cursors: [50us, 190us]
```

</details>

## 見るべき値 (シミュレーションを実行して得た値)

| 入れた物 | 立ち上がり | Y | 計算 |
| --- | --- | --- | --- |
| インパルス (15 µs に 160 を 1 標本) | 25・35・45・55・65 µs | 10・40・60・40・10 | 160 × (1, 4, 6, 4, 1) ÷ 16 |
| ステップ (75 µs から 160 が続く) | 85・95・105・115・125 µs | 10・50・110・150・160 | 160 × (1, 5, 11, 15, 16) ÷ 16 |
| 255 と 0 の交互 (135 µs から) | 145〜175 µs | 166・174・162・138 | ステップの 160 が抜けていく途中 |
| 同上 | 185 µs から | 128 一定 | (255 × 8 + 8) ÷ 16 = 128.0 |

- 図2のカーソル X1 = 50 µs では Y = 60 (インパルスの真ん中、係数 6)。X2 = 190 µs では X が 0・255 と振れているのに Y = 128 で動かない
- 入れてから出るまで: 15 µs に取り込んだインパルスは、25 µs に係数 1 の分 (10) で出始め、65 µs (5 標本目) で出終わる
- ステップの出力は 4 標本かけて 0 から 160 へ上がる。急な段を、係数の和の形になだらかに変える
- 255 と 0 の交互は、遅延の列に 5 標本そろった 185 µs から 128 に止まる。利得 0 の周波数 (f<sub>s</sub> ÷ 2) が消えた
- この題の数は、1 クロックを 1 標本とした値で、時間の目盛は 10 µs に決めただけである。実物では、標本化の周波数で全部の周波数が比例して決まる

## FPGA に載せるとき

```bash
# WSL2 の bash
yosys -p "read_verilog fir5.v; synth_gowin -top fir5 -json f.json; stat"
```

| 部品 | yosys 0.33 (`/usr/bin/yosys`) | yosys 0.70+16 (OSS CAD Suite) |
| --- | --- | --- |
| DFF (DFFRE) | 48 | 48 |
| ALU | 12 | 12 |
| LUT (LUT1〜LUT4) | 133 | 205 |
| MUX2_LUT | 67 | 134 |
| 乗算器 (MULT9X9 など) | 0 | 0 |

- DFF 48 個は、遅延の列 8 ビット × 5 と y の 8 ビット。`ce` は DFF のイネーブルの入力 (CE) に入るので DFFRE になり、LUT と MUX の数は `ce` の無い形と同じだった
- 係数はずらしと足し算で書いたので、乗算器は使われていない。定数の掛け算 (`12'd6 * d2`) で書いても乗算器は 0 個だった (どちらの版も。下の確かめ)
- 5 つの数の和は、ALU (2 つの数の加算器) を並べるのではなく、大半が LUT で組まれた。版で LUT の数が 1.5 倍ほど違う
- タップを増やすと、掛けて足す数がそのまま増える。係数が 2 の累乗の和で書けない値なら、乗算器か、10-4 の繰り返しの掛け算を使う
- 数は合成の結果である。実機で動かしたものではない

## Tang Nano 20K で組む — AD3 で利得を測る

ここからは `fir5` を実物の FPGA に載せ、電圧を入れて電圧を出し、利得の周波数特性を測る。

- **計器は AD3 の Network Analyzer** にする。NanoVNA (LiteVNA64・NanoVNA-H4) は 50 kHz より下を掃引できない。
  この回路は 40 kHz で標本化するので、見たいのは 0〜20 kHz で、NanoVNA の範囲の外にある。
  AD3 の Network Analyzer は低い周波数から掃引でき、W1 で正弦を出して 1+ (入力) と 2+ (出力) の振幅の比を dB で描く。
  NanoVNA で見るなら、標本化を数 MHz に上げ、速い ADC と DAC を使うことになる (この題では扱わない)
- **標本化は 40 kHz**: 27 MHz を 27 で割った 1 MHz を SPI の CLK にし、24 クロックで 1 標本を読み、1 クロック分休む。
  25 クロック × 1 µs = 25 µs ごと、つまり 40 kHz。MCP3008 は 2.7 V でも CLK 1.35 MHz・75 ksps まで動く (データシート) ので、3.3 V の 1 MHz・40 ksps は範囲に収まる
- **ADC と DAC の刻みをそろえる**: MCP3008 は VREF = 3.3 V の 10 ビットで、上位 8 ビット (B9〜B2) を使うと 1 LSB = 3.3 V ÷ 256 = 12.9 mV。
  R-2R (12-5 と同じ 10 kΩ / 20 kΩ) の出力も 3.3 V × `dac` ÷ 256 なので、通過域の利得は 1 (0 dB) になる
- **入力は 1.65 V を中心に振幅 1 V** (0.65〜2.65 V)。MCP3008 の入力は 0〜VREF なので、AD3 の W1 に直流 (Offset) を足して真ん中に置く

### 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/circuit/07-fir-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図3 MCP3008 で読み、20K の fir5 を通し、R-2R で電圧に戻す
parts:
  IN: port 2.25,9
  U2: dip16 4,8 MCP3008
  VCC: vcc 6,6.5 3.3V
  C1: capacitor 7.25,6.75 7.25,7.75 0.1u
  G1: ground 7.25,9.5
  CLK: port 5.5,8
  DOUT: port 5.5,8.25
  DIN: port 5.5,8.5
  CS: port 5.5,8.75
  U1: tang-nano-20k 12,8.5 mirror
  VCC: vcc 9.25,9.5 3.3V
  G2: ground 10.75,9.75 r90
  CS: port 10.5,8.5
  DIN: port 10.5,9
  DOUT: port 10.5,10.25
  CLK: port 10.5,10.5
  RT: resistor 14,4 14,6 20k
  GT: ground 14,6
  R0: resistor 16,4 16,6 20k
  R1: resistor 18,4 18,6 20k
  R2: resistor 20,4 20,6 20k
  R3: resistor 22,4 22,6 20k
  R4: resistor 24,4 24,6 20k
  R5: resistor 26,4 26,6 20k
  R6: resistor 28,4 28,6 20k
  R7: resistor 30,4 30,6 20k
  R8: resistor 16,4 18,4 10k
  R9: resistor 18,4 20,4 10k
  R10: resistor 20,4 22,4 10k
  R11: resistor 22,4 24,4 10k
  R12: resistor 24,4 26,4 10k
  R13: resistor 26,4 28,4 10k
  R14: resistor 28,4 30,4 10k
  AD:
    type: device
    at: 33,4.5
    label: AD3
    pins: [2+, W1, 1+, 1-, 2-, GND]
  IN: port 31,6
  G3: ground 32.25,5.5
wires:
  - U2.CH7 -- 2.25,9
  - U2.VDD -- 6,7.25
  - U2.VREF -- 6,7.5
  - 6,7.5 -- 6,7.25 -- 6,6.75 -- 6,6.5
  - 6,6.75 -- 7.25,6.75
  - U2.AGND -- 7.25,7.75
  - U2.DGND -- 7.25,9
  - 7.25,7.75 -- 7.25,9 -- 7.25,9.5
  - U2.CLK -- 5.5,8
  - U2.DOUT -- 5.5,8.25
  - U2.DIN -- 5.5,8.5
  - U2.CS/SHDN -- 5.5,8.75
  - U1.3V3_25 -| 9.25,9.5
  - U1.GND26 -- 10.75,9.75
  - U1.IO48 -- 10.5,8.5
  - U1.IO49 -- 10.5,9
  - U1.IO72 -- 10.5,10.25
  - U1.IO71 -- 10.5,10.5
  - 14,4 -- 16,4
  - U1.IO77 -| 16,6
  - U1.IO27 -| 18,6
  - U1.IO28 -| 20,6
  - U1.IO25 -| 22,6
  - U1.IO26 -| 24,6
  - U1.IO29 -| 26,6
  - U1.IO30 -| 28,6
  - U1.IO31 -| 30,6
  - 30,4 -- AD.2+
  - AD.W1 -- 31.75,4.25
  - AD.1+ -- 31.75,4.5
  - 31.75,4.25 -- 31.75,6 -- 31,6
  - AD.1- -- 32.25,4.75
  - AD.2- -- 32.25,5
  - AD.GND -- 32.25,5.25
  - 32.25,4.75 -- 32.25,5.5
```

</details>

- 信号は左から右へ: AD3 の W1 (左下の `IN`) → MCP3008 の CH7 → SPI → 20K の `fir5` → 8 本のピン → R-2R → AD3 の 2+。W1 と 1+ は同じ `IN` の札でつながる
- MCP3008 と 20K の間の SPI 4 本 (`CLK` `DOUT` `DIN` `CS`) は、同じ名前の札でつないだ。
  20K の側は IO71・IO72・IO49・IO48 (並び 23・24・29・31) で、下から CLK・DOUT・DIN・CS の順になり、MCP3008 の並びと上下が逆になる。
  線で直につなぐと交わるので札にした (実体配線図では直につなぐ)
- VDD と VREF を 3.3 V に、AGND と DGND を GND に。C<sub>1</sub> (0.1 µF) は VDD の近くのパスコン
- R-2R は 12-5 と同じ値と形で、右端の節の電圧が V<sub>out</sub> = 3.3 V × `dac` ÷ 256。ピンの出力抵抗による誤差は 12-5 の表のとおり (DNL 0.1〜0.2 LSB)
- R-2R の出口の抵抗は 10 kΩ。AD3 の 2+ (1 MΩ ‖ 24 pF) と線の容量 (約 30 pF) で決まる 1 次の遮断は 12-5 の 531 kHz で、20 kHz までの測定には効かない (20 kHz で −0.006 dB。計算値)

#### ピンの選び方

20K のヘッダには、ボードの上の部品とつながっているピンがある。Sipeed の例の制約ファイルで確かめ、次を避けた。

| ピン | つながっている物 |
| --- | --- |
| 15〜20 | ボードの LED |
| 51・54・55・56 | I2S のアンプ (MAX98357A) の PA_EN・DIN・WS・BCK (15-10) |
| 79 | WS2812 (15-1) |
| 80・85 | TF カード |
| 52・53 | HDMI の EDID の線 (ボードの上でプルアップ) |
| 75・76・86 | ボードの BL616 (書き込みと USB シリアルの石)。75 は起動の切り替え (BOOT) |

- SPI は 71・72・49・48 (ヘッダの並び 23・24・29・31)。Sipeed の NES の例は外付けのジョイスティック (SPI) に 52・53・71・72 (ヘッダの並び 21〜24) を使うが、52・53 は HDMI の EDID の線にもつながる (8-2) ので避けた
- R-2R の 8 本 (25〜31・77) は液晶の端子 (40 ピンの FPC) と共用。この題は液晶をつながないので使える
- ヘッダの IO75 (並び 03) はボードの上で BL616 の起動の切り替え (BOOT) につながるので使わない (8-2)。IO86 (並び 28)・IO76 (並び 38) も BL616 につながる
- ヘッダのピンはどれも 3.3 V (8-25)

### 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から給電し、3V3 のピンから MCP3008 に配る |
| U2 | MCP3008-I/P (DIP16) | 1 | 10 ビット 8 チャネルの A/D 変換器 (SPI)。CH7 だけ使う |
| C1 | 0.1 µF、積層セラミック | 1 | MCP3008 のパスコン |
| R0〜R7、RT | 20 kΩ (E24)、1 %、1/4 W | 9 | R-2R の 2R |
| R8〜R14 | 10 kΩ (E24)、1 %、1/4 W | 7 | R-2R の R |
| — | ブレッドボード (full、63 列) | 1 | |
| — | ジャンパ線 | 約 25 本 | |
| AD | Analog Discovery 3 | 1 | Network Analyzer。W1 で入れ、1+ で入力、2+ で出力を見る |

電源は教科書の既定の 5 V ではなく **3.3 V** (20K の 3V3 のピン)。FPGA のピンに 5 V を入れると壊れるため (0-3)。
MCP3008 も 3.3 V で動かすと、DOUT の H が 3.3 V になり、FPGA のピンにそのまま入れられる。

### 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/breadboard/07-fir-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図4 Tang Nano 20K・MCP3008・R-2R を 1 枚のブレッドボードに組む
board: full
parts:
  U1: tang-nano-20k @ b5
  U2: dip16 @ e26 MCP3008
  C1: capacitor b26 b28 0.1u
  R7: resistor e36 f36 20k
  R6: resistor e39 f39 20k
  R5: resistor e42 f42 20k
  R4: resistor e45 f45 20k
  R3: resistor e48 f48 20k
  R2: resistor e51 f51 20k
  R1: resistor e54 f54 20k
  R0: resistor e57 f57 20k
  RT: resistor d57 d60 20k
  R14: resistor c36 c39 10k
  R13: resistor b39 b42 10k
  R12: resistor c42 c45 10k
  R11: resistor b45 b48 10k
  R10: resistor c48 c51 10k
  R9: resistor b51 b54 10k
  R8: resistor c54 c57 10k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [W1, 1+, 2+, 1-, 2-, GND]
wires:
  - a20 -- +t20 red
  - a19 -- -t19 black
  - +t26 -- a26 red
  - +t27 -- a27 red
  - -t28 -- a28 black
  - -t33 -- a33 black
  - a22 -- a29 yellow [h10, v-110, h140]
  - a21 -- a30 green [h10, v-120, h180]
  - a16 -- a31 blue [h10, v-130, h300]
  - a14 -- a32 orange [h10, v-140, h360]
  - j18 -- j36 purple [h10, v12, h350]
  - j17 -- j39 blue [h10, v19, h430]
  - j16 -- j42 green [h10, v26, h510]
  - j15 -- j45 yellow [h10, v33, h590]
  - j14 -- j48 orange [h10, v40, h670]
  - j13 -- j51 brown [h10, v47, h750]
  - j12 -- j54 gray [h10, v54, h830]
  - j9 -- j57 white [h10, v61, h950]
  - a60 -- -t60 black
  - AD.W1 -- i33 pink
  - AD.1+ -- j33 pink
  - AD.2+ -- a36 green
  - AD.1- -- -t43 black
  - AD.2- -- -t44 black
  - AD.GND -- -t45 black
```

</details>

- 20K は溝をまたいで b 行と h 行に挿す (`@ b5`)。上の列 (b) は左から並び 40〜21、下の列 (h) は左から並び 01〜20。b の上の a 行と、h の下の i・j 行から線を取る
- MCP3008 は 26〜33 列に、切り欠きを左にして挿す (25 列を空けないと 20K の基板と胴がぶつかる)。上の列 (e26〜e33) が 16 VDD・15 VREF・14 AGND・13 CLK・12 DOUT・11 DIN・10 CS・9 DGND、下の列 (f26〜f33) が CH0〜CH7
- SPI の 4 本は、20K の a22・a21・a16・a14 (23・24・29・31 番ピン) から板の上の外を回して MCP3008 の a29〜a32 へ入れる。内側 (黄) ほど低く、外側 (橙) ほど高く回したので、線どうしも電源の短い線 (26〜28・33 列) とも交わらない
- 入力は CH7 (f33)。CH0 (f26) だと、上から来る AD3 の線が SPI の線を横切る。CH7 の列の i33 に W1、j33 に 1+ を挿す
- R-2R は 12-5 と同じ組み方を 36〜60 列に置いた。`dac[7]` (31 番ピン、h18) が 36 列の R<sub>7</sub>、`dac[0]` (77 番ピン、h9) が 57 列の R<sub>0</sub>。8 本は入れ子で、内側 (紫) ほど浅く、外側 (白) ほど深く基板の下の縁へ回した
- 出力は 36 列の節 (`dac[7]` の節) の a36 から AD3 の 2+ へ。R<sub>T</sub> は 57 列の節から 60 列へ、60 列を GND のレールへ落とす
- 電源: 20K の 3V3 (並び 25、a20) を上の + のレールへ、GND (並び 26、a19) を − のレールへ。MCP3008 の VDD・VREF (a26・a27) は + のレールから、AGND・DGND (a28・a33) は − のレールから取る
- 線の色: 赤は 3.3 V、黒は GND だけ。R-2R への 8 本は `dac[0]` から順に白・灰・茶・橙・黄・緑・青・紫 (12-5 と同じ)
- 信号は 1 MHz (SPI の CLK) 以下で、ブレッドボードの範囲 (3 MHz 以下) に収まる

### Verilog (20K の上の回路)

```verilog
// fir_top.v  Tang Nano 20K で fir5 を動かす。MCP3008 (10 ビットの ADC) の CH7 を 40 kHz ごとに読み、
//   上位 8 ビットを fir5 に入れ、出力を 8 本のピンから R-2R の抵抗網へ出す
//   27 MHz を 27 で割った 1 MHz が SPI のクロック。1 標本は 25 クロック分 (24 クロックで読み、1 クロック分は CS を上げて休む)
//   = 675 クロック = 25 us = 40 kHz
module fir_top (
    input  wire       clk,         // 4 番ピン。ボードの 27 MHz
    input  wire       rst,         // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output reg        adc_cs_n,    // MCP3008 の CS/SHDN (10 番)
    output reg        adc_sclk,    // MCP3008 の CLK (13 番)
    output reg        adc_din,     // MCP3008 の DIN (11 番)。FPGA から ADC へ
    input  wire       adc_dout,    // MCP3008 の DOUT (12 番)。ADC から FPGA へ
    output wire [7:0] dac          // R-2R へ。dac[7] が最上位
);
    // 送る 24 ビット: 0x01 (スタートビット)、0xF0 (SGL/DIFF = 1・D2 D1 D0 = 111 で CH7)、0x00。上の桁から 1 つずつ出す
    localparam [23:0] CMD = 24'h01_F0_00;

    reg  [4:0] ph;       // SPI の 1 クロックの中の位置 0〜26 (0〜12 は CLK が 0、13〜26 は 1)
    reg  [4:0] slot;     // 何クロック目か 0〜24 (0〜23 で読み、24 は休み)
    reg  [7:0] got;      // 読んだ B9〜B2 (10 ビットの上位 8 ビット)
    reg  [7:0] x;        // fir5 に入れる標本
    reg        ce;       // 1 標本ごとに 1 クロックだけ 1

    // 書き込んだ直後の値。リセット (S1) を押さなくてもここから始まる (2-18)
    initial begin
        ph = 5'd0; slot = 5'd0;
        adc_cs_n = 1'b1; adc_sclk = 1'b0; adc_din = 1'b0;
        got = 8'd0; x = 8'd0; ce = 1'b0;
    end

    always @(posedge clk) begin
        if (rst) begin
            ph <= 5'd0; slot <= 5'd0;
            adc_cs_n <= 1'b1; adc_sclk <= 1'b0; adc_din <= 1'b0;
            got <= 8'd0; x <= 8'd0; ce <= 1'b0;
        end else begin
            ce <= 1'b0;
            ph <= (ph == 5'd26) ? 5'd0 : ph + 5'd1;
            if (ph == 5'd26) slot <= (slot == 5'd24) ? 5'd0 : slot + 5'd1;

            if (ph == 5'd0) begin                        // CLK を下げ、次のビットを DIN に置く
                adc_sclk <= 1'b0;
                adc_cs_n <= (slot == 5'd24);             // 24 番目は CS を上げて休む
                adc_din  <= (slot < 5'd24) ? CMD[5'd23 - slot] : 1'b0;
                if (slot == 5'd24) begin                 // 読み終えた標本を fir5 へ渡す
                    x  <= got;
                    ce <= 1'b1;
                end
            end
            if (ph == 5'd13 && slot < 5'd24) begin       // CLK を上げる。ADC は前の立ち下がりで DOUT を出してある
                adc_sclk <= 1'b1;
                if (slot >= 5'd14 && slot <= 5'd21)      // 14〜21 番目 (15〜22 クロック目) が B9〜B2
                    got <= {got[6:0], adc_dout};
            end
        end
    end

    fir5 u_fir (.clk(clk), .rst(rst), .ce(ce), .x(x), .y(dac));
endmodule
```

- `ph` が 0〜26 を回って SPI の 1 クロック (1 µs) を作る。0 で CLK を下げて DIN に次のビットを置き、13 で CLK を上げる。MCP3008 は CLK の立ち上がりで DIN を取り込み、立ち下がりで DOUT を出すので、FPGA は立ち上がりの時に DOUT を読む (立ち下がりから 481 ns 後。データシートの t<sub>DO</sub> は 2.7 V でも 200 ns 以内)
- 24 ビットの並びは Analog Discovery の冊の [7-5](../../02-analog-discovery/07-logic/05-spi.md) (AD3 の Protocol で MCP3008 を読む題) と同じ (そちらは CH0 で 2 バイト目が 0x80、この題は CH7 で 0xF0): 8 クロック目がスタートビット、9 クロック目が SGL/DIFF、10〜12 クロック目がチャネル、14 クロック目が null、15〜24 クロック目が B9〜B0。B1・B0 は読み捨てる
- 25 番目 (`slot` = 24) は CS を上げて休む。CS の H は 1 µs で、データシートの t<sub>CSH</sub> (270 ns 以上) を満たす。この時に読んだ値を `x` に渡し、`ce` を 1 クロックだけ 1 にする
- 制約ファイル `07-fir-top.cst`:

```text
// 07-fir-top.cst  Tang Nano 20K の制約。番号は FPGA のピン番号 (ボードの印字の数)
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
// MCP3008 へ。ヘッダの並び 23・24・29・31 (並び 21・22 の IO52・IO53 は HDMI の EDID の線でプルアップされているので避けた)
IO_LOC "adc_sclk" 71;
IO_PORT "adc_sclk" IO_TYPE=LVCMOS33;
IO_LOC "adc_dout" 72;
IO_PORT "adc_dout" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "adc_din" 49;
IO_PORT "adc_din" IO_TYPE=LVCMOS33;
IO_LOC "adc_cs_n" 48;
IO_PORT "adc_cs_n" IO_TYPE=LVCMOS33;
// R-2R へ。25〜31・77 番は液晶の端子と共用 (液晶はつながない)。75 番 (ヘッダの並び 03) は BL616 の BOOT につながるので使わない
IO_LOC "dac[7]" 31;
IO_LOC "dac[6]" 30;
IO_LOC "dac[5]" 29;
IO_LOC "dac[4]" 26;
IO_LOC "dac[3]" 25;
IO_LOC "dac[2]" 28;
IO_LOC "dac[1]" 27;
IO_LOC "dac[0]" 77;
IO_PORT "dac[7]" IO_TYPE=LVCMOS33;
IO_PORT "dac[6]" IO_TYPE=LVCMOS33;
IO_PORT "dac[5]" IO_TYPE=LVCMOS33;
IO_PORT "dac[4]" IO_TYPE=LVCMOS33;
IO_PORT "dac[3]" IO_TYPE=LVCMOS33;
IO_PORT "dac[2]" IO_TYPE=LVCMOS33;
IO_PORT "dac[1]" IO_TYPE=LVCMOS33;
IO_PORT "dac[0]" IO_TYPE=LVCMOS33;
```

### 動かす

```bash
# WSL2 の bash
verilator --lint-only -Wall fir_top.v fir5.v
verilator --binary --timing --top-module tb_fir_sweep fir5.v fir_top.v tb_fir_sweep.v
./obj_dir/Vtb_fir_sweep
yosys -p "read_verilog fir_top.v fir5.v; synth_gowin -family gw2a -top fir_top -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
    --vopt cst=fir_top.cst --freq 27
gowin_pack -d GW2A-18C -o fir_top.fs pnr.json
openFPGALoader -b tangnano20k fir_top.fs
```

テストベンチ `tb_fir_sweep` (`sim/07-fir-sweep-tb.v`) は、MCP3008 の振る舞いを真似た模型を `fir_top` につなぐ。
模型は CLK の 13 回目の立ち下がりで入力の電圧を 10 ビットに固め、14 回目から B9〜B0 を出す。
入力の正弦の周波数を 100 Hz〜19.5 kHz の 23 点で変え、`dac` を 3.3 V × `dac` ÷ 256 の電圧と見て、27 MHz の毎クロックで入力と同じ周波数の成分を取る (Network Analyzer と同じ量)。
結果は `07-fir-sweep.csv` に書き、図5 に ○ で重ねた。lint は警告 0 件、配置配線は 27 MHz で通った (最大 159.85 MHz。SPI のピンを IO52・IO53 (並び 21・22) から移し、`initial` を足したあとに回し直した値)。

### Tang Nano 9K で組むとき

<details><summary>9K の回路図・実体配線図・ピンの表・最上位と制約・合成の結果 (図6・図7)</summary>

9K (8-2) は溝をまたいで b 行と i 行に挿す (`@ b1`)。ボードの基板が 28 列あたりまで来るので、MCP3008 と R-2R は 20K の図4 より 3 列右 (MCP3008 が 29〜36 列、R-2R が 39〜63 列) に組む。
組み方・線の色・AD3 のつなぎ方は 20K と同じで、違うのは FPGA から出る線と電源の 2 本である。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/circuit/07-fir-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図6 Tang Nano 9K で組むとき。MCP3008 で読み、fir5 を通し、R-2R で電圧に戻す
parts:
  IN: port 2.25,9
  U2: dip16 4,8 MCP3008
  VCC: vcc 6,6.5 3.3V
  C1: capacitor 7.25,6.75 7.25,7.75 0.1u
  G1: ground 7.25,9.5
  CLK: port 5.5,8
  DOUT: port 5.5,8.25
  DIN: port 5.5,8.5
  CS: port 5.5,8.75
  U1: tang-nano-9k 12,8.5 mirror
  VCC: vcc 9.25,11.25 3.3V
  G2: ground 10.75,11.24 r90
  CS: port 10.5,10.24
  DIN: port 10.5,10.49
  DOUT: port 10.5,10.74
  CLK: port 10.5,10.99
  RT: resistor 14,4 14,6 20k
  GT: ground 14,6
  R0: resistor 16,4 16,6 20k
  R1: resistor 18,4 18,6 20k
  R2: resistor 20,4 20,6 20k
  R3: resistor 22,4 22,6 20k
  R4: resistor 24,4 24,6 20k
  R5: resistor 26,4 26,6 20k
  R6: resistor 28,4 28,6 20k
  R7: resistor 30,4 30,6 20k
  R8: resistor 16,4 18,4 10k
  R9: resistor 18,4 20,4 10k
  R10: resistor 20,4 22,4 10k
  R11: resistor 22,4 24,4 10k
  R12: resistor 24,4 26,4 10k
  R13: resistor 26,4 28,4 10k
  R14: resistor 28,4 30,4 10k
  AD:
    type: device
    at: 33,4.5
    label: AD3
    pins: [2+, W1, 1+, 1-, 2-, GND]
  IN: port 31,6
  G3: ground 32.25,5.5
wires:
  - U2.CH7 -- 2.25,9
  - U2.VDD -- 6,7.25
  - U2.VREF -- 6,7.5
  - 6,7.5 -- 6,7.25 -- 6,6.75 -- 6,6.5
  - 6,6.75 -- 7.25,6.75
  - U2.AGND -- 7.25,7.75
  - U2.DGND -- 7.25,9
  - 7.25,7.75 -- 7.25,9 -- 7.25,9.5
  - U2.CLK -- 5.5,8
  - U2.DOUT -- 5.5,8.25
  - U2.DIN -- 5.5,8.5
  - U2.CS/SHDN -- 5.5,8.75
  - U1.3V3 -| 9.25,11.25
  - U1.GND |- 10.75,11.24
  - U1.IO48 |- 10.5,10.24
  - U1.IO49 |- 10.5,10.49
  - U1.IO31 |- 10.5,10.74
  - U1.IO32 |- 10.5,10.99
  - 14,4 -- 16,4
  - U1.IO40 -| 16,6
  - U1.IO35 -| 18,6
  - U1.IO41 -| 20,6
  - U1.IO42 -| 22,6
  - U1.IO51 -| 24,6
  - U1.IO53 -| 26,6
  - U1.IO54 -| 28,6
  - U1.IO55 -| 30,6
  - 30,4 -- AD.2+
  - AD.W1 -- 31.75,4.25
  - AD.1+ -- 31.75,4.5
  - 31.75,4.25 -- 31.75,6 -- 31,6
  - AD.1- -- 32.25,4.75
  - AD.2- -- 32.25,5
  - AD.GND -- 32.25,5.25
  - 32.25,4.75 -- 32.25,5.5
```

</details>

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/breadboard/07-fir-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図7 Tang Nano 9K で組むとき。MCP3008・R-2R を 1 枚のブレッドボードに組む
board: full
parts:
  U1: tang-nano-9k @ b1
  U2: dip16 @ e29 MCP3008
  C1: capacitor b29 b31 0.1u
  R7: resistor e39 f39 20k
  R6: resistor e42 f42 20k
  R5: resistor e45 f45 20k
  R4: resistor e48 f48 20k
  R3: resistor e51 f51 20k
  R2: resistor e54 f54 20k
  R1: resistor e57 f57 20k
  R0: resistor e60 f60 20k
  RT: resistor d60 d63 20k
  R14: resistor c39 c42 10k
  R13: resistor b42 b45 10k
  R12: resistor c45 c48 10k
  R11: resistor b48 b51 10k
  R10: resistor c51 c54 10k
  R9: resistor b54 b57 10k
  R8: resistor c57 c60 10k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [W1, 1+, 2+, 1-, 2-, GND]
wires:
  - a24 -- +t24 red
  - a23 -- -t23 black
  - +t29 -- a29 red
  - +t30 -- a30 red
  - -t31 -- a31 black
  - -t36 -- a36 black
  - a22 -- a32 yellow [h10, v-110, h190]
  - a21 -- a33 green [h10, v-120, h230]
  - a20 -- a34 blue [h10, v-130, h270]
  - a19 -- a35 orange [h10, v-140, h310]
  - j20 -- j39 purple [h10, v12, h370]
  - j19 -- j42 blue [h10, v19, h450]
  - j18 -- j45 green [h10, v26, h530]
  - j17 -- j48 yellow [h10, v33, h610]
  - j16 -- j51 orange [h10, v40, h690]
  - j15 -- j54 brown [h10, v47, h770]
  - j14 -- j57 gray [h10, v54, h850]
  - j13 -- j60 white [h10, v61, h930]
  - a63 -- -t63 black
  - AD.W1 -- i36 pink
  - AD.1+ -- j36 pink
  - AD.2+ -- a39 green
  - AD.1- -- -t46 black
  - AD.2- -- -t47 black
  - AD.GND -- -t48 black
```

</details>

| 信号 | 20K のピン | 20K のヘッダ | 9K のピン | 9K のヘッダ (穴) |
| --- | --- | --- | --- | --- |
| `adc_sclk` (MCP3008 の CLK) | IO71 | 並び 23 | IO32 | 並び 27 (`a22`) |
| `adc_dout` (DOUT) | IO72 | 並び 24 | IO31 | 並び 28 (`a21`) |
| `adc_din` (DIN) | IO49 | 並び 29 | IO49 | 並び 29 (`a20`) |
| `adc_cs_n` (CS/SHDN) | IO48 | 並び 31 | IO48 | 並び 30 (`a19`) |
| `dac[0]` 〜 `dac[3]` | IO77・IO27・IO28・IO25 | 並び 05・08〜10 | IO40・IO35・IO41・IO42 | 並び 13〜16 (`j13`〜`j16`) |
| `dac[4]` 〜 `dac[7]` | IO26・IO29・IO30・IO31 | 並び 11〜14 | IO51・IO53・IO54・IO55 | 並び 17〜20 (`j17`〜`j20`) |
| 3.3 V | 3V3 | 並び 25 | 3V3 | 並び 25 (`a24`) |
| GND | GND | 並び 26 | GND | 並び 26 (`a23`) |
| リセット | 88 (S1、押すと 1) | ボードの上 | 4 (**押すと 0**) | ボードの上 |
| クロック (27 MHz) | 4 | ボードの上 | 52 | ボードの上 |

- **9K の右の列の `IO79`〜`IO86` (BANK3、ヘッダの並び 40〜47) は 1.8 V** (0-3)。3.3 V の MCP3008 の DOUT を入れると壊れるおそれがあり、R-2R の出力も 3.3 V に届かないので使わない。SPI の 4 本は 3V3・GND の隣の並び 27〜30、R-2R の 8 本は並び 13〜20 で、どれも 3.3 V の列
- 下の列の IO38・IO37・IO36・IO39 (並び 01〜04) はボードの TF カードにもつながる (Sipeed の wiki のピン配置図) ので避けた。R-2R のピンは 12-5 の 9K と同じ
- SPI の 4 本は 20K と同じく、ボードのピン (a19〜a22) から上の外を入れ子に回して MCP3008 の a32〜a35 へ入れる。内側 (黄、CLK) ほど低く、外側 (橙、CS) ほど高い。3V3 (`a24`) と GND (`a23`) は SPI の右にあるが、レールへ縦に短く下ろすので、上を回る SPI の線とは交わらない
- R-2R の 8 本は `dac[7]` (並び 20、`j20`) が 39 列の R<sub>7</sub>、`dac[0]` (並び 13、`j13`) が 60 列の R<sub>0</sub>。内側 (紫) ほど浅く、外側 (白) ほど深く基板の下の縁へ回した
- R<sub>T</sub> は 60 列の節から 63 列 (右端) へ、63 列を GND のレールへ落とす。入力は CH7 (`f36`) の列の `i36` に W1、`j36` に 1+、出力は 39 列の節の `a39` から 2+ へ
- MCP3008 は 3V3 (並び 25) から上の + レールを通して VDD・VREF (`a29`・`a30`) に、AGND・DGND (`a31`・`a36`) は − レールから取る

9K の最上位は、`fir_top` をボタンの向きだけ合わせて包む (`sim/07-fir-top-9k.v`)。9K のボタンは押すと 0 なので反転して `rst` へ入れる。
20K の `fir_top` はボタン (押すと 1) をそのまま `rst` に受けるので、20K では包みが要らず、9K で要る (12-5 などとは逆の向き)。

```verilog
// 07-fir-top-9k.v  10-7 の fir_top を Tang Nano 9K に載せる包み。9K のボタンは押すと 0 なので反転して rst へ
module fir_top_9k (
    input  wire       clk,         // 52 番ピン。ボードの 27 MHz
    input  wire       rst_n,       // 4 番ピン。ボードの押しボタン (押すと 0)
    output wire       adc_cs_n,    // MCP3008 の CS/SHDN (10 番)。ヘッダの IO48 (並び 30)
    output wire       adc_sclk,    // MCP3008 の CLK (13 番)。ヘッダの IO32 (並び 27)
    output wire       adc_din,     // MCP3008 の DIN (11 番)。ヘッダの IO49 (並び 29)
    input  wire       adc_dout,    // MCP3008 の DOUT (12 番)。ヘッダの IO31 (並び 28)
    output wire [7:0] dac          // R-2R へ。ヘッダの並び 13〜20 (dac[0] が並び 13)
);
    fir_top u (.clk(clk), .rst(~rst_n), .adc_cs_n(adc_cs_n), .adc_sclk(adc_sclk),
               .adc_din(adc_din), .adc_dout(adc_dout), .dac(dac));
endmodule
```

制約ファイル `07-fir-top-9k.cst`:

```text
// 07-fir-top-9k.cst  Tang Nano 9K の制約。番号は FPGA のピン番号 (ボードの印字の数)
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
// MCP3008 へ。ヘッダの並び 27〜30 (3.3 V の列)
IO_LOC "adc_sclk" 32;
IO_PORT "adc_sclk" IO_TYPE=LVCMOS33;
IO_LOC "adc_dout" 31;
IO_PORT "adc_dout" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "adc_din" 49;
IO_PORT "adc_din" IO_TYPE=LVCMOS33;
IO_LOC "adc_cs_n" 48;
IO_PORT "adc_cs_n" IO_TYPE=LVCMOS33;
// R-2R へ。ヘッダの並び 13〜20 (12-5 の 9K と同じピン)
IO_LOC "dac[7]" 55;
IO_LOC "dac[6]" 54;
IO_LOC "dac[5]" 53;
IO_LOC "dac[4]" 51;
IO_LOC "dac[3]" 42;
IO_LOC "dac[2]" 41;
IO_LOC "dac[1]" 35;
IO_LOC "dac[0]" 40;
IO_PORT "dac[7]" IO_TYPE=LVCMOS33;
IO_PORT "dac[6]" IO_TYPE=LVCMOS33;
IO_PORT "dac[5]" IO_TYPE=LVCMOS33;
IO_PORT "dac[4]" IO_TYPE=LVCMOS33;
IO_PORT "dac[3]" IO_TYPE=LVCMOS33;
IO_PORT "dac[2]" IO_TYPE=LVCMOS33;
IO_PORT "dac[1]" IO_TYPE=LVCMOS33;
IO_PORT "dac[0]" IO_TYPE=LVCMOS33;
```

打ち方は 8-4 の 9K と同じ (書き込みは未実行。yosys 0.70+16、nextpnr-himbaechel 0.11.1-63、gowin_pack)。

```bash
# WSL2 の bash
verilator --lint-only -Wall --top-module fir_top_9k fir_top_9k.v fir_top.v fir5.v
verilator --binary --timing --top-module tb_fir_sweep_9k tb_fir_sweep_9k.v fir_top_9k.v fir_top.v fir5.v
./obj_dir/Vtb_fir_sweep_9k
yosys -p "read_verilog fir_top_9k.v fir_top.v fir5.v; synth_gowin -top fir_top_9k -json top9k.json; stat"
nextpnr-himbaechel --json top9k.json --write pnr9k.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=fir_top_9k.cst --freq 27
gowin_pack -d GW1N-9C -o fir_top_9k.fs pnr9k.json
openFPGALoader -b tangnano9k fir_top_9k.fs
```

| 見る所 | yosys 0.33 | yosys 0.70+16 |
| --- | --- | --- |
| LUT (LUT1〜LUT4) | 215 (86 + 18 + 15 + 96) | 157 (11 + 23 + 14 + 109) |
| MUX2_LUT | 76 (MUX2_LUT5 53・MUX2_LUT6 18・MUX2_LUT7 5) | 88 (MUX2_LUT5 56・MUX2_LUT6 20・MUX2_LUT7 8・MUX2_LUT8 4) |
| ALU | 45 | 35 |
| FF (DFFR・DFFRE・DFFSE) | 78 (6 + 71 + 1) | 78 (6 + 71 + 1) |
| IBUF・OBUF | 3・11 | 3・11 |
| nextpnr の LUT4 (LUT + ALU) | — | 199 / 8 640 |
| nextpnr の ALU・DFF・IOB | — | 42・78 / 6 480・14 / 276 |
| nextpnr の最高の周波数の見積り | — | 94.82〜102.34 MHz (27 MHz で PASS) |

- lint は警告 0 件 (Verilator 5.053)。`tb_fir_sweep_9k` (`sim/07-fir-sweep-9k-tb.v`) は `tb_fir_sweep` の `fir_top` を `fir_top_9k` に替えただけの物で、PASS (10 483 標本)、23 点の利得は `07-fir-sweep.csv` と同じ値 (5 kHz −2.94 dB・10 kHz −12.77 dB・15 kHz −35.94 dB) になった
- 乗算器 (MULT9X9 など) は 9K でも 0 個。GW1NR-9 の LUT4 8 640 個の 2 % ほどで、20K (LUT4 182 / 20 736) と同じく十分に収まる
- 最高の周波数は `--seed` 1・2・3 と指定なしの 4 回の幅 (指定なしは 98.41 MHz)。`fir_top_9k.fs` は 2 069 320 バイト。書き込みは**未実行**

</details>

### 計器の設定

| 計器 | 設定 |
| --- | --- |
| Network Analyzer | Start 100 Hz、Stop 20 kHz、Scale **Linear** (横軸を線形に)、Steps 200 |
| 同 (Wavegen) | W1、Amplitude 1 V、**Offset 1.65 V** (MCP3008 の入力の真ん中) |
| 同 (Scope) | Reference は Channel 1 (1+ = 入力)、Channel 2 (2+ = 出力) の Magnitude を dB で見る。Range は 2 つとも 5 V |

- 横軸を線形にしたのは、FIR の特性が f ÷ f<sub>s</sub> だけで決まり、f<sub>s</sub> ÷ 8・÷ 4・÷ 2 が等間隔に並んで読みやすいため (教科書のほかの図は対数の軸が多い)
- 20 kHz の近くは出力が数 mV より小さく、雑音に埋もれる。各点で測る周期の数を増やす (Network Analyzer の Periods の設定) と読みやすくなる (この設定の名前は WaveForms の版で確かめる)

### 見えるはずのグラフ

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/graph/07-fir.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図5 40 kHz で標本化した fir5 の利得。横軸は線形
x: 周波数 Hz 100..20k
y: 利得 dB -80..5
lines:
  FIR だけ dB: 20*log10(max(cos(pi*x/40k)^4, 100u))
  FIR と保持 dB: 20*log10(max(cos(pi*x/40k)^4 * sin(pi*x/40k)/(pi*x/40k), 100u))
data: 07-fir-sweep.csv シミュレーション
notes:
  - mark 5k
  - mark 10k
  - mark 15k
  - text below: 保持 = R-2R が次の標本まで値を保つ (0 次ホールド)\n○ は Verilator で回した値 (実機で測った値ではない)
```

</details>

- **FIR だけ** は cos<sup>4</sup>(π f ÷ f<sub>s</sub>)。**FIR と保持** はそれに sin(π f ÷ f<sub>s</sub>) ÷ (π f ÷ f<sub>s</sub>) を掛けた線。
  R-2R は次の標本が来るまで 25 µs 同じ電圧を保つ (階段になる) ので、その分だけ高い周波数が少し下がる。AD3 で測るのはこちらの線になる
- 階段の角が作る 40 kHz の周りの成分 (折り返しの像) も出力に含まれる。Network Analyzer は W1 と同じ周波数の成分だけを取るので、図には出ない。オシロで見ると、正弦が 25 µs の階段になって見える
- ○ は 8 ビットに丸めた分だけ線から外れる。17 kHz より上では ○ が線より上に残る (丸めの誤差が −50〜−75 dB の床になる)。実機ではこれに ADC と R-2R の誤差・雑音が加わる

### 見るべき値 (計算とシミュレーション)

| 周波数 | 計算 (FIR だけ) | 計算 (FIR と保持) | シミュレーション | 実機 |
| --- | --- | --- | --- | --- |
| 1 kHz | −0.11 dB | −0.12 dB | −0.13 dB | 測って書く |
| 5 kHz (f<sub>s</sub> ÷ 8) | −2.75 dB | −2.98 dB | −2.94 dB | 測って書く |
| 10 kHz (f<sub>s</sub> ÷ 4) | −12.0 dB | −13.0 dB | −12.8 dB | 測って書く |
| 15 kHz (3 f<sub>s</sub> ÷ 8) | −33.4 dB | −35.5 dB | −35.9 dB | 測って書く |
| −3 dB になる周波数 | 5.22 kHz | 5.03 kHz | — | 測って書く |

- 図5のマーカー 5 kHz・10 kHz・15 kHz が上の表の 3 行。−3 dB は約 5 kHz で、f<sub>s</sub> の約 1/8 に当たる
- 通過域 (1 kHz 以下) は 0 dB で平ら。ADC と DAC の刻みをそろえたので、利得の目盛の 0 dB がそのまま「素通し」になる
- 20 kHz に近づくと利得はいくらでも下がるはずだが、実機では雑音と ADC・R-2R の誤差の床で止まる。どこで止まるかは測って書く
- 測ったら WaveForms の Network Analyzer の結果を CSV で書き出し (Export)、題のファイルの隣に置いて、図5 の `data:` に足す

## シミュレーションでの確かめ

Verilator 5.042・Yosys 0.33・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63・gowin_pack (Apicula 0.35.dev3) で、`sim/07-fir.v` (`fir5`)・`sim/07-fir-tb.v` (`tb_fir`)・`sim/07-fir-top.v` (`fir_top`)・`sim/07-fir-top.cst`・`sim/07-fir-sweep-tb.v` (`tb_fir_sweep`) を走らせた。
9K の包みと制約と掃引は `sim/07-fir-top-9k.v` (`fir_top_9k`)・`sim/07-fir-top-9k.cst`・`sim/07-fir-sweep-9k-tb.v` (`tb_fir_sweep_9k`) で、Verilator 5.053 で走らせた。
この題の `sim/` の名前は 20K が先にできたので、印の無い `07-fir-top` が 20K、`-9k` が 9K である (12 章の題の `-20k` と逆)。
`fir5` に `ce` を足した後に、前半の項目を全部走らせ直した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`) | 警告 0 件 | 0 件 | 合った |
| インパルス応答 | 10・40・60・40・10 | 同じ | 合った |
| ステップ応答 | 10・50・110・150・160 | 同じ | 合った |
| 255 と 0 の交互 | 166・174・162・138 の後 128 一定 | 同じ | 合った |
| 乱数 10 000 標本 | 参照のモデルと同じ | PASS | 合った |
| 図2の Y の並び | 上の 3 行 | VCD と同じ | 合った |
| 合成 (0.33 / 0.70+16) | 上の表 | 同じ | 合った |
| 定数の `*` で書いた形の合成 (0.33 / 0.70+16) | 乗算器 0 個 | ALU 22・DFF 48 / ALU 22・DFF 48、乗算器はどちらも 0 (`sim/07-fir-mul.v`) | 合った |
| 20K の回路の lint (`-Wall`) | 警告 0 件 | 0 件 | 合った |
| SPI の命令と CLK の数 | 0x01 0xF0 0x00 (CH7)・CLK 24 回 | 10 483 標本とも (PASS) | 合った |
| 標本化の周波数 | 40 kHz | 262 ms で 10 483 標本 (40.0 kHz) | 合った |
| 掃引の利得 (図5の ○) | 計算 (FIR と保持) 5 kHz −2.98 dB・10 kHz −13.0 dB・15 kHz −35.5 dB | −2.94・−12.8・−35.9 dB | 合った (差は 8 ビットに丸めた分) |
| 配置配線 (20K、27 MHz) | 通る | 最大 159.85 MHz (SPI のピンを移し、`initial` を足したあと)。LUT4 182・ALU 52・DFF 78・IOB 14 | 合った |
| 図3と図4のつながり | 同じ | ネットリストが同じ (`npm run parity`) | 合った |
| 9K の lint (`-Wall`、`fir_top_9k` を最上位) | 警告 0 件 | 0 件 | 合った |
| 9K の掃引 (`tb_fir_sweep_9k`) | PASS、23 点が `07-fir-sweep.csv` と同じ | 同じ (10 483 標本、`diff` で差なし) | 合った |
| 9K の合成 (0.33 / 0.70+16) | LUT 215 / 157・ALU 45 / 35・FF 78 / 78、乗算器 0 | 同じ | 合った |
| 9K の配置配線 (27 MHz) | 94.82〜102.34 MHz。LUT4 199・ALU 42・DFF 78・IOB 14 | 同じ (`--seed` 1・2・3 が 98.78・94.82・102.34 MHz、指定なしが 98.41 MHz) | 合った |
| 9K の `gowin_pack` | 2 069 320 バイト | 同じ | 合った |
| 図6と図7のつながり | 同じ | ネットリストが同じ (`npm run parity`) | 合った |

利得の表 (cos<sup>4</sup>) は算術で出した値で、MCP3008 の模型をつないだ掃引 (図5) で 23 点を確かめた。模型は CLK の数え方と B9〜B0 の出し方だけを真似ていて、ADC の誤差・雑音・入力の容量は入っていない。
実機は無いので、書き込み・ピンの位置・実機で出る数は確かめていない (20K も 9K も)。

## 出典

自作。係数 1・4・6・4・1 は二項係数 (パスカルの三角形の 5 段目) で、整数だけで作れる低域通過の FIR の例としてよく使われる。

参考: [FIR フィルタ (Wikipedia)](https://ja.wikipedia.org/wiki/FIRフィルタ)、[Finite impulse response (Wikipedia)](https://en.wikipedia.org/wiki/Finite_impulse_response)

- MCP3008 の速さ (2.7 V で 75 ksps・CLK 1.35 MHz)・t<sub>DO</sub>・t<sub>CSH</sub>: Microchip の [MCP3004/3008 のデータシート](https://cdn-shop.adafruit.com/datasheets/MCP3008.pdf)
- 20K のヘッダのピンとボードの上の部品の共用: Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の制約ファイル (`led/blink_leds`・`audio`・`ws2812`・`rgb_lcd`・`nestang` の `.cst`)
- 20K のピンの並びと電圧: Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- 9K のピンの並び・1.8 V の BANK3 (IO79〜IO86)・リセットの押しボタン (4 番)・クロック (52 番): Sipeed の [Tang Nano 9K のページ](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html) と [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example) の制約ファイル

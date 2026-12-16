---
book: fpga
chapter: 10
id: 10-9
title: 1 ビットの ΔΣ DAC — RC で均して AD3 のスペクトルで見る
tier: 200
source: 自作
board: BB
device: FPGA
---

# 10-9 1 ビットの ΔΣ DAC — RC で均して AD3 のスペクトルで見る

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は Verilator で 0.2 秒ぶん回し、出た 600 000 ビットを Python で RC に通して FFT した。
> 合成・配置配線・ビットストリーム作りまで手元の PC で通した (Tang Nano 20K 向けと 9K 向け)。書き込み・RC の出力・AD3 での測定はしていない。
> 「見るべき値」はシミュレーションと計算の値で、測った値ではない。

FPGA のピンは 0 か 3.3 V しか出せない。それでも、**1 になる割合**を細かく変えて抵抗とコンデンサ (RC) で均せば、間の電圧が作れる。
割合を決める方法の 1 つが **ΔΣ (デルタシグマ) 変調**で、ピン 1 本と抵抗・コンデンサ 1 個ずつで DAC になる。

この題では、10-8 の DDS で作った 1 kHz の正弦 (8 ビット) を、1 次の ΔΣ で 1 ビットの列にして Tang Nano 20K の IO71 から出し、
10 kΩ (キロオーム) と 10 nF の RC で均す。AD3 の Logic でビットの並びを、Scope の Spectrum (FFT) で均した電圧のスペクトルを見る。
同じ RC で PWM を均すとどうなるかは 10-10 で比べる。
Tang Nano 9K で組むときは、実体配線図の後の「Tang Nano 9K で組むとき」を開く (8-2)。

## 説明

- **1 次の ΔΣ**: 8 ビットの入力 x (0〜255) を、刻みごとに積分器 `acc` (8 ビット) に足す。**256 を超えたら 1 を出し、超えた分だけを残す**。超えなければ 0 を出す。
  x = 192 なら 4 回に 3 回が 1、x = 128 なら 1 と 0 が交互になり、1 の割合は x ÷ 256 に近づく
- 1 の割合がそのまま平均の電圧になる: V = 3.3 V × x ÷ 256。出し損ねた端数は `acc` に残って次の刻みに持ち越されるので、長い目で見た平均は x に合う。
  これは 10-8 の位相アキュムレータと同じ形で、**桁あふれ (キャリー) が出力**になっている
- **刻み**: 27 MHz を 9 で割った **3 MHz** ごとに 1 ビットを出す (クロックイネーブル。2-5)。ブレッドボードに出す信号は 3 MHz 以下にする決まり (8-13) に合わせた。
  ビットは 333 ns ごとに変わり、0 と 1 が交互のとき、ピンは 1.5 MHz の方形波になる
- **雑音を高い方へ追いやる**: 0 か 1 しか出せない誤差 (量子化の雑音) は、積分器で持ち越すので、低い周波数では打ち消し合い、高い周波数に寄る (雑音の整形)。
  RC の低域通過が高い方を削るので、信号の帯域に残る雑音は小さい
- **RC**: R<sub>1</sub> = 10 kΩ、C<sub>1</sub> = 10 nF で、遮断周波数は f<sub>c</sub> = 1 ÷ (2π R C) = 1.59 kHz。
  1 kHz の信号も 0.847 倍 (−1.44 dB) に減る。信号を減らさずに雑音だけ削るなら、f<sub>c</sub> を上げて RC を 2 段にする (10-10)
- **入力の 1 kHz**: 10-8 と同じ DDS で、位相 24 ビットを 3 MHz の刻みごとに FTW = 5 592 進め、上位 8 ビットで 256 語 × 8 ビットの正弦の表を引く。
  周波数は 5 592 × 3 MHz ÷ 2<sup>24</sup> = 999.93 Hz

## ブロック図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/plantuml/09-delta-sigma.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 3 MHz ごとに正弦の値 x を acc に足し、256 を超えたら 1 を出す。RC で均すと x に比例した電圧になる

rectangle "clk 27 MHz\n÷ 9 → ce (3 MHz)" as CE
rectangle "DDS\nphase + 5592\n256 語の表" as DDS #E8F0FE
rectangle "acc + x\n9 ビット" as SUM #FFF8E1
rectangle "acc\n(下の 8 ビット)" as ACC #FFF8E1
rectangle "out\n(9 ビット目)\nIO71・IO73" as OUT #F3E5F5
rectangle "R1 10 kΩ\nC1 10 nF" as RC #E6F4EA
rectangle "AD3 1+" as AD

CE --> DDS
DDS --> SUM : x
ACC --> SUM
SUM --> ACC : 残り
SUM --> OUT : 桁あふれ
OUT --> RC
RC --> AD
@enduml
```

</details>

## Verilog

```verilog
// dsdac.v  1 ビットの ΔΣ (デルタシグマ) DAC。27 MHz を 9 で割った 3 MHz ごとに 1 ビットを出す
//   入力は DDS (10-8) の 256 語の正弦の表 (1 kHz)。出力 out_rc を RC で均すと、表の値 ÷ 256 × 3.3 V の電圧になる
module dsdac #(
    parameter [23:0] FTW = 24'd5592     // 3 MHz で 2^24 を 1 周: 5592 × 3 MHz ÷ 2^24 = 999.93 Hz
) (
    input      clk,                     // 52 番ピン。27 MHz
    input      rst_n,                   // 4 番ピン。押しボタン (押すと 0)
    output reg out_rc,                  // IO69。ΔΣ の 1 ビット。RC へ
    output reg out_la,                  // IO68。同じビットを Logic へ
    output     sync                     // IO57。正弦の位相の前半だけ 1
);
    reg [3:0]  div;                     // 0〜8 を数え、0 のクロックで 1 歩進める (3 MHz のクロックイネーブル。2-5)
    wire       ce = (div == 4'd0);
    reg [23:0] phase;
    reg [7:0]  sine [0:255];
    reg [7:0]  x;                       // いまの入力 (0〜255)
    reg [7:0]  acc;                     // ΔΣ の積分器 (足し残し)
    wire [8:0] sum = {1'b0, acc} + {1'b0, x};

    initial $readmemh("sine256.hex", sine);

    // 書き込んだ直後の値。リセット (S1) を押さなくてもここから始まる (2-18)
    initial begin
        div = 4'd0; phase = 24'd0; x = 8'd128; acc = 8'd0;
        out_rc = 1'b0; out_la = 1'b0;
    end

    always @(posedge clk)
        if (!rst_n) begin
            div <= 4'd0; phase <= 24'd0; x <= 8'd128; acc <= 8'd0;
            out_rc <= 1'b0; out_la <= 1'b0;
        end else begin
            div <= (div == 4'd8) ? 4'd0 : div + 4'd1;
            if (ce) begin
                phase  <= phase + FTW;
                x      <= sine[phase[23:16]];   // 上位 8 ビットで表を引く
                acc    <= sum[7:0];             // 256 を超えた分を出し、残りを持ち越す
                out_rc <= sum[8];               // 超えたら 1
                out_la <= sum[8];
            end
        end

    assign sync = ~phase[23];
endmodule
```

- ΔΣ の本体は `sum` の 1 行と、`acc <= sum[7:0]`・`out_rc <= sum[8]` の 2 行だけである
- 表 `sine256.hex` (`sim/09-delta-sigma-sine.hex`) は floor(127.5 + 127.5 × sin(2π i ÷ 256) + 0.5) の 256 語。10-8 の 16 語の表と同じ式で、語を増やした
- 同じビットを `out_rc` と `out_la` の 2 本のピンに出した。RC に出すピン (IO71) と Logic で読むピン (IO73) を分けると、ブレッドボードで 1 つの穴に 2 本を挿さずに済む
- ピンに出すのはフリップフロップの出力だけ (8-13)。`out_rc` と `out_la` は同じ値の別々の FF で、合成でまとめられることがある

`dsdac` のポートの注釈は 9K のピンの番号のままにしてある。20K ではボタンが押すと 1 なので、最上位を 1 つ足し、反転して `dsdac` の `rst_n` へ入れる (`sim/09-delta-sigma-20k.v`。8-25 と同じ考え)。`dsdac` の中は変えない。

```verilog
// top_ds20k.v  Tang Nano 20K に載せる最上位。S1 は押すと 1 なので、反転して rst_n へ
module top_ds20k (
    input  clk,       // 4 番ピン。ボードの 27 MHz
    input  rst,       // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output out_rc,    // ヘッダ IO71 (並び 23)。RC へ
    output out_la,    // ヘッダ IO73 (並び 01)。Logic の DIO0 へ
    output sync       // ヘッダ IO74 (並び 02)。Logic の DIO1 へ
);
    dsdac u (.clk(clk), .rst_n(~rst), .out_rc(out_rc), .out_la(out_la), .sync(sync));
endmodule
```

制約ファイル (`sim/09-delta-sigma-20k.cst`) は、8-25 と同じクロック (4 番)・リセット (88 番、`PULL_MODE=DOWN`) に、`out_rc` を 71 番、`out_la` を 73 番、`sync` を 74 番に割り当てた (20K のヘッダは全部 3.3 V)。

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "out_rc" 71;
IO_PORT "out_rc" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "out_la" 73;
IO_PORT "out_la" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "sync" 74;
IO_PORT "sync" IO_TYPE=LVCMOS33 DRIVE=8;
```

## 動かす (シミュレーション)

テストベンチ (`sim/09-delta-sigma-tb.v`) は 27 MHz で 5 400 000 クロック (0.2 秒) を回し、3 MHz の刻みごとの `out_rc` を `ds_bits.txt` に 1 行 1 ビットで書く。
最初の 600 µs (マイクロ秒) は `out_la` が変わったクロックの番号も出す。

```bash
# WSL2 の bash
verilator --lint-only -Wall dsdac.v
verilator --binary --timing --top-module tb_ds dsdac.v tb_ds.v
./obj_dir/Vtb_ds
python3 ds_rc_fft.py ds_bits.txt        # RC (10 kΩ・10 nF) に通して FFT (後半の 0.1 秒)
```

lint は警告 0 件 (Verilator 5.042)。テストベンチは次を出した。

```text
600000 ビットのうち 1 は 298838 (平均 0.4981、3.3 V なら 1.6436 V)
```

表の平均は 127.5 ÷ 256 = 0.4980 で、1 の割合と合う。Python (`ds_rc_fft.py`、`sim/09-delta-sigma-fft.py`) は、ビットを 0 V・3.3 V にして
RC の 1 次の応答 (刻みごとに e<sup>−Δt/RC</sup> で近づく) に通し、落ち着いた後半の 300 000 点を Hann の窓で FFT する。出したのは次の値である。

```text
fo 999.93 Hz amp 1.3916 Vp = 12.87 dBm, mean 1.6437 V
 h2 0.0636 mV -86.8 dBc -73.9 dBm
 h3 0.5510 mV -68.0 dBc -55.2 dBm
 h4 0.0382 mV -91.2 dBc -78.4 dBm
 h5 0.1828 mV -77.6 dBc -64.8 dBm
 other max 0-20000: 8290 Hz -77.7 dBc -64.8 dBm
 other max 20000-100000: 43290 Hz -79.1 dBc -66.2 dBm
 other max 100000-1.5e+06: 218280 Hz -82.2 dBc -69.3 dBm
 fit amp 1.3917 V, resid rms 3.20 mV, resid pp 14.1 mV, SNR 49.8 dB
```

- 1 kHz の振幅は 1.3916 V<sub>p</sub>。表の振幅 3.3 V × 127.5 ÷ 256 = 1.6436 V に RC の 0.847 倍を掛けた 1.392 V と合う
- 正弦に合わせた残り (雑音とひずみ) は 3.20 mV<sub>rms</sub> で、SN 比は 49.8 dB。8 ビットの量子化の理論値 (6.02 × 8 + 1.76 = 49.9 dB) とほぼ同じで、**表の 8 ビットの粗さで決まっている**
- 高調波は 3 次が最大で −68 dBc。ΔΣ の雑音 (8.29 kHz・43.3 kHz に立つ細い線を含む) はどれも −77 dBc より下

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/circuit/09-delta-sigma-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 IO71 の 1 ビットを R1 と C1 で均して AD3 の 1+ へ
parts:
  LA:
    type: device
    at: 4,2
    label: AD3 Logic
    pins: [DIO0, DIO1, GND]
    turn: mirror
  U1: tang-nano-20k 8,4
  G0: ground 5.5,3
  G1: ground 6.5,7.25
  R1: resistor 10,6 12,6 10k
  C1: capacitor 13,6 13,7.25 10n
  G2: ground 13,7.25
  SC:
    type: device
    at: 15.5,6
    label: AD3 Scope
    pins: [1+, 1-]
  G3: ground 14,7.25
wires:
  - LA.DIO0 -- U1.IO73
  - LA.DIO1 -- U1.IO74
  - LA.GND -| 5.5,3
  - U1.GND20 -| 6.5,7.25
  - U1.IO71 -- 10,6
  - 12,6 -- 13,6
  - 13,6 -- SC.1+
  - SC.1- -| 14,7.25
```

</details>

- R<sub>1</sub> と C<sub>1</sub> の 1 次の低域通過。AD3 の入力 (1 MΩ ‖ 24 pF、AD3 の仕様) は 10 nF に比べて小さく、ほとんど影響しない
- AD3 は 1 台で、Logic (DIO0・DIO1) と Scope (1+・1−) の口を別の箱に描いた。`out_la` (IO73) は DIO0、`sync` (IO74) は DIO1 へ
- 図に無いピン: 27 MHz のクロック (4 番) と押しボタン (S1、88 番、押すと 1) はボードの上で FPGA につながっている (8-25)
- ピンから流れる電流は最大でも 3.3 V ÷ 10 kΩ = 0.33 mA

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から給電と書き込み |
| R1 | 10 kΩ (E24)、1/4 W | 1 | RC の R |
| C1 | 10 nF (103、E12)、積層セラミックかフィルム | 1 | RC の C |
| — | ブレッドボード (full、63 列) | 1 | |
| — | ジャンパ線 | 約 11 本 | 電池の + の 2 本を含む |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源 (8-3) |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める |
| AD | Analog Discovery 3 | 1 | Scope の 1 で RC の出力、Logic の DIO0 でビット列、DIO1 で `sync` を見る |

電源は教科書の既定の 5 V ではなく **3.3 V** (FPGA のピン)。FPGA のピンに 5 V を入れると壊れるため (0-3)。ボードは USB-C の 5 V (または電池の約 4.2 V を `5V` のピンへ) で動く。ブレッドボードの + レールには電池の電圧だけが来る。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/breadboard/09-delta-sigma-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図3 R1 と C1 を 31〜38 列に。RC は IO71 (並び 23) から、Logic は並び 01・02 へ
board: full
parts:
  U1: tang-nano-20k @ b10
  R1: resistor c31 c35 10k
  C1: capacitor e35 e38 10n
  SC:
    type: device
    at: top
    label: AD3 Scope
    pins: [1+, 1-]
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky b1 b5 1N5819 cap=above
  LA:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, DIO1, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - -t45 -- -b45 black
  - a27 -- a31 blue
  - a38 -- -t38 black
  - SC.1+ -- a35 green
  - SC.1- -- -t36 black
  - LA.GND -- -b15 black
  - LA.DIO1 -- j11 pink
  - LA.DIO0 -- j10 yellow
```

</details>

- Tang Nano 20K は 8-3 と同じ置き方 (`@ b10`)。左の 1〜9 列を電池とダイオードに空ける。ボードが 29 列まで来るので、RC は上の列の IO71 (並び 23、27 列) から右へ置いた。右端の IO52・IO53 (並び 21・22) は HDMI の EDID の線でボードの上でプルアップされているので使わない (8-2)
- IO71 (並び 23) の節で空いている穴は `a27` だけ (b27 がピン、c〜e 行はボードの下) なので、青の短い線で 31 列へ渡し、R<sub>1</sub> を `c31` から `c35` へ、C<sub>1</sub> を `e35` から `e38` へ挿した。
  35 列の上の組が RC の節で、Scope の 1+ は `a35` から取る。C<sub>1</sub> の 38 列は上の − レールへ落とす
- Logic で読む 2 本は下の列の IO73・IO74 (並び 01・02、j10・j11) から取る。下の列の IO17〜IO20 (並び 15〜18) はボードの LED にもつながる番号 (8-25) で、並び 19・20 は 3V3 と GND なので使わない
- 線の色: 黒は GND だけ。赤は電池からボードの `5V` (並び 40、10 列) までの + だけ。信号は 3 MHz 以下で、ブレッドボードの範囲に収まる
- 電池の配線は 8-3 と同じ (D<sub>1</sub> は USB と電池を同時につないだときの逆流止め。`b1` がアノード、`b5` がカソード)。**`5V` のピンから入れてボードが動くかは確かめていない** (8-3)
- **電池で動かすときは、Scope と Spectrum の床に電池の配線の雑音が乗るかもしれない** (どれだけかは測って書く)

### Tang Nano 9K で組むとき

<details><summary>9K の回路図・実体配線図・ピンの対応・制約ファイル・合成の結果 (図6・図7)</summary>

9K (8-2) も 10 列から挿す (`@ b10`)。9K では下の列の右端の IO57・IO68・IO69 (並び 22・23・24) が j31・j32・j33 に出るので、RC も Logic もそこから取る。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/circuit/09-delta-sigma-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図6 9K の IO69 の 1 ビットを R1 と C1 で均して AD3 の 1+ へ
parts:
  U1: tang-nano-9k 3,6 mirror
  G0: ground 1.5,9.5
  R1: resistor 7,9.75 9,9.75 10k
  C1: capacitor 10,9.75 10,11 10n
  G1: ground 10,11
  AD:
    type: device
    at: 13,9
    label: AD3
    pins: [DIO1, DIO0, 1+, 1-, GND]
  G2: ground 12,11
wires:
  - U1.IO57 -- AD.DIO1
  - U1.IO68 -- AD.DIO0
  - U1.IO69 -- 5.5,9 -- 5.5,9.75 -- 7,9.75
  - 9,9.75 -- 10,9.75
  - 10,9.75 -- 11,9.75 -- 11,9 -- AD.1+
  - AD.1- -- 12,9.25
  - AD.GND -- 12,9.5
  - 12,9.25 -- 12,9.5 -- 12,11
  - U1.GND -| 1.5,9.5
```

</details>

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/breadboard/09-delta-sigma-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図7 9K で組むとき。R1 と C1 を 33〜40 列に。1+ は 37 列の節を溝の上へ渡して取る
board: full
parts:
  U1: tang-nano-9k @ b10
  R1: resistor j33 j37 10k
  C1: capacitor i37 i40 10n
  SC:
    type: device
    at: top
    label: AD3 Scope
    pins: [1+, 1-]
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky c1 c5 1N5819 cap=above
  LA:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [GND, DIO1, DIO0]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - -t44 -- -b44 black
  - j40 -- -b40 black
  - f37 -- e37 green
  - SC.1+ -- a37 green
  - SC.1- -- -t39 black
  - LA.GND -- -b29 black
  - LA.DIO1 -- j31 pink
  - LA.DIO0 -- j32 yellow
```

</details>

| 信号 | 20K のピン | 9K のピン |
| --- | --- | --- |
| `clk` (ボードの 27 MHz) | 4 (8-25) | 52 |
| リセット (ボードの押しボタン S1) | 88 (`rst`。押すと 1、8-25) | 4 (`rst_n`。**押すと 0**) |
| `out_rc` (R<sub>1</sub> へ) | IO71 (並び 23) | IO69 (並び 24) |
| `out_la` (DIO0) | IO73 (並び 01) | IO68 (並び 23) |
| `sync` (DIO1) | IO74 (並び 02) | IO57 (並び 22) |

- 9K のボタンは押すと 0 なので、`dsdac` をそのまま最上位にする (`top_ds20k` は要らない)。制約ファイルは `sim/09-delta-sigma.cst` で、8-13 と同じクロック・リセットに、`out_rc` を 69 番、`out_la` を 68 番、`sync` を 57 番 (どれも 3.3 V の列) に割り当てた。**9K の右の列の `IO79`〜`IO86` (BANK3) は 1.8 V** なので使わない (0-3)
- R<sub>1</sub> は j33 から j37 へ。37 列の下の組が RC の節で、C<sub>1</sub> を i37 から i40 へ挿し、40 列を下の − レールへ落とす
- AD3 の Scope の線はブレッドボードの上から挿すので (breadboard-wiring の #26)、37 列の節を緑の短い線 (f37 → e37) で溝の上の組へ渡し、a37 から 1+ を取る
- Logic の線はブレッドボードの下から j31・j32 へ。上下の − レールは 44 列の黒い線でつないだ
- 電池の配線は 8-3 の図4 と同じ。D<sub>1</sub> は左の 1〜5 列 (`c1` がアノード、`c5` がカソード) に置き、上の + レールから `5V` (並び 31、`a27`) へ下ろした
- 合成・配置配線は `-family gw2a` を外し、`--device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C`、`gowin_pack -d GW1N-9C` で通した。書き込みのボードの名前は `tangnano9k` (未実行)

| 見る所 | yosys 0.33 | yosys 0.70+16 |
| --- | --- | --- |
| nextpnr の LUT4・ALU・DFF | 245・38・42 | 159・38・42 |
| BSRAM・乗算器 (DSP) | 0 / 26・0 | 0 / 26・0 |
| nextpnr の最高の周波数の見積り | 161.32 MHz (27 MHz で PASS) | 229.78 MHz (27 MHz で PASS) |

- `gowin_pack` はエラー無しで `.fs` を書いた
- 20K のピンの H の電圧と出力抵抗が 9K と同じかは確かめていない。RC の値と、Scope・Spectrum に見えるはずの画面 (図5) は同じ

</details>

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Logic | DIO0 (ビット列)・DIO1 (`sync`) を Enable。6 µs/div、20 MS/s (1 ビット 333 ns に約 7 標本) |
| Scope | CH1 を DC 結合、500 mV/div、オフセット −1.64 V。時間軸 200 µs/div |
| Spectrum | CH1。0〜20 kHz、8 192 点、窓は Flat Top、縦軸 dBm |

## Logic に見えるはずの画面

テストベンチがクロックの番号で出した変わり目を、1 クロック = 1/27 µs で時刻に直して描いた (測った値ではない)。t = 0 はリセットを解いた立ち上がり。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/logic/09-delta-sigma.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図4 初めは 1 と 0 が交互で正弦が上るにつれ 1 が多くなる
device: ad3
time: 6us/div
sample: 20MHz
signals:
  OUT: dio0 edges 0s=0 0.37us=1 0.704us=0 1.037us=1 1.37us=0 1.704us=1 2.037us=0 2.37us=1 2.704us=0 3.037us=1 3.37us=0 3.704us=1 4.037us=0 4.37us=1 4.704us=0 5.037us=1 5.37us=0 5.704us=1 6.037us=0 6.37us=1 6.704us=0 7.037us=1 7.37us=0 7.704us=1 8.037us=0 8.37us=1 8.704us=0 9.037us=1 9.37us=0 9.704us=1 10.037us=0 10.37us=1 10.704us=0 11.037us=1 11.37us=0 11.704us=1 12.037us=0 12.37us=1 12.704us=0 13.037us=1 13.704us=0 14.037us=1 14.37us=0 14.704us=1 15.037us=0 15.37us=1 15.704us=0 16.037us=1 16.37us=0 16.704us=1 17.037us=0 17.37us=1 18.037us=0 18.37us=1 18.704us=0 19.037us=1 19.37us=0 19.704us=1 20.037us=0 20.37us=1 21.037us=0 21.37us=1 21.704us=0 22.037us=1 22.37us=0 22.704us=1 23.037us=0 23.37us=1 24.037us=0 24.37us=1 24.704us=0 25.037us=1 25.37us=0 25.704us=1 26.37us=0 26.704us=1 27.037us=0 27.37us=1 27.704us=0 28.037us=1 28.704us=0 29.037us=1 29.37us=0 29.704us=1 30.037us=0 30.37us=1 31.037us=0 31.37us=1 31.704us=0 32.037us=1 32.704us=0 33.037us=1 33.37us=0 33.704us=1 34.37us=0 34.704us=1 35.037us=0 35.37us=1 36.037us=0 36.37us=1 36.704us=0 37.037us=1 37.704us=0 38.037us=1 38.37us=0 38.704us=1 39.37us=0 39.704us=1 40.037us=0 40.37us=1 41.037us=0 41.37us=1 42.037us=0 42.37us=1 42.704us=0 43.037us=1 43.704us=0 44.037us=1 44.704us=0 45.037us=1 45.37us=0 45.704us=1 46.37us=0 46.704us=1 47.37us=0 47.704us=1 48.37us=0 48.704us=1 49.037us=0 49.37us=1 50.037us=0 50.37us=1 51.037us=0 51.37us=1 52.037us=0 52.37us=1 53.037us=0 53.37us=1 54.037us=0 54.37us=1 55.037us=0 55.37us=1 55.704us=0 56.037us=1 56.704us=0 57.037us=1 57.704us=0 58.037us=1 58.704us=0 59.037us=1 59.704us=0
  SYNC: dio1 high
cursors: [0.37us, 30.37us]
```

</details>

| 時刻 | 入力 x (表の値) | 1 の割合 (60 ビット) | x ÷ 256 |
| --- | --- | --- | --- |
| 0〜20 µs | 128〜143 | 0.517 | 0.50〜0.56 |
| 20〜40 µs | 143〜158 | 0.583 | 0.56〜0.62 |
| 40〜60 µs | 158〜173 | 0.633 | 0.62〜0.68 |

1 の割合は `ds_bits.txt` の 60 ビットずつの平均、x は表と位相から出した値。窓の幅の中で x が変わるので、割合は範囲の中ほどになる。
カーソル X1 = 0.37 µs は最初の 1 の頭 (リセットを解いてから 10 クロック目)、X2 = 30.37 µs はそこから 90 刻み後で、どちらも 1。窓の 60 µs の中で、OUT は 75 回立ち上がる (1 の続きが 75 回始まる)。

## Spectrum に見えるはずの画面

Python の FFT で出た線を、大きい順に 4 本選んで描いた (計算値)。直流 (1.64 V) と、細かな雑音の床は描いていない。

![スペクトラムアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/spectrum/09-delta-sigma.svg)

<details><summary>図の元 (spectrum フェンス)</summary>

```spectrum
# スペクトラムアナライザの画面 (tommie-fence の spectrum フェンス)
title: 図5 1 kHz の線が立ち 3 kHz の高調波は約 68 dB 下
device: ad3
sweep: 0-20kHz
samples: 8192
window: flattop
unit: dBm
signal:
  - sine 999.93Hz 1.3916V
  - sine 2999.8Hz 0.551mV
  - sine 4999.6Hz 0.183mV
  - sine 8290Hz -64.8dBm
markers: [1kHz, 3kHz, 5kHz, 8.29kHz]
```

</details>

## 見るべき値

シミュレーションと計算の値。実機で測っていない。

| 項目 | 見るべき値 | どこで得たか | 測った値 |
| --- | --- | --- | --- |
| RC の出力の平均 | 1.644 V | シミュレーション (1 の割合 0.4981 × 3.3 V) | 測って書く |
| 1 kHz の振幅 | 1.392 V<sub>p</sub> (12.87 dBm) | シミュレーション + RC の計算 | 測って書く |
| 3 次の高調波 | −68.0 dBc (−55.2 dBm) | 同上 | 測って書く |
| 5 次の高調波 | −77.6 dBc (−64.8 dBm) | 同上 | 測って書く |
| ほかの最大の線 (20 kHz まで) | 8.29 kHz に −77.7 dBc | 同上 | 測って書く |
| 残りの振れ (正弦を引いた残り) | 3.20 mV<sub>rms</sub>・14.1 mVpp (SN 比 49.8 dB) | 同上 | 測って書く (Scope で見るなら 2 mV/div まで拡大) |
| ビットの刻み | 333 ns (3 MHz) | シミュレーション | 測って書く |

- 実機では、ピンの H が 3.3 V ちょうどではないこと、H と L で出力抵抗が違うこと、電源の雑音で、平均と高調波が上の値からずれる (どれだけかは測って書く)
- AD3 のスペクトルの床は、上の 8.29 kHz の線より高いかもしれない。見えなければ「床より下」と書く

## 合成・配置配線

8-25 の 20K の 3 手を通した (書き込みは未実行)。道具は OSS CAD Suite の Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63・gowin_pack (Apicula 0.35.dev3)。表 `sine256.hex` は合成するディレクトリに置く。

```bash
# WSL2 の bash
yosys -p "read_verilog top_ds20k.v dsdac.v; synth_gowin -family gw2a -top top_ds20k -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=09-delta-sigma-20k.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
```

| 見る所 | yosys 0.70+16 |
| --- | --- |
| nextpnr の LUT4・ALU・DFF | 158・38・42 |
| nextpnr の IOB | 5 / 384 |
| BSRAM・乗算器 (DSP) | 0 / 46・0 |
| nextpnr の最高の周波数の見積り | 415.28 MHz (27 MHz で PASS) |

- 256 語の表は、ブロック RAM ではなく LUT になった (読み出しの番地を足し算の後の `phase` で直に引いているため。8-24)。ブロック RAM に入れる書き方は 12-5
- `gowin_pack` はエラー無しで `.fs` (4 618 782 字) を書いた。書き込みは `openFPGALoader -b tangnano20k top.fs` (未実行)
- 手元の Yosys 0.33 の `synth_gowin` は `-family` を知らず、20K 向けには合成できない。9K では 0.33 と比べた (「Tang Nano 9K で組むとき」)

## シミュレーションでの確かめ

Verilator 5.042・Python 3 (NumPy) で `sim/09-delta-sigma.v` (`dsdac`)・`sim/09-delta-sigma-tb.v` (`tb_ds`)・`sim/09-delta-sigma-sine.hex`・`sim/09-delta-sigma-fft.py` を走らせた。
20K は Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63・gowin_pack (Apicula 0.35.dev3) で `sim/09-delta-sigma-20k.v`・`sim/09-delta-sigma.v`・`sim/09-delta-sigma-20k.cst` を通した。9K は Yosys 0.33・0.70+16 で `sim/09-delta-sigma.v`・`sim/09-delta-sigma.cst` を通した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`) | 警告 0 件 | 0 件 | 合った |
| 1 の割合 | 0.4981 (600 000 ビット中 298 838) | 同じ | 合った |
| RC の後の振幅・高調波・SN 比 | 上の表 | `sim/09-delta-sigma-fft.py` の出力と同じ | 合った |
| 図4の変わり目 | 0.37 µs から 333 ns 刻み | テストベンチのクロックの番号 (10・19・28 …) ÷ 27 と同じ | 合った |
| 60 ビットごとの 1 の割合 | 0.517・0.583・0.633 | 同じ | 合った |
| 20K の合成・配置配線 (0.70+16) | LUT4 158・ALU 38・DFF 42・IOB 5、BSRAM 0、415.28 MHz | 同じ (`out_rc` を IO52 (並び 21) から IO71 (並び 23) へ移したあとに回し直した。前は 468.16 MHz) | 合った |
| 20K のビットストリーム | `.fs` ができる | 4 618 782 字 | 合った |
| 9K の合成・配置配線 (0.33 / 0.70+16) | 「Tang Nano 9K で組むとき」の表 | 同じ | 合った |

RC は理想の 1 次のモデルで、部品の誤差・AD3 の入力の容量・ピンの出力抵抗は入れていない。nextpnr の `Max frequency` は 1 回の実行の値で、`--seed` は振っていない。
実機は無いので、実機で出る数は確かめていない。

## 出典

自作。1 次の ΔΣ を「積分器の桁あふれを出す」形で書くのは、FPGA でよく使われる 1 ビット DAC の作り方である。
AD3 の入力 (1 MΩ ‖ 24 pF) は 12-5 と同じ値。Tang Nano 20K のクロックとボタンのピン (押すと 1、`PULL_MODE=DOWN`) は Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の制約ファイル (8-25)。Tang Nano 9K のクロックとリセットのピンは Sipeed の [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example) の制約ファイル。

参考: [ΔΣ変調 (Wikipedia)](https://ja.wikipedia.org/wiki/ΔΣ変調)、[Delta-sigma modulation (Wikipedia)](https://en.wikipedia.org/wiki/Delta-sigma_modulation)

---
book: fpga
chapter: 8
id: 8-20
title: 5 V の回路とつなぐ — レベル変換
tier: 200
source: 自作
board: BB
device: FPGA
---

# 8-20 5 V の回路とつなぐ — レベル変換

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は Verilator と Icarus Verilog で回し、合成・配置配線・ビットストリーム作りまで手元の PC で通した。
> トランジスタと分圧の電圧と時間は LTspice で計算した値で、トランジスタは**仮に置いた目安のモデル**である。書き込みと、AD3 での測定は実行していない。

FPGA のピンは 3.3 V で、5 V を入れると壊れる (0-3)。けれども 74HC を 5 V で動かした回路や、5 V のセンサーのように、
手元には 5 V で動く物も多い。この題では、**3.3 V の出力を 5 V に上げる**向きと、**5 V の信号を 3.3 V に下げて受ける**向きの 2 つを、
トランジスタ 1 個と抵抗 4 本で作り、AD3 の Scope で電圧の高さを見る。
この本はふつう Logic (`logic` の図) を使うが、この題は 0 と 1 の並びではなく**電圧そのもの**が主役なので、オシロの図 (`scope`) にする。
Tang Nano 9K で組むときは、題の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

## 何 V なら H と読むか

| 読む側 | H と読む電圧 (最小) | L と読む電圧 (最大) | 入れてよい電圧 | 出典 |
| --- | --- | --- | --- | --- |
| FPGA (LVCMOS33) | 2.0 V | 0.8 V | 3.6 V まで | Gowin の DS226 の表 3-11 |
| 74HC (V<sub>CC</sub> = 4.5 V) | 3.15 V | 1.35 V | V<sub>CC</sub> まで | TI の SN74HC04 の資料 |
| 74HC (V<sub>CC</sub> = 6 V) | 4.2 V | 1.8 V | V<sub>CC</sub> まで | 同上 |

- **3.3 V を 5 V の 74HC に直に入れると、H と読まれる保証が無い。** 5 V のときの H の下限は 4.5 V と 6 V の値の間で、目安 3.5 V。3.3 V はそれより低い
- **5 V を FPGA に直に入れると、3.6 V を超えて壊す。** 下げてから入れる
- Tang Nano 20K のヘッダのピンは全部 3.3 V のバンクにある (8-2)。どのピンで受けても、H と読む電圧と入れてよい電圧は上の表の 1 行目である

## 2 つの向きの作り方

| 向き | 部品 | 働き |
| --- | --- | --- |
| 3.3 V → 5 V | 2SC1815 1 個、R<sub>B</sub> 10 kΩ、R<sub>C</sub> 1 kΩ | FPGA が 1 を出すとトランジスタが入り、コレクタが 0 V 近くになる。0 を出すと切れ、R<sub>C</sub> がコレクタを 5 V に引き上げる。**向きが反転する**ので、FPGA の中で先に反転しておく |
| 5 V → 3.3 V | R<sub>1</sub> 10 kΩ、R<sub>2</sub> 15 kΩ | 5 V × 15 ÷ (10 + 15) = 3.0 V に分ける。FPGA の H の下限 2.0 V より高く、上限 3.6 V より低い |

- R<sub>B</sub> はベースに流す電流を決める。(3.3 − 0.7) V ÷ 10 kΩ ≒ 0.26 mA で、コレクタの約 5 mA の 1/19。トランジスタを確実に飽和させる目安の量である
- R<sub>C</sub> を 1 kΩ にしたのは、分圧の 25 kΩ がつながっても 5 V の側が下がりすぎないため。5 V × 25 ÷ (1 + 25) = 4.81 V (計算値)。R<sub>C</sub> を 10 kΩ にすると 3.57 V まで下がり、分圧した先は 2.14 V と H の下限 2.0 V すれすれになる (計算値)
- 5 V は Tang Nano 20K の **5V ピン (並び 40)** から取る。USB の 5 V が出ているピンで、FPGA のピンではない。**このピンを FPGA の IO につながない**

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/20-level-shift-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 3.3 V を 2SC1815 で 5 V にし、5 V を分圧して FPGA へ戻す
parts:
  U1: tang-nano-20k 16,11.75
  RB: resistor 13,10 11,10 10k
  Q1: npn 9.5,10 mirror 2SC1815
  RC: resistor 9,4.5 9,6.25 1k
  R1: resistor 6,7 6,9 10k
  R2: resistor 6,9.5 6,11.5 15k
  AD:
    type: device
    at: 1,7.25
    label: AD3
    pins: [1+, 2+, 1-, 2-]
    turn: mirror
  G1: ground 9,11.5
  G2: ground 6,11.5
  G3: ground 3,11.5
  G4: ground 18.5,11.5
wires:
  - U1.IO77 -- 14.5,10.5 -- 14.5,10 -- 13,10
  - 11,10 -- Q1.B
  - Q1.E |- 9,11.5
  - Q1.C |- 9,7
  - 9,7 -- 9,6.25
  - 9,4.5 -- 9,3.75 -- 19.5,3.75
  - 19.5,3.75 |- U1.5V
  - AD.1+ -- 6,7
  - 6,7 -- 9,7
  - AD.2+ -- 4,7.25 -- 4,9 -- 6,9
  - 6,9 -- 6,9.5
  - 6,9.5 -- 7,9.5 -- 7,9.25 -- 14,9.25 -- 14,9.75 -- U1.IO74
  - AD.1- -| 3,11.5
  - AD.2- -| 3,11.5
  - U1.GND39 -| 18.5,11.5
```

</details>

- この題では、5 V の側の「相手の回路」は置かず、AD3 の 1+ で 5 V の側を見る。74HC などをつなぐなら、Q<sub>1</sub> のコレクタ (AD3 の 1+ の所) から入れる
- 分圧した 3.0 V 前後の信号を IO74 (ヘッダの並び 02) で受け、FPGA の中で 2 段の FF に通す (9-2)。受けた値は IO73 (ヘッダの並び 01、`echo`) に出し直すが、この図では IO73 につながない (Logic で見るなら DIO0 に)
- 2SC1815 のベースへは IO77 (ヘッダの並び 05) から出す。ヘッダの IO75 (並び 03) はボードの上で BL616 の起動の切り替え (BOOT) につながるので使わない (8-2)。20K の `5V` (並び 40) と `GND` (並び 39) は、ヘッダの並び 01・02 の向かいにある

## Verilog

`sim/20-level-shift.v`。10 kHz の方形波 `sq` を作り、反転してから `drv_n` に出す。`top_level` は 9K と 20K で同じ。

```verilog
// 5 V の回路との行き来。10 kHz の方形波を 2SC1815 で 5 V に上げ、5 V の信号を分圧して戻し、2 段で受けて 3.3 V のピンに出し直す
module top_level (
    input  clk,        // ボードの 27 MHz (20K は 4 番、9K は 52 番ピン)
    input  rst_n,      // 0 でリセット (20K は包みでボタンを反転して渡す)
    output drv_n,      // 2SC1815 のベースへ (20K は IO77、9K は IO57)。トランジスタが反転するので、ここで先に反転しておく
    input  in5,        // 5 V の信号を 10 kΩ と 15 kΩ で分圧した物 (H は約 2.9 V。20K は IO74、9K は IO56)
    output echo        // 受けた値を 3.3 V で出し直す (20K は IO73、9K は IO38。Logic で見るなら DIO0)
);
    localparam [11:0] HALF = 12'd1350;   // 1350 クロックごとに反転 → 27 MHz ÷ 2700 = 10 kHz

    reg [11:0] cnt;
    reg        sq;
    // 書き込んだ直後の値。リセット (S1) を押さなくてもここから始まる (2-18)
    initial begin cnt = 12'd0; sq = 1'b0; end
    always @(posedge clk)
        if (!rst_n) begin
            cnt <= 12'd0;
            sq  <= 1'b0;
        end else if (cnt == HALF - 12'd1) begin
            cnt <= 12'd0;
            sq  <= ~sq;
        end else begin
            cnt <= cnt + 12'd1;
        end

    assign drv_n = ~sq;      // sq = 1 のとき 2SC1815 が切れ、5 V の側が H になる

    // 外から来る信号は 2 段で受ける (9-2)
    reg s1, s2;
    always @(posedge clk) begin
        s1 <= in5;
        s2 <= s1;
    end
    assign echo = s2;
endmodule
```

20K のボタンは押すと 1 なので、`top_level` を包み `top20k` (`sim/20-level-shift-20k.v`) で包み、ボタンを反転して `rst_n` へ渡す (8-25)。

```verilog
// 8-20 の top_level を Tang Nano 20K に載せる包み。20K のボタンは押すと 1 なので、反転して rst_n に渡す (8-25)
module top20k (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    input  btn,        // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output drv_n,      // IO77 (ヘッダの並び 05)。2SC1815 のベースへ
    input  in5,        // IO74 (ヘッダの並び 02)。5 V の信号を分圧した物
    output echo        // IO73 (ヘッダの並び 01)。受けた値を 3.3 V で出し直す
);
    top_level u (.clk(clk), .rst_n(~btn), .drv_n(drv_n), .in5(in5), .echo(echo));
endmodule
```

制約ファイル `sim/20-level-shift-20k.cst`。`drv_n` を 77 番、`in5` を 74 番、`echo` を 73 番に置く。どれも 3.3 V の LVCMOS33 で、5 V の設定は無い。

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "btn" 88;
IO_PORT "btn" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "drv_n" 77;
IO_PORT "drv_n" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "in5" 74;
IO_PORT "in5" IO_TYPE=LVCMOS33 PULL_MODE=NONE;
IO_LOC "echo" 73;
IO_PORT "echo" IO_TYPE=LVCMOS33 DRIVE=8;
```

## 動かす (シミュレーション)

テストベンチ `sim/20-level-shift-tb.v` は、外の回路を「反転して 56 クロック遅れる」モデルで置く
(56 クロック = 2.07 µs。下の LTspice の、トランジスタが切れて 5 V の側が立ち上がるまでの遅れ)。

```text
echo: H 2700 クロック・L 2700 クロック (5400 クロック = 2 周期)
sq の立ち上がりから echo の立ち上がりまで: 58 クロック
```

- `echo` は H と L が 2,700 クロックずつで、10 kHz の 50 % のまま戻ってきた。反転が 2 回 (FPGA の中と 2SC1815) で打ち消し、`echo` は `sq` と同じ向き
- 遅れは 58 クロック = 外の 56 + 2 段の FF の 2 (Verilator と Icarus Verilog で同じ)

## LTspice での確かめ

`sim/20-level-shift.cir` を LTspice で回した (.tran 200 µs)。FPGA の出力は 3.3 V を 25 Ω で出すとし、5 V の側と分圧の側に、AD3 のプローブ・ブレッドボード・ピンの容量をまとめて 30 pF ずつ置いた (仮定)。
2SC1815 は、東芝の資料の値ではなく、hFE 200 と蓄積の時間の目安 (`TR` = 400 ns) を置いた**汎用の NPN のモデル**である。

<details><summary>結果の表</summary>

| 量 | LTspice の値 | 手で計算した値 |
| --- | --- | --- |
| 5 V の側の H・L | 4.81 V・0.054 V | 5 × 25 ÷ 26 = 4.81 V |
| 分圧の側 (FPGA の入力) の H・L | 2.88 V・0.032 V | 4.81 × 15 ÷ 25 = 2.88 V |
| ベースの電流・コレクタの電流 | 0.259 mA・4.95 mA | 0.26 mA・(5 − 0.05) ÷ 1 kΩ = 4.95 mA |
| 5 V の側の立ち上がり (10〜90 %) | 168 ns | — |
| 分圧の側の立ち上がり (10〜90 %) | 454 ns | 2.2 × (10 kΩ ∥ 15 kΩ = 6 kΩ) × 30 pF = 396 ns (分圧の上の 1 kΩ も効く) |
| FPGA が 1 → 0 にしてから 5 V の側が 2.5 V を越えるまで | 2.07 µs | — (トランジスタの蓄積の時間。モデル次第) |
| FPGA が 0 → 1 にしてから 5 V の側が 2.5 V を切るまで | 62 ns | — |

</details>

- **電圧の高さ** (4.81 V・2.88 V) は抵抗の比で決まり、モデルに依らない
- **遅れの 2.07 µs は仮のモデルの値で、実物では違う。** 飽和したトランジスタは、ベースの電流を切っても蓄えた電荷が抜けるまで入ったままになる。10 kHz (半周期 50 µs) なら気にならないが、
  100 kHz を超えると効いてくる。速い信号には、専用のレベル変換の IC を使う (この本の部品の表には無い)

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から給電と書き込み。5V ピンから 5 V を取る |
| Q1 | 2SC1815 (NPN) | 1 | 3.3 V → 5 V。東芝の品は製造中止で、互換品を使う |
| RB | 10 kΩ | 1 | ベースの電流 |
| RC | 1 kΩ | 1 | 5 V への引き上げ |
| R1・R2 | 10 kΩ・15 kΩ | 各 1 | 5 V → 3.0 V の分圧 |
| — | ブレッドボード (full、63 列) | 1 | |
| — | ジャンパ線 | 13 本 | 回路の 10 本と、電池の 3 本 |
| — | USB-C のケーブル (データの通る物) | 1 | PC とボード |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源 (8-3)。測るときは使わない |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める |
| AD | Analog Discovery 3 | 1 | Scope の 1+ で 5 V の側、2+ で分圧の側 |

電源は FPGA のピンが 3.3 V、5 V の側は Tang Nano 20K の 5V ピン (USB の 5 V)。5 V はこの題の題材で、FPGA のピンには入れない。電池で動かすと 5V ピンは約 4.2 V になる (図2 の説明)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/20-level-shift-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図2 2SC1815 は下の段、1 kΩ と分圧は上の段。5 V は Tang Nano 20K の 5V ピンから
board: full
parts:
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky b1 b5 1N5819 cap=above
  RB: resistor i32 i36 10k cap=above
  Q1: transistor h38 h37 h36 2SC1815
  RC: resistor d37 d33 1k
  R1: resistor c37 c39 10k
  R2: resistor d39 d43 15k
  AD:
    type: device
    at: top
    label: AD3 Scope
    pins: [1-, 1+, 2+, 2-]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - j14 -- j32 yellow
  - f37 -- e37 orange
  - f38 -- e38 black
  - a38 -- -t38 black
  - a33 -- +t33 red
  - a43 -- -t43 black
  - f39 -- e39 blue
  - j11 -- j39 blue [v12]
  - AD.1+ -- b37 orange
  - AD.1- -- -t36 black
  - AD.2+ -- b39 blue
  - AD.2- -- -t41 black
```

</details>

- Tang Nano 20K を 10 列から挿し (`@ b10`、8-3 の図2)、右の空いた 32〜43 列に組む。IO77 (ヘッダの並び 05、14 列) から j の行で 32 列へ渡し、R<sub>B</sub> でベース (36 列) へ
- 2SC1815 は下の段 (h36〜h38。左から B・C・E)。コレクタとエミッタは溝をまたぐ短い線で上の段へ上げ、R<sub>C</sub>・R<sub>1</sub>・R<sub>2</sub> と電源のレールは上の段にまとめた
- `5V` (並び 40、上の列の 10 列) を上の + のレールへ、`GND` (並び 39、11 列) を上の − のレールへ。**+ のレールは 5 V** で、FPGA のピンにはつながない
- 分圧の 3.0 V は 39 列から、j の行の下を通る青の線で IO74 (ヘッダの並び 02、11 列) へ戻す。分圧の側が若い番号なので、青は黄の外を回る
- AD3 は上に置き、1+ を 37 列 (コレクタ)、2+ を 39 列 (分圧) に挿す
- 電池と D<sub>1</sub> は左の 1〜5 列に置く。配線の考えは 8-3 と同じ (D<sub>1</sub> は USB と電池を同時につないだときの逆流止め。`5V` から入れて動くかは未確認)。
  D<sub>1</sub> のカソード (5 列) を上の + のレールへ入れる。**この図の + のレールは 5V ピンの線でもあるので、電池の電気もそのまま 5V ピンへ届く**
- **電池で動かすと、+ のレールは 5 V ではなく約 4.2 V になる** (4.5 V から D<sub>1</sub> の 0.3 V を引いた計算値)。
  5 V の側の H は 4.2 × 25 ÷ 26 = 4.04 V、分圧した先は 4.04 × 0.6 = 2.42 V (計算値) で、FPGA の H の下限 2.0 V はまだ越える。
  「見るべき値」の 4.81 V・2.88 V は USB の 5 V のときの値なので、**測るときは USB-C から給電する**

### Tang Nano 9K で組むとき

<details><summary>9K の回路図・実体配線図・ピンの表・制約・1.8 V のピンの注意 (図4・図5)</summary>

9K (8-2) でも、full のブレッドボードの 10 列から挿し (`@ b10`)、電池と D<sub>1</sub> は左の 1〜5 列に置く。回路は 20K の図から右へ 4 列ずらして 36〜47 列に置く。
9K の `5V` は並び 31 (上の列の 27 列)、`GND` は並び 26 (32 列) で、20K と場所が違う。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/20-level-shift-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図4 3.3 V を 2SC1815 で 5 V にし、5 V を分圧して FPGA へ戻す
parts:
  U1: tang-nano-9k 16,7.5
  RB: resistor 13,10 11,10 10k
  Q1: npn 9.5,10 mirror 2SC1815
  RC: resistor 9,4.5 9,6.25 1k
  R1: resistor 6,7 6,9 10k
  R2: resistor 6,9.5 6,11.5 15k
  AD:
    type: device
    at: 1,7.25
    label: AD3
    pins: [1+, 2+, 1-, 2-]
    turn: mirror
  G1: ground 9,11.5
  G2: ground 6,11.5
  G3: ground 3,11.5
  G4: ground 18.5,10.8
wires:
  - U1.IO57 -- 13,10
  - 11,10 -- Q1.B
  - Q1.E |- 9,11.5
  - Q1.C |- 9,7
  - 9,7 -- 9,6.25
  - 9,4.5 -- 9,3.75 -- 19.5,3.75
  - 19.5,3.75 |- U1.5V
  - AD.1+ -- 6,7
  - 6,7 -- 9,7
  - AD.2+ -- 4,7.25 -- 4,9 -- 6,9
  - 6,9 -- 6,9.5
  - 6,9.5 -- 7,9.5 -- 7,9.25 -- 14,9.25 -- 14,9.75 -- U1.IO56
  - AD.1- -| 3,11.5
  - AD.2- -| 3,11.5
  - U1.GND |- 18.5,10.25 -- 18.5,10.8
```

</details>

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/20-level-shift-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図5 2SC1815 は下の段、1 kΩ と分圧は上の段。5 V は Tang Nano 9K の 5V ピンから
board: full
parts:
  U1: tang-nano-9k @ b10
  RB: resistor i36 i40 10k cap=above
  Q1: transistor h42 h41 h40 2SC1815
  RC: resistor d41 d37 1k
  R1: resistor c41 c43 10k
  R2: resistor d43 d47 15k
  AD:
    type: device
    at: top
    label: AD3 Scope
    pins: [1-, 1+, 2+, 2-]
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky c1 c5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - a32 -- -t32 black
  - a27 -- +t27 red
  - j31 -- j36 yellow
  - f41 -- e41 orange
  - f42 -- e42 black
  - a42 -- -t42 black
  - a37 -- +t37 red
  - a47 -- -t47 black
  - f43 -- e43 blue
  - j30 -- j43 blue [v12]
  - AD.1+ -- b41 orange
  - AD.1- -- -t40 black
  - AD.2+ -- b43 blue
  - AD.2- -- -t45 black
notes:
  - text: 給電は USB-C (電池のときは D1 から + のレールへ)。5V ピン (並び 31) と + のレールは同じ線。FPGA のピンには + のレールをつながない
```

</details>

| 信号 | 20K | 9K |
| --- | --- | --- |
| クロック `clk` (27 MHz) | 4 番 | 52 番 |
| ボタン (S1) | 88 番 (`btn`、押すと 1。包みで反転して `rst_n` へ) | 4 番 (`rst_n`、押すと 0。`top_level` を最上位にする) |
| `echo` | IO73 (ヘッダの並び 01) | IO38 (ヘッダの並び 01) |
| `drv_n` (2SC1815 のベースへ) | IO77 (ヘッダの並び 05) | IO57 (ヘッダの並び 22) |
| `in5` (分圧した 5 V の信号) | IO74 (ヘッダの並び 02) | IO56 (ヘッダの並び 21) |
| `5V`・`GND` | 並び 40・39 | 並び 31・26 |

9K の制約ファイル `sim/20-level-shift.cst`。

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "drv_n" 57;
IO_PORT "drv_n" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "in5" 56;
IO_PORT "in5" IO_TYPE=LVCMOS33 PULL_MODE=NONE;
IO_LOC "echo" 38;
IO_PORT "echo" IO_TYPE=LVCMOS33 DRIVE=8;
```

- IO57 (並び 22、31 列) から j の行で 36 列へ渡し、R<sub>B</sub> でベース (40 列) へ。2SC1815 は h40〜h42。分圧の 3.0 V は 43 列から青の線で IO56 (並び 21、30 列) へ戻す。AD3 の 1+ は 41 列、2+ は 43 列
- 9K の FPGA (GW1NR-9) の LVCMOS33 の入力の電圧は、DS117 の表 3-12 で H 2.0 V 以上・L 0.8 V 以下・3.6 V まで。20K と同じ
- **9K の右の列の `IO79`〜`IO86` (BANK3) は 1.8 V のバンク**である (8-5)。このバンクのピンは 1.8 V の LVCMOS18 で働き、上の表の 3.3 V の値は当てはまらない。**この題の 3 本 (IO57・IO56・IO38) は 3.3 V のバンクから選ぶ**
- 9K の合成・配置配線 (yosys 0.70+16 の `json`) は LUT4 22・ALU 14・DFF 15・IOB 5、最高の周波数の見積り 226.65 MHz。`gowin_pack -d GW1N-9C` で 2,069,320 バイト
- ボードの名前は `tangnano9k` (`openFPGALoader -b tangnano9k`。未実行)

</details>

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Scope | 1+ にコレクタ (5 V の側)、2+ に分圧の側。1−・2− は GND |
| 縦軸 | 両方 1 V/div、0 V を中央から 3 目盛下に |
| 時間軸 | 20 µs/div。10 kHz が 2 周期 |
| トリガ | 1+ の立ち上がり、2.5 V |
| Measurements | Maximum・Minimum・Frequency |

## Scope に見えるはずの画面

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/scope/20-level-shift.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 5 V の側 (CH1) と、分圧して FPGA に入る側 (CH2)
time: 20us/div
trigger: ch1 rising 2.5V at -4div
ch1: {wave: square 10kHz 2.38V offset 2.43V, range: 1V/div, position: -3div}
ch2: {wave: ch1 | gain 0.6, range: 1V/div, position: -3div}
measure: [vmax, vmin, freq]
```

</details>

- 図は LTspice の H と L の値 (4.81 V・0.05 V、2.88 V・0.03 V) を方形波にして描いた。20 µs/div では立ち上がりの数百 ns と遅れの 2 µs は線の太さほどで、形は見えない
- CH2 の H 2.88 V は、FPGA の H の下限 2.0 V より 0.88 V 高く、上限 3.6 V より 0.72 V 低い。**両方に余裕があるかを、この 2 つの差で読む**
- 遅れを見るなら、時間軸を 1 µs/div にし、IO77 (FPGA の出力) と 1+ を並べる。測ったら「見るべき値」に書く

## 見るべき値

計算値・シミュレーションの値。実機で測っていない。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| 5 V の側の H・L | 4.81 V・0.05 V (目安)。実測は「測って書く」 | LTspice・計算 |
| FPGA の入力の H・L | 2.88 V・0.03 V (目安)。実測は「測って書く」 | 同上 |
| 周波数 | 10.00 kHz | 27 MHz ÷ 2700 (計算)。シミュレーションで H・L 2,700 クロックずつ |
| 5 V の側が立ち上がるまでの遅れ | 2.07 µs (仮のモデルの目安)。実測は「測って書く」 | LTspice |
| `echo` が `sq` と同じ向きで戻るか | 戻る (遅れ 58 クロック、外の遅れを 56 クロックと置いたとき) | Verilator・Icarus Verilog |
| 使った量 | LUT4 21・ALU 14・DFF 15・IOB 5、445.04 MHz (見積り) | nextpnr |

## シミュレーションでの確かめ

Verilator 5.042・Icarus Verilog 12.0・LTspice・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63・gowin_pack (Apicula 0.35.dev3。3 つとも OSS CAD Suite 2026-10-14) で、`sim/20-level-shift.v` `sim/20-level-shift-20k.v` `sim/20-level-shift-tb.v`
`sim/20-level-shift-20k.cst` `sim/20-level-shift.cir` を走らせ直した。9K の分は `sim/20-level-shift.cst`。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`、`top_level` と `top20k`) | 警告 0 件 | 0 件 | 合った |
| 試験 (Verilator・Icarus Verilog) | H・L 2700 ずつ、遅れ 58 クロック | 2 つとも同じ | 合った |
| 20K の配置配線 (0.70+16、`GW2AR-LV18QN88C8/I7`) | LUT4 21・ALU 14・DFF 15・IOB 5・445.04 MHz | 同じ (2026-12-14、`drv_n` を 75 番から 77 番に移して打ち直した。見積りは 430.66 MHz から変わった) | 合った |
| 20K のビットストリーム | `gowin_pack -d GW2A-18C` が通る | 通った (4,618,782 バイト) | 合った |
| 9K の配置配線 (0.70+16 の `json`) | LUT4 22・ALU 14・DFF 15・IOB 5・226.65 MHz | 同じ | 合った |
| 9K のビットストリーム | `gowin_pack` が通る | 通った (2,069,320 バイト) | 合った |
| LTspice の電圧と電流 | 4.81・0.054・2.88・0.032 V、0.259・4.95 mA | 同じ | 合った |
| LTspice の時間 | 168 ns・454 ns・2.07 µs・62 ns | 同じ | 合った |
| 図3 の読み値 | 4.81 V・50.0 mV・2.89 V・30.0 mV・10.00 kHz | scope フェンスの `check` で同じ | 合った |

図3 の CH2 は CH1 を 0.6 倍した線で、2.886 V が 2.89 V と丸めて出る。LTspice の値 2.885 V と同じ量である。
トランジスタの遅れはモデルに依る (2SC1815 の正式な SPICE のモデルは使っていない)。

## 出典

自作。

- 20K の FPGA の入力の電圧: Gowin の [GW2AR series of FPGA Products Data Sheet (DS226)](https://cdn.gowinsemi.com.cn/DS226E.pdf) (DS226-2.7E) の表 3-11
- 9K の FPGA の入力の電圧: Gowin の [GW1NR series of FPGA Products Data Sheet (DS117)](https://cdn.gowinsemi.com.cn/DS117E.pdf) の表 3-12 (8-17 と同じ)
- 74HC の入力の電圧: TI の [SN74HC04 の資料](https://www.ti.com/lit/ds/symlink/sn74hc04.pdf) (Recommended Operating Conditions)
- 2SC1815 のピンの並び (E・C・B): この本の部品の表 (`datasheets.md`)

参考: [Logic level (Wikipedia 英語版)](https://en.wikipedia.org/wiki/Logic_level)

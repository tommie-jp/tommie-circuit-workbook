---
book: fpga
chapter: 8
id: 8-17
title: ピンの駆動の強さと立ち上がりを波形で見る
tier: 200
source: 自作
board: BB
device: FPGA
---

# 8-17 ピンの駆動の強さと立ち上がりを波形で見る

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は Verilator で動かして値を確かめ、合成・配置配線・ビットストリーム作りまで
> 手元の PC で通した。書き込みと、AD3 での測定は実行していない。
> 図3 の波形と「見るべき値」の立ち上がりの時間は、データシートの値から作った**目安のモデル**で、測った値ではない。

これまでの題の制約ファイルには、出力のピンごとに `DRIVE=8` と書いてきた (8-5)。これは**駆動の強さ**で、
ピンが何 mA まで流しても決まった電圧を保てるかを決める。強さを変えても 0 と 1 は変わらない。変わるのは、
**ピンの先に付いた容量をどれだけ速く充電できるか**、つまり立ち上がりの速さである。

この題では、同じ方形波を `DRIVE=4` のピンと `DRIVE=24` のピンに出し、どちらにも 4.7 nF のコンデンサを付けて、
AD3 の **Scope** で立ち上がりを比べる。この本はふつう Logic (`logic` の図) を使うが、この題は 0 と 1 の並びではなく
**電圧の形**を見るので、オシロの図 (`scope`) にする。
Tang Nano 9K で組むときは、題の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

## 駆動の強さとは

Tang Nano 20K の FPGA (GW2AR-18) のデータシート (DS226) の表 2-1 は、3.3 V の LVCMOS33 の出力の強さを 4・8・12・16・24 mA から選べるとしている。
表 3-11 は、その電流を流したときの出力の電圧を決めている。

| 項目 | データシートの値 |
| --- | --- |
| 選べる強さ (LVCMOS33、GW2AR-18) | 4・8・12・16・24 mA |
| L のときの電圧 V<sub>OL</sub> (最大) | 0.4 V (I<sub>OL</sub> = 選んだ強さの電流のとき) |
| H のときの電圧 V<sub>OH</sub> (最小) | V<sub>CCIO</sub> − 0.4 V (I<sub>OH</sub> = 同じ電流を出すとき) |

選べる強さと V<sub>OL</sub>・V<sub>OH</sub> は、9K の FPGA (GW1NR-9) と同じである。
DS226 には、9K のデータシートにある「負荷 30 pF での出力の最高の周波数」の表が見当たらなかった (9K の値は題の終わりの小節)。

「4 mA を流しても 0.4 V しか下がらない」ので、出力をスイッチと抵抗と見ると、抵抗は 0.4 V ÷ 4 mA = 100 Ω より小さい。
24 mA なら 0.4 V ÷ 24 mA = 16.7 Ω より小さい。**この抵抗と付けた容量の積が、立ち上がりの時定数の上限の目安**になる (仮定: 出力は抵抗 1 本で表せる。本物の出力回路は抵抗ではないので、形も値も目安)。

| 強さ | 抵抗の上限 (目安) | τ = R × 4.7 nF (目安) | 10〜90 % の立ち上がり = 2.2 τ (目安) |
| --- | --- | --- | --- |
| 4 mA | 100 Ω | 470 ns | 1.03 µs |
| 24 mA | 16.7 Ω | 78 ns | 172 ns |

τ (タウ) は時定数。どちらも上限の目安で、実物はこれより速いはずである。
4.7 nF は、AD3 のオシロの帯域 (9 MHz。立ち上がりにして 0.35 ÷ 9 MHz ≒ 39 ns) より十分遅くなるように選んだ。付けないと、ピンとブレッドボードと AD3 の容量 (数十 pF) だけになり、立ち上がりは数 ns で AD3 では読めない。

## Verilog

回路は 1 つの FF の出力を 2 本のピンに分けるだけである。違いは Verilog ではなく、**制約ファイルの 1 語**にある。
`top_drive` は 9K と 20K で同じ (置き場は `sim/17-drive-strength.v`)。

```verilog
// 同じ 50 kHz の方形波を 2 本のピンに出す。2 本の違いは制約ファイルの DRIVE (駆動の強さ) だけ
module top_drive (
    input  clk,        // ボードの 27 MHz (20K は 4 番、9K は 52 番ピン)
    input  rst_n,      // 0 でリセット (20K は最上位でボタンを反転して渡す)
    output sq_4ma,     // DRIVE=4 のピン (20K は IO73、9K は IO38)
    output sq_24ma     // DRIVE=24 のピン (20K は IO31、9K は IO57)
);
    localparam [8:0] HALF = 9'd270;   // 270 クロックごとに反転 → 27 MHz ÷ 540 = 50 kHz

    reg [8:0] cnt;
    reg       q;

    // 書き込んだ直後の値。リセット (S1) を押さなくてもここから始まる (2-18)
    initial begin cnt = 9'd0; q = 1'b0; end

    always @(posedge clk)
        if (!rst_n) begin
            cnt <= 9'd0;
            q   <= 1'b0;
        end else if (cnt == HALF - 9'd1) begin
            cnt <= 9'd0;
            q   <= ~q;
        end else begin
            cnt <= cnt + 9'd1;
        end

    assign sq_4ma  = q;
    assign sq_24ma = q;
endmodule
```

20K のボタンは押すと 1 なので、最上位 `top_drive20k` で反転して `top_drive` の `rst_n` へ渡す (8-25。置き場は `sim/17-drive-strength-20k.v`)。

```verilog
// Tang Nano 20K で 8-17 の 2 本の方形波を出す最上位。top_drive (17-drive-strength.v) はそのまま使い、ボタンの向きだけ合わせる
module top_drive20k (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    input  rst,        // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output sq_4ma,     // 73 番ピン (ヘッダの 1 番)。DRIVE=4
    output sq_24ma     // 31 番ピン (ヘッダの 14 番)。DRIVE=24
);
    top_drive u (.clk(clk), .rst_n(~rst), .sq_4ma(sq_4ma), .sq_24ma(sq_24ma));
endmodule
```

制約ファイル `sim/17-drive-strength-20k.cst`。出力は最後の 4 行。

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "sq_4ma" 73;
IO_PORT "sq_4ma" IO_TYPE=LVCMOS33 DRIVE=4;
IO_LOC "sq_24ma" 31;
IO_PORT "sq_24ma" IO_TYPE=LVCMOS33 DRIVE=24;
```

50 kHz は半周期が 10 µs で、4 mA の立ち上がり (目安 1 µs) が終わってから次の立ち下がりが来る。

## 動かす (シミュレーション)

```bash
# WSL2 の bash
verilator --lint-only -Wall -Wno-DECLFILENAME 17-drive-strength.v
verilator --binary --timing --top-module tb_drive 17-drive-strength-tb.v 17-drive-strength.v
./obj_dir/Vtb_drive
```

```text
sq_4ma : H 2700 クロック・L 2700 クロック (5400 クロック = 10 周期)
sq_4ma と sq_24ma が違ったクロック: 0
```

lint は警告 0 件。1 周期は 540 クロック (20 µs、50 kHz) で、2 本は 1 クロックも違わない。
試験台は共通の `top_drive` を動かす。20K の `top_drive20k` は、ボタンを反転してつなぐだけである。
**シミュレーションには駆動の強さは出てこない。** 0 と 1 しか扱わないからで、違いは実物のピンの上でだけ現れる。

## 合成・配置配線と、DRIVE がビットストリームに入るか

8-4 と同じ 3 手を、8-25 の 20K の打ち方で通した (書き込みは未実行)。

```bash
# WSL2 の bash
yosys -p "read_verilog 17-drive-strength.v 17-drive-strength-20k.v; synth_gowin -family gw2a -top top_drive20k -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=17-drive-strength-20k.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
```

yosys 0.70+16 の合成を nextpnr に通すと、LUT4 20・ALU 10・DFF 10・IOB 4、最高の周波数の見積りは 397.14 MHz (27 MHz で PASS)。
見積りは打ち直すと変わる (2026-12-14 に打ち直すと 413.91 MHz)。

開いた道具が `DRIVE` を本当にビットストリームに入れているかを確かめるため、IO31 (`sq_24ma`) の `DRIVE` だけを変えて `gowin_pack` で作り、`.fs` (文字で書いた 1,358 行) を比べた。

| IO31 の DRIVE | DRIVE=4 の `.fs` と違う行 |
| --- | --- |
| 6 | 4 |
| 8 | 4 |
| 12 | 3 |
| 16 | 2 |
| 24 | 3 |

- **強さを変えると、ビットストリームの数行が変わる。** 制約ファイルの `DRIVE` は、FPGA の出力の設定として書き込まれる
- **データシートに無い 6 を書いても、道具はエラーを出さなかった。** できた `.fs` は `DRIVE=8` と 1 行も違わなかった。
  道具が近い値に寄せたと読めるが、黙って替わるので、強さはデータシートの 5 つから選ぶ

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/17-drive-strength-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 IO73 (4 mA) と IO31 (24 mA) に 4.7 nF を付け、AD3 の 1+ と 2+ で見る
parts:
  AD:
    type: device
    at: 1,6
    label: AD3
    pins: [1+, 2+, 1-, 2-]
    turn: mirror
  U1: tang-nano-20k 12,6
  C1: capacitor 8,3.75 8,5.5 4.7n
  C2: capacitor 8,7 8,9 4.7n
  G1: ground 4.5,8
  G2: ground 8,5.5
  G3: ground 8,9
  G4: ground 14.5,5.3
wires:
  - AD.1+ -| 5.5,3.75
  - 5.5,3.75 -- 8,3.75
  - 8,3.75 -- U1.IO73
  - AD.2+ -| 6.5,7
  - 6.5,7 -- 8,7
  - 8,7 -- U1.IO31
  - AD.1- -| 4.5,8
  - AD.2- -| 4.5,8
  - U1.GND39 -| 14.5,5.3
```

</details>

- C<sub>1</sub>・C<sub>2</sub> は同じ 4.7 nF。ピンの違いは制約ファイルの `DRIVE` だけ
- AD3 の 1− と 2− は GND へ。プローブの GND は短く
- IO73 と IO31 は 3.3 V のピン。20K のヘッダのピンは全部 3.3 V (8-2)

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から給電と書き込み (書き込んだあとは電池でも動かせる) |
| C1・C2 | 4.7 nF (472)、セラミック | 2 | ピンに付ける負荷の容量 |
| — | ブレッドボード (full、63 列) | 1 | |
| — | ジャンパ線 | 13 本 | 図2 の 10 本と、電池の + の 3 本 |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源 (8-3)。リード線をブレッドボードに挿す |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める (8-3) |
| AD | Analog Discovery 3 | 1 | Scope の 1+・2+ で 2 本のピンを見る |

電源は教科書の既定の 5 V ではなく **3.3 V** (FPGA のピン)。FPGA のピンに 5 V を入れると壊れるため (0-3)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/17-drive-strength-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図2 4 mA は IO73 (20 列)、24 mA は IO31 (33 列)。4.7 nF と AD3 を挿す
board: full
parts:
  U1: tang-nano-20k @ b20
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky b11 b15 1N5819 cap=above
  C1: capacitor i16 i14 4.7n cap=left
  C2: capacitor i43 i45 4.7n cap=right
  AD:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [1-, 1+, 2+, 2-]
wires:
  - BAT.+ -- a11 red
  - BAT.- -- -t13 black
  - a15 -- +t15 red
  - +t20 -- a20 red
  - -t21 -- a21 black
  - -t52 -- -b52 black
  - j20 -- h16 yellow [h-70, v-40]
  - j33 -- h43 blue [v-10, h190, v-30]
  - j14 -- -b14 black
  - j45 -- -b45 black
  - AD.1+ -- j16 yellow
  - AD.1- -- -b13 black
  - AD.2+ -- j43 blue
  - AD.2- -- -b46 black
```

</details>

- full のブレッドボードの 20 列 (`@ b20`) に Tang Nano 20K を挿し、両側に空いた列を作る。IO73 (ヘッダの 1 番) は 20 列、IO31 (ヘッダの 14 番) は 33 列の j の穴から、それぞれ左の 16 列・右の 43 列 (h の穴) へ線を渡す
- コンデンサは C<sub>1</sub>・C<sub>2</sub> とも i の行に寝かせ、もう片方のピンの列 (14 列・45 列) を j の穴から下の GND のレールへつなぐ。AD3 の 1+・2+ は 16 列・43 列の j の穴に挿す
- 2 本のピンを離して選んだのは、コンデンサと AD3 の線を交差させずに置くため。
  15〜18 番 (IO17〜IO20) はボードの LED にもつながる番号 (8-25) で、LED の負荷が付くと立ち上がりの比べ合いにならないので避けた
- `5V` (40 番) は 20 列、`GND` (39 番) は 21 列。電池は左の a・b 行に置く (D<sub>1</sub> は `b11`→`b15`。USB-C のケーブルの絵を避けて b 行)。
  電池の配線は 8-3 の「電池で動かす」と同じ考えで、D<sub>1</sub> は USB と電池を同時につないだときの逆流止め。`5V` のピンから入れて動くかは確かめていない
- USB-C のケーブルの絵が左の c〜g 行にかぶるので、IO73 の線は `j20` から `h16` へ渡す

### Tang Nano 9K で組むとき

<details><summary>9K の回路図・実体配線図・ピンの表・データシートの値・合成と DRIVE の比べの結果 (図4・図5)</summary>

9K (8-2) でも、full のブレッドボードの 20 列 (`@ b20`) に挿す。4 mA の側は同じヘッダの 1 番 (IO38)、24 mA の側は右の端に近い 22 番 (IO57)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/17-drive-strength-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図4 IO38 (4 mA) と IO57 (24 mA) に 4.7 nF を付け、AD3 の 1+ と 2+ で見る
parts:
  AD:
    type: device
    at: 1,6
    label: AD3
    pins: [1+, 2+, 1-, 2-]
    turn: mirror
  U1: tang-nano-9k 12,6
  C1: capacitor 8,3.25 8,5.5 4.7n
  C2: capacitor 8,8.5 8,10.5 4.7n
  G1: ground 4.5,10.5
  G2: ground 8,5.5
  G3: ground 8,10.5
  G4: ground 14.5,9.3
wires:
  - AD.1+ -| 6,3.25
  - 6,3.25 -- 8,3.25
  - 8,3.25 -- U1.IO38
  - AD.2+ -| 6,8.5
  - 6,8.5 -- 8,8.5
  - 8,8.5 -- U1.IO57
  - AD.1- -| 4.5,10.5
  - AD.2- -| 4.5,10.5
  - U1.GND |- 14.5,8.75 -- 14.5,9.3
```

</details>

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/17-drive-strength-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図5 IO38 は左の 16 列、IO57 は右の 49 列へ線を渡し、4.7 nF と AD3 を挿す
board: full
parts:
  U1: tang-nano-9k @ b20
  C1: capacitor i16 i14 4.7n cap=left
  C2: capacitor g49 g51 4.7n
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky c1 c5 1N5819 cap=above
  AD:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [1-, 1+, 2+, 2-]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t37 -- a37 red
  - a42 -- -t42 black
  - -t54 -- -b54 black
  - j20 -- h16 yellow [h-70, v-40]
  - j41 -- f49 blue
  - j14 -- -b14 black
  - j51 -- -b51 black
  - AD.1+ -- j16 yellow
  - AD.1- -- -b13 black
  - AD.2+ -- j49 blue
  - AD.2- -- -b52 black
```

</details>

| 信号 | 20K のピン | 9K のピン | 替わる所 |
| --- | --- | --- | --- |
| `clk` | 4 番 | 52 番 | ボードの 27 MHz (8-25) |
| リセット | 88 番 (`rst`、押すと 1) | 4 番 (`rst_n`、押すと 0) | 9K は `top_drive` を最上位にして、ボタンを `rst_n` へそのままつなぐ |
| `sq_4ma` | IO73 (ヘッダ 1 番) | IO38 (ヘッダ 1 番) | |
| `sq_24ma` | IO31 (ヘッダ 14 番) | IO57 (ヘッダ 22 番) | |

9K の制約ファイル `sim/17-drive-strength.cst`。

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "sq_4ma" 38;
IO_PORT "sq_4ma" IO_TYPE=LVCMOS33 DRIVE=4;
IO_LOC "sq_24ma" 57;
IO_PORT "sq_24ma" IO_TYPE=LVCMOS33 DRIVE=24;
```

- 9K の FPGA (GW1NR-9) のデータシート (DS117) の表 2-1・表 3-12 も、LVCMOS33 の強さは 4・8・12・16・24 mA、V<sub>OL</sub> 0.4 V・V<sub>OH</sub> V<sub>CCIO</sub> − 0.4 V で、20K と同じ。
  表 3-18 は、出力の最高の周波数を負荷 30 pF で 4 mA のとき 150 MHz、それより強いと 300 MHz としている
- 9K の合成・配置配線は `synth_gowin -top top_drive`、`--device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C`、`gowin_pack -d GW1N-9C`。
  yosys 0.70+16 の合成を nextpnr に通すと、LUT4 21・ALU 10・DFF 10、最高の周波数の見積りは 203.71 MHz (27 MHz で PASS)
- 9K で IO57 の `DRIVE` だけを変えて `.fs` (728 行) を比べると、DRIVE=4 と違う行は 6: 5・8: 5・12: 5・16: 3・24: 4 で、6 と 8 は 1 行も違わなかった
- ブレッドボード: IO38 (1 番ピン) は 20 列、IO57 (22 番ピン) は 41 列の j の穴から、それぞれ左の 16 列 (h の穴)・右の 49 列 (f の穴) へ短い線を渡す。
  C<sub>1</sub> は i の行、C<sub>2</sub> は g の行に寝かせ、14 列・51 列を GND のレールへ。AD3 の 1+・2+ は 16 列・49 列
- 電池は左の 1〜5 列に置く。D<sub>1</sub> は `c1`→`c5`、+ レールからボードの `5V` (31 番ピン) へは 37 列へ下ろす
- **右の列の `IO79`〜`IO86` (BANK3) は 1.8 V** (8-5) なので、この題の 2 本には使わない。IO38・IO57 は 3.3 V のピン
- 9K の書き込みのボードの名前は `tangnano9k` (未実行)

</details>

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Scope | 1+ に IO73 (4 mA)、2+ に IO31 (24 mA)。1−・2− は GND |
| 縦軸 | 両方 500 mV/div、0 V を中央から 3 目盛下に置く。3.3 V が画面の上の近くに来る |
| 時間軸 | 500 ns/div。トリガの点を左から 1 目盛の所に置く |
| トリガ | 2+ (24 mA) の立ち上がり、1.65 V |
| Measurements | Rise Time (10〜90 %)、Maximum |

## Scope に見えるはずの画面

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/scope/17-drive-strength.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 同じ方形波でも、4 mA のピンは 4.7 nF をゆっくり充電する (目安のモデル)
time: 500ns/div
trigger: ch2 rising 1.65V at -4div
ch1: {wave: square 50kHz 1.65V offset 1.65V | rc 470ns, range: 500mV/div, position: -3div}
ch2: {wave: square 50kHz 1.65V offset 1.65V | rc 78ns, range: 500mV/div, position: -3div}
measure: [rise, vmax]
```

</details>

- 図は、データシートから作った抵抗の上限 (100 Ω と 16.7 Ω) と 4.7 nF の RC の充電で描いた**目安**である
- 立ち上がり (10〜90 %) は CH1 (4 mA) が 1.032 µs、CH2 (24 mA) が 171.4 ns。上の表の 2.2 τ と合う
- 実物の出力は抵抗より速く立ち上がるので、測った値はこれより短いはずである。測ったら `data:` で重ねる

## 実機で確かめる手順

1. `sim/17-drive-strength-20k.cst` のまま書き込み、図3 と同じ設定で 2 本の立ち上がりを測る
2. IO31 の `DRIVE` を 8・12・16 に変えて書き込み直し、立ち上がりを並べる (1 回ごとに 3 手を回す。8-4)
3. コンデンサを外して同じことをする。立ち上がりが AD3 の帯域 (目安 39 ns) より速くなり、強さの差が読めなくなるはずである

## 見るべき値

計算値とシミュレーションの値。実機で測っていない。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| 方形波の周波数 | 50 kHz (H 270・L 270 クロック) | 27 MHz ÷ 540 (計算)。シミュレーションで確かめた |
| IO73 (4 mA) の立ち上がり | 1.03 µs 以下 (目安)。実測は「測って書く」 | 0.4 V ÷ 4 mA × 4.7 nF × 2.2 (計算) |
| IO31 (24 mA) の立ち上がり | 172 ns 以下 (目安)。実測は「測って書く」 | 0.4 V ÷ 24 mA × 4.7 nF × 2.2 (計算) |
| H の電圧 | 3.3 V に近い (目安)。実測は「測って書く」 | 負荷は容量だけで、直流は流れない |
| DRIVE を変えたビットストリーム | 2〜4 行が変わる。6 は 8 と同じ | `gowin_pack` の `.fs` を比べた |

## シミュレーションでの確かめ

Verilator 5.042・Yosys 0.33・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63・gowin_pack で、`sim/17-drive-strength.v` `sim/17-drive-strength-tb.v` `sim/17-drive-strength-20k.v` (`top_drive` をそのまま入れ、ボタンの向きだけ反転する最上位) `sim/17-drive-strength-20k.cst` を走らせ直した。
9K の分は `sim/17-drive-strength.cst`。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`) | 警告 0 件 | 0 件 | 合った |
| H・L のクロック数 (5400 クロック) | 2700・2700、2 本の違い 0 | 同じ | 合った |
| 20K の配置配線 (0.70+16) | LUT4 20・ALU 10・DFF 10・IOB 4・397.14 MHz | 同じ。2026-12-14 に打ち直すと 413.91 MHz (27 MHz で PASS)。`.fs` は 1,358 行 | 合った (最高の周波数は打ち直しで変わる) |
| 20K の `.fs` の違う行 (`sq_24ma` の DRIVE を 4 と比べて) | 6: 4・8: 4・12: 3・16: 2・24: 3、6 と 8 は 0 | 同じ (2026-12-14 に打ち直した) | 合った |
| 9K の配置配線 (0.70+16 の `json`) | LUT4 21・ALU 10・DFF 10・203.71 MHz | 同じ (IOB 4) | 合った |
| 9K の `.fs` の違う行 (DRIVE=4 と比べて) | 6: 5・8: 5・12: 5・16: 3・24: 4、6 と 8 は 0 | 同じ | 合った |
| 図3 の立ち上がり | 1.032 µs・171.4 ns | scope フェンスの `check` で同じ | 合った |
| 2.2 τ の計算 | 1.03 µs・172 ns | 2.197 × 470 ns = 1.033 µs、2.197 × 78.3 ns = 172 ns | 合った |

立ち上がりは計算と図のモデルだけで、LTspice は回していない (抵抗 1 本と容量 1 個の充電で、式で決まる)。実物の出力の形は確かめていない。

## 出典

自作。

- 20K の選べる強さ・V<sub>OL</sub>・V<sub>OH</sub>: Gowin の [GW2AR series of FPGA Products Data Sheet (DS226)](https://cdn.gowinsemi.com.cn/DS226E.pdf) (DS226-2.7E) の表 2-1・表 3-11
- 9K の選べる強さ・V<sub>OL</sub>・V<sub>OH</sub>・出力の最高の周波数: Gowin の [GW1NR series of FPGA Products Data Sheet (DS117)](https://cdn.gowinsemi.com.cn/DS117E.pdf) の表 2-1・表 3-12・表 3-18
- 配置配線とビットストリーム: [nextpnr](https://github.com/YosysHQ/nextpnr)・[Apicula](https://github.com/YosysHQ/apicula)
- AD3 のオシロの帯域の扱い: CONTRIBUTING.md の「段と周波数」 (8-13 と同じ)

参考: [時定数 (Wikipedia)](https://ja.wikipedia.org/wiki/時定数)

---
book: fpga
chapter: 0
id: 0-10
title: 開いた道具で FPGA を合成する — Yosys と nextpnr
tier: 200
source: 自作
board: BB
device: FPGA
---

# 0-10 開いた道具で FPGA を合成する — Yosys と nextpnr

FPGA のメーカーは自前の道具 (Tang Nano 20K なら Gowin EDA) を配っているが、中身の見えない道具で、入れるのに登録が要ることもある。
この本は、ソースの公開された**開いた道具**を使う。合成の Yosys、配置配線の nextpnr、Tang Nano のビットストリームを作る Apicula (`gowin_pack`) だ。
3 つは **OSS CAD Suite** という 1 つの包みにまとめて配られている。

この題では、OSS CAD Suite を入れ、1-6 の全加算器を Tang Nano 20K 向けに、合成から書き込む直前のファイルまで通す。
ボードはまだ要らない。書き込みと点灯は 8-3・8-4 で行う。
Tang Nano 9K で組むときは、題の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

この題の本体は PC の中で道具を回すだけで、ボードは要らない。8-3・8-4 を済ませて書き込んで確かめるときのために、回路図と実体配線図を「見るべき値」の前に置く。
Analog Discovery 3 とロジックアナライザの画面の図は付けない。結果はボードの LED 2 つで見え、時間で変わらない組み合わせ回路なので、波形を見る物が無い。

> [!NOTE]
> 書き込み (`openFPGALoader`) と、ボードでの点灯は実行していない。合成・配置配線・ビットストリームまでを PC で回した。

## 説明

| 段 | 道具 | 入る物 | 出る物 |
| --- | --- | --- | --- |
| 1. 合成 | Yosys (`synth_gowin`) | Verilog | LUT と FF のネットリスト (`fa_top.json`) |
| 2. 配置配線 | nextpnr-himbaechel | ネットリストと制約ファイル (`fa_top.cst`) | 置き場所と配線を決めたネットリスト (`pnr.json`) |
| 3. ビットストリーム | `gowin_pack` (Apicula) | `pnr.json` | FPGA に書く設定 (`fa_top.fs`) |
| 4. 書き込み | openFPGALoader | `fa_top.fs` | 動いている FPGA (8-4) |

- **合成**は、Verilog を FPGA の部品 (LUT・FF・入出力のバッファ) の組み合わせに直す。どこに置くかはまだ決めない
- **配置配線**は、部品を FPGA の中のどの場所に置き、どの配線でつなぐかを決める。ピンの番号は制約ファイルで決める (8-5)
- **ビットストリーム**は、決めた置き場所と配線を、FPGA に書き込む 0 と 1 の並びに直したもの
- Tang Nano 20K の FPGA は GW2AR-18 (型番 `GW2AR-LV18QN88C8/I7`)。道具には型番と系列 (`GW2A-18C`) を渡し、合成には `-family gw2a` を足す (8-25)

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/00-tools/plantuml/10-open-synthesis.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "fa_top.v\nfull_adder.v\nhalf_adder.v" as V #FFF8E1
rectangle "Yosys\nsynth_gowin" as Y #E8F0FE
rectangle "fa_top.cst\n(ピンの番号)" as C #FFF8E1
rectangle "nextpnr-himbaechel" as N #E8F0FE
rectangle "gowin_pack" as G #E8F0FE
rectangle "fa_top.fs" as F #E6F4EA
rectangle "openFPGALoader\n(8-4。この題ではしない)" as L #EEEEEE

V --> Y
Y --> N : fa_top.json
C --> N
N --> G : pnr.json
G --> F
F --> L
@enduml
```

</details>

## 1. OSS CAD Suite を入れる

[OSS CAD Suite の Release](https://github.com/YosysHQ/oss-cad-suite-build/releases) は毎日出る。この題は `2026-10-14` の版で確かめた。
Linux (WSL2 を含む) なら、次の 3 行で入る。Windows 用 (`oss-cad-suite-windows-x64-….tgz`) もある (この題では試していない)。

```bash
# WSL2 の bash
wget https://github.com/YosysHQ/oss-cad-suite-build/releases/download/2026-10-14/oss-cad-suite-linux-x64-20261014.tgz
tar xzf oss-cad-suite-linux-x64-20261014.tgz
source oss-cad-suite/environment
```

- `source oss-cad-suite/environment` は、その端末の `PATH` の前に OSS CAD Suite の `bin` を足す。端末を開き直したら、もう一度打つ
- OS の `apt` で入れた Yosys (Ubuntu 24.04 なら 0.33) があっても、`environment` を読んだ端末では OSS CAD Suite の物が先に見つかる。どちらを使ったかは `yosys -V` で確かめる
- 版は日付で固定する。毎日の版で結果の数が少しずつ変わる (8-4 で LUT の数が版で変わった)

```bash
# WSL2 の bash
yosys -V
nextpnr-himbaechel --version
```

確かめた版は、Yosys `0.70+16`、nextpnr `nextpnr-0.11.1-63-g44a6c739`、Apicula `0.35.dev3` (パッケージの名前から読んだ)。

## Verilog

回路は 1-6 の全加算器 (`full_adder.v` と `half_adder.v` はそのまま)。ボードにつなぐ最上位だけを足す。

```verilog
// fa_top.v  1-6 の全加算器を Tang Nano のピンにつなぐ最上位 (20K と 9K で同じ)
// スイッチ 3 つ (押すと 0) を a・b・cin に、ボードの LED 2 つ (0 で点く) を sum・cout にする
module fa_top (
    input  wire [2:0] sw_n,    // sw_n[0] = a、sw_n[1] = b、sw_n[2] = cin。0 で入
    output wire [1:0] led_n    // led_n[0] = sum、led_n[1] = cout。0 で点灯
);
    wire a   = ~sw_n[0];
    wire b   = ~sw_n[1];
    wire cin = ~sw_n[2];
    wire sum;
    wire cout;
    full_adder u_fa (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));
    assign led_n = ~{cout, sum};
endmodule
```

- スイッチはプルアップで、入れると 0 になる。ボードの LED は 0 で点く (8-4)。どちらも反転してから全加算器に渡す
- 名前の末尾の `_n` は「0 で働く」の印。この本の決まり

制約ファイル `fa_top.cst` (抜粋)。スイッチは 8-6 の TD4 と同じ IO26・IO25・IO28 (ヘッダの 11・10・9 番)、LED はボードの 15・16 番。

```text
IO_LOC "sw_n[0]" 26;
IO_PORT "sw_n[0]" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "led_n[0]" 15;
IO_PORT "led_n[0]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
```

20K のヘッダのピンは全部 3.3 V だ (8-2)。IO15〜IO20 はボードの LED と共用なので、スイッチには使わない (8-25)。

## 動かす

3 つの段を `Makefile` にまとめた。`make` で 1 から 3 まで回り、途中で落ちれば止まる。

```make
# Makefile  合成 → 配置配線 → ビットストリームを 1 本で回す (Tang Nano 20K。書き込みはしない。抜粋、clean は省いた)
TOP    = fa_top
SRC    = fa_top.v full_adder.v half_adder.v
DEVICE = GW2AR-LV18QN88C8/I7
FAMILY = GW2A-18C

all: $(TOP).fs

$(TOP).json: $(SRC)
    yosys -p "read_verilog $(SRC); synth_gowin -family gw2a -top $(TOP) -json $@" -l synth.log

pnr.json: $(TOP).json $(TOP).cst
    nextpnr-himbaechel --json $< --write $@ --device $(DEVICE) \
        --vopt family=$(FAMILY) --vopt cst=$(TOP).cst -l pnr.log

$(TOP).fs: pnr.json
    gowin_pack -d $(FAMILY) -o $@ $<
```

- `Makefile` の字下げは**タブ**で書く (空白だと `make` が読めない)。本文は Markdown の決まりで空白にして見せている。原本の `sim/10-open-synthesis-20k.mk` はタブ
- `-l synth.log` と `-l pnr.log` で、画面に流れる報告をファイルに残す。数を読むのはこのファイルから
- 合成の前に、いつもどおり `verilator --lint-only -Wall fa_top.v full_adder.v half_adder.v` を掛けた。警告は 0 件だった

### 合成の報告 (`synth.log`)

```text
       10 cells
        3   $scopeinfo
        3   IBUF
        2   LUT3
        2   OBUF
```

- LUT3 が 2 個。sum と cout が、どちらも 3 入力 (a・b・cin) の関数だからだ。スイッチと LED の反転は LUT の表に入り、別の部品にならない
- `$scopeinfo` は、module の階層 (`u_fa` など) の名前を残す印で、回路の部品ではない
- OS の Yosys 0.33 は `synth_gowin` に `-family` の指定が無く (`Unknown option`)、20K の合成はできなかった。OSS CAD Suite の Yosys を使う

### 配置配線の報告 (`pnr.log`)

```text
Info:                  IOB:       5/    384     1%
Info:                 LUT4:       2/  20736     0%
Info:                  ALU:       0/  15552     0%
Info:                  DFF:       0/  15552     0%
Info: No Fmax available; no interior timing paths found in design.
```

- IOB (ピンのバッファ) 5 本は、スイッチ 3 本と LED 2 本。LUT4 2 個は、合成の LUT3 2 個が 4 入力の LUT に置かれたもの
- フリップフロップが無いので、最高の動作周波数 (Fmax) は出ない。「クロックで区切られた道が無い」と言っている。Fmax の読み方は 9-3
- 制約ファイルの `led_n[0]` を 15 番から 17 番 (ボードの 3 個目の LED) に書き換えると、出力のバッファの置き場所 (`pnr.json` の `NEXTPNR_BEL`) が `X0Y46/IOBA` から `X0Y48/IOBA` に移った。制約ファイルが効いていることが、こうして確かめられる

### ビットストリーム

`fa_top.fs` は 4,618,782 バイトだった。8-25 の点滅の回路と同じ大きさだ。ビットストリームは FPGA の全部の設定を並べたもので、回路が小さくても大きさは変わらない。
`gowin_pack` は `Numpy is not available` などの警告を出すが、遅くなるだけで結果は変わらない (8-4)。

## 回路図と実体配線図 (書き込んで確かめるとき)

8-4 の手順で書き込んで確かめるときの配線。ボードの置き方 (`@ b10`) と電池の配線は 8-3 の「電池で動かす」と同じで、DIP スイッチの置き方は 8-6 と同じ。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/00-tools/circuit/10-open-synthesis-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 DIP スイッチ 3 つで IO26・IO25・IO28 を GND に落とす
parts:
  U1: tang-nano-20k 8,6
  SW1: dip-switch4 5.8,5.88 mirror
  G1: ground 5,6.8
  G2: ground 9.8,4
wires:
  - SW1.A2 -| 6.6,5.75
  - U1.IO28 -- 6.6,5.75
  - SW1.A3 -| 6.6,6
  - U1.IO25 -- 6.6,6
  - SW1.A4 -| 6.6,6.25
  - U1.IO26 -- 6.6,6.25
  - SW1.B2 -| 5,6.8
  - SW1.B3 -| 5,6.8
  - SW1.B4 -| 5,6.8
  - U1.GND39 -| 9.8,4
```

</details>

- DIP スイッチの k 番は `Ak` と `Bk` の間の接点。A の側を FPGA のピンへ、B の側をまとめて GND に落とす。プルアップの抵抗は FPGA の中 (`PULL_MODE=UP`) なので、図に抵抗は無い
- 4・3・2 番のスイッチが `sw_n[0]` (a、IO26)・`sw_n[1]` (b、IO25)・`sw_n[2]` (cin、IO28)。1 番は使わない
- 図に無い物: sum と cout のボードの LED (15・16 番) は、ボードの上で FPGA につながっている。計器はつながない

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から給電と書き込み |
| SW1 | DIP スイッチ 4 回路 | 1 | a・b・cin (3 回路を使う) |
| — | ブレッドボード (full、63 列) | 1 | DIP スイッチまで入れると half (30 列) には収まらない (8-6) |
| — | ジャンパ線 | 9 本 | GND の 4 本、DIP スイッチの 3 本、電池の + の 2 本 |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源 (8-3)。リード線をブレッドボードに挿す |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める (8-3) |

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/00-tools/breadboard/10-open-synthesis-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図2 DIP スイッチ 3 つを 9〜11 番ピン (IO28・IO25・IO26) へ。電池でも動かせる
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
  SW1: dip-switch4 @ e32 r180
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - a32 -- -t32 black
  - a33 -- -t33 black
  - a34 -- -t34 black
  - j18 -- j34 orange [v17]
  - j19 -- j33 yellow [v10]
  - j20 -- j32 orange [v3]
```

</details>

- DIP スイッチは溝をまたいで 32〜35 列に挿す (8-6 と同じ)。下の列 (j 行) にヘッダの 9〜11 番ピン (IO28・IO25・IO26、18〜20 列) から橙と黄の線を引き、
  上の列は a 行から上の − レール (GND) へ落とす。ON にするとピンが 0 になる (FPGA の中のプルアップ、`PULL_MODE=UP`)。35 列のスイッチは使わない
- 32・33・34 列のスイッチが `sw_n[0]` (a、IO26)・`sw_n[1]` (b、IO25)・`sw_n[2]` (cin、IO28)
- sum と cout はボードの LED (15 番・16 番) に出るので、ブレッドボードに LED は要らない
- 電池の配線は 8-3 と同じ (D<sub>1</sub> は USB と電池を同時につないだときの逆流止め。`5V` から入れて動くかは未確認)。
  赤は電池から `5V` までの + だけで、IO には引かない
- 線の色: 黒は GND だけ。橙と黄は DIP スイッチ

### Tang Nano 9K で組むとき

<details><summary>9K の回路図・実体配線図・ピンの表・制約ファイル・合成の結果 (図3・図4)</summary>

9K (8-2) では、置き方と電池の配線が 8-3 の「Tang Nano 9K で組むとき」と同じになる (`@ b1`)。DIP スイッチは 28〜31 列に挿し、ヘッダの 18〜20 番ピン (IO53・IO54・IO55) から線を引く。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/00-tools/circuit/10-open-synthesis-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図3 Tang Nano 9K で組むとき。DIP スイッチで IO53・IO54・IO55 を GND へ
parts:
  U1: tang-nano-9k 8,6
  SW1: dip-switch4 5.8,7.63 mirror
  G1: ground 5,8.55
  G2: ground 9.8,9.1
wires:
  - SW1.A2 -| 6.6,7.5
  - U1.IO53 -- 6.6,7.5
  - SW1.A3 -| 6.6,7.75
  - U1.IO54 -- 6.6,7.75
  - SW1.A4 -| 6.6,8
  - U1.IO55 -- 6.6,8
  - SW1.B2 -| 5,8.55
  - SW1.B3 -| 5,8.55
  - SW1.B4 -| 5,8.55
  - U1.GND -| 9.8,9.1
```

</details>

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/00-tools/breadboard/10-open-synthesis-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図4 Tang Nano 9K で組むとき。DIP スイッチ 3 つを 55・54・53 番へ。電池でも動かせる
board: full
parts:
  U1: tang-nano-9k @ b1
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky c34 c37 1N5819 cap=below:1,0
  SW1: dip-switch4 @ e28 r180
wires:
  - BAT.+ -- a34 red
  - BAT.- -- -t39 black
  - a37 -- +t37 red
  - +t18 -- a18 red
  - a23 -- -t23 black
  - a28 -- -t28 black
  - a29 -- -t29 black
  - a30 -- -t30 black
  - j18 -- j30 orange [v17]
  - j19 -- j29 yellow [v10]
  - j20 -- j28 orange [v3]
```

</details>

- 28・29・30 列のスイッチが `sw_n[0]` (a、55 番)・`sw_n[1]` (b、54 番)・`sw_n[2]` (cin、53 番)。31 列のスイッチは使わない
- D<sub>1</sub> は 34〜37 列に置いた (8-3 の 9K の図の 26〜29 列は DIP スイッチの GND の線と重なるため)
- 部品は 20K と同じで、U1 を Sipeed Tang Nano 9K (GW1NR-9) に替える

| 信号 | 20K のピン | 9K のピン | 9K の制約ファイル |
| --- | --- | --- | --- |
| `sw_n[0]` (a) | IO26 (ヘッダの 11 番、20 列) | 55 番 (ヘッダの 20 番、20 列) | `IO_LOC "sw_n[0]" 55;` |
| `sw_n[1]` (b) | IO25 (ヘッダの 10 番、19 列) | 54 番 (ヘッダの 19 番、19 列) | `IO_LOC "sw_n[1]" 54;` |
| `sw_n[2]` (cin) | IO28 (ヘッダの 9 番、18 列) | 53 番 (ヘッダの 18 番、18 列) | `IO_LOC "sw_n[2]" 53;` |
| `led_n[0]` (sum) | 15 番 (ボードの LED) | 10 番 (ボードの LED) | `IO_LOC "led_n[0]" 10;` |
| `led_n[1]` (cout) | 16 番 (ボードの LED) | 11 番 (ボードの LED) | `IO_LOC "led_n[1]" 11;` |

- Verilog (`fa_top.v`) は 1 行も変えない。ボタンを使わない回路なので、ボタンの向きの違い (8-25) も関わらない。制約ファイルは `sim/10-open-synthesis.cst`
- 55・54・53 番は 3.3 V の IO だ。**9K の右の列の IO79〜IO86 は 1.8 V** なので割り当てない (0-3)
- `Makefile` は 2 行を替え、合成の `-family gw2a` を消す (`sim/10-open-synthesis.mk`)

```make
DEVICE = GW1NR-LV9QN88PC6/I5
FAMILY = GW1N-9C
```

9K の結果:

| 見る所 | 9K の値 |
| --- | --- |
| 合成 (Yosys 0.70+16) | 10 cells (`$scopeinfo` 3・IBUF 3・LUT3 2・OBUF 2)。20K と同じ |
| 合成 (OS の Yosys 0.33) | 7 個 (IBUF 3・LUT3 2・OBUF 2)。`$scopeinfo` は出ない |
| 配置配線 | IOB 5 / 276・LUT4 2 / 8640・ALU 0 / 6480・DFF 0 / 6480、Fmax なし |
| `led_n[0]` を 10 番から 13 番に書き換える | 出力の置き場所が `X0Y14/IOBA` から `X0Y20/IOBB` に移る |
| `fa_top.fs` | 2,069,320 バイト (8-4 の点滅の回路と同じ) |
| ボードの名前 | `tangnano9k` (`openFPGALoader -b tangnano9k`。未実行) |

</details>

## 見るべき値

| 確かめること | 値 |
| --- | --- |
| 道具の版 | Yosys 0.70+16、nextpnr 0.11.1-63、Apicula 0.35.dev3 (OSS CAD Suite 2026-10-14) |
| `make` の終了コード | 0 |
| 合成 | IBUF 3・LUT3 2・OBUF 2 (と `$scopeinfo` 3) |
| 配置配線 | IOB 5・LUT4 2・ALU 0・DFF 0、Fmax なし |
| `fa_top.fs` | 4,618,782 バイト |
| 書き込んで、スイッチで LED が点くか | 測って書く (8-4 の手順で書き込む) |

書き込んだら、スイッチの 8 通りで LED が 1-6 の真理値表のとおりに点くかを見る (sum が LED0、cout が LED1。点いているのが 1)。

## シミュレーションでの確かめ

回路は `sim/10-open-synthesis.v`、20K の制約ファイルは `sim/10-open-synthesis-20k.cst`、`Makefile` は `sim/10-open-synthesis-20k.mk` に置いた
(9K は `sim/10-open-synthesis.cst` と `sim/10-open-synthesis.mk`)。
作業用のフォルダに本文の名前 (`fa_top.v` ほか) で写し、OSS CAD Suite 2026-10-14 の `environment` を読んだ端末で `make` を回した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (Verilator 5.042) | 警告 0 件 | 0 件 | 合った |
| `make` (20K) | 終了コード 0 | 0 | 合った |
| 合成 (Yosys 0.70+16、20K) | 10 cells (`$scopeinfo` 3・IBUF 3・LUT3 2・OBUF 2) | 同じ | 合った |
| 合成 (Yosys 0.33、20K) | `-family` が無く通らない | `Unknown option` | 合った |
| 配置配線 (20K) | IOB 5 / 384・LUT4 2 / 20736・Fmax なし | 同じ | 合った |
| 制約を 17 番に変える (20K) | 出力の置き場所が変わる | `X0Y46/IOBA` → `X0Y48/IOBA` | 合った |
| `fa_top.fs` (20K) | 4,618,782 バイト | 同じ | 合った |
| 9K の合成 (Yosys 0.70+16 / 0.33) | 10 cells / 7 個 | 同じ | 合った |
| 9K の配置配線 | IOB 5 / 276・LUT4 2・Fmax なし | 同じ | 合った |
| 9K で制約を 13 番に変える | 出力の置き場所が変わる | `X0Y14/IOBA` → `X0Y20/IOBB` | 合った |
| 9K の `fa_top.fs` | 2,069,320 バイト | 同じ | 合った |

この全加算器の論理そのものは、1-6 で 8 通りを確かめてある。この題では配置配線の後のシミュレーションはしていない。

## 出典

自作。道具は [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build) の 2026-10-14 の版。
打ち方 (`--device` と `--vopt family`、`gowin_pack -d`) は [Apicula](https://github.com/YosysHQ/apicula) の README と 8-4・8-25 による。
スイッチ・LED の番号は 8-6・8-25 の制約ファイルと同じ (元は Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) と [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example))。

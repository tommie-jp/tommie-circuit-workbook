---
book: fpga
chapter: 15
id: 15-4
title: フレームバッファ — 160 × 120 の絵をブロック RAM に置いて HDMI に出す
tier: 200
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-17
---

# 15-4 フレームバッファ — 160 × 120 の絵をブロック RAM に置いて HDMI に出す

> [!WARNING]
> **この題は実機で組んでいない。** 絵を読み出して TMDS にする部分は Verilator の lint を通し、Icarus Verilog で 4 画面ぶんシミュレーションして、
> 出てきた全部の画素を元の絵と比べた。PLL・OSER10・差動の出力を含む最上位は yosys の合成・nextpnr の配置配線・`gowin_pack` のビットストリーム作りまで、
> Tang Nano 20K と 9K の両方で手元の PC で通した。
> **書き込みと、モニタに絵が出るかは確かめていない。** 「見るべき値」の実機の欄は「測って書く」。

8-19 のカラーバーは、画面の位置 `x` から色を**その場で計算**していた。計算で作れる絵は縞や市松くらいで、円や字や、あとから描き足した点は出せない。

そこで絵を**メモリに置く**。画面の 1 画素にメモリの 1 語を割り当て、走査に合わせて読み出して出す。このメモリを**フレームバッファ**と呼ぶ。
メモリに書けば画面が変わるので、絵を描く回路は「どの番地に何色を書くか」だけを考えればよくなる。

この題では 160 × 120 画素・1 画素 3 ビットの絵を、Tang Nano 20K の FPGA の中のブロック RAM (8-11) に置き、4 倍に引き伸ばして 8-19 の 640 × 480 の画面に出す。
走査のタイミング (`video_timing`)・TMDS の符号器 (`tmds_encoder`)・PLL と `OSER10` の最上位は 8-19 の原本をそのまま使う (ここには写さない)。
Tang Nano 9K で組むときは、題の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

Analog Discovery 3 は入れない (HDMI の線は 252 Mbps で AD3 の Logic の外。8-19 と同じ)。実体配線図は、ボードを電池で動かし、HDMI のケーブルを挿す配線 (図3) を描く。
画面の図は、シミュレーションで落とした 1 画面 (図2) にする。

## なぜ 160 × 120 か

| 絵の大きさ | 1 画素 | 要るメモリ | Tang Nano 20K のブロック RAM (828 kbit) に |
| --- | --- | --- | --- |
| 640 × 480 | 3 ビット | 921.6 kbit | 入らない |
| 320 × 240 | 3 ビット | 230.4 kbit | 入る (3 割ほどを使う) |
| **160 × 120** | **3 ビット** | **57.6 kbit** | **入る (5 個 / 46 個)** |

- 3 ビットは赤・緑・青が 1 ビットずつで、8 色。8-19 のカラーバーと同じ 8 色が出る
- 画面と同じ 640 × 480 を置くには、FPGA の外のメモリが要る。20K ならパッケージの中の SDRAM (15-3)、9K なら同じくパッケージの中の PSRAM (15-2) に置く。
  読み書きの手順が増えるだけで、「座標から番地を作って読む」というこの題の仕組みは同じである
- 外のメモリは 20K と 9K で別物だが、この題は外のメモリを使わない。絵はブロック RAM に置くので、同じ Verilog が 20K でも 9K でも入る (下の「合成・配置配線」)

## 仕組み

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/plantuml/04-framebuffer-hdmi.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 座標から番地を作って RAM を読む。同期は RAM の遅れと同じ 1 クロックだけ遅らせる

rectangle "video_timing (8-19)\nx 0〜799・y 0〜524" as TM
rectangle "番地を作る\n(y ÷ 4) × 160 + (x ÷ 4)" as AD #E6F4EA
rectangle "fb_ram\n19 200 語 × 3 ビット\n(ブロック RAM)" as RAM #FFF8E1
rectangle "1 クロック遅らせる\n(FF 3 個)" as DL #E6F4EA
rectangle "tmds_encoder × 3 (8-19)" as ENC
rectangle "fb_pen\n1 フレームに 1 画素を書く" as PEN #FFF8E1

TM --> AD : x・y
AD --> RAM : raddr
RAM --> ENC : rgb (1 クロック後)
TM --> DL : de・hsync・vsync
DL --> ENC : 色と同じクロックにそろった同期
PEN --> RAM : we・waddr・wdata
TM --> PEN : 見える所の終わり
@enduml
```

</details>

### 座標から番地を作る

絵を 4 倍に引き伸ばすには、画面の座標を 4 で割る。2 進数では**下の 2 ビットを捨てるだけ**で、割り算の回路は要らない。
画面の `x` = 80〜83 の 4 画素はどれも絵の 20 列めを読むので、絵の 1 画素が画面では 4 × 4 の四角になる。

番地は「行の番号 × 1 行の画素数 + 列の番号」。160 = 128 + 32 なので、掛け算は**シフト 2 つの足し算**になる。

```verilog
    wire [7:0] fx = x[9:2];          // 0〜159 (見える所で)
    wire [7:0] fy = y[9:2];          // 0〜119
    // 番地 = fy × 160 + fx。160 = 128 + 32 なので、掛け算はシフト 2 つの足し算になる
    wire [14:0] raddr = {fy[6:0], 7'd0} + {2'd0, fy[6:0], 5'd0} + {7'd0, fx};
```

### RAM の 1 クロックの遅れを合わせる

ブロック RAM は、番地を渡した**次のクロック**で値を出す (8-11)。`x` = 80 のクロックで渡した番地の色は、`x` = 81 のクロックに出てくる。
一方、`de`・`hsync`・`vsync` は `x` からその場で決まる。そのまま符号器に渡すと、**色だけが 1 画素遅れる**。

| クロック | `x` | `raddr` | RAM の出す `rgb` | そのままの `de` | 1 クロック遅らせた `de` |
| --- | --- | --- | --- | --- | --- |
| n | 0 | 160 | (前の行の残り) | 1 | 0 |
| n + 1 | 1 | 160 | `x` = 0 の色 | 1 | 1 |
| n + 2 | 2 | 160 | `x` = 1 の色 | 1 | 1 |

(`y` = 4 の行。シミュレーションで 1 クロックずつ出した値)

直し方は、**遅れていない側を同じだけ遅らせる**こと。同期の 3 本をフリップフロップ 1 段に通す。

```verilog
    // RAM は 1 クロック遅れて色を出す。de・hsync・vsync も 1 クロック遅らせて、色と同じクロックにそろえる
    reg [2:0] sync_d;
    always @(posedge clk) sync_d <= {vsync, hsync, de};
```

画面全体が 1 クロック (40 ns) 遅れるが、色と同期が一緒に遅れるので、モニタから見れば何も変わらない。
回路の段を増やしたら、並んで走る信号も同じ段数だけ遅らせる。パイプライン (2-19) の決まりと同じである。

### フレームバッファ

```verilog
module fb_ram #(
    parameter INIT = "04-framebuffer-image.hex"
) (
    input             clk,
    input             we,          // 1 のクロックで waddr に wdata を書く
    input      [14:0] waddr,
    input      [2:0]  wdata,
    input      [14:0] raddr,
    output reg [2:0]  rdata        // raddr を渡した次のクロックで出る
);
    reg [2:0] mem [0:19199];       // 160 × 120 = 19 200 語

    initial $readmemh(INIT, mem);

    always @(posedge clk) begin
        if (we) mem[waddr] <= wdata;
        rdata <= mem[raddr];
    end
endmodule
```

- 読み口と書き口が別の RAM (10-13)。画面が読んでいる最中でも、別の番地に書ける
- 初めの絵は `$readmemh` で入れる (8-24)。`sim/04-framebuffer-image.py` が、1 行に 16 進 1 桁の 19,200 行のファイルを作る。
  絵は、縁の白い枠・上のカラーバー・真ん中の円・斜めの線・下の市松
- 合成すると、この配列は 4 ビット幅のブロック RAM (`DPB`) 5 個になった (4,096 語 × 5 個で 19,200 語が入る)

### 書く側 — ペン

`fb_pen` は、絵の上を斜めに進んで縁で跳ね返る点。**1 フレームに 1 回、今いる番地に白 (7) を書いて 1 画素進む。**
消さないので、通った跡が白い線になって残る。60 フレームで 60 画素、1 秒に画面の幅の 3 分の 1 ほど進む。

書くのは、見える所が終わった最初のクロック (`x` = 0、`y` = 480) にした。画面を読んでいる途中で絵を書き換えると、
動く物では上半分が古い絵、下半分が新しい絵になることがある。**書き換えは見えない所 (縦の空き) で済ませる**のが定石である。
この RAM は読み書きが同時にできるので、1 画素だけなら途中で書いても乱れないが、定石の形にしておく。

## 動かす (シミュレーション)

`sim/04-framebuffer-tb.v` は、PLL や `OSER10` を除いた画素のクロックの部分 (`fb_core`) を 4 画面ぶんシミュレーションする。
10 ビットの TMDS を元の 8 ビットに戻し、見える画素の色を 1 画面ずつファイルに落とす。`sim/04-framebuffer-compare.py` が、
元の絵を 4 倍に引き伸ばしたものと 307,200 画素を 1 つずつ比べる。

```bash
# WSL2 の bash
python3 04-framebuffer-image.py > 04-framebuffer-image.hex
iverilog -g2012 -o tb 04-framebuffer-tb.v 04-framebuffer-core.v 04-framebuffer-ram.v \
    ../../08-fpga-board/sim/19-hdmi-timing.v ../../08-fpga-board/sim/19-hdmi-tmds.v
vvp tb
python3 04-framebuffer-compare.py . screen.png
```

```text
ALIGN = 1: 1 画面 (420000 クロック) の中の de 307200 クロック、hsync の 0 50400 クロック、vsync の 0 1600 クロック
落とした画面 3 枚、0x00 でも 0xFF でもない色 0、4 画面の間に書き込んだ回数 4
1 枚め: 食い違い 0 画素 / 307200、初めの絵と違う画素 16
2 枚め: 食い違い 0 画素 / 307200、初めの絵と違う画素 32
3 枚め: 食い違い 0 画素 / 307200、初めの絵と違う画素 48
```

- 走査の数は 8-19 と同じ (見える画素 307,200、`hsync` 96 クロック × 525 行、`vsync` 2 行)。同期を遅らせても数は変わらない
- **3 枚とも、307,200 画素の全部が期待した絵と合った。** 期待した絵は、初めの絵にペンの点を足したもの
- 初めの絵と違う画素は 1 枚ごとに 16 ずつ増える。ペンが絵の 1 画素を書くと、画面では 4 × 4 = 16 画素が変わる
- リセットの直後の 1 画面は比べていない。リセットの間に同期の遅らせ役に入った値が、頭の 1 画素に出るため

![図2 シミュレーションで落とした 1 枚めの画面 (640 × 480)。下の市松の左上の白い点がペンの 1 画素め](04-framebuffer-screen.png)

図2 は、試験が落とした 1 枚めを `04-framebuffer-compare.py` (Pillow) が PNG にしたもの。斜めの線は絵の 1 画素の幅で、画面では 4 画素の階段になる。

### 同期を遅らせないとどうなるか

`fb_core` の `ALIGN` を 0 にすると、同期を遅らせずに符号器へ渡す。同じ試験の結果はこうなる。

```text
1 枚め: 食い違い 4944 画素 / 307200、初めの絵と違う画素 4952
```

絵の全体が右へ 1 画素ずれ、色の変わる縁の 4,944 画素が食い違った。各行の左端には、前に読んだ番地の色が 1 画素だけ出る。
1 画素のずれは目では見逃しやすい。**全画素を比べる試験**なら 1 回で見つかる。

## 合成・配置配線

yosys 0.70+16 と nextpnr-himbaechel 0.11.1-179、`gowin_pack` (Apicula 0.37.dev29) で通した (書き込みは未実行)。
`fb_core`・`fb_ram`・初めの絵は 9K と同じ物を 1 行も変えずに使う。20K で替えるのは最上位のまわりの 2 つだけ (8-19・8-25)。

- 20K の HDMI の口のピンは本物の差動 (True LVDS) のピンなので、`top_fb` の `ELVDS_OBUF` を `TLVDS_OBUF` に書き替える (2 か所。`sed` で替える)
- 20K のボタンは押すと 1 なので、反転して `rst_n` に渡す包み `top20k` (`sim/04-framebuffer-20k.v`) で包む。PLL の値 (126 MHz) は 9K と同じまま通った

制約ファイルは 8-19 の 20K の物と同じ (`sim/04-framebuffer-20k.cst`)。`$readmemh` はファイルを今いる場所から探すので、`04-framebuffer-image.hex` のある場所で打つ。

```bash
# WSL2 の bash
sed 's/ELVDS_OBUF/TLVDS_OBUF/g' 04-framebuffer-top.v > 04-framebuffer-top-tlvds.v
yosys -p "read_verilog 04-framebuffer-top-tlvds.v 04-framebuffer-20k.v 04-framebuffer-core.v 04-framebuffer-ram.v \
    19-hdmi-timing.v 19-hdmi-tmds.v; synth_gowin -family gw2a -top top20k -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=04-framebuffer-20k.cst --freq 27
gowin_pack -d GW2A-18C -o top_fb.fs pnr.json
```

| 見る所 | この題 | 8-19 (カラーバー) |
| --- | --- | --- |
| LUT4 (nextpnr) | 431 / 20,736 | 335 |
| ALU | 196 | 178 |
| DFF | 111 | 70 |
| **BSRAM (ブロック RAM)** | **5 / 46** | 0 |
| OSER10 (`IOLOGICO`)・rPLL・CLKDIV | 3・1・1 | 3・1・1 |
| IOB | 10 | 10 |
| 画素のクロックの最高の周波数の見積り | 128.39 MHz | 147.41 MHz |
| ビットストリーム (`.fs`) の大きさ | 7,261,512 バイト | 4,618,824 バイト |

(8-19 の列は 8-19 の「Tang Nano 20K で組むとき」の値。同じ道具で打ち直して同じだった)

- **nextpnr の `BSRAM: 5/46` が、絵がブロック RAM に載った印。** LUT で作られていたら、19,200 語 × 3 ビットで LUT が何千個も増える
- `.fs` が 8-19 より 2.6 MB ほど大きい。ブロック RAM の初めの中身が入ったぶんと見られる。**初めの絵が正しく入っているかは、ビットストリームからは確かめていない**
- 最高の周波数の見積りは配置のたびに動く。使うのは 25.2 MHz で、どちらも十分に速い

## 電池で動かす

図3 は、書き込んだあとの Tang Nano 20K を単 3 電池 3 本 (4.5 V) で動かし、HDMI のケーブルでモニタへつなぐ配線。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/breadboard/04-framebuffer-hdmi-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図3 Tang Nano 20K を単 3 電池 3 本で動かし、HDMI でモニタへつなぐ
board: half
parts:
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  W2:
    type: hdmi-cable
    from: U1.HDMI
  D1: schottky b1 b5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
```

</details>

- **HDMI のケーブル (W<sub>2</sub>) は、ボードの USB-C と反対の端の HDMI の口 (Type A、ふつうの大きさ) に挿す。** 図の右へ伸びる太いケーブルで、向こうの端をモニタの HDMI の入力へ挿す。USB-C (W<sub>1</sub>、図の左) は書き込みのときだけ要る
- 置き方と電池の配線は 8-3 の「電池で動かす」と同じ (`@ b10`)。電池の + は 1 列 (`a1`) へ入れ、ショットキーダイオード D<sub>1</sub> (1N5819。`b1` がアノード、帯の側のカソードが `b5`) を通して
  上の + レール (`a5` から) へ。+ レールからボードの `5V` (並び 40、10 列) へ赤の線を下ろす。
  電池の − は上の − レールへ、ボードの `GND` (並び 39、11 列) も − レールへ
- **D<sub>1</sub> は、USB のケーブルと電池を同時につないだとき、USB の 5 V が電池へ流れ込むのを止める** (01-circuits 11-11 で Pico 2 の VSYS に入れたのと同じ考え)。
  電池の 4.5 V は D<sub>1</sub> で 0.3 V ほど下がり、`5V` には約 4.2 V が入る (計算値)。USB をつなぐと USB の 5 V のほうが高いので、ボードは USB から電気を取る
- **`5V` のピンから入れた電気でボードが動くか、4.2 V でボードの中の電源 (3.3 V ほか) が出るかは確かめていない**。
  動かないときは、ニッケル水素電池 4 本 (4.8 V) に替えるか、USB-C から給電する
- ヘッダの信号のピンには何もつながない
- ブレッドボードを流れるのはボードの電流 (100 mA 前後の見込み。測っていない) だけで、ブレッドボードの範囲 (1 穴 200 mA・全体 500 mA) に収まる

### Tang Nano 9K で組むとき

<details><summary>9K の合成の結果・実体配線図・書き込み (図4)</summary>

9K (8-2) では、同じ `top_fb` をそのまま最上位にする。HDMI の口のピンは抵抗で差動を真似る `ELVDS_OBUF` で出し、ボタンは押すと 0 なので包みは要らない。
制約ファイルは 8-19 の 9K の物と同じ (`sim/04-framebuffer.cst`)。9K のブロック RAM は 468 kbit (26 個) で、160 × 120 の絵は 5 個に入る。320 × 240 なら半分を使う。

```bash
# WSL2 の bash
yosys -p "read_verilog 04-framebuffer-top.v 04-framebuffer-core.v 04-framebuffer-ram.v \
    19-hdmi-timing.v 19-hdmi-tmds.v; synth_gowin -top top_fb -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=04-framebuffer.cst --freq 27
gowin_pack -d GW1N-9C -o top_fb.fs pnr.json
```

| 見る所 | この題 | 8-19 (カラーバー) |
| --- | --- | --- |
| LUT4 (nextpnr) | 442 / 8,640 | 336 |
| ALU | 196 | 178 |
| DFF | 96 | 55 |
| **BSRAM (ブロック RAM)** | **5 / 26** | 0 |
| OSER10 (`IOLOGICO`)・rPLL・CLKDIV | 3・1・1 | 3・1・1 |
| IOB | 10 | 10 |
| 画素のクロックの最高の周波数の見積り | 68.96 MHz | 81.17 MHz |
| ビットストリーム (`.fs`) の大きさ | 3,556,722 バイト | 2,069,362 バイト |

- 9K でも `BSRAM` は 5 個で、20K と同じ数だった。`.fs` は 8-19 より 1.5 MB ほど大きい
- 書き込みは `openFPGALoader -b tangnano9k` (8-4。未実行)。ペンを初めの位置へ戻す押しボタンは 4 番ピン (押すと 0)

図4 は、9K を電池で動かし、HDMI のケーブルでモニタへつなぐ配線。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/breadboard/04-framebuffer-hdmi-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図4 Tang Nano 9K を単 3 電池 3 本で動かし、HDMI でモニタへつなぐ
board: full
parts:
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  U1: tang-nano-9k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  W2:
    type: hdmi-cable
    from: U1.HDMI
  D1: schottky c1 c5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - -t32 -- a32 black
```

</details>

- 9K は 24 列ぶんと長いので full のブレッドボードを使う。ボードは 10 列から挿し、左の 1〜9 列を電池と D<sub>1</sub> に空ける。D<sub>1</sub> は `c1` (アノード)・`c5` (カソード)
- 赤の線は + レールからボードの `5V` (並び 31、27 列) へ下ろし、ボードの `GND` (並び 26、32 列) を − レールへ。`5V` と `GND` の場所が 20K と違う
- HDMI の口は 9K でも USB-C と反対の端にある。D<sub>1</sub> の役と、`5V` から入れて動くかを確かめていないことは 20K と同じ

</details>

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から書き込み。給電は USB-C か電池 (図3)。9K でも組める (図4) |
| — | 単 3 電池 3 本と電池ボックス | 1 | 4.5 V。USB を抜いて動かすとき |
| D<sub>1</sub> | 1N5819 (ショットキー、1 A・40 V) | 1 | USB の 5 V が電池へ流れ込むのを止める |
| — | ブレッドボード (half、30 列) | 1 | 電池と D<sub>1</sub> を挿す。9K は full (図4) |
| W<sub>2</sub> | HDMI のケーブル (Type A – Type A) | 1 | ボードの HDMI の口 (USB-C と反対の端) からモニタへ (図3) |
| — | HDMI の入力のあるモニタ | 1 | 640 × 480・60 Hz を映せる物 |

## 実機で確かめる手順

1. HDMI のケーブルを、ボードの USB-C と反対の端の口とモニタの入力に挿す (図3)。先に 8-19 のカラーバーを書き込み、モニタに映ることを確かめる。映らなければ原因は 8-19 の側 (PLL・ピン・モニタ) にある
2. `top_fb.fs` を `openFPGALoader -b tangnano20k` で書き込む (8-4)。図2 の絵が出るかを見る。結果は「測って書く」
3. 左下から白い点が右下へ進み、下の縁で跳ね返って線を残すかを見る。88 番ピンの押しボタン (S1) を押すとペンは初めの位置へ戻る (描いた線は消えない。RAM はリセットで消えない)
4. 絵が出てペンだけ動かないなら `fb_pen`、絵が左右に 1 画素ずれるなら同期の遅らせ方、絵が砂嵐なら初期値のファイルを疑う

## 見るべき値

シミュレーションと合成の値。実機の欄は測っていない。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| 絵の番地 | (y ÷ 4) × 160 + (x ÷ 4)。0〜19,199 | 計算 |
| 絵と画面の食い違い | 0 (307,200 画素 × 3 枚) | シミュレーション |
| ペンが 1 回書いて変わる画面の画素 | 16 (4 × 4) | 同上 |
| 同期を遅らせないときの食い違い | 4,944 画素 | 同上 |
| ペンの速さ | 1 フレームに絵の 1 画素 (画面の 4 画素)。60 フレームで 60 画素 | 計算値 (60.00 Hz、8-19) |
| ブロック RAM | 5 / 46 (9K は 5 / 26) | nextpnr |
| モニタに図2 の絵が出るか・ペンが進むか | 「測って書く」 | 実機 |

## シミュレーションでの確かめ

Verilator 5.042 (lint。20K の包みは 5.053)・Icarus Verilog 12.0・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack (Apicula 0.37.dev29) で走らせた。
置き場は `sim/04-framebuffer-ram.v` (`fb_ram`)・`sim/04-framebuffer-core.v` (`fb_core` と `fb_pen`)・`sim/04-framebuffer-top.v`・`sim/04-framebuffer.cst`・
`sim/04-framebuffer-20k.v` (20K の包み `top20k`)・`sim/04-framebuffer-20k.cst`・
`sim/04-framebuffer-tb.v`・`sim/04-framebuffer-image.py`・`sim/04-framebuffer-image.hex`・`sim/04-framebuffer-compare.py`。走査と符号器は 8-19 の `sim/19-hdmi-timing.v`・`sim/19-hdmi-tmds.v`。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`、`fb_core`) | 警告 0 件 | 0 件 | 合った |
| lint (`top_fb`、Gowin の部品のモデルと一緒に) | 自作の Verilog の警告 0 件 | 0 件 (警告は yosys に付いてくるモデルの中だけ) | 合った |
| 走査の数 | de 307,200・hsync の 0 が 50,400・vsync の 0 が 1,600 クロック | 同じ | 合った |
| 絵との食い違い (3 枚) | 0・0・0 | 同じ | 合った |
| 初めの絵と違う画素 | 16・32・48 | 同じ | 合った |
| `ALIGN` = 0 の食い違い | 4,944 | 4,944 (2・3 枚めは 4,952・4,960) | 合った |
| 遅れの表 (`y` = 4 の行) | `x` = 1 のクロックに `x` = 0 の色が出る | 1 クロックずつ出して確かめた | 合った |
| lint (`top20k`、`TLVDS_OBUF` に替えた `top_fb`、Gowin の部品のモデルと一緒に) | 自作の Verilog の警告 0 件 | 0 件 (警告はモデルの中だけ) | 合った |
| 合成と配置配線 (20K) | LUT4 431・ALU 196・DFF 111・BSRAM 5・IOLOGICO 3・rPLL 1・CLKDIV 1・IOB 10・128.39 MHz | 同じ (yosys の表では `DPB` 5 個) | 合った |
| ビットストリーム (20K) | `gowin_pack -d GW2A-18C` が通る | 通った (7,261,512 バイト) | 合った |
| 合成と配置配線 (9K) | LUT4 442・ALU 196・DFF 96・BSRAM 5・IOLOGICO 3・rPLL 1・CLKDIV 1・IOB 10・68.96 MHz | 同じ (yosys の表では `DPB` 5 個、4 ビット幅) | 合った |
| ビットストリーム (9K) | `gowin_pack` が通る | 通った (3,556,722 バイト) | 合った |
| 合成したあとのネットリストでの同じ試験 | — | していない (yosys に付いてくる `DPB` のモデルは中身の無い箱) | 対象外 |

確かめていない数: 書き込み、モニタの絵、ブロック RAM の初めの中身が実機で絵のとおりか (実機が要る)。

## 出典

自作。走査・TMDS・最上位の形は 8-19 の原本。

- HDMI のピン・126 MHz と 25.2 MHz・`OSER10` の使い方: Sipeed の [TangNano-9K-example の hdmi](https://github.com/sipeed/TangNano-9K-example/tree/main/hdmi) (8-19 と同じ。Verilog は写していない)
- 20K のブロック RAM の数 (828 kbit・46 個) とボードの仕様: Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- 20K の HDMI のピン: Sipeed の [TangNano-20K-example の hdmi.cst](https://github.com/sipeed/TangNano-20K-example/blob/main/hdmi/src/hdmi.cst)
- 9K のブロック RAM の数 (468 kbit) とボードの仕様: Sipeed の [Tang Nano 9K のページ](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
- 開いた道具が扱えるブロック RAM の部品 (`DPB`・`SDPB` など): Apicula の [Supported primitives](https://github.com/YosysHQ/apicula/wiki/Supported-primitives)

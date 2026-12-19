---
book: fpga
chapter: 15
id: 15-5
title: 40 ピンの RGB 液晶に出す — 480 × 272 を 9 MHz のドットクロックで
tier: 200
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-17
---

# 15-5 40 ピンの RGB 液晶に出す — 480 × 272 を 9 MHz のドットクロックで

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は Verilator の lint を通し、Icarus Verilog で 2 画面ぶんシミュレーションして走査の数を数え、
> 見える画素の全部を別に作った絵と比べた。yosys の合成・nextpnr の配置配線・`gowin_pack` のビットストリーム作りまで、Tang Nano 20K と 9K の両方で手元の PC で通した。
> **書き込みと、液晶に絵が出るかは確かめていない。** 走査の数は Sipeed の例の値で、液晶のデータシートでは確かめていない。

Tang Nano 20K には、40 ピンのフラットケーブルの受け口がある。ここに 4.3 インチ・480 × 272 画素の液晶をつなぐと、
FPGA のピンから**色の 16 本をそのまま並べて**送れる。8-19 の HDMI のような符号器も PLL も要らない。

この題では、赤・緑・青・白の 4 本の帯が左から右へ明るくなる試験の絵を出す。1 画素は **RGB565** (赤 5 ビット・緑 6 ビット・青 5 ビット) の 16 ビット。
Tang Nano 9K にも同じ受け口がある。9K で組むときは、題の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

Analog Discovery 3 は入れない (ドットクロックは 9 MHz で、ブレッドボードに出す信号の 3 MHz (8-13) の外)。実体配線図は、ボードを電池で動かす配線 (図4) だけを描く (液晶はボードの受け口に挿すので図に無い)。
画面の図は、シミュレーションで落とした 1 画面 (図3) と走査の波形 (図1・図2) にする。

## HDMI との違い

| | HDMI (8-19) | 40 ピンの RGB 液晶 (この題) |
| --- | --- | --- |
| 色の送り方 | 1 色 8 ビットを 10 ビットの TMDS にして、1 本の差動の線で順に送る | 16 本の線に 1 ビットずつ**並べて**送る |
| 線の速さ | 252 Mbps | 9 MHz (1 画素 111 ns) |
| 線の数 | 差動 4 組 (8 ピン) | 色 16・ドットクロック 1・`de` 1・同期 2 の 20 ピン |
| FPGA の専用の回路 | PLL・`CLKDIV`・`OSER10`・差動の出力 | 使わない (ふつうの出力ピンだけ) |
| 見える所の印 | 符号の種類で伝える | `de` の線が 1 の間が見える所 |
| 画面 | 640 × 480・60 Hz | 480 × 272・54 Hz |

速さを線の数で買っている、と言える。液晶は 16 本ぶんのピンを使う代わりに、回路は 8-19 のタイミングの部分だけで済む。

## ピン

Sipeed の例 (TangNano-20K-example の `rgb_lcd/lcd_480_272/cross_bar/src/lcd.cst`) の番号。同じ例集のほかの 2 つの制約ファイルも、書いてあるピンは同じ番号だった (`color_bar` は同期の 2 本を、`color_bar_1` は `de` を書いていない)。

| 信号 | 20K の FPGA のピン | 役 |
| --- | --- | --- |
| `lcd_clk` | 77 | ドットクロック。液晶はこの縁で色を取り込む |
| `lcd_de` | 48 | 見える所で 1 |
| `lcd_hsync`・`lcd_vsync` | 25・26 | 横・縦の同期 |
| `lcd_r[0]`〜`[4]` | 42・41・40・39・38 | 赤 5 ビット |
| `lcd_g[0]`〜`[5]` | 37・36・35・34・33・32 | 緑 6 ビット |
| `lcd_b[0]`〜`[4]` | 31・30・29・28・27 | 青 5 ビット |

- **赤の上の 3 本と緑の下の 5 本 (33〜40 番) は、HDMI の線と同じピンである** (8-19 の 20K の制約ファイル)。液晶と HDMI は同時に使えない。
  液晶を使うときは HDMI のケーブルを抜く
- この 20 本はヘッダにも出ているピンを含む (25〜31 番・41・42・48・77 番)。液晶をつないだら、ヘッダの同じピンには何もつながない
- 緑だけ 6 ビットなのは、人の目が緑の明るさの差にいちばん敏感だから。16 ビットを 3 色に分けるときの決まった割り方である
- バックライトの入り切りのピンは Sipeed の例の制約ファイルに無い。何もしなくても点くかは**未確認**

## 走査のタイミング

| 向き | 後ろの空き | 見える所 | 前の空き | 合計 |
| --- | --- | --- | --- | --- |
| 横 (画素) | 30 | 480 | 50 | 560 |
| 縦 (行) | 5 | 272 | 20 | 297 |

- 数は **Sipeed の例 (TangNano-20K-example の `rgb_lcd/lcd_480_272/color_bar/src/lcd_timing.v`) の値**。9K の例 (`lcd_4.3/src/VGA_timing.v`) も同じ値である。
  液晶のデータシートの値ではない。Sipeed の例はカウンタの終わりを 1 つ多く数えていて、1 行が 561 画素になる。この題は表のとおり 560 にした
- 1 画面は 560 × 297 = 166,320 画素。9 MHz で割ると 18.48 ms、**54.11 Hz**
- この液晶は `de` で位置を決める使い方 (Sipeed の例の注釈は「SYNC-DE MODE」)。`hsync`・`vsync` は、前の空きの間だけ 1 にした。
  Sipeed の例も `hsync` は同じ形で、`vsync` は 0 のままにしている。**液晶が同期の線を見ているかは未確認**

## 9 MHz の作り方 — 分周を選ぶ

27 MHz ÷ 3 = 9 MHz で、割り切れる。作り方は 2 つある。

| 作り方 | 中身 | 良い所 | 気を付ける所 |
| --- | --- | --- | --- |
| **3 クロックに 1 回の `tick` (この題)** | 回路は 27 MHz のまま動かし、`tick` のクロックだけ画素を進める (2-5)。`lcd_clk` はフリップフロップの出力として出す | クロックが 1 本のまま。PLL が要らず、そのままシミュレーションできる | `lcd_clk` の 1 と 0 の長さが 2 : 1 になる |
| `rPLL` (Sipeed の例) | PLL で 9 MHz を作り、それで回路を動かす | 1 と 0 の長さが同じ | PLL の設定が要る。20K の `gowin_pll` の答えは `IDIV_SEL` 2・`FBDIV_SEL` 0・`ODIV_SEL` 64 (VCO 576 MHz) |

この題は `tick` を選んだ。8-13 の「分周した信号をクロックにせず、クロックは 1 本のまま」の形で、色と `lcd_clk` の間の時間を**クロックの数で決められる**からである。

```verilog
    reg [1:0] phase;            // 0 → 1 → 2 → 0。画素の中の何クロック目か
    assign tick = (phase == 2'd2);

    // 書き込んだ直後の値。リセット (S1) を押さなくてもここから始まる (2-18)
    initial begin phase = 2'd0; lcd_clk = 1'b0; x = 10'd0; y = 10'd0; end

    always @(posedge clk)
        if (rst) begin
            phase   <= 2'd0;
            lcd_clk <= 1'b0;
            x       <= 10'd0;
            y       <= 10'd0;
        end else begin
            phase   <= tick ? 2'd0 : phase + 2'd1;
            lcd_clk <= (phase != 2'd2);          // phase 0 の間 0、phase 1・2 の間 1
            if (tick) begin
                if (x == H_TOTAL - 10'd1) begin
                    x <= 10'd0;
                    y <= (y == V_TOTAL - 10'd1) ? 10'd0 : y + 10'd1;
                end else
                    x <= x + 10'd1;
            end
        end
```

色と `de` は `tick` のクロックで出し直す。`lcd_clk` は同じクロックで 0 に下がり、次のクロックで 1 に上がる。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/logic/05-rgb-lcd-1.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図1 色と de は lcd_clk の立ち上がりの 37 ns 前に変わり、74 ns 後まで動かない
device: generic
time: 40ns/div
start: -100ns
signals:
  lcd_clk: edges -100ns=0 -74.07ns=1 0ns=0 37.04ns=1 111.11ns=0 148.15ns=1 222.22ns=0 259.26ns=1
  lcd_de:  edges -100ns=0 0ns=1
cursors: [0ns, 37.04ns]
trigger: lcd_de rising at 0s
```

</details>

- 液晶が `lcd_clk` の立ち上がりで色を取り込むなら、取り込む前に 37 ns (セットアップ)、後に 74 ns (ホールド) の余裕がある
- **液晶が立ち上がりと立ち下がりのどちらで取り込むか、1 と 0 の長さが 2 : 1 でよいかは未確認** (データシートを確かめていない)。
  立ち下がりで取り込む液晶なら、色が変わるのと同時になってしまう。そのときは `lcd_clk` の式を `(phase == 2'd0)` などに変えて縁をずらす
- 時刻は 27 MHz の 1 クロック (37.04 ns) の数で、ピンから先の配線の遅れは入っていない

## 絵を作る

`sim/05-rgb-lcd-top.v` の `lcd_pattern`。見える所の中の位置 `px` (0〜479)・`py` (0〜271) から 16 ビットを作る。

```verilog
    wire [4:0] ramp5 = px[8:4];                  // 16 画素ごとに 1 段 (0〜29)。赤と青は 5 ビット
    wire [5:0] ramp6 = px[8:3];                  // 8 画素ごとに 1 段 (0〜59)。緑は 6 ビット
    wire       edge_px = (px == 10'd0) || (px == 10'd479) || (py == 10'd0) || (py == 10'd271);

    always @*
        if (edge_px)           rgb = 16'hFFFF;                 // 白い枠
        else if (py < 10'd68)  rgb = {ramp5, 6'd0, 5'd0};      // 赤の帯
        else if (py < 10'd136) rgb = {5'd0, ramp6, 5'd0};      // 緑の帯 (段が赤の 2 倍細かい)
        else if (py < 10'd204) rgb = {5'd0, 6'd0, ramp5};      // 青の帯
        else                   rgb = {ramp5, ramp6, ramp5};    // 白の帯 (3 色を同じ明るさで)
```

- 赤と青は 16 画素ごと、緑は 8 画素ごとに 1 段明るくなる。**緑の帯だけ段が 2 倍細かく見えれば、緑の 6 本が全部つながっている**
- 帯の中で縦の縞が 1 本おきに抜けていたら、その色の 1 本が切れているか隣とつながっている。どのビットかは縞の幅で分かる (16 画素おきなら `[0]`、32 画素おきなら `[1]`)
- 縁の 1 画素の白い枠は、見える所の 480 × 272 が液晶の端とぴったり合っているかを見るため。枠の 1 辺が欠けたら、空きの数がその向きに 1 つずれている

## 動かす (シミュレーション)

`sim/05-rgb-lcd-tb.v` は、液晶と同じく `lcd_clk` の立ち上がりで線を読み、2 画面ぶんシミュレーションして数える。見える画素は 16 進 4 桁で落とし、
`sim/05-rgb-lcd-compare.py` が、同じ絵を Python で作ったものと 1 画素ずつ比べる。

```bash
# WSL2 の bash
iverilog -g2012 -o tb 05-rgb-lcd-tb.v 05-rgb-lcd-top.v 05-rgb-lcd-timing.v
vvp tb
python3 05-rgb-lcd-compare.py frame.txt screen.png
```

```text
ドットクロック: 周期 111.11 ns (9.000 MHz)、1 の幅 74.08 ns
1 画面 166320 画素 (vsync の間隔 166320 画素)、見える画素 130560、見える行 272、480 画素でない行 0
hsync: 1 の数 14850 画素 (立ち上がり 297 回、1 回 50 画素)、vsync が 1 の行 20
画面の速さ 54.111 Hz
セットアップの最小 37.04 ns、ホールドの最小 74.08 ns
食い違い 0 画素 / 130560
赤の段 31、緑の段 61、青の段 31
```

- 見える画素は 130,560 = 480 × 272。272 行のどれも 480 画素ちょうど
- 段の数は、帯の 30 段 (緑は 60 段) に枠の白の 1 段を足した数。0〜29 と 31、0〜59 と 63
- **130,560 画素の全部が、Python で作った絵と合った**

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/logic/05-rgb-lcd-2.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 見える行の 1 本。de が 1 の 480 画素のあと、50 画素だけ hsync が 1
device: generic
time: 8us/div
start: -6us
signals:
  lcd_de:    edges -6us=0 0s=1 53.333us=0 62.222us=1
  lcd_hsync: edges -6us=1 -3.333us=0 53.333us=1 58.889us=0
cursors: [0s, 62.222us]
trigger: lcd_de rising at 0s
```

</details>

カーソルの ΔX (Δ はデルタ) は 1 行の 62.22 µs (マイクロ秒)、1/ΔX は 16.07 kHz (横の周波数)。時刻は画素の数を 9 MHz で割った計算値で、画素の数はシミュレーションで数えた。

![図3 シミュレーションで落とした 1 画面 (480 × 272)。上から赤・緑・青・白の帯](05-rgb-lcd-screen.png)

図3 は、試験が落とした 16 ビットを `05-rgb-lcd-compare.py` (Pillow) が 8 ビットずつに広げて PNG にしたもの。実物の液晶の色あいとは違う。

## 合成・配置配線

yosys 0.70+16 と nextpnr-himbaechel 0.11.1-179、`gowin_pack` (Apicula 0.37.dev29) で通した (書き込みは未実行)。
`top_lcd`・`lcd_timing` は 9K と同じ物を 1 行も変えずに使う。20K のボタンは押すと 1 なので、反転して `rst_n` に渡す包み `top20k` (`sim/05-rgb-lcd-20k.v`) で包む (8-25)。
制約ファイルは `sim/05-rgb-lcd-20k.cst`。

```bash
# WSL2 の bash
yosys -p "read_verilog 05-rgb-lcd-top.v 05-rgb-lcd-timing.v 05-rgb-lcd-20k.v; synth_gowin -family gw2a -top top20k -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=05-rgb-lcd-20k.cst --freq 27
gowin_pack -d GW2A-18C -o top_lcd.fs pnr.json
```

| 見る所 | 値 | 8-19 (HDMI) |
| --- | --- | --- |
| LUT4 (nextpnr) | 180 / 20,736 | 335 |
| ALU | 100 | 178 |
| DFF | 42 | 70 |
| IOB | 22 (液晶 20 本とクロック・ボタン) | 10 |
| rPLL・CLKDIV・OSER10 | 0 | 1・1・3 |
| クロックの最高の周波数の見積り | 148.41 MHz (27 MHz で PASS) | 147.41 MHz |

(8-19 の列は 8-19 の「Tang Nano 20K で組むとき」の値)

- ピンは 2 倍に増え、専用の回路は 0 になった。上の表の「速さを線の数で買う」が数に出ている
- LUT4 は 9K の 285 より少ない。同じ Verilog でも、機種によって yosys の割り付け方が違う (理由は調べていない)
- 制約ファイルの `DRIVE` は 8 mA にした。Sipeed の例は 24 mA で、nextpnr は 24 でも通した。9 MHz のフラットケーブルにどちらが合うかは、実機で波形を見て決める (8-17)

## 電池で動かす

図4 は、書き込んだあとの Tang Nano 20K を単 3 電池 3 本 (4.5 V) で動かす配線。液晶のフラットケーブルはボードの受け口に挿す (図には描かない)。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/breadboard/05-rgb-lcd-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図4 Tang Nano 20K を単 3 電池 3 本で動かす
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
  D1: schottky b1 b5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
```

</details>

- 置き方と電池の配線は 8-3 の「電池で動かす」と同じ (`@ b10`)。電池の + は 1 列 (`a1`) へ入れ、ショットキーダイオード D<sub>1</sub> (1N5819。`b1` がアノード、帯の側のカソードが `b5`) を通して
  上の + レール (`a5` から) へ。+ レールからボードの `5V` (並び 40、10 列) へ赤の線を下ろす。
  電池の − は上の − レールへ、ボードの `GND` (並び 39、11 列) も − レールへ
- **D<sub>1</sub> は、USB のケーブルと電池を同時につないだとき、USB の 5 V が電池へ流れ込むのを止める** (01-circuits 11-11 で Pico 2 の VSYS に入れたのと同じ考え)。
  電池の 4.5 V は D<sub>1</sub> で 0.3 V ほど下がり、`5V` には約 4.2 V が入る (計算値)。USB をつなぐと USB の 5 V のほうが高いので、ボードは USB から電気を取る
- **`5V` のピンから入れた電気でボードが動くか、4.2 V でボードの中の電源 (3.3 V ほか) が出るかは確かめていない**。
  動かないときは、ニッケル水素電池 4 本 (4.8 V) に替えるか、USB-C から給電する
- ブレッドボードを流れるのはボードの電流 (100 mA 前後の見込み。測っていない) だけで、ブレッドボードの範囲 (1 穴 200 mA・全体 500 mA) に収まる
- **液晶のバックライトの電流は未確認で、電池で足りるかも未確認。** 暗い・点かないときは USB-C から給電して比べる

### Tang Nano 9K で組むとき

<details><summary>9K のピンの表・合成の結果・実体配線図・書き込み (図5)</summary>

9K (8-2) では、同じ `top_lcd` をそのまま最上位にする。ボタンは押すと 0 なので包みは要らない。ピンの番号は Sipeed の例 (TangNano-9K-example の `lcd_4.3/src/Tang_nano_9K_LCD.cst`) の値で、制約ファイルは `sim/05-rgb-lcd.cst`。

| 信号 | 9K の FPGA のピン | 役 |
| --- | --- | --- |
| `lcd_clk` | 35 | ドットクロック。液晶はこの縁で色を取り込む |
| `lcd_de` | 33 | 見える所で 1 |
| `lcd_hsync`・`lcd_vsync` | 40・34 | 横・縦の同期 |
| `lcd_r[0]`〜`[4]` | 75・74・73・72・71 | 赤 5 ビット |
| `lcd_g[0]`〜`[5]` | 70・69・68・57・56・55 | 緑 6 ビット |
| `lcd_b[0]`〜`[4]` | 54・53・51・42・41 | 青 5 ビット |

- **赤の 5 本と緑の下 3 本 (68〜75 番) は、HDMI の線と同じピンである** (8-19 の制約ファイル)。液晶と HDMI は同時に使えない。
  Sipeed のページには「HDMI のピンにはプルアップが付いている」とあり、これが液晶の色に響くかは**未確認**
- 9K の PLL で 9 MHz を作るなら、`gowin_pll` の答えは `IDIV_SEL` 2・`FBDIV_SEL` 0・`ODIV_SEL` 48 (VCO 432 MHz)。この題は `tick` で作るので使わない

```bash
# WSL2 の bash
yosys -p "read_verilog 05-rgb-lcd-top.v 05-rgb-lcd-timing.v; synth_gowin -top top_lcd -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=05-rgb-lcd.cst --freq 27
gowin_pack -d GW1N-9C -o top_lcd.fs pnr.json
```

| 見る所 | 値 | 8-19 (HDMI) |
| --- | --- | --- |
| LUT4 (nextpnr) | 285 / 8,640 | 336 |
| ALU | 102 | 178 |
| DFF | 42 | 55 |
| IOB | 22 (液晶 20 本とクロック・ボタン) | 10 |
| rPLL・CLKDIV・OSER10 | 0 | 1・1・3 |
| クロックの最高の周波数の見積り | 87.15 MHz (27 MHz で PASS) | 81.17 MHz |

- `DRIVE=24` の制約も、9K の nextpnr は通した
- 書き込みは `openFPGALoader -b tangnano9k` (8-4。未実行)。`lcd_clk` は 35 番で、ヘッダにも出ている

図5 は、9K を電池で動かす配線。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/breadboard/05-rgb-lcd-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図5 Tang Nano 9K を単 3 電池 3 本で動かす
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
- D<sub>1</sub> の役と、`5V` から入れて動くか・バックライトが電池で足りるかを確かめていないことは 20K と同じ

</details>

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から書き込み。給電は USB-C か電池 (図4)。9K でも組める (図5) |
| — | 単 3 電池 3 本と電池ボックス | 1 | 4.5 V。USB を抜いて動かすとき |
| D<sub>1</sub> | 1N5819 (ショットキー、1 A・40 V) | 1 | USB の 5 V が電池へ流れ込むのを止める |
| — | ブレッドボード (half、30 列) | 1 | 電池と D<sub>1</sub> を挿す。9K は full (図5) |
| — | 4.3 インチの RGB 液晶 (480 × 272、40 ピンのフラットケーブル) | 1 | Sipeed の例が使っている大きさ。型番は**未確認** |

液晶の電源とバックライトをボードの受け口がどう配っているか、電流が USB の 5 V で足りるかは**未確認** (ボードの回路図を読めていない)。

## 実機で確かめる手順

1. HDMI のケーブルを抜く。液晶のフラットケーブルを受け口に挿す (向きは Sipeed のページの写真で確かめる)
2. `top_lcd.fs` を `openFPGALoader -b tangnano20k` で書き込む (8-4)。図3 の 4 本の帯と白い枠が出るかを見る。結果は「測って書く」
3. 何も出なければ、バックライトが点いているか (液晶の側)、`lcd_clk` が出ているか (77 番はヘッダの並び 05 にも出ている。**9 MHz はブレッドボードに引き出さず**、オシロのプローブをピンに直に当てる) の順に見る
4. 絵が横にずれる・流れるなら走査の数、色が違うなら「絵を作る」の縞の見方でピンを疑う。画面がちらつくなら、`lcd_clk` の縁の向きを変えてみる

## 見るべき値

シミュレーションと合成の値。実機の欄は測っていない。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| ドットクロック | 9.000 MHz (周期 111.11 ns、1 の幅 74.07 ns) | シミュレーション |
| 1 画面の画素・見える画素 | 166,320・130,560 | 同上 |
| 1 行の時間 | 62.22 µs (横 16.07 kHz) | 計算値 (560 ÷ 9 MHz) |
| 画面の速さ | 54.11 Hz | シミュレーション (9 MHz ÷ 166,320) |
| セットアップ・ホールド (立ち上がりで取り込むとき) | 37.04 ns・74.07 ns | 同上 (ピンから先の遅れは別) |
| 絵の食い違い | 0 (130,560 画素) | 同上 |
| 使った量 | LUT4 180・DFF 42・IOB 22、PLL なし (9K は LUT4 285) | nextpnr |
| 液晶に図3 の絵が出るか | 「測って書く」 | 実機 |

## シミュレーションでの確かめ

Verilator 5.042 (lint。20K の包みは 5.053)・Icarus Verilog 12.0・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack (Apicula 0.37.dev29) で走らせた。
置き場は `sim/05-rgb-lcd-timing.v` (`lcd_timing`)・`sim/05-rgb-lcd-top.v` (`top_lcd` と `lcd_pattern`)・`sim/05-rgb-lcd.cst`・
`sim/05-rgb-lcd-20k.v` (20K の包み `top20k`)・`sim/05-rgb-lcd-20k.cst`・`sim/05-rgb-lcd-tb.v`・`sim/05-rgb-lcd-compare.py`。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`、`top_lcd`) | 警告 0 件 | 0 件 | 合った |
| ドットクロック | 9.000 MHz、1 の幅 74.07 ns | 周期 111.11 ns、1 の幅 74.08 ns (時刻の丸め) | 合った |
| 走査の数 | 1 画面 166,320・見える 130,560・272 行 | 同じ。480 画素でない行は 0 | 合った |
| 同期 | hsync は 1 行に 50 画素、vsync は 20 行 | 同じ | 合った |
| 画面の速さ | 54.11 Hz | 54.111 Hz | 合った |
| セットアップ・ホールド | 37.04 ns・74.07 ns | 37.04 ns・74.08 ns | 合った |
| 絵との食い違い | 0 | 0 / 130,560。段は赤 31・緑 61・青 31 | 合った |
| lint (`-Wall`、`top20k`) | 警告 0 件 | 0 件 (ファイル名と部品の名前が違う `DECLFILENAME` は外した) | 合った |
| 合成と配置配線 (20K) | LUT4 180・ALU 100・DFF 42・IOB 22・148.41 MHz | 同じ | 合った |
| ビットストリーム (20K) | `gowin_pack -d GW2A-18C` が通る | 通った (4,618,824 バイト) | 合った |
| 合成と配置配線 (9K) | LUT4 285・ALU 102・DFF 42・IOB 22・87.15 MHz | 同じ | 合った |
| `DRIVE=24` の制約 | 20K・9K とも nextpnr が通す | 通った | 合った |
| ビットストリーム (9K) | `gowin_pack` が通る | 通った (2,069,362 バイト) | 合った |
| 9 MHz の PLL の値 (20K) | 2・0・64 (VCO 576 MHz) | `gowin_pll -d "GW2AR-18 C8/I7" -i 27 -o 9` の出力と同じ (道具は「untested」と言う。この値で合成はしていない) | 合った |
| 9 MHz の PLL の値 (9K) | 2・0・48 (VCO 432 MHz) | `gowin_pll -d "GW1NR-9 C6/I5" -i 27 -o 9` の出力と同じ (この値で合成はしていない) | 合った |

確かめていない数: 書き込み、液晶の絵、液晶が取り込む縁と同期の線の扱い、バックライト (実機と液晶のデータシートが要る)。

## 出典

自作。走査の数とピンの番号は Sipeed の例の値 (Verilog は写さず書き直した)。

- 9K の液晶のピン・走査の数・PLL で 9 MHz を作る形: Sipeed の [TangNano-9K-example の lcd_4.3](https://github.com/sipeed/TangNano-9K-example/tree/main/lcd_4.3) の `src/Tang_nano_9K_LCD.cst`・`src/VGA_timing.v`・`src/TOP.v`
- 液晶のつなぎ方と 5 インチの液晶の値: Sipeed の [Tang Nano 9K の RGB の画面の例](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/examples/rgb_screen.html)
- HDMI のピンのプルアップの注意: Sipeed の [Tang Nano 9K のページ](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
- 20K の液晶のピン: Sipeed の [TangNano-20K-example の lcd.cst](https://github.com/sipeed/TangNano-20K-example/blob/main/rgb_lcd/lcd_480_272/cross_bar/src/lcd.cst)。
  同じ番号を [color_bar の tang_nano_20K_LCD.cst](https://github.com/sipeed/TangNano-20K-example/blob/main/rgb_lcd/lcd_480_272/color_bar/src/tang_nano_20K_LCD.cst)・
  [color_bar_1 の rgb_lcd.cst](https://github.com/sipeed/TangNano-20K-example/blob/main/rgb_lcd/lcd_480_272/color_bar_1/src/rgb_lcd.cst) でも確かめた (書いてあるピンだけ)
- 20K の走査の数: 同じ例集の [color_bar の lcd_timing.v](https://github.com/sipeed/TangNano-20K-example/blob/main/rgb_lcd/lcd_480_272/color_bar/src/lcd_timing.v)
- 20K の 40 ピンの受け口と HDMI があること: Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)

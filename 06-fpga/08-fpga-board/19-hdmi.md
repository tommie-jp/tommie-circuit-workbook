---
book: fpga
chapter: 8
id: 8-19
title: HDMI に絵を出す
tier: 200
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-17
---

# 8-19 HDMI に絵を出す

> [!WARNING]
> **この題は実機で組んでいない。** 走査のタイミングと TMDS の符号器は Verilator と Icarus Verilog で回して自分で合否を言う試験を通し、
> PLL・OSER10・差動の出力を含む最上位は yosys の合成・nextpnr の配置配線・`gowin_pack` のビットストリーム作りまで手元の PC で通した。
> **書き込みと、モニタに絵が出るかは確かめていない。** 「見るべき値」の実機の欄は「測って書く」。

Tang Nano 20K には HDMI の受け口が付いている。FPGA のピンから直に配線されていて、間に映像の IC は無い。
**HDMI の信号は FPGA が全部作る。** この題では 640 × 480・60 Hz の画面に 8 本のカラーバーを出す。
Tang Nano 9K で組むときは、題の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

Analog Discovery 3 は入れない (HDMI の線の 1 本は 252 Mbps で、AD3 の Logic の 125 MS/s の外)。
画面の図は、シミュレーションで数えた走査のタイミング (図2) にする。実体配線図は、ボードを電池でも動かせるようにブレッドボードに挿し、HDMI のケーブルでモニタへつなぐ形 (図3) を描く。
回路図は描かない。HDMI の受け口はボードの上で FPGA につながっていて、ボードの外に部品が無いため。

## HDMI の中身

この題が出すのは、HDMI の土台の **DVI** と同じ形の信号である (音や付け足しの情報は送らない)。HDMI の受け口のモニタは、この形も映す (目安。モニタによる)。

| 線 | 中身 |
| --- | --- |
| データ 0 | 青 8 ビット。見えない所では hsync・vsync |
| データ 1 | 緑 8 ビット |
| データ 2 | 赤 8 ビット |
| クロック | 画素のクロック (25.2 MHz) そのもの |

- **1 画素の 8 ビットは、10 ビットの記号 (TMDS) にして 1 本の線で順に送る。** 1 画素のあいだに 10 ビットなので、1 本は 25.2 MHz × 10 = 252 Mbps
- 4 本とも 2 本の線の電圧の差で送る**差動**で、FPGA は `TLVDS_OBUF` (差動の出力) で出す
- 10 ビットを 1 本に並べるのは、ピンの横にある専用の回路 `OSER10` で、画素のクロックの 5 倍 (126 MHz) の両方の縁で 1 ビットずつ出す

| 段 | 周波数 | 作り方 |
| --- | --- | --- |
| ボードの発振器 | 27 MHz | 4 番ピン |
| PLL | 126 MHz (画素の 5 倍) | `rPLL`。`IDIV_SEL` 2・`FBDIV_SEL` 13・`ODIV_SEL` 4 (27 × 14 ÷ 3。VCO 504 MHz。20K の下限 500 MHz のすぐ上)。`gowin_pll` で求めた (8-10) |
| 画素のクロック | 25.2 MHz | `CLKDIV` で 126 MHz を 5 で割る |

640 × 480・60 Hz の決まりの画素のクロックは 25.175 MHz で、25.2 MHz は 0.1 % 速い。1 画面 420,000 クロックなので、画面の速さは 25.2 MHz ÷ 420,000 = 60.00 Hz になる。Sipeed の例も同じ 126 MHz と 25.2 MHz を使っている。

## 走査のタイミング

| 向き | 見える所 | 前の空き | 同期 | 後ろの空き | 合計 |
| --- | --- | --- | --- | --- | --- |
| 横 (画素) | 640 | 16 | 96 | 48 | 800 |
| 縦 (行) | 480 | 10 | 2 | 33 | 525 |

同期 (`hsync` `vsync`) はこの解像度では負 (同期の間 0)。見える所で 1 になる印を `de` と呼ぶ。`sim/19-hdmi-timing.v` は 2 つのカウンタ (`x` 0〜799、`y` 0〜524) と、この表の比べだけで書いた。

## TMDS の符号器

`sim/19-hdmi-tmds.v` の中身 (抜粋)。DVI 1.0 の規格の手順をそのまま Verilog にした。

```verilog
    // 1 段目: 変わり目を減らす
    wire [3:0] n1d = ones8(d);
    wire       use_xnor = (n1d > 4'd4) || (n1d == 4'd4 && !d[0]);
    wire [8:0] qm;
    assign qm[0] = d[0];
    genvar i;
    generate
        for (i = 1; i < 8; i = i + 1) begin : g_qm
            assign qm[i] = use_xnor ? ~(qm[i-1] ^ d[i]) : (qm[i-1] ^ d[i]);
        end
    endgenerate
    assign qm[8] = ~use_xnor;

    // 2 段目: これまでに送った 1 と 0 の差 (cnt) を見て、反転するかを決める
    wire [3:0]        n1q  = ones8(qm[7:0]);
    wire signed [5:0] diff = $signed({2'b00, n1q}) - $signed(6'd4);   // (1 の数 − 0 の数) ÷ 2
    reg  signed [5:0] cnt;

    always @(posedge clk)
        if (rst) begin
            q   <= 10'd0;
            cnt <= 6'sd0;
        end else if (!de) begin
            case (ctrl)
                2'b00:   q <= 10'b1101010100;
                2'b01:   q <= 10'b0010101011;
                2'b10:   q <= 10'b0101010100;
                default: q <= 10'b1010101011;
            endcase
            cnt <= 6'sd0;
        end else if (cnt == 6'sd0 || diff == 6'sd0) begin
            q   <= {~qm[8], qm[8], qm[8] ? qm[7:0] : ~qm[7:0]};
            cnt <= qm[8] ? cnt + 2 * diff : cnt - 2 * diff;
        end else if ((cnt > 0 && diff > 0) || (cnt < 0 && diff < 0)) begin
            q   <= {1'b1, qm[8], ~qm[7:0]};
            cnt <= cnt + (qm[8] ? 6'sd2 : 6'sd0) - 2 * diff;
        end else begin
            q   <= {1'b0, qm[8], qm[7:0]};
            cnt <= cnt - (qm[8] ? 6'sd0 : 6'sd2) + 2 * diff;
        end
```

- **1 段目は、ビットの変わり目を減らす。** 前のビットとの XOR (または XNOR) で並べ直し、どちらを使ったかを 9 ビット目に書く。1 の多い色は XNOR のほうが変わり目が少ない
- **2 段目は、1 と 0 の数をならす。** これまでに送った 1 と 0 の差 `cnt` を覚えておき、差が広がる向きなら 8 ビットを反転して送り、反転したことを 10 ビット目に書く。
  線に直流が溜まらないようにするためである
- 見えない所 (`de` = 0) では、色の代わりに 4 つの決まった記号の 1 つを送る。データ 0 の線では、その選び方で `hsync` と `vsync` を伝える

## Verilog の残り

カラーバーは `x` を 80 画素ずつに分けて、白・黄・水色・緑・紫・赤・青・黒の 8 色にした (`sim/19-hdmi-video.v`。色は各 8 ビットが全部 0 か全部 1)。
最上位 `sim/19-hdmi-top.v` (`top_hdmi`) は、PLL・`CLKDIV`・3 本の `OSER10`・4 本の差動の出力をつなぐ。
20K では、その中の `ELVDS_OBUF` を `TLVDS_OBUF` に書き替え (2 か所。`sed 's/ELVDS_OBUF/TLVDS_OBUF/g'`)、ボタンを反転する包み `sim/19-hdmi-20k.v` (`top20k`) で包む。
20K の HDMI の口のピンは本物の差動 (True LVDS) のピンで、`TLVDS_OBUF` でないとビットストリーム作りが止まる (15-8)。`OSER10` の 1 本はこう書く。

```verilog
OSER10 s (.Q(ser[c]),
          .D0(t[c][0]), .D1(t[c][1]), .D2(t[c][2]), .D3(t[c][3]), .D4(t[c][4]),
          .D5(t[c][5]), .D6(t[c][6]), .D7(t[c][7]), .D8(t[c][8]), .D9(t[c][9]),
          .PCLK(clk_px), .FCLK(clk_5x), .RESET(rst));
TLVDS_OBUF o (.I(ser[c]), .O(tmds_d_p[c]), .OB(tmds_d_n[c]));
```

20K の制約ファイル `sim/19-hdmi-20k.cst` (15-8 の物と同じ) は、差動の 4 組を `p` と `n` に分けて 1 本ずつ書き、`IO_TYPE=LVDS25` を付ける。抜粋はこうなる (データ 1・2 も同じ形)。

```text
IO_LOC "clk" 4;
IO_LOC "btn" 88;
IO_PORT "btn" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "tmds_clk_p" 33;
IO_PORT "tmds_clk_p" IO_TYPE=LVDS25 PULL_MODE=NONE DRIVE=3.5;
IO_LOC "tmds_clk_n" 34;
IO_PORT "tmds_clk_n" IO_TYPE=LVDS25 PULL_MODE=NONE DRIVE=3.5;
IO_LOC "tmds_d_p[0]" 35;
IO_LOC "tmds_d_n[0]" 36;
```

ピンは、クロックが 33・34、データ 0〜2 が 35・36 / 37・38 / 39・40 (`p`・`n` の順)。20K のボタン (88 番) は押すと 1 なので、包みで反転して `top_hdmi` の `rst_n` へ渡す (8-25)。

```bash
# WSL2 の bash
verilator --lint-only -Wall -Wno-DECLFILENAME --top-module video_core \
    19-hdmi-video.v 19-hdmi-timing.v 19-hdmi-tmds.v
```

lint は警告 0 件 (9K の最上位 `top_hdmi` も、Gowin の部品のモデルと一緒に掛けて 0 件)。

## 動かす (シミュレーション)

`sim/19-hdmi-tb.v` は、PLL や `OSER10` を除いた画素のクロックの部分 (`video_core`) を 2 画面ぶんシミュレーションする。
1 画面の中のタイミングを数え、出てきた 10 ビットをテストベンチの中で元の 8 ビットに戻して、カラーバーの色と全画素で比べる。

```bash
# WSL2 の bash
verilator --binary --timing --top-module tb_hdmi 19-hdmi-tb.v 19-hdmi-video.v 19-hdmi-timing.v 19-hdmi-tmds.v
./obj_dir/Vtb_hdmi
```

```text
1 画面 (420000 クロック) の中: de 307200 クロック、見える行 480
hsync: 0 の数 50400 (立ち下がり 525 回、1 回 96 クロック)
vsync: 0 の数 1600 クロック (2 行)
vsync の立ち下がりの間隔: 420000 クロック
色の食い違い 0、制御の記号の食い違い 0
1 行の中の 1 と 0 の差の最大: 8 ビット
```

- `de` は 307,200 クロック = 640 × 480。`hsync` は 525 行の全部で 96 クロック、`vsync` は 2 行 (1,600 クロック)
- `vsync` の間隔 420,000 クロックは、25.2 MHz で 16.667 ms、60.00 Hz (計算値)
- **307,200 画素の全部で、10 ビットから戻した色がカラーバーと合い、見えない所の記号も全部合った**
- 送ったビットの 1 と 0 の差は、1 行の中でいちばん広がっても 8 ビットだった。符号器が差を見て反転している (差を見なければ、白の 1 行で 1 が 640 × 8 ビットぶん多くなる)

## シミュレーションの波形

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/logic/19-hdmi.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 見える行の 1 本ぶん。de が 0 の間に hsync が 96 画素 (3.81 µs) だけ 0 になる
device: generic
time: 4us/div
start: -2us
signals:
  de:    edges -2us=0 0s=1 25.397us=0 31.746us=1
  hsync: edges -2us=1 26.032us=0 29.841us=1
cursors: [0s, 31.746us]
trigger: de rising at 0s
```

</details>

見える行の 1 本。`de` の 1 は 640 画素 (25.40 µs)、そのあと前の空き 16 画素 (0.63 µs) をおいて `hsync` が 96 画素 (3.81 µs) だけ 0 になる。
カーソルの ΔX は 1 行の 31.75 µs、1/ΔX は 31.50 kHz (横の周波数)。時刻は画素の数を 25.2 MHz で割った計算値で、変わり目の画素の数はシミュレーションで数えた物である。

## 合成・配置配線

yosys 0.70+16 と nextpnr-himbaechel 0.11.1-179、`gowin_pack` (Apicula 0.37.dev29) で、8-25 の 20K の打ち方で通した (書き込みは未実行)。

| 見る所 | 値 |
| --- | --- |
| LUT4 (nextpnr) | 335 / 20,736 |
| ALU | 178 |
| DFF | 70 |
| OSER10 (nextpnr の `IOLOGICO`) | 3 |
| rPLL・CLKDIV | 1 / 2・1 / 8 |
| IOB | 10 (差動の 4 組で 8 本、クロックとボタンで 2 本) |
| 画素のクロックの最高の周波数の見積り | 147.41 MHz (25.2 MHz の 6 倍近く) |

nextpnr の判定は `--freq 27` に対して PASS と出る。本当に使うのは 25.2 MHz で、見積りはそれより十分速い。126 MHz の側は `OSER10` の中だけで使う。

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から書き込み。給電は USB-C か電池 (図3) |
| — | ブレッドボード (half、30 列) | 1 | ボードと電池と D<sub>1</sub> を挿す |
| — | ジャンパ線 | 5 本 | 電池の + の 3 本、GND の 2 本 |
| W<sub>1</sub> | USB-C のケーブル (データの通る物) | 1 | PC とボード。書き込みのときだけ要る |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源。リード線をブレッドボードに挿す |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める |
| W<sub>2</sub> | HDMI のケーブル (Type A – Type A) | 1 | ボードの受け口 (USB-C と反対の端) からモニタへ |
| — | HDMI の入力のあるモニタ | 1 | 640 × 480・60 Hz を映せる物 |

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/19-hdmi-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図3 Tang Nano 20K を電池でも動かせるように挿し、HDMI でモニタへつなぐ
board: half
parts:
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  W2:
    type: hdmi-cable
    from: U1.HDMI
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky b1 b5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
```

</details>

- 置き方と電池の配線は 8-3 の図2 と同じ (`@ b10`、電池と D<sub>1</sub> は左の 1〜9 列)。HDMI の口は USB-C と反対の端にあり、W<sub>2</sub> は図の右へ伸びる
- 電池の配線の考えは 8-3 と同じ (D<sub>1</sub> は USB と電池を同時につないだときの逆流止め。`5V` から入れて動くかは未確認)。`5V` (並び 40) は 10 列、`GND` (並び 39) は 11 列
- ヘッダの信号のピンには何もつながない。20K の HDMI のピン (33〜40 番) はヘッダには出ていない

### Tang Nano 9K で組むとき

<details><summary>9K の実体配線図・ピンの表・差動の出力と制約・合成の結果 (図4)</summary>

9K (8-2) にも HDMI の受け口があり、USB-C と反対の端に付いている。ボードを 10 列から挿し、左の 1〜9 列を電池と D<sub>1</sub> に空けた (配線は 15-4 の図4 と同じ)。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/19-hdmi-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図4 Tang Nano 9K で組むとき。HDMI の口は 9K でも USB-C と反対の端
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

- `5V` (並び 31) は 27 列、`GND` (並び 26) は 32 列。部品は 20K と同じで、U1 を Sipeed Tang Nano 9K (GW1NR-9)、ブレッドボードを full (63 列) に替える
- **9K のヘッダの IO68・IO69 (並び 23・24) は HDMI の線と同じピンである。** HDMI を使うときは、ヘッダのこの 2 本に何もつながない

9K の HDMI の口は FPGA の別のピンにつながっていて、**差動の出力の部品の名前も替わる** (15-8)。9K の口のピンは抵抗で差動を真似る `ELVDS_OBUF` で出す。

| 信号 | 20K | 9K |
| --- | --- | --- |
| クロック `clk` (27 MHz) | 4 番 | 52 番 |
| ボタン (S1) | 88 番 (`btn`、押すと 1。包みで反転して `rst_n` へ) | 4 番 (`rst_n`、押すと 0) |
| HDMI のクロック (p・n) | 33・34 番 | 69・68 番 |
| HDMI のデータ 0・1・2 (p・n) | 35・36 / 37・38 / 39・40 番 | 71・70 / 73・72 / 75・74 番 |
| 差動の出力の部品 | `TLVDS_OBUF`・`IO_TYPE=LVDS25` | `ELVDS_OBUF`・`IO_TYPE=LVDS25E` |

9K では `sim/19-hdmi-top.v` (`top_hdmi`) をそのまま最上位にする (`ELVDS_OBUF` のまま、包みは要らない)。制約ファイル `sim/19-hdmi.cst` は、差動の 4 組を `p` と `n` に分けて 8 行で書き、`IO_TYPE=LVDS25E` を付ける。

```text
IO_LOC "tmds_d_p[0]" 71;
IO_PORT "tmds_d_p[0]" IO_TYPE=LVDS25E PULL_MODE=NONE DRIVE=8;
IO_LOC "tmds_d_n[0]" 70;
IO_PORT "tmds_d_n[0]" IO_TYPE=LVDS25E PULL_MODE=NONE DRIVE=8;
```

Sipeed の 9K の例の制約ファイルは `IO_LOC "tmds_d_p[0]" 71,70;` と 1 行で書くが、
**この形を nextpnr に渡すと `n` の側が `Unconstrained IO` で止まった**。`n` を別の行に書くと、こんどは `p` と同じ場所に別のバッファを置こうとして止まり、
`IO_TYPE=LVDS25E` を足して初めて通った (Apicula の例の `tangnano9k.cst` と同じ書き方)。

9K の合成・配置配線 (yosys 0.70+16・nextpnr-himbaechel 0.11.1-179):

| 見る所 | 値 |
| --- | --- |
| LUT4 (nextpnr) | 336 / 8,640 |
| ALU | 178 |
| DFF | 55 |
| OSER10 (nextpnr の `IOLOGICO`) | 3 |
| rPLL・CLKDIV | 1 / 2・1 / 8 |
| IOB | 10 |
| 画素のクロックの最高の周波数の見積り | 81.17 MHz |

- PLL の値 (2・13・4) は 9K でも同じ (`gowin_pll -d "GW1NR-9 C6/I5"`)。ビットストリームは 2,069,362 バイト
- 書き込みは `openFPGALoader -b tangnano9k` (未実行)

</details>

## 実機で確かめる手順

1. `top20k.fs` を作り、`openFPGALoader -b tangnano20k` で書き込む (8-4・8-25)
2. HDMI のケーブルでモニタにつなぐ。左から白・黄・水色・緑・紫・赤・青・黒の 8 本が、どれも 80 画素の幅で出るかを見る。結果は「測って書く」
3. 映らなければ、モニタの情報の表示で 640 × 480・60 Hz と認識しているかを見る。モニタが 25.2 MHz を受け付けないなら、PLL の値を変えて 25.175 MHz に寄せる (`gowin_pll`、8-10)

## 見るべき値

シミュレーションと合成の値。実機の欄は測っていない。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| 1 画面のクロック数・見える画素 | 420,000・307,200 | シミュレーション |
| hsync・vsync の幅 | 96 クロック・2 行 | 同上 |
| 画面の速さ | 60.00 Hz (25.2 MHz ÷ 420,000) | 計算値 |
| 1 行の時間 | 31.75 µs (横 31.50 kHz) | 計算値 (800 ÷ 25.2 MHz) |
| 色の食い違い | 0 (307,200 画素) | シミュレーション |
| 1 と 0 の差の最大 | 8 ビット | 同上 |
| 使った量 | LUT4 335・OSER10 3・rPLL 1・CLKDIV 1 | nextpnr |
| モニタに映るか | 「測って書く」 | 実機 |

## シミュレーションでの確かめ

Verilator 5.042・Icarus Verilog・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack (Apicula 0.37.dev29) で、`sim/19-hdmi-timing.v` `sim/19-hdmi-tmds.v` `sim/19-hdmi-video.v`
`sim/19-hdmi-top.v` `sim/19-hdmi-tb.v` `sim/19-hdmi-20k.v` `sim/19-hdmi-20k.cst` `sim/19-hdmi.cst` を走らせ直した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`video_core`・`top_hdmi`) | 0 件 | 0 件 | 合った |
| 試験 (Verilator・Icarus Verilog) | 上の 6 行 | 2 つとも同じ | 合った |
| 20K の合成と配置配線 (`top20k`、`TLVDS_OBUF` に替えた `top_hdmi`) | LUT4 335・ALU 178・DFF 70・IOLOGICO 3・rPLL 1・CLKDIV 1・IOB 10・147.41 MHz | 同じ | 合った |
| 20K のビットストリーム | `gowin_pack -d GW2A-18C` が通る | 通った (4,618,824 バイト) | 合った |
| PLL の値 | 2・13・4 で 126 MHz | `gowin_pll -d "GW2AR-18 C8/I7" -i 27 -o 126` と `-d "GW1NR-9 C6/I5"` の出力と同じ (VCO 504 MHz)。Sipeed の例の PLL の値とも同じ | 合った |
| `OSER10` と差動の出力の動き | — | シミュレーションしていない (PLL と `CLKDIV` のモデルがクロックを作らない) | 対象外 |
| 9K の合成と配置配線 | LUT4 336・ALU 178・DFF 55・IOLOGICO 3・rPLL 1・CLKDIV 1・IOB 10・81.17 MHz | 同じ | 合った |
| 9K の制約ファイルの 3 つの書き方 | `71,70` の 1 行は `Unconstrained IO`、`n` を足すだけでは場所の取り合い、`LVDS25E` で通る | 同じ (手元で 3 通りを回した。`sim/` には通る形だけを置いた) | 合った |
| 9K のビットストリーム | `gowin_pack` が通る | 通った (2,069,362 バイト) | 合った |

## 出典

自作。

- TMDS の符号の手順: Digital Display Working Group の DVI 1.0 の規格 (3.3 節)。解説は [Transition Minimized Differential Signaling (Wikipedia)](https://ja.wikipedia.org/wiki/Transition_Minimized_Differential_Signaling)
- HDMI のピン・126 MHz と 25.2 MHz・`OSER10` と差動の出力の使い方: Sipeed の [TangNano-20K-example の hdmi](https://github.com/sipeed/TangNano-20K-example) (`hdmi/src/hdmi.cst`、8-25・15-8) と [TangNano-9K-example の hdmi](https://github.com/sipeed/TangNano-9K-example/tree/main/hdmi) (Verilog は写さず書き直した)
- 開いた道具での制約ファイルの書き方 (`LVDS25E`): Apicula の [tangnano9k.cst](https://github.com/YosysHQ/apicula/blob/master/examples/tangnano9k.cst) と [DVI の例](https://github.com/YosysHQ/apicula/tree/master/examples/DVI)

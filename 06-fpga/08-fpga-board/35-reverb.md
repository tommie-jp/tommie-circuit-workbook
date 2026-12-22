---
book: fpga
chapter: 8
id: 8-35
title: 残響と飽和 — 遅らせた音を戻す輪を 2 本、足した値は 16 ビットの端で止める
tier: 200
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-19
reviewed: 2026-12-19
---

# 8-35 残響と飽和 — 遅らせた音を戻す輪を 2 本、足した値は 16 ビットの端で止める

> [!NOTE]
> 2026-12-19 に Tang Nano 20K に書き込み、S1 の長押しで残響の入り切りが効くことを確かめた。値が正しいかは、Python のモデルと 1 標本ずつ突き合わせて確かめた (残響と飽和も)。
> 2026-12-19 に実機の試験 (`npm run fpga:hw`。I2S の 3 本と LED をシミュレーションと 1 クロックずつ照合) に合格した。
> **2026-12-22 に足した RGB LED のレベルメーター (8-29) は、実機で確かめていない** (PC のシミュレーションと、ビットストリーム作りまで)。

[8-34](34-volume.md) の音は、スピーカーから出たままの「乾いた」音に聞こえる。部屋で鳴る楽器の音には、壁で返ってきた音が少し遅れて重なる。
この題では、**遅らせた音を小さくして足す残響 (リバーブ)** を FPGA の中のメモリで作る。

音を足すと、値が大きくなる。16 ビット (−32 768〜32 767) を超えると、2 の補数では端から反対の端へ回り込み (正の大きな値が負の大きな値になり)、「バリッ」と大きな雑音が出る。
そこで、**足した値が端を超えたら端で止める (飽和)**。この題の音量では超えないが、8-36 で和音を足すと超えうるので、ここで入れておく。

| 操作 | 音 | LED |
| --- | --- | --- |
| 動き出した直後 | 曲 1 から、残響入り・0 dB で鳴らす | LED0 が点滅、LED1〜LED4 に曲の番号、LED5 は残響の入り。RGB LED は音の大きさのメーター |
| S1 を短く押して離す | 次の曲を頭から | 番号が 1 つ進む |
| S1 を 1 秒押し続ける | 残響の入り切り | LED5 が点く・消える |
| S2 | 8-34 と同じ (短押しで音量、1 秒で始めに戻る。始めに戻ると残響は入り) | 8-34 と同じ |

S1 も S2 と同じく、短押しと長押しを分けた。8-34 までは押した瞬間に次の曲へ進んだが、ここでは**離した時**に進む (長押しの最初で曲が替わらないように)。

回路とつなぎ方は 8-28 と同じで、足す部品は無い。前の題と同じ基板をそのまま使い、プログラムだけを替える題なので、AD3・オシロの図は 8-28 を指して載せない。
実体配線図は、ボードの LED の見え方を示す 1 枚 (「RGB LED」の図1) だけ載せる。配線は 8-28 の図1 と同じ。

## 残響 — コム・フィルタを 2 本

N 標本の輪 (遅延線) を作り、輪から出てきた値の 5/8 に入力の 1/4 を足して輪に戻す。輪から出る値は、N 標本ごとに 5/8 ずつ小さくなる「こだま」の並びになる。
周波数で見ると、46 875 ÷ N Hz の間隔で山が並ぶ櫛 (コム) の形になるので、コム・フィルタと呼ぶ。

y[n] = x[n] ÷ 4 + 5/8 × y[n − N]

| 輪 | 遅れ N | 時間 | 山の間隔 |
| --- | --- | --- | --- |
| 1 | 1 531 標本 | 32.7 ms | 30.6 Hz |
| 2 | 1 999 標本 | 42.6 ms | 23.4 Hz |

- **遅れを素数にする。** 輪 1 本だと、N 標本ごとのこだまが「ブーン」という一定の高さの音に聞こえる。遅れの違う 2 本を平均すると、山が重ならず、響きが均される。2 本の遅れの最小公倍数は 1531 × 1999 標本 = 65 秒で、曲の中で同じ並びが繰り返さない
- **戻す割合 5/8 で、こだまは 1 回ごとに −4.1 dB。** −60 dB まで減る時間 (残響時間) は 60 ÷ 4.1 × 32.7 ms ≈ 0.48 秒 (輪 1)、60 ÷ 4.1 × 42.6 ms ≈ 0.63 秒 (輪 2)。小さな部屋くらい
- **輪の中の値は ±5 462 を超えない。** 入力は ±8 192 (+12 dB) で、その 1/4 が ±2 048。等比級数で 2 048 ÷ (1 − 5/8) = 5 461.3
- 5/8 は、5 を掛けて 3 ビット右へずらす。掛け算器は 1 本に 1 個
- 輪は 2 048 語のメモリ 2 つ。16 ビット × 2 048 語は BSRAM 1 個 (18 K ビット) に収まらないので、輪 1 本に 2 個、合わせて 4 個を使う。番地 `p` に書くと、ちょうど N 標本後にまた `p` を読む

出す値 = 元の音 + (輪 1 + 輪 2) ÷ 2。

## 飽和

元の音と残響を 20 ビットで足し、16 ビットの範囲を超えたら端の値 (32 767 か −32 768) にする。

| 足した値 | 出す値 |
| --- | --- |
| 32 767 より大きい | 32 767 |
| −32 768 より小さい | −32 768 |
| その間 | そのまま |

この題の音量では、いちばん大きくて 8 192 + 5 462 ≈ 13 700 なので、飽和は起きない。働きを見るため、テストベンチでは出す前に 4 倍する (`BOOST = 2`)。

## Verilog

`35-reverb-top.v`。8-34 の `top.v` に、残響・飽和・S1 の長押しを足した。全体はリポジトリの `06-fpga/08-fpga-board/sim/35-reverb-top.v`。
残響と飽和の所を抜き出すと次のとおり (`dry` は 8-34 の音量を掛けた後の値、`rev` は残響の入り切りで S1 の長押しで替わる)。

```verilog
// 残響の輪。輪の中身は 2 つの BSRAM に置く。ptr の番地には、ちょうど N 標本前に書いた値が入っている
reg signed [15:0] c1 [0:2047];
reg signed [15:0] c2 [0:2047];
reg [10:0]        p1, p2;
reg signed [15:0] r1, r2;              // N 標本前の輪の値 (クロックで読む)
integer           ci;
initial begin
    for (ci = 0; ci < 2048; ci = ci + 1) begin c1[ci] = 16'sd0; c2[ci] = 16'sd0; end
    p1 = 11'd0; p2 = 11'd0; r1 = 16'sd0; r2 = 16'sd0;
end
always @(posedge clk) begin r1 <= c1[p1]; r2 <= c2[p2]; end
// 輪に戻す値 = 入力の 1/4 + N 標本前の 5/8。入力は ±8192 なので、輪の中は ±2048 ÷ (1 - 5/8) = ±5462 を超えない
/* verilator lint_off UNUSEDSIGNAL */      // 下の 3 ビットは ÷ 8 で捨てる
wire signed [18:0] fb1 = $signed({{3{r1[15]}}, r1}) * 19'sd5;
wire signed [18:0] fb2 = $signed({{3{r2[15]}}, r2}) * 19'sd5;
/* verilator lint_on UNUSEDSIGNAL */
// 切り出し (fb1[18:3]) は符号なしになり、式の全体が符号なしで計算される。$signed で包む
wire signed [15:0] y1  = (dry >>> 2) + $signed(fb1[18:3]);
wire signed [15:0] y2  = (dry >>> 2) + $signed(fb2[18:3]);
always @(posedge clk) if (tick) begin
    c1[p1] <= y1;
    c2[p2] <= y2;
    p1 <= (p1 == N1 - 11'd1) ? 11'd0 : p1 + 11'd1;
    p2 <= (p2 == N2 - 11'd1) ? 11'd0 : p2 + 11'd1;
end

// 元の音と残響を足し、16 ビットに飽和させる
wire signed [16:0] wet  = ($signed({r1[15], r1}) + $signed({r2[15], r2})) >>> 1;
wire signed [19:0] mix  = ($signed({{4{dry[15]}}, dry}) + (rev ? $signed({{3{wet[16]}}, wet}) : 20'sd0)) <<< BOOST;
wire               over = (mix > 20'sd32767);
wire               under = (mix < -20'sd32768);
wire signed [15:0] out  = over ? 16'sd32767 : under ? -16'sd32768 : $signed(mix[15:0]);
```

- **範囲を切り出した値 (`fb1[18:3]`) は符号なしになる。** `$signed` で包まないと式の全体が符号なしで計算され、`dry >>> 2` まで論理シフト (上を 0 で埋める) になる。この不具合はモデルとの突き合わせで見つかった
- **輪もクロックで読む** (`r1 <= c1[p1]`)。番地は `tick` の時にしか変わらないので、1 クロック遅れて読んでも間に合う
- `BOOST` は試験のためだけの引数で、実機は 0

合成から書き込みまでは 8-34 と同じ (`34-volume-top.v` を `35-reverb-top.v` に替える)。

```bash
# WSL2 の bash (06-fpga/08-fpga-board/sim のフォルダで)
yosys -p "read_verilog -sv 35-reverb-top.v 33-envelope-env.v ../../15-tang-nano/sim/10-i2s-audio-i2s.v 29-level-meter.v ../../07-serial/sim/12-ws2812.v; synth_gowin -top top -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=33-envelope.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

## RGB LED

ボードの RGB LED は、アンプへ送る音の大きさのレベルメーター。[8-29](../08-fpga-board/29-beep-button.md) の `level_meter` (`29-level-meter.v`) に、
I2S へ出す標本 `sample` と標本の合図 `tick` をつなぐ。ピークの追い方と色の並び (緑 → 黄 → 赤) は 8-29 の「RGB LED のレベルメーター」。
0 dB では残響を足しても緑。モデルの WAV で曲 1 を測ると、色の表の番号の最大は 90 (−22 dBFS) だった。+12 dB では 16 番 (12 dB) 上がり、黄緑から黄に寄る。
図1 は、曲 1 を残響入り・0 dB で鳴らしている間のボードの LED。LED1 (曲の番号 1) と LED5 (残響) が点き、LED0 は点滅、RGB LED は緑。LED の周りだけを切り抜いて描いた。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/35-reverb.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図1 曲 1 を残響入りで鳴らしている間 (LED の周り)
board: full
view: U1.LED U1.WS2812
parts:
  U1: tang-nano-20k @ b10 led=1,5 blink=0 rgb=green
  W1:
    type: usb-cable
    from: U1.USB
  SP1: speaker b36 b32 8Ω
wires:
  - U1.SPEAKER_P -- a36 orange
  - U1.SPEAKER_N -- a32 blue
```

</details>

## シミュレーションでの確かめ

テストベンチ (`35-reverb-tb.v`) が標本を書き、Python のモデル (`35-reverb-model.py`) が 1 標本ずつ突き合わせる。モデルは 8-34 のモデルを読み込み、残響と飽和を足してある。

テンポは 10 倍速 (`SCALE = 10`)、長押しは 0.2 秒 (`LONG = 20`) に縮め、出す前に 4 倍する (`BOOST = 2`)。
筋書きは、S1 を 0.3 秒 (残響を切る) → S1 を短く (曲 2) → S1 を 0.3 秒 (残響を入れる) → S2 を短く 2 回 (+12 dB。ここで飽和する) → S2 を 0.3 秒 (始めに戻る)。

```bash
# WSL2 の bash (06-fpga/08-fpga-board/sim のフォルダで)
iverilog -g2012 -s tb_reverb -o tb 35-reverb-tb.v 35-reverb-top.v 33-envelope-env.v ../../15-tang-nano/sim/10-i2s-audio-i2s.v \
    29-level-meter.v ../../07-serial/sim/12-ws2812.v
vvp -n tb
python3 -I 35-reverb-model.py check 35-reverb-dump.txt
```

```text
S1 を 0.3 秒: 曲 1・残響 0・LED5〜LED1 = 00001
S1 を 0.1 秒: 曲 2・残響 0・LED5〜LED1 = 00010
S1 を 0.3 秒: 曲 2・残響 1・LED5〜LED1 = 10010
S2 を 0.1 秒を 2 回: 音量の段 4・LED5〜LED1 = 11111
S2 を 0.3 秒: 曲 1・残響 1・音量の段 2・LED5〜LED1 = 10001
端 (32767 か -32768) の標本 6922
標本 83265。I2S で読んだフレーム 83264: 内部の標本と食い違い 0 (1 フレーム遅れ)、左右の違い 0、pa_en = 1
RGB LED の色の標本 (消・緑・黄系・赤): 6 58 58904 24297、色の表の番号の最大 120、WS2812 へ送ったビットの 1 は 129072 回
35-reverb-tb.v:133: $finish called at 1776320064703839 (1fs)
モデルと突き合わせた標本 83265、全部一致 (いちばん大きい値 32768、飽和させた標本 6923)
```

- S1 の長押しで残響が切れ、入り、LED5 がそれに従う。短押しでは曲だけが進む
- 4 倍した +12 dB では 6 923 標本が端で止まった。モデルも同じ標本を同じ値で止め、全部一致した
- RGB LED の色の標本に黄と赤が多いのは、テストベンチが出す前に大きくして桁をあふれさせたから。実機の音量 (0 dB) では緑 (上の「RGB LED」の節)

WAV は `python3 -I 35-reverb-model.py wav <ファイル> <all か曲の番号> [off]` で書き出す。`off` を付けると残響なし。聞き比べると、残響の入りは音の切れ目が埋まり、音が後ろへ伸びる。

Verilator 5.053 の lint (`-Wall`) は、DECLFILENAME のほかは何も言わない。合成・配置配線の結果は次のとおり。

| 見る所 | 結果 |
| --- | --- |
| LUT4・ALU・DFF・IOB | 1 364・556・369・14 (レベルメーターを足す前は 968・450・300・13) |
| ブロック RAM (BSRAM) | 5 / 46 (曲の表 1・残響の輪 4) |
| 掛け算器 (MULT18X18) | 5 (音の長さ・エンベロープ・音量・輪 2 本) |
| 最高の周波数の見積り | 104.20 MHz (27 MHz で PASS。レベルメーターを足す前は 103.61 MHz) |

## 見るべき値

| 項目 | 見るべき値 | 実機 (聞いて・見て書く) |
| --- | --- | --- |
| 書き込んだ直後 | 8-34 より響きのある音。LED5 が点く | S1 の長押しの効き方がねらいどおり (2026-12-19) |
| S1 を 1 秒押し続ける | 残響が切れ、乾いた音になる。LED5 が消える。もう 1 回で戻る | 同上 |
| S1 を短く押す | 次の曲へ (離した時に進む) | |
| +12 dB | 「バリッ」という割れた音が出ない | |
| RGB LED | 0 dB で緑。+12 dB で黄緑から黄 | 未確認 |

## 出典

自作。ピンと部品の出典は 8-28、I2S の決まりは 15-10、曲の出典は 8-30 と同じ。

参考: [Comb filter — Wikipedia](https://en.wikipedia.org/wiki/Comb_filter)・[Schroeder Reverberators (Julius O. Smith III, Physical Audio Signal Processing)](https://ccrma.stanford.edu/~jos/pasp/Schroeder_Reverberators.html)・[Saturation arithmetic — Wikipedia](https://en.wikipedia.org/wiki/Saturation_arithmetic)

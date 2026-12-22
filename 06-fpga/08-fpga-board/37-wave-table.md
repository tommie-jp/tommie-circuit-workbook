---
book: fpga
chapter: 8
id: 8-37
title: 波形の表で音色を作る — 倍音を足した 1 周期を 256 語に、間は線形補間
tier: 200
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-19
reviewed: 2026-12-19
---

# 8-37 波形の表で音色を作る — 倍音を足した 1 周期を 256 語に、間は線形補間

> [!NOTE]
> 2026-12-19 に Tang Nano 20K に書き込み、5 曲 (歓喜の歌・家路・一月一日・ふるさと・赤とんぼ) の音色を耳で確かめた。家路は大きすぎたので、表の大きさを半分 (−6 dB) にした。
> 値が正しいかは、Python のモデルと 1 標本ずつ突き合わせて確かめた。2026-12-19 に実機の試験 (`npm run fpga:hw`。I2S の 3 本と LED をシミュレーションと 1 クロックずつ照合) に合格した。
> **2026-12-22 に足した RGB LED のレベルメーター (8-29) は、実機で確かめていない** (PC のシミュレーションと、ビットストリーム作りまで)。

[8-36](36-chord.md) までの音は矩形波で、どの曲も同じ音色に聞こえる。楽器の音色の違いは、主に**倍音 (基本の周波数の整数倍の成分) の強さの並び**で決まる。
この題では、倍音を足して作った 1 周期の波形を**表**にしておき、位相でその表を引いて鳴らす。表を替えれば音色が替わる。

| 番号 | 音色 | 倍音 (基本を 1 とした強さ) | 使う曲 |
| --- | --- | --- | --- |
| 0 | 正弦 | 1 だけ | 下の 5 曲のほか (8-33 のピアノ風の減衰で鳴らす) |
| 1 | パイプオルガン | 1・0.6・0・0.35・0・0.12・0・0.15 (2・4・8 倍が強い) | 2 歓喜の歌 |
| 2 | リードオルガン | 1・0.7・0.55・0.45 … 0.12 (10 次まで、ゆっくり減る) | 12 ふるさと |
| 3 | クラリネット | 1・0・0.75・0・0.5・0・0.3 … (奇数次だけ) | 8 家路 (原曲はイングリッシュホルン) |
| 4 | フルート | 1・0.25・0.1・0.05 (正弦に近い) | 15 赤とんぼ |
| 5 | 笙 | 1・0.45・0.6・0.35・0.4 … 0.1 (12 次まで、奇数次が少し強い) | 10 一月一日 |

ほかの曲 (ピアノ・ギター・鐘などに向く曲) は、この題では正弦で鳴らし、8-38・8-39 で音色を割り当てる。

回路とつなぎ方は 8-28 と同じで、足す部品は無い。前の題と同じ基板をそのまま使い、プログラムだけを替える題なので、AD3・オシロの図は 8-28 を指して載せない。
実体配線図は、ボードの LED の見え方を示す 1 枚 (「RGB LED」の図1) だけ載せる。配線は 8-28 の図1 と同じ。

## 波形の表

`37-wave-gen.py` が、音色ごとに倍音の正弦を足し、最大値が 3 072 になるようにそろえて 256 語の表にする。6 音色 × 256 語 = 1 536 語を `37-wave-tables.hex` に書き、BSRAM 2 個に置く (16 ビット × 1 536 語は 1 個の 18 K ビットに収まらない)。

- **倍音の位相はそろえて (全部 sin で) 足す。** 耳は位相の違いをほとんど聞き分けないので、強さだけで音色が決まる
- **最大値 3 072 は、8-36 の矩形波 (±2 048) と大きさをそろえた値。** 矩形波は正弦より大きく聞こえる (同じ最大値で、基本の成分は 4/π (パイ) = 1.27 倍) ので、少し大きくした
- クラリネットだけは、実機で大きすぎたので最大値を半分 (1 536、−6 dB) にした
- いちばん高い倍音でも 12 次。曲でいちばん高い音 (C6、1 047 Hz) の 12 倍は 12.6 kHz で、標本の速さの半分 (23.4 kHz) より低い。**表を引いて折り返し (エイリアス) は起きない**

## 線形補間

位相 (24 ビット) の上 8 ビットで表の語 i を、次の 8 ビットで語 i と語 i+1 の間の位置を決め、2 つの語を直線でつなぐ。

値 = 語 i + (語 i+1 − 語 i) × (次の 8 ビット) ÷ 256

正弦の表で、表の大きさと補間の効き方を比べると次のとおり (440 Hz・最大値 3 072。基本以外の成分の和と基本の比。直流は数えない。`37-wave-thd.py` で計算した)。

| 表 | 補間 | 歪み (基本に対する比) |
| --- | --- | --- |
| 64 語 (15-10 の正弦の表と同じ大きさ) | なし | −31 dB |
| 256 語 | なし | −43 dB |
| 256 語 | あり | −75 dB |

補間なしだと、表の語の間で値が階段になり、その段が倍音のような雑音になる。256 語に補間を足すと、残るのは表の語を整数に丸めた分と、補間の切り捨ての分だけになる。

補間には表を 2 回引く。表はクロックで読むので、1 声部の計算は 3 クロックになる (語 i を引く → 語 i+1 を引く → 補間して計算)。4 声部で 12 クロックで、1 標本の 576 クロックにまだ十分収まる。

## 音色ごとのエンベロープ

減っていくピアノ風の減衰は、オルガンや管楽器には合わない。オルガンは鍵を押している間ずっと鳴り続け、管楽器は息を吹き込むので少しゆっくり立ち上がる。
そこで、8-33 のエンベロープの引数を音色ごとに替える (`env_of`)。

| 音色 | 立ち上がり (`atk`) | 減衰 (`dec`) | 保持 (`sus`) | 離した後 (`rel`) |
| --- | --- | --- | --- | --- |
| 正弦 (ピアノ風) | 700 → 2 ms | 2<sup>15</sup> → 0.70 秒 | 0 | 2<sup>8</sup> → 5.5 ms |
| パイプオルガン | 280 → 5 ms | 2<sup>12</sup> → 87 ms | 60 000 (−0.8 dB) | 2<sup>9</sup> → 11 ms |
| リードオルガン | 150 → 9 ms | 2<sup>12</sup> → 87 ms | 55 000 (−1.5 dB) | 2<sup>10</sup> → 22 ms |
| クラリネット | 100 → 14 ms | 2<sup>13</sup> → 0.17 秒 | 50 000 (−2.4 dB) | 2<sup>9</sup> → 11 ms |
| フルート | 30 → 47 ms | 2<sup>13</sup> → 0.17 秒 | 50 000 (−2.4 dB) | 2<sup>10</sup> → 22 ms |
| 笙 | 20 → 70 ms | 2<sup>14</sup> → 0.35 秒 | 60 000 (−0.8 dB) | 2<sup>11</sup> → 44 ms |

立ち上がりの時間は 65 535 ÷ `atk` 標本、減衰と離した後は時定数。保持の dB は 20 log<sub>10</sub>(`sus` ÷ 65 535)。

## Verilog

`37-wave-top.v`。全体はリポジトリの `06-fpga/08-fpga-board/sim/37-wave-top.v`。曲ごとの音色と、音色ごとのエンベロープの表は次のとおり。

```verilog
// 曲ごとの音色: 0 = 正弦 (ピアノ風)、1 = パイプオルガン、2 = リードオルガン、3 = クラリネット、4 = フルート、5 = 笙
function [2:0] timbre_of(input [3:0] song);
    case (song)
        4'd1:  timbre_of = 3'd1;   // 歓喜の歌: パイプオルガン
        4'd7:  timbre_of = 3'd3;   // 家路: クラリネット (原曲はイングリッシュホルン)
        4'd9:  timbre_of = 3'd5;   // 一月一日: 笙
        4'd11: timbre_of = 3'd2;   // ふるさと: リードオルガン
        4'd14: timbre_of = 3'd4;   // 赤とんぼ: フルート
        default: timbre_of = 3'd0; // 正弦
    endcase
endfunction
// 音色ごとのエンベロープ {atk, dec, sus, rel}。atk は毎標本足す量 (65 535 ÷ atk 標本で立ち上がる)
function [39:0] env_of(input [2:0] t);
    case (t)
        3'd1: env_of = {16'd280, 4'd12, 16'd60000, 4'd9};    // オルガン: 5 ms で立ち上がり、鳴り続ける
        3'd2: env_of = {16'd150, 4'd12, 16'd55000, 4'd10};   // リードオルガン: 9 ms
        3'd3: env_of = {16'd100, 4'd13, 16'd50000, 4'd9};    // クラリネット: 14 ms
        3'd4: env_of = {16'd30,  4'd13, 16'd50000, 4'd10};   // フルート: 47 ms
        3'd5: env_of = {16'd20,  4'd14, 16'd60000, 4'd11};   // 笙: 70 ms
        default: env_of = {16'd700, 4'd15, 16'd0, 4'd8};     // ピアノ風: 2 ms で立ち上がり、0.7 秒で減る (8-33)
    endcase
endfunction
```

声部の計算の所 (表の引き方と補間)。3 クロックの進め方は上の「線形補間」のとおりで、矩形波を表の補間に替えた。

```verilog
// 表は、今計算している声部の番地と音の番号で引く (クロックで読む。次のクロックで使う)
wire [1:0] v = vi[1:0];
always @(posedge clk) word <= rom[vaddr[v]];
always @(posedge clk) ftw  <= ftw_rom[vnote[v]];
// 波形の表は 1 声部に 2 回引く (ph = 0 で語 i、ph = 1 で語 i+1)
wire [2:0]  tmb   = timbre_of(song);
wire [7:0]  widx  = vphase[v][23:16] + {7'd0, ph == 2'd1};
always @(posedge clk) wd <= wrom[{tmb, widx}];

wire [3:0] next = (song == NSONG - 4'd1) ? 4'd0 : song + 4'd1;
wire deb      = (dcnt == DEB - 9'd1);  // ボタンを読む標本 (10 ms に 1 回)
wire long_hit = tick & deb & b2[1] & (hold == LONG - 7'd1);   // S2 を押して 1 秒たった標本
wire bump     = deb & ~b2[1] & btn2 & (hold != LONG);         // S2 を 1 秒より短く押して離した標本
wire long1    = deb & b1[1] & (hold1 == LONG - 7'd1);         // S1 を押して 1 秒たった標本
wire short1   = deb & ~b1[1] & btn & (hold1 != LONG);         // S1 を 1 秒より短く押して離した標本

// ---- 1 声部の計算 (時分割で使い回す) ----
wire        gate = (state == PLAY) & ~vdone[v] & (vnote[v] != 6'd0) & (vrem[v] >= GAP);
wire [1:0]  st_n;
wire [31:0] level_n;
wire [39:0] ep = env_of(tmb);
env_step u_env (.st(vst[v]), .level(vlevel[v]), .trig(vtrig[v]), .gate(gate),
                .atk(ep[39:24]), .dec(ep[23:20]), .sus(ep[19:4]), .rel(ep[3:0]), .st_n(st_n), .level_n(level_n));
// 線形補間: 語 i (wa) と語 i+1 (wd) の間を、位相の次の 8 ビット (frac) で分ける
wire [7:0]         frac = vphase[v][15:8];
wire signed [16:0] dw   = $signed({wd[15], wd}) - $signed({wa[15], wa});
/* verilator lint_off UNUSEDSIGNAL */      // 下の 8 ビットは ÷ 256、下の 16 ビットは ÷ 65 536 で捨てる
wire signed [25:0] dfr  = dw * $signed({1'b0, frac});
wire signed [15:0] wave = $signed(wa) + $signed(dfr[23:8]);
wire signed [31:0] prod = wave * $signed({1'b0, vlevel[v][31:16]});
/* verilator lint_on UNUSEDSIGNAL */
wire signed [15:0] vs   = (v == 2'd0) ? $signed(prod[31:16]) : ($signed(prod[31:16]) >>> 1);   // 伴奏は半分
```

- **表の番地は `{音色, 位相の上 8 ビット}`。** 6 音色の表を 1 つのメモリに並べ、音色の番号を番地の上に足すだけで切り替える
- 2 回めは番地に 1 を足して語 i+1 を引く。255 の次は 0 に回る (8 ビットの足し算があふれる) ので、表の終わりと始めもつながる
- 範囲を切り出した値 (`dfr[23:8]`) は符号なしになるので、`$signed` で包む

合成から書き込みまでは 8-36 と同じ (`36-chord-top.v` を `37-wave-top.v` に替える)。表を作り直すときは先に `python3 -I 37-wave-gen.py`。

```bash
# WSL2 の bash (06-fpga/08-fpga-board/sim のフォルダで)
python3 -I 37-wave-gen.py             # 波形の表を書く (リポジトリには書いた物も置いてある)
yosys -p "read_verilog -sv 37-wave-top.v 33-envelope-env.v ../../15-tang-nano/sim/10-i2s-audio-i2s.v 29-level-meter.v ../../07-serial/sim/12-ws2812.v; synth_gowin -top top -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=33-envelope.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

## RGB LED

ボードの RGB LED は、アンプへ送る音の大きさのレベルメーター。[8-29](../08-fpga-board/29-beep-button.md) の `level_meter` (`29-level-meter.v`) に、
I2S へ出す標本 `sample` と標本の合図 `tick` をつなぐ。ピークの追い方と色の並び (緑 → 黄 → 赤) は 8-29 の「RGB LED のレベルメーター」。
0 dB では緑。モデルの WAV で曲 1 を測ると、色の表の番号の最大は 97 (−17 dBFS) だった。+12 dB では黄に寄る。
図1 は、曲 1 を残響入り・0 dB で鳴らしている間のボードの LED。LED1 (曲の番号 1) と LED5 (残響) が点き、LED0 は点滅、RGB LED は緑。LED の周りだけを切り抜いて描いた。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/37-wave-table.svg)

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

テストベンチ (`37-wave-tb.v`) が標本を書き、Python のモデル (`37-wave-model.py`) が 1 標本ずつ突き合わせる。モデルは 8-36 のモデルを読み込み、声部の計算を表の補間と音色ごとのエンベロープに替えてある。
テストベンチは 15 曲の頭を S1 で順に聞き、曲ごとの音色の番号も見る。

```bash
# WSL2 の bash (06-fpga/08-fpga-board/sim のフォルダで)
iverilog -g2012 -s tb_wave -o tb 37-wave-tb.v 37-wave-top.v 33-envelope-env.v ../../15-tang-nano/sim/10-i2s-audio-i2s.v \
    29-level-meter.v ../../07-serial/sim/12-ws2812.v
vvp -n tb
python3 -I 37-wave-model.py check 37-wave-dump.txt
```

```text
曲ごとの音色 (曲 1〜15): 0 1 0 0 0 0 0 3 0 5 0 2 0 0 4、音量の段 4
S2 を 0.3 秒: 曲 1・残響 1・音量の段 2
伴奏 (声部 1) が音を持っていた標本 99030
標本 104558。I2S で読んだフレーム 104557: 内部の標本と食い違い 0 (1 フレーム遅れ)、左右の違い 0、pa_en = 1
RGB LED の色の標本 (消・緑・黄系・赤): 10 274 36911 67363、色の表の番号の最大 120、WS2812 へ送ったビットの 1 は 162096 回
37-wave-tb.v:141: $finish called at 2230570743181023 (1fs)
モデルと突き合わせた標本 104558、全部一致 (いちばん大きい値 32768、飽和させた標本 3100)
```

- 曲ごとの音色の番号が、上の表のとおり (2 曲めがオルガン、8 曲めがクラリネット …) に出た
- 104 558 標本が全部モデルと一致した。飽和は、テストベンチが出す前に大きくして起こした物
- RGB LED の色の標本に黄と赤が多いのは、テストベンチが出す前に大きくして桁をあふれさせたから。実機の音量 (0 dB) では緑 (上の「RGB LED」の節)

WAV は `python3 -I 37-wave-model.py wav <ファイル> <all か曲の番号> [off]` で書き出す (`off` で残響なし)。

Verilator 5.053 の lint (`-Wall`) は、DECLFILENAME のほかは何も言わない。合成・配置配線の結果は次のとおり。

| 見る所 | 結果 |
| --- | --- |
| LUT4・ALU・DFF・IOB | 1 968・636・510・14 (レベルメーターを足す前は 1 673・530・441・13) |
| ブロック RAM (BSRAM) | 8 / 46 (曲の表 2・残響の輪 4・波形の表 2) |
| 掛け算器 (MULT18X18) | 5 |
| 最高の周波数の見積り | 84.35 MHz (27 MHz で PASS。レベルメーターを足す前は 90.35 MHz) |

## 見るべき値

| 項目 | 見るべき値 | 実機 (聞いて・見て書く) |
| --- | --- | --- |
| 2 歓喜の歌 | オルガンらしく、押している間鳴り続ける | ねらいどおり (2026-12-19) |
| 8 家路 | 鼻にかかったような管楽器の音 (奇数次の倍音) | 大きすぎたので −6 dB にした。直した後はねらいどおり (2026-12-19) |
| 10 一月一日 | ゆっくり立ち上がり、和音が長く伸びる | ねらいどおり (2026-12-19) |
| 12 ふるさと・15 赤とんぼ | リードオルガン・フルートらしい音 | ねらいどおり (2026-12-19) |
| ほかの曲 | 正弦で、8-33 と同じく減っていく | |
| RGB LED | 0 dB で緑。+12 dB で黄に寄る | 未確認 |

## 出典

自作。ピンと部品の出典は 8-28、I2S の決まりは 15-10、曲の出典は 8-30 と同じ。倍音の強さは、楽器の倍音の並びの一般的な傾向 (クラリネットは奇数次が強い、フルートは正弦に近い) に合わせて耳で決めた。

参考: [Wavetable synthesis — Wikipedia](https://en.wikipedia.org/wiki/Wavetable_synthesis)・[Additive synthesis — Wikipedia](https://en.wikipedia.org/wiki/Additive_synthesis)・[Clarinet (Acoustics) — UNSW Music Acoustics](https://newt.phys.unsw.edu.au/jw/clarinetacoustics.html)

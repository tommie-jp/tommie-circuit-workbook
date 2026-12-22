---
book: fpga
chapter: 8
id: 8-38
title: 弦をはじく音 — Karplus-Strong の輪で、ギター・チェンバロ・ハープ・琴
tier: 200
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-19
reviewed: 2026-12-19
---

# 8-38 弦をはじく音 — Karplus-Strong の輪で、ギター・チェンバロ・ハープ・琴

> [!NOTE]
> 2026-12-19 に Tang Nano 20K に書き込み、弦の 4 曲 (グリーンスリーブス・メヌエット・カノン・さくらさくら) の音色を耳で確かめた。
> 値が正しいかは、Python のモデルと 1 標本ずつ突き合わせて確かめた。2026-12-19 に実機の試験 (`npm run fpga:hw`。I2S の 3 本と LED をシミュレーションと 1 クロックずつ照合) に合格した。
> **2026-12-22 に足した RGB LED のレベルメーター (8-29) は、実機で確かめていない** (PC のシミュレーションと、ビットストリーム作りまで)。

[8-37](37-wave-table.md) の波形の表は、音が鳴っている間ずっと同じ波形を繰り返す。はじいた弦の音は違う。はじいた瞬間は高い倍音を多く含む明るい音で、
**高い倍音から先に消えて**丸い音になりながら減っていく。

これを短い計算で作るのが **Karplus-Strong** の方法。弦の 1 往復の長さの輪 (遅延線) に乱数を入れ、輪を回るたびに隣どうしを平均して戻す。
平均は高い成分ほど強く落とす (ローパスフィルタ) ので、回るたびに高い倍音から消えていく。輪の 1 周の時間が音の周期になる。

| 番号 | 音色 | 1 周ごとに掛ける値 `g` | はじき方 | 使う曲 |
| --- | --- | --- | --- | --- |
| 6 | ギター (リュート) | 0.9979 | 柔らかい | 4 グリーンスリーブス |
| 7 | チェンバロ | 0.9964 (短め) | 硬い | 5 メヌエット ト長調 |
| 8 | ハープ | 0.9990 (長く響く) | 柔らかい | 6 カノン |
| 9 | 琴 | 0.9972 | 硬い | 11 さくらさくら |

ほかの曲は 8-37 と同じ。

回路とつなぎ方は 8-28 と同じで、足す部品は無い。前の題と同じ基板をそのまま使い、プログラムだけを替える題なので、AD3・オシロの図は 8-28 を指して載せない。
実体配線図は、ボードの LED の見え方を示す 1 枚 (「RGB LED」の図1) だけ載せる。配線は 8-28 の図1 と同じ。

## 輪の計算

音の周期 P = 46 875 ÷ f 標本。P を整数の部分 L と端数 a に分け、輪の 1 標本の計算を次のようにする。

y[n] = g × ((1 − a) × y[n − L] + a × y[n − L − 1])

- **はじいた瞬間 (`trig`) から L 標本のあいだ (輪の 1 周) は、輪に乱数を書く。** 乱数は 16 ビットの LFSR (±4 096 に縮める)。これが弦の最初の形になる
- **柔らかいはじき方は、乱数を同じ声部の 1 つ前の乱数と平均して入れる。** 平均で高い成分が減り、指の腹ではじいたような音になる。硬いはじき方 (チェンバロの爪・琴の爪) は乱数のまま
- **その後は、2 つの値の重みつき平均に `g` を掛けて戻す。** 平均の重みを端数 a にすると、輪の遅れが L + a 標本になり (低い周波数で)、音の高さが合う。重みを半々にすると遅れが L + 0.5 標本に決まってしまい、高い音ほど高さがずれる
- **音の終わり (`gate` が 0) では `g` を 0.92 に下げる。** 弦を手で押さえたように速く止まる (1 周ごとに −0.8 dB。C4 なら時定数は約 43 ms)
- エンベロープは掛けない。立ち上がりと減り方は、輪そのものが作る

`38-ks-gen.py` が、音の番号ごとに round(P × 256) を書いた表 `38-ks-delay.hex` を作る (上 9 ビットが L、下 8 ビットが a)。
輪は声部ごとに 512 語なので、L は 510 まで (いちばん低い音は 92 Hz、F#2 くらい)。

音の高さのずれは、輪だけを取り出して鳴らし、スペクトルの山から測った (`python3 -I 38-ks-model.py pitch`)。山は 0.045 Hz 刻みで読むので、C3 では ±0.3 セントより細かいずれは読めない。

| 音 | 平均律 | 出た高さ | ずれ |
| --- | --- | --- | --- |
| C3 | 130.81 Hz | 130.80 Hz | −0.1 セント |
| C4 | 261.63 Hz | 261.60 Hz | −0.1 セント |
| C5 | 523.25 Hz | 523.25 Hz | +0.0 セント |
| C6 | 1 046.50 Hz | 1 046.55 Hz | +0.1 セント |
| C7 | 2 093.00 Hz | 2 093.87 Hz | +0.7 セント |

弦の音色の曲で使う範囲 (D3〜A5) では、ずれは測れる細かさ (0.3 セント) の内側に収まる。端数の重みで遅れを合わせるのは低い周波数での近似なので、P が十数標本になる C8 (4 186 Hz) くらいでは大きく外れる (この題の曲では使わない)。

## 時分割の中の輪

輪のメモリは 4 声部ぶん 2 048 語を 1 つにまとめ、番地を `{声部, 輪の中の位置}` にする (BSRAM 2 個)。1 声部の 3 クロックの中で、輪を 2 回読んで 1 回書く。

| クロック | 波形の表 (8-37) | 輪 |
| --- | --- | --- |
| 1 | 語 i を引く | y[n − L] を引く |
| 2 | 語 i+1 を引く | y[n − L − 1] を引く |
| 3 | 補間して計算 | 重みつき平均 × `g` を計算し、y[n] を書く |

乱数の LFSR は声部を 1 つ計算するたびに進めるので、4 声部が同時にはじいても別の乱数になる。

## Verilog

`38-ks-top.v`。全体はリポジトリの `06-fpga/08-fpga-board/sim/38-ks-top.v`。弦の音色の引数と、輪の所を抜き出すと次のとおり。

```verilog
// 弦の音色の引数 {g, soft}。g は輪を 1 周するごとに掛ける値 (65 536 で 1 倍)。1 に近いほど長く響く。
// soft = 1 なら、はじく乱数を 2 つずつ平均して入れる (指や爪でなく、柔らかくはじいた音)
function [16:0] ks_of(input [3:0] t);
    case (t)
        4'd6: ks_of = {16'd65400, 1'b1};   // ギター: 0.9979
        4'd7: ks_of = {16'd65300, 1'b0};   // チェンバロ: 0.9964、硬い
        4'd8: ks_of = {16'd65470, 1'b1};   // ハープ: 0.9990、長く響く
        default: ks_of = {16'd65350, 1'b0};   // 琴: 0.9972、硬い
    endcase
endfunction
localparam [15:0] GDAMP = 16'd60000;   // 音の終わりの g (0.92)。弦を押さえたように速く止める
```

```verilog
// ---- 弦 (Karplus-Strong) ----
reg signed [15:0] ksm [0:2047];        // 声部ごとの輪 (512 語 × 4)。番地 = {声部, 輪の中の位置}
reg [8:0]  kw   [0:NV-1];              // 次に書く位置
reg [8:0]  kexc [0:NV-1];              // はじいた乱数を出す残りの標本の数
reg signed [15:0] kr, xa;              // 輪から読んだ値、x[n-L]
reg [15:0] lfsr;                       // 乱数 (16 ビットの LFSR)。声部を 1 つ計算するたびに進める
reg signed [15:0] kprev [0:NV-1];      // 声部ごとの前の乱数 (柔らかい音色の平均に使う)
integer    ki;
initial begin
    for (ki = 0; ki < 2048; ki = ki + 1) ksm[ki] = 16'sd0;
    for (ki = 0; ki < NV; ki = ki + 1) begin kw[ki] = 9'd0; kexc[ki] = 9'd0; kprev[ki] = 16'sd0; end
    kr = 16'sd0; xa = 16'sd0; lfsr = 16'hACE1;
end
wire [16:0] dly  = dly_rom[vnote[v]];  // LUT の表 (クロックを待たずに読む)
wire [8:0]  dl   = dly[16:8];          // L
wire [7:0]  da   = dly[7:0];           // a (1/256 単位)
wire [16:0] kp   = ks_of(tmb);
wire [8:0]  kra  = kw[v] - dl - {8'd0, ph == 2'd1};   // ph = 0 で x[n-L]、ph = 1 で x[n-L-1] の位置
wire        kwe  = run & (ph == 2'd2) & ks;
wire signed [15:0] nz0   = $signed(lfsr) >>> 3;        // 乱数 (±4096)
/* verilator lint_off UNUSEDSIGNAL */      // ÷ 2・÷ 256・÷ 65 536 で捨てる下のビット
wire signed [16:0] nzs   = $signed({nz0[15], nz0}) + $signed({kprev[v][15], kprev[v]});
wire signed [15:0] burst = kp[0] ? $signed(nzs[16:1]) : nz0;   // 柔らかい音色は前の乱数と平均
wire signed [26:0] kmix  = xa * $signed({1'b0, 10'd256 - {2'd0, da}}) + kr * $signed({2'b0, da});
wire signed [15:0] kavg  = kmix[23:8];
wire [15:0]        kg    = gate ? kp[16:1] : GDAMP;
wire signed [32:0] kfb   = kavg * $signed({1'b0, kg});
/* verilator lint_on UNUSEDSIGNAL */
wire               pluck = vtrig[v] | (kexc[v] != 9'd0);
wire signed [15:0] ky    = pluck ? burst : $signed(kfb[31:16]);
always @(posedge clk) begin
    kr <= ksm[{v, kra}];
    if (kwe) ksm[{v, kw[v]}] <= ky;
end

wire signed [15:0] vw   = ks ? ky : $signed(prod[31:16]);   // 声部の値 (弦か、波形の表 × エンベロープ)
wire signed [15:0] vs   = (v == 2'd0) ? vw : (vw >>> 1);    // 伴奏は半分
```

- **前の乱数は声部ごとに取っておく** (`kprev`)。乱数の LFSR は 4 声部が順に 1 つずつ使うので、1 つのレジスタに取っておくと、隣の声部に渡した乱数と平均してしまう。それでは隣り合う標本の平均にならず、高い成分が減らない (音が少し小さくなるだけ)
- **重みつき平均は掛け算 2 つ** (`xa × (256 − a)` と `kr × a`)。`g` の掛け算と合わせて、弦の分で掛け算器が増える
- 遅延の表 (64 語) は小さいので、クロックを待たずに読む (LUT に入る)
- 声部の値は、弦の音色なら輪の出力 `ky` そのもの、ほかは 8-37 と同じ (波形の表 × エンベロープ)

合成から書き込みまでは 8-37 と同じ (`37-wave-top.v` を `38-ks-top.v` に替える)。表を作り直すときは先に `python3 -I 38-ks-gen.py`。

```bash
# WSL2 の bash (06-fpga/08-fpga-board/sim のフォルダで)
python3 -I 38-ks-gen.py               # 輪の長さの表を書く (リポジトリには書いた物も置いてある)
yosys -p "read_verilog -sv 38-ks-top.v 33-envelope-env.v ../../15-tang-nano/sim/10-i2s-audio-i2s.v 29-level-meter.v ../../07-serial/sim/12-ws2812.v; synth_gowin -top top -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=33-envelope.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

## RGB LED

ボードの RGB LED は、アンプへ送る音の大きさのレベルメーター。[8-29](../08-fpga-board/29-beep-button.md) の `level_meter` (`29-level-meter.v`) に、
I2S へ出す標本 `sample` と標本の合図 `tick` をつなぐ。ピークの追い方と色の並び (緑 → 黄 → 赤) は 8-29 の「RGB LED のレベルメーター」。
0 dB では緑。モデルの WAV で曲 1 を測ると、色の表の番号の最大は 97 (−17 dBFS) だった。弦の音色の曲もはじいた瞬間がいちばん大きく、そこで明るくなる。+12 dB では黄に寄る。
図1 は、曲 1 を残響入り・0 dB で鳴らしている間のボードの LED。LED1 (曲の番号 1) と LED5 (残響) が点き、LED0 は点滅、RGB LED は緑。LED の周りだけを切り抜いて描いた。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/38-karplus-strong.svg)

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

テストベンチ (`38-ks-tb.v`) が標本を書き、Python のモデル (`38-ks-model.py`) が 1 標本ずつ突き合わせる。モデルは 8-37 のモデルを読み込み、弦の輪・乱数・はじき方を足してある。
筋書きは 8-37 と同じ (15 曲の頭を S1 で順に聞く)。

```bash
# WSL2 の bash (06-fpga/08-fpga-board/sim のフォルダで)
iverilog -g2012 -s tb_ks -o tb 38-ks-tb.v 38-ks-top.v 33-envelope-env.v ../../15-tang-nano/sim/10-i2s-audio-i2s.v \
    29-level-meter.v ../../07-serial/sim/12-ws2812.v
vvp -n tb
python3 -I 38-ks-model.py check 38-ks-dump.txt
```

```text
曲ごとの音色 (曲 1〜15): 0 1 0 6 7 8 0 3 0 5 9 2 0 0 4、音量の段 4
S2 を 0.3 秒: 曲 1・残響 1・音量の段 2
伴奏 (声部 1) が音を持っていた標本 99030
標本 104558。I2S で読んだフレーム 104557: 内部の標本と食い違い 0 (1 フレーム遅れ)、左右の違い 0、pa_en = 1
RGB LED の色の標本 (消・緑・黄系・赤): 10 274 36911 67363、色の表の番号の最大 120、WS2812 へ送ったビットの 1 は 162096 回
38-ks-tb.v:141: $finish called at 2230570743181023 (1fs)
モデルと突き合わせた標本 104558、全部一致 (いちばん大きい値 32768、飽和させた標本 2242)
```

- 曲 4・5・6・11 が弦の音色 (6・7・8・9) になった
- 104 558 標本が全部モデルと一致した。輪の中身と乱数の並びも、Verilog とモデルで同じ
- RGB LED の色の標本に黄と赤が多いのは、テストベンチが出す前に大きくして桁をあふれさせたから。実機の音量 (0 dB) では緑 (上の「RGB LED」の節)

WAV は `python3 -I 38-ks-model.py wav <ファイル> <all か曲の番号> [off]` で書き出す (`off` で残響なし)。

Verilator 5.053 の lint (`-Wall`) は、DECLFILENAME のほかは何も言わない。合成・配置配線の結果は次のとおり。

| 見る所 | 結果 |
| --- | --- |
| LUT4・ALU・DFF・IOB | 2 530・732・665・14 (レベルメーターを足す前は 2 220・626・596・13) |
| ブロック RAM (BSRAM) | 10 / 46 (8-37 の 8 と弦の輪 2) |
| 掛け算器 (MULT18X18) | 6 |
| 最高の周波数の見積り | 85.94 MHz (27 MHz で PASS。レベルメーターを足す前は 89.89 MHz) |

## 見るべき値

| 項目 | 見るべき値 | 実機 (聞いて・見て書く) |
| --- | --- | --- |
| 4 グリーンスリーブス | はじいた瞬間が明るく、丸くなりながら減るギターの音 | ねらいどおり (2026-12-19) |
| 5 メヌエット | 硬く短いチェンバロの音 | ねらいどおり (2026-12-19) |
| 6 カノン | 柔らかく長く響くハープの音 | ねらいどおり (2026-12-19) |
| 11 さくらさくら | 硬くはじく琴の音 | ねらいどおり (2026-12-19) |
| 音の高さ | 8-37 の正弦の曲と並べても外れて聞こえない | |
| RGB LED | 0 dB で緑。+12 dB で黄に寄る | 未確認 |

## 出典

自作。ピンと部品の出典は 8-28、I2S の決まりは 15-10、曲の出典は 8-30 と同じ。

- 方法: Kevin Karplus・Alex Strong「Digital Synthesis of Plucked-String and Drum Timbres」(Computer Music Journal 7(2), 1983)。[Karplus–Strong string synthesis — Wikipedia](https://en.wikipedia.org/wiki/Karplus%E2%80%93Strong_string_synthesis)
- 端数の遅れ: [Karplus-Strong Algorithm (Julius O. Smith III, Physical Audio Signal Processing)](https://ccrma.stanford.edu/~jos/pasp/Karplus_Strong_Algorithm.html)

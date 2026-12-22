---
book: fpga
chapter: 8
id: 8-36
title: 和音を鳴らす — 1 つの回路を 4 声部に使い回し、原曲の伴奏を重ねる
tier: 200
source: 自作 (伴奏は原曲の楽譜から。出典の節)
board: BB
device: FPGA
hwtest: 2026-12-19
reviewed: 2026-12-19
---

# 8-36 和音を鳴らす — 1 つの回路を 4 声部に使い回し、原曲の伴奏を重ねる

> [!NOTE]
> 2026-12-19 に Tang Nano 20K に書き込んで鳴らした。値が正しいかは、Python のモデルと 1 標本ずつ突き合わせて確かめた (4 声部の時分割も)。
> 2026-12-19 に実機の試験 (`npm run fpga:hw`。I2S の 3 本と LED をシミュレーションと 1 クロックずつ照合) に合格した。
> 伴奏の一部は楽譜 1 つからしか写せていない (下の「伴奏」)。
> **2026-12-22 に足した RGB LED のレベルメーター (8-29) は、実機で確かめていない** (PC のシミュレーションと、ビットストリーム作りまで)。

[8-35](35-reverb.md) までは、旋律の 1 声だけを鳴らしている。この題では、旋律に**伴奏の声部**を重ねて和音にする。

声部を増やすには、音を作る回路を声部の数だけ並べる手もある。ここでは **1 つの回路を順に使い回す (時分割)**。
1 標本は 27 MHz ÷ 46 875 Hz = 576 クロックあり、1 声部の計算は 2 クロックで済む。4 声部でも 8 クロックで、残りの 568 クロックは何もしない。
回路を増やさずに声部を増やせるのは、音の標本の速さに比べて FPGA のクロックがずっと速いから。

| 声部 | 中身 | 大きさ |
| --- | --- | --- |
| 0 | 旋律 (8-33 の表) | ±2 048 |
| 1 | 低音 (15 曲) | 旋律の半分 |
| 2 | 内声 (カノンの第 2 ヴァイオリンだけ) | 旋律の半分 |
| 3 | 空 (この題の曲では使わない) | — |

ボタン・LED・残響・飽和は 8-35 と同じ。曲は旋律 (声部 0) が終わると終わる。

回路とつなぎ方は 8-28 と同じで、足す部品は無い。前の題と同じ基板をそのまま使い、プログラムだけを替える題なので、AD3・オシロの図は 8-28 を指して載せない。
実体配線図は、ボードの LED の見え方を示す 1 枚 (「RGB LED」の図1) だけ載せる。配線は 8-28 の図1 と同じ。

## 伴奏

伴奏のある曲は、**原曲の楽譜の伴奏を写した**。伴奏の無い唱歌・民謡は、小節か半小節ごとに和音の根音を 1 音置いた。
写したのはパブリックドメインの曲の音の高さと長さだけで、楽譜の版面は写していない。

| 曲 | 伴奏 (声部 1・2) | 写した所 |
| --- | --- | --- |
| 3 エリーゼのために | 左手の分散和音。1 オクターブ上げた | Mutopia Project の譜。1〜5 小節は別の譜とも一致。6〜8 小節は 1 つの譜だけ |
| 5 メヌエット ト長調 | 左手 (和音は一番下の音) | Mutopia Project の譜。1 小節めの一番下が G3 か D3 で譜の間で食い違い、G3 にした |
| 6 カノン | 通奏低音 D A B F# G D G A (1 オクターブ上げた) と、第 2 ヴァイオリン (第 1 ヴァイオリンを 2 小節遅らせた物) | Mutopia Project の譜。終わりは低音の D4 を伸ばし、第 2 ヴァイオリンに原曲に無い F#4 の全音符を足して閉じた |
| 7 トルコ行進曲 | 左手 (和音は一番下の音、8 分音符) | Mutopia Project の譜。1〜8 小節は別の譜とも一致。9〜16 小節は 1 つの譜だけ |
| 8 家路 | 一番下の声部 (チェロ・コントラバス) | Mutopia Project の総譜 1 つだけ。コントラバスは書いた音より 1 オクターブ低く鳴る前提で写した |
| 1・2・4・9〜15 | 和音の根音 1 音 (C3〜B3) | 自作。グリーンスリーブスの E-D#-E の所や、さくらさくら (都節の音階で和音が決まらない) は迷った所 |

- 歓喜の歌には、ベートーヴェン自身が付けた伴奏 (2 回め以降の提示) があるが、自由に使える機械で読める版が見つからず、根音にした
- 唱歌は、後の人が付けたピアノ伴奏を写していない。作曲者自身の伴奏譜 (赤とんぼ・夕焼け小焼け・お正月) が残っているかは確かめていない

表の形は 8-30 と同じ (1 語 = 音の番号 6 ビット + 長さ 6 ビット、`000` で終わり) で、声部ごとに 1 本ずつ持つ。
`36-chord-gen.py` が、旋律 (`33-envelope-songs.hex`)・声部 1 (`36-chord-v1.hex`)・声部 2 (`36-chord-v2.hex`) を 1 つの表 `36-chord-songs.hex` (1 231 語) に並べ、
曲 × 声部の始めの番地を `36-chord-starts.vh` に書く。**どの曲も、伴奏の長さ (16 分音符の数の和) が旋律と同じか**を確かめ、違えば止まる。
空の声部は表の末尾の `000` を指す (始めから終わっている)。

## 時分割

声部ごとに持つのはレジスタ (表の番地・音の番号・残りの長さ・位相・エンベロープの段と音量) だけで、計算の回路は 1 つ。
`tick` の後、声部 0 から 3 へ順に、1 声部を 2 クロックで計算する。

| クロック | すること |
| --- | --- |
| 1 クロックめ (`ph` = 0) | その声部の番地で曲の表を、音の番号で FTW の表を引く (次のクロックでそろう) |
| 2 クロックめ (`ph` = 1) | 位相を進め、エンベロープ (8-33 の `env_step`) を 1 標本進め、表を進める。声部の値を `acc` に足し込む |

4 声部を足し終えた値 `mix` を、次の `tick` で音量を掛け、8-35 の残響と飽和を通して出す。
4 声部がそろって最大だと 2 048 + 3 × 1 024 = 5 120、+12 dB で 20 480 になり、残響 (いちばん大きくて 13 653) を足すと 34 133 で 16 ビットを超えうる。そのときは 8-35 で入れた飽和が効く。
この題の 15 曲は 4 声部が同時に最大にはならず、モデルで +12 dB・残響入りで全曲を鳴らすと、いちばん大きい値は 20 155 (曲 6) で、飽和しなかった。

## Verilog

`36-chord-top.v`。全体はリポジトリの `06-fpga/08-fpga-board/sim/36-chord-top.v`。声部の時分割の所を抜き出すと次のとおり。

```verilog
// 表は、今計算している声部の番地と音の番号で引く (クロックで読む。次のクロックで使う)
wire [1:0] v = vi[1:0];
always @(posedge clk) word <= rom[vaddr[v]];
always @(posedge clk) ftw  <= ftw_rom[vnote[v]];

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
env_step u_env (.st(vst[v]), .level(vlevel[v]), .trig(vtrig[v]), .gate(gate),
                .atk(ATK), .dec(DEC), .sus(SUS), .rel(REL), .st_n(st_n), .level_n(level_n));
wire signed [12:0] wave = vphase[v][23] ? 13'sd2048 : -13'sd2048;
/* verilator lint_off UNUSEDSIGNAL */      // 下の 16 ビットは ÷ 65 536 で捨てる
wire signed [31:0] prod = wave * $signed({1'b0, vlevel[v][31:16]});
/* verilator lint_on UNUSEDSIGNAL */
wire signed [15:0] vs   = (v == 2'd0) ? $signed(prod[31:16]) : ($signed(prod[31:16]) >>> 1);   // 伴奏は半分

always @(posedge clk) begin
    if (tick) begin                    // 声部の計算を始める
        run <= 1'b1; vi <= 3'd0; ph <= 1'b0; acc <= 16'sd0;
    end else if (run) begin
        if (!ph)
            ph <= 1'b1;                // 表を引く (word・ftw が次のクロックでそろう)
        else begin
            acc <= acc + vs;
            if (vclr) begin
                vphase[v] <= 24'd0; vst[v] <= 2'd0; vlevel[v] <= 32'd0;
            end else begin
                vphase[v] <= vphase[v] + ftw;
                vst[v]    <= st_n;
                vlevel[v] <= level_n;
            end
            // 表を進める
            vtrig[v] <= 1'b0;
            if (restart) begin
                vaddr[v] <= start_of(song, v); vrem[v] <= 20'd0; vnote[v] <= 6'd0; vdone[v] <= 1'b0;
            end else if (vdone[v])
                ;
            else if (vrem[v] != 20'd0)
                vrem[v] <= vrem[v] - 20'd1;
            else if (word == 12'h000) begin
                vdone[v] <= 1'b1; vnote[v] <= 6'd0;
            end else begin
                vnote[v] <= word[11:6];
                vrem[v]  <= word[5:0] * sixteenth_of(song) - 20'd1;
                vaddr[v] <= vaddr[v] + 11'd1;
                vtrig[v] <= (word[11:6] != 6'd0);
            end
            ph <= 1'b0;
            if (vi == NV - 1) begin
                run <= 1'b0;
                mix <= acc + vs;
            end else
                vi <= vi + 3'd1;
        end
    end
end
```

- **声部の値は配列 (`vaddr[v]`・`vlevel[v]` など) で持つ。** 添字 `v` が 1 つなので、Yosys は読み出しの選択回路を 1 組だけ作る
- **曲を替える時 (`restart`) は、各声部をその曲の始めの番地へ戻す。** 番地の初期値も曲 1 の各声部の頭にしてある。0 にすると、最初の `tick` までの間に伴奏が番地 0 (曲 1 の旋律) を読んでしまう。この不具合はモデルとの突き合わせで見つかった
- 旋律の終わり (`vdone[0]`) で曲を終える。伴奏の長さは旋律と同じなので、同時に終わる

合成から書き込みまでは 8-35 と同じ (`35-reverb-top.v` を `36-chord-top.v` に替える)。表を作り直すときは先に `python3 -I 36-chord-gen.py`。

```bash
# WSL2 の bash (06-fpga/08-fpga-board/sim のフォルダで)
python3 -I 36-chord-gen.py            # 声部の表を並べ、始めの番地を書く (リポジトリには書いた物も置いてある)
yosys -p "read_verilog -sv 36-chord-top.v 33-envelope-env.v ../../15-tang-nano/sim/10-i2s-audio-i2s.v 29-level-meter.v ../../07-serial/sim/12-ws2812.v; synth_gowin -top top -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=33-envelope.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

## RGB LED

ボードの RGB LED は、アンプへ送る音の大きさのレベルメーター。[8-29](../08-fpga-board/29-beep-button.md) の `level_meter` (`29-level-meter.v`) に、
I2S へ出す標本 `sample` と標本の合図 `tick` をつなぐ。ピークの追い方と色の並び (緑 → 黄 → 赤) は 8-29 の「RGB LED のレベルメーター」。
伴奏を足しても 0 dB では緑。モデルの WAV で曲 1 を測ると、色の表の番号の最大は 94 (−19 dBFS) だった。+12 dB では黄に寄る。
図1 は、曲 1 を残響入り・0 dB で鳴らしている間のボードの LED。LED1 (曲の番号 1) と LED5 (残響) が点き、LED0 は点滅、RGB LED は緑。LED の周りだけを切り抜いて描いた。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/36-chord.svg)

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

テストベンチ (`36-chord-tb.v`) が標本を書き、Python のモデル (`36-chord-model.py`) が 1 標本ずつ突き合わせる。モデルは声部を 1 つずつ計算し、8-35 と同じ音量・残響・飽和を通す。
テストベンチは、旋律が終わると曲が終わること、伴奏が旋律と別の音を鳴らしていることも見る。

テンポは 50 倍速 (`SCALE = 50`)、長押しは 0.2 秒 (`LONG = 20`)、出す前に 2 倍する (`BOOST = 1`。和音と残響を +12 dB で足して桁をあふれさせる)。
筋書きは、曲 1 を終わりまで → 休んで曲 2 → S1 を短く (曲 3) → S2 を短く 2 回 (+12 dB) → S1 を 0.3 秒 (残響を切る) → S2 を 0.3 秒 (始めに戻る)。

```bash
# WSL2 の bash (06-fpga/08-fpga-board/sim のフォルダで)
iverilog -g2012 -s tb_chord -o tb 36-chord-tb.v 36-chord-top.v 33-envelope-env.v ../../15-tang-nano/sim/10-i2s-audio-i2s.v \
    29-level-meter.v ../../07-serial/sim/12-ws2812.v
vvp -n tb
python3 -I 36-chord-model.py check 36-chord-dump.txt
```

```text
曲 1 の後は曲 2、S1 を短く: 曲 3
S2 を短く 2 回: 音量の段 4
S1 を 0.3 秒: 残響 0
S2 を 0.3 秒: 曲 1・残響 1・音量の段 2・LED5〜LED1 = 10001
伴奏 (声部 1) が音を持っていた標本 63636、そのうち旋律と同じ音の標本 1443
標本 74819。I2S で読んだフレーム 74818: 内部の標本と食い違い 0 (1 フレーム遅れ)、左右の違い 0、pa_en = 1
RGB LED の色の標本 (消・緑・黄系・赤): 7 77 60731 14004、色の表の番号の最大 120、WS2812 へ送ったビットの 1 は 115992 回
36-chord-tb.v:137: $finish called at 1596138726685791 (1fs)
モデルと突き合わせた標本 74819、全部一致 (いちばん大きい値 32768、飽和させた標本 60)
```

- 伴奏の声部 1 は 63 636 標本で音を持ち、旋律と同じ音だったのは 1 443 標本 (2 %) だけ。旋律の写しではなく、別の音を鳴らしている
- 2 倍した +12 dB で 60 標本が端で止まった。74 819 標本が全部モデルと一致した
- RGB LED の色の標本に黄と赤が多いのは、テストベンチが出す前に大きくして桁をあふれさせたから。実機の音量 (0 dB) では緑 (上の「RGB LED」の節)

WAV は `python3 -I 36-chord-model.py wav <ファイル> <all か曲の番号> [off]` で書き出す (`off` で残響なし)。

Verilator 5.053 の lint (`-Wall`) は、DECLFILENAME のほかは何も言わない。合成・配置配線の結果は次のとおり。

| 見る所 | 結果 |
| --- | --- |
| LUT4・ALU・DFF・IOB | 1 846・604・493・14 (レベルメーターを足す前は 1 463・498・424・13) |
| ブロック RAM (BSRAM) | 6 / 46 (曲の表 2・残響の輪 4) |
| 掛け算器 (MULT18X18) | 4 |
| 最高の周波数の見積り | 97.93 MHz (27 MHz で PASS。レベルメーターを足す前は 101.19 MHz) |

## 見るべき値

| 項目 | 見るべき値 | 実機 (聞いて・見て書く) |
| --- | --- | --- |
| きらきら星 | 旋律の下で低音が鳴る | |
| エリーゼのために | 左手の分散和音が鳴る | |
| カノン | 2 小節遅れて同じ旋律が追いかける | |
| +12 dB | 和音でも「バリッ」と割れない | |
| RGB LED | 0 dB で緑。+12 dB で黄に寄る | 未確認 |

## 出典

自作。ピンと部品の出典は 8-28、I2S の決まりは 15-10、旋律の出典は 8-30 と同じ。伴奏は次の譜から音の高さと長さを写した
([Mutopia Project](https://www.mutopiaproject.org/) の LilyPond の入力。曲はどれもパブリックドメイン)。

- エリーゼのために: [BeethovenLv/WoO59](https://github.com/MutopiaProject/MutopiaProject/tree/master/ftp/BeethovenLv/WoO59) (CC0。Breitkopf & Härtel 1888 年の版)・別の譜として [Für Elise — Wikipedia](https://en.wikipedia.org/wiki/F%C3%BCr_Elise)
- メヌエット ト長調: [BachJS/BWVAnh114](https://github.com/MutopiaProject/MutopiaProject/tree/master/ftp/BachJS/BWVAnh114) (CC0)
- カノン: [PachelbelJ](https://github.com/MutopiaProject/MutopiaProject/tree/master/ftp/PachelbelJ) (入力は CC BY 4.0)・別の譜として [Pachelbel's Canon — Wikipedia](https://en.wikipedia.org/wiki/Pachelbel%27s_Canon)
- トルコ行進曲: [MozartWA/KV331](https://github.com/MutopiaProject/MutopiaProject/tree/master/ftp/MozartWA/KV331) (CC0)・別の譜として [Piano Sonata No. 11 (Mozart) — Wikipedia](https://en.wikipedia.org/wiki/Piano_Sonata_No._11_(Mozart))
- 家路: [DvorakA/O95](https://github.com/MutopiaProject/MutopiaProject/tree/master/ftp/DvorakA/O95) (入力は CC BY-SA 4.0。写したのはパブリックドメインの曲の音の高さと長さだけ)

参考: [Polyphony and monophony in instruments — Wikipedia](https://en.wikipedia.org/wiki/Polyphony_and_monophony_in_instruments)

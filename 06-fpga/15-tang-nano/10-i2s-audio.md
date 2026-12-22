---
book: fpga
chapter: 15
id: 15-10
title: 20K の I2S アンプで音を出す — 正弦波の表を 46.875 kHz (約 48 kHz) で送る
tier: 200
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-19
---

# 15-10 20K の I2S アンプで音を出す — 正弦波の表を 46.875 kHz (約 48 kHz) で送る

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は Verilator の lint を通し、PC のシミュレーションで I2S を受け手と同じ読み方で読み戻し、
> Yosys・nextpnr・gowin_pack で Tang Nano 20K 向けの合成・配置配線・ビットストリーム作りまで通した。
> 書き込みと、スピーカーの音は確かめていない。「見るべき値」は計算値とシミュレーションの値。
> 2026-12-22 に、ボードの RGB LED をレベルメーター (8-29) にする回路を足した。これも実機で確かめていない。

Tang Nano 20K には、デジタルの音の信号を受けてスピーカーを鳴らす IC (MAX98357A) が載っている。
DAC とアンプが 1 つになっていて、FPGA からは **I2S** という 3 本の線で、音の値 (標本) を数のまま送る。
10-9 の ΔΣ (デルタシグマ) や 10-10 の PWM のように、FPGA の側で 1 ビットの波に直す必要が無い。

この題では I2S の枠を作り、10-8 の DDS と同じ作りの正弦波 (440 Hz と 1 kHz) を送る。新しい原理は **I2S の枠の決まり**である。

**題名は 48 kHz だが、この題が出す標本の速さは 46 875 Hz** (48 kHz より 2.34 % 遅い)。27 MHz を整数で割って作るためで、理由は下に書く。

## I2S の 3 本の線

| 線 | FPGA のピン | 役 |
| --- | --- | --- |
| BCLK | 56 番 | ビットのクロック。1 ビットに 1 周期 |
| LRCLK (WS) | 55 番 | 左右の切り替え。0 の間が左、1 の間が右。1 周期が 1 標本 |
| DIN | 54 番 | 音の値。2 の補数で、最上位ビットから 1 ビットずつ |
| PA_EN | 51 番 | アンプを動かす (I2S の線ではない)。Sipeed の例は 1 に固定している |

決まりは 3 つ (MAX98357A のデータシートの図と本文)。

1. **受け手は BCLK の立ち上がりで DIN を読む。** 送り手は立ち下がりで DIN と LRCLK を変える (I2S の習わし)。変える縁と読む縁を半周期ずらすので、セットアップとホールド (9-1) に余裕ができる
2. **LRCLK が 0 の間が左、1 の間が右。**
3. **各チャンネルの最上位ビットは、LRCLK が変わった 1 BCLK 後に出す。** 1 ビット遅れるので、最下位ビットは LRCLK が次のチャンネルに変わったあとの最初の BCLK に入る

3 つめが I2S の癖で、これを外すと (LRCLK と同時に最上位ビットを出すと) 「左詰め」という別の形式になり、値が 2 倍か半分にずれて聞こえる。

MAX98357A は 1 個で 1 チャンネルしか鳴らさない。左右のどちらを鳴らすかは IC の SD_MODE ピンのつなぎ方で決まる。
**ボードの上で PA_EN が SD_MODE にどうつながっているかは確かめていない。** この題は左右に同じ値を送るので、どちらが選ばれていても同じ音になる。

## 27 MHz から標本の速さを作る

MAX98357A は、BCLK が LRCLK の 32・48・64 倍のどれかであることを求める (データシートの表)。マスタークロック (MCLK) は要らない。
この題は 16 ビット × 2 チャンネルで、1 フレーム 32 BCLK にする。

| 作り方 | BCLK | 標本の速さ (LRCLK) | 48 kHz との差 |
| --- | --- | --- | --- |
| ちょうど 48 kHz にしたい | 1.536 MHz (27 MHz ÷ 17.578) | 48 000 Hz | 0 (整数で割れない) |
| 27 MHz ÷ 17 | 1.588 MHz | 49 632 Hz | +3.40 % |
| **27 MHz ÷ 18 (この題)** | **1.500 MHz** | **46 875 Hz** | **−2.34 %** |

- 27 MHz は 1.536 MHz で割り切れない。18 で割ると BCLK は 1 と 0 が 9 クロックずつで、デューティ 50 %・揺れ (ジッタ) の無い波になる
- データシートの表は、LRCLK の範囲を 30.4〜50.4 kHz (代表 48 kHz) としている。46 875 Hz はこの中に入る。
  一方で本文は「8・16・32・44.1・48・88.2・96 kHz だけに対応する」とも書く。**46 875 Hz で鳴るかは実機で確かめる**
- Sipeed の例 (`audio`) も、PLL で作った 6 MHz を 4 で割った 1.5 MHz を「1.536 MHz の近似」として BCLK に使っている。この題と同じ速さ
- 割り切れない分周を、17 と 18 を混ぜてならす手もある (平均は合う)。ただし BCLK の周期が 1 クロック (37 ns) ずつ揺れる。
  データシートが許す BCLK の揺れは 40 kHz より低い成分で 0.5 ns (RMS)、広い帯域で 12 ns (RMS) なので、この手は使わない
- 音の高さは標本の速さで決まる。DDS の刻み (FTW) を 46 875 Hz で計算すれば、**出る音の高さは正しい** (48 kHz のつもりで計算すると 2.34 % 低く出る)。
  ちょうど 48 kHz が要るときは PLL (8-10) で 1.536 MHz に近いクロックを作る

## 正弦波を作る

10-8 の DDS と同じ。24 ビットの位相に FTW を足し、上位 6 ビットで 64 語の正弦の表を引く。違いは、足すのがクロックごとではなく**標本ごと** (46 875 Hz) なこと。

| 出したい音 | FTW = round(f × 2<sup>24</sup> ÷ 46 875) | 出る周波数 (計算値) |
| --- | --- | --- |
| 440 Hz (S1) | 157 482 | 439.9996 Hz |
| 1 kHz (S2) | 357 914 | 1000.0002 Hz |

- 表の値は round(2047 × sin(2π (パイ) i ÷ 64))。16 ビットの一杯 (32 767) の 1/16 で、**−24 dB に抑えてある** (下の「音量」)
- 64 語の表は 1 周を 5.6° 刻みでしか持たないので、波形は階段になり、高調波が乗る (10-8)。耳で聞いて正弦波らしく聞こえる程度

## Verilog

### i2s_tx.v — 枠を作る

```verilog
// I2S の送信 (16 ビット × 2 チャンネル、1 フレーム 32 BCLK)。clk を DIV で割って BCLK を作る。
// LRCLK は BCLK の立ち下がりで変わり、0 が左・1 が右。各チャンネルの最上位ビットは、LRCLK が変わった 1 BCLK 後に出す。
// DIN は BCLK の立ち下がりで変え、受け手 (MAX98357A) は立ち上がりで読む
module i2s_tx #(
    parameter DIV = 18                 // 1 BCLK のクロック数 (27 MHz ÷ 18 = 1.5 MHz。32 BCLK で 46 875 Hz)
) (
    input             clk,
    input      [15:0] left,            // tick の次のスロットで取り込む
    input      [15:0] right,
    output reg        bclk,
    output reg        lrclk,
    output reg        din,
    output reg        tick             // フレームの頭 (スロット 0 に入るクロック) だけ 1。次の標本を用意させる
);
    localparam integer W = $clog2(DIV);
    reg [W-1:0] cnt;                   // BCLK の中のクロックを数える。前半が 0、後半が 1
    reg [4:0]   slot;                  // フレームの中の BCLK の番号 0〜31
    reg [31:0]  sh;
    initial begin cnt = {W{1'b0}}; slot = 5'd0; sh = 32'd0; bclk = 1'b0; lrclk = 1'b0; din = 1'b0; tick = 1'b0; end

    wire [W-1:0] ncnt  = (cnt == DIV[W-1:0] - 1'b1) ? {W{1'b0}} : cnt + 1'b1;
    wire [4:0]   nslot = slot + 5'd1;
    always @(posedge clk) begin
        bclk <= (ncnt >= DIV[W-1:0] / 2);           // FF から出す。比較の組み合わせ回路をピンに直に出すと、変わり目にひげが出る
        tick <= 1'b0;
        if (cnt == DIV[W-1:0] - 1'b1) begin          // BCLK の立ち下がり。次のスロットへ
            cnt   <= {W{1'b0}};
            slot  <= nslot;
            lrclk <= nslot[4];                       // スロット 0〜15 が左、16〜31 が右
            tick  <= (nslot == 5'd0);
            if (nslot == 5'd1) begin                 // 左の最上位ビットは LRCLK が 0 になった 1 BCLK 後
                din <= left[15];
                sh  <= {left[14:0], right, 1'b0};
            end else begin
                din <= sh[31];
                sh  <= {sh[30:0], 1'b0};
            end
        end else
            cnt <= cnt + 1'b1;
    end
endmodule
```

- スロット 0〜15 で LRCLK を 0、16〜31 で 1 にする。左の最上位ビットはスロット 1 で出すので、32 ビットのシフトレジスタには
  `{left[14:0], right, 1'b0}` を入れ、スロット 2 から 1 ビットずつ出す。右の最下位ビットは次のフレームのスロット 0 に出る
- BCLK と LRCLK は、音を出していない間も止めない。データシートは「BCLK があるのに LRCLK を止めると、大きな直流が出ることがある」と注意している
- **BCLK は FF から出す。** 初めは `assign bclk = (cnt >= 9)` と比較の組み合わせ回路をピンに直に出していた。カウンタのビットが何本も同時に変わる所 (15 → 16 など) で
  ごく短いひげ (グリッチ) が出ると、アンプはそれを余分なクロックとして数え、ビットがずれる。2026-12-19 に 8-29 で、ピピピにガリガリという雑音が乗り、
  BCLK を FF から出すと消えた。次のカウンタの値 `ncnt` で比べて FF に入れるので、変わる時刻は元と同じ (シミュレーションで 1 クロックも違わないと確かめた)

### top.v — Tang Nano 20K に載せる最上位

```verilog
// Tang Nano 20K の最上位。ボタンを押している間だけ、ボードの I2S のアンプ (MAX98357A) へ正弦波を送る。
// S1 (88 番) で 440 Hz、S2 (87 番) で 1 kHz。離すと PA_EN を 0 にしてアンプを止める。
// 正弦波は 10-8 の DDS と同じ作りで、位相を進めるのがクロックごとではなく標本 (46 875 Hz) ごと
// ボードの RGB LED は、出す音の大きさのレベルメーター (8-29 の level_meter)
module top #(
    parameter [23:0] FTW_A = 24'd157_482,   // 440 Hz。2^24 × 440 ÷ 46 875
    parameter [23:0] FTW_B = 24'd357_914    // 1 kHz。2^24 × 1000 ÷ 46 875
) (
    input  clk,                        // 4 番ピン。ボードの 27 MHz
    input  s1,                         // 88 番ピン。ボタン S1 (押すと 1)
    input  s2,                         // 87 番ピン。ボタン S2 (押すと 1)
    output pa_en,                      // 51 番ピン。アンプを動かす (1 で動く)
    output bclk,                       // 56 番ピン
    output lrclk,                      // 55 番ピン
    output din,                        // 54 番ピン
    output rgb                         // 79 番ピン。ボードの RGB LED (WS2812) の DIN。レベルメーター (8-29)
);
    // 64 語の正弦の表: round(2047 × sin(2π i / 64))。16 ビットの一杯 (32 767) の 1/16 (−24 dB) に抑えてある
    function signed [15:0] sine64(input [5:0] i);
        case (i)
            6'd0:    sine64 = 16'sd0;  6'd1:    sine64 = 16'sd201;  6'd2:    sine64 = 16'sd399;  6'd3:    sine64 = 16'sd594;
            6'd4:    sine64 = 16'sd783;  6'd5:    sine64 = 16'sd965;  6'd6:    sine64 = 16'sd1137;  6'd7:    sine64 = 16'sd1299;
            6'd8:    sine64 = 16'sd1447;  6'd9:    sine64 = 16'sd1582;  6'd10:   sine64 = 16'sd1702;  6'd11:   sine64 = 16'sd1805;
            6'd12:   sine64 = 16'sd1891;  6'd13:   sine64 = 16'sd1959;  6'd14:   sine64 = 16'sd2008;  6'd15:   sine64 = 16'sd2037;
            6'd16:   sine64 = 16'sd2047;  6'd17:   sine64 = 16'sd2037;  6'd18:   sine64 = 16'sd2008;  6'd19:   sine64 = 16'sd1959;
            6'd20:   sine64 = 16'sd1891;  6'd21:   sine64 = 16'sd1805;  6'd22:   sine64 = 16'sd1702;  6'd23:   sine64 = 16'sd1582;
            6'd24:   sine64 = 16'sd1447;  6'd25:   sine64 = 16'sd1299;  6'd26:   sine64 = 16'sd1137;  6'd27:   sine64 = 16'sd965;
            6'd28:   sine64 = 16'sd783;  6'd29:   sine64 = 16'sd594;  6'd30:   sine64 = 16'sd399;  6'd31:   sine64 = 16'sd201;
            6'd32:   sine64 = 16'sd0;  6'd33:   sine64 = -16'sd201;  6'd34:   sine64 = -16'sd399;  6'd35:   sine64 = -16'sd594;
            6'd36:   sine64 = -16'sd783;  6'd37:   sine64 = -16'sd965;  6'd38:   sine64 = -16'sd1137;  6'd39:   sine64 = -16'sd1299;
            6'd40:   sine64 = -16'sd1447;  6'd41:   sine64 = -16'sd1582;  6'd42:   sine64 = -16'sd1702;  6'd43:   sine64 = -16'sd1805;
            6'd44:   sine64 = -16'sd1891;  6'd45:   sine64 = -16'sd1959;  6'd46:   sine64 = -16'sd2008;  6'd47:   sine64 = -16'sd2037;
            6'd48:   sine64 = -16'sd2047;  6'd49:   sine64 = -16'sd2037;  6'd50:   sine64 = -16'sd2008;  6'd51:   sine64 = -16'sd1959;
            6'd52:   sine64 = -16'sd1891;  6'd53:   sine64 = -16'sd1805;  6'd54:   sine64 = -16'sd1702;  6'd55:   sine64 = -16'sd1582;
            6'd56:   sine64 = -16'sd1447;  6'd57:   sine64 = -16'sd1299;  6'd58:   sine64 = -16'sd1137;  6'd59:   sine64 = -16'sd965;
            6'd60:   sine64 = -16'sd783;  6'd61:   sine64 = -16'sd594;  6'd62:   sine64 = -16'sd399;  default: sine64 = -16'sd201;
        endcase
    endfunction

    reg [1:0]  b1, b2;                 // ボタンはクロックと無関係に変わるので 2 段で受ける
    reg [23:0] phase;
    reg [15:0] sample;
    reg        on;
    wire       tick;
    initial begin b1 = 2'b00; b2 = 2'b00; phase = 24'd0; sample = 16'd0; on = 1'b0; end

    always @(posedge clk) begin
        b1 <= {b1[0], s1};
        b2 <= {b2[0], s2};
        if (tick) begin                // 1 フレームに 1 回。次の標本を作る
            on <= b1[1] | b2[1];
            if (b1[1] | b2[1]) begin
                phase  <= phase + (b2[1] ? FTW_B : FTW_A);
                sample <= sine64(phase[23:18]);
            end else begin
                phase  <= 24'd0;       // 離したら位相を 0 に戻し、0 を送る
                sample <= 16'd0;
            end
        end
    end

    i2s_tx u_i2s (.clk(clk), .left(sample), .right(sample),
                  .bclk(bclk), .lrclk(lrclk), .din(din), .tick(tick));

    assign pa_en = on;

    level_meter u_meter (.clk(clk), .tick(tick), .sample(sample), .rgb(rgb));   // RGB LED: 出す音の大きさ (8-29)
endmodule
```

- **ボタンを押している間だけ鳴らす。** 離すと 0 を送り、PA_EN を 0 にする。書き込んだ直後に大きな音が出続けることがない
- リセットのボタンが無いので、初期値は `initial` で与える (2-18)
- **ボードの RGB LED は、送る音の大きさのレベルメーター。** [8-29](../08-fpga-board/29-beep-button.md) の `level_meter` (`29-level-meter.v`) に `sample` と `tick` をつなぐ。しくみと色の並び (緑 → 黄 → 赤) は 8-29 の「RGB LED のレベルメーター」。この題の振幅 2047 は −24 dBFS なので、押している間は緑。離すと 20 dB を約 1.5 秒で下げ、−60 dBFS より下で消える。`ws2812.v` (7-12)・`29-level-meter.v`・色の表 `29-level-meter.hex` を同じフォルダに置く

制約ファイル `top.cst`。54・55・56・51 番は Sipeed の例 (TangNano-20K-example の `audio/src/audio.cst`) と同じ番号。79 番は RGB LED (7-12・15-1 と同じ)。

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "s1" 88;
IO_PORT "s1" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "s2" 87;
IO_PORT "s2" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "pa_en" 51;
IO_PORT "pa_en" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "bclk" 56;
IO_PORT "bclk" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "lrclk" 55;
IO_PORT "lrclk" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "din" 54;
IO_PORT "din" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "rgb" 79;
IO_PORT "rgb" IO_TYPE=LVCMOS33 DRIVE=8;
```

## スピーカーをつなぐ

アンプの出力は、ボードの `SPEAKER_P` と `SPEAKER_N` の 2 本 (MAX98357A の OUTP と OUTN)。
Sipeed のピンの図では、基板の表の「SPEAKER CONNECTOR」の所、裏で「SPK」と書かれた 2 つの穴に出ている
(56 番ピンの側が P、54 番ピンの側が N)。FPGA のピンではなく、アンプの出力である。

- **つなぐのはコイルのあるスピーカー (ダイナミックスピーカー) の 4 Ω か 8 Ω。** データシートの出力の値は 4 Ω と 8 Ω で書かれている。
  扱いやすいのは 8 Ω・0.5〜1 W・直径 30〜40 mm くらいの小さなもの
- この IC は出力に LC のフィルタを置かず、スピーカーのコイルのインダクタンスで方形波をならす (データシートは 10 µH より大きいものを求める。
  ふつうの 8 Ω のスピーカーは 20〜100 µH)。**圧電スピーカー (圧電ブザー) はコイルが無いので、この出力にはつながない。**
  ビープ音だけなら、アンプを通さず FPGA の別のピンから鳴らす
- スピーカーの 2 本の線を P と N の間につなぐ。**どちらも GND につながない** (両方の線が動く BTL の出力。片方を GND に落とすと短絡になる)
- 出力の上限 (5 V、1 % ひずみ): 4 Ω に 2.5 W、8 Ω に 1.4 W (10 % ひずみなら 3.2 W・1.8 W)。スピーカーの定格がこれより小さくても、
  この題の振幅なら下の「音量」のとおり数十 mW までにとどまる
- 出力の波形を見るときは、GND の付いたオシロのプローブを P や N に当てない (クリップが出力を GND に短絡する)。
  Analog Discovery 3 なら 2 本の線を 1+ と 1− に当てて差で見る。見えるのはならす前の方形波 (PWM) である

図1 は、ボードをブレッドボードに挿してスピーカーを鳴らし、出力を Analog Discovery 3 で差で見る配線。P と N の線は、どちらも GND ではないので赤と黒を使わない。書き込みは USB-C のケーブルで行い、書き込んだあとは単 3 電池 3 本 (4.5 V) でも動かせる (左上)。図は S1 を押して鳴らしている間で、RGB LED (レベルメーター) が緑。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/breadboard/10-i2s-audio.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図1 Tang Nano 20K にスピーカーをつなぐ
board: full
parts:
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [1-, 1+]
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  U1: tang-nano-20k @ b10 rgb=green
  W1:
    type: usb-cable
    from: U1.USB
  D1: schottky c1 c5 1N5819 cap=above
  SP1: speaker b36 b32 8Ω
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - U1.SPEAKER_P -- a36 orange
  - U1.SPEAKER_N -- a32 blue
  - AD.1+ -- e36 yellow
  - AD.1- -- e32 green
```

</details>

- 電池の + は 1 列 (`a1`) へ入れ、ショットキーダイオード D<sub>1</sub> (1N5819。`c1` がアノード、帯の側のカソードが `c5`) を通して
  上の + レール (`a5` から) へ。+ レールからボードの `5V` (並び 40、10 列) へ赤の線を下ろす。
  電池の − は上の − レールへ、ボードの `GND` (並び 39、11 列) も − レールへ
- **D<sub>1</sub> は、USB のケーブルと電池を同時につないだとき、USB の 5 V が電池へ流れ込むのを止める** (01-circuits 11-11 で Pico 2 の VSYS に入れたのと同じ考え)。
  電池の 4.5 V は D<sub>1</sub> で 0.3 V ほど下がり、`5V` には約 4.2 V が入る (計算値)。USB をつなぐと USB の 5 V のほうが高いので、ボードは USB から電気を取る
- **`5V` のピンから入れた電気でボードとアンプが動くか、4.2 V でボードの中の電源 (3.3 V ほか) が出るかは確かめていない** (ボードの回路図を読めていない)。
  アンプは大きな音のときに電流が増えるので、音が割れる・止まるときは USB-C から給電して比べる
- ブレッドボードを流れるのはボードとアンプの電流だけ。この題の音量 (下の「音量」の数十 mW まで) なら 200 mA を超えない見込み (測っていない) で、板の範囲 (1 穴 200 mA・全体 500 mA) に収まる

## 音量

**スピーカーは小さな音から試す。** MAX98357A は 5 V で 4 Ω (オーム) に 3.2 W (10 % ひずみ) を出せる IC で、一杯の値を送ると小さなスピーカーには大きすぎる。

- この題の振幅は一杯の 1/16 (−24 dB)。データシートのゲインの基準 (一杯で 2.1 dBV) から計算すると、ゲインが 9 dB のとき
  出力は 2.1 + 9 − 24 = −12.9 dBV = 0.23 V (実効値)、8 Ω のスピーカーで約 6 mW。ゲインが最大の 15 dB でも 0.45 V・約 25 mW (計算値)
- **ボードのゲインの設定 (GAIN_SLOT ピンのつなぎ方) は確かめていない。** 3〜15 dB のどれかで、上の数はその幅で動く
- もっと小さくするには、表の 2047 を 511 (−36 dB) などに書き換える。耳をスピーカーに近づけて試さない

## 動かす (シミュレーション)

テストベンチ (`sim/10-i2s-audio-tb.v`) は受け手と同じ読み方をする。BCLK の立ち上がりで DIN を読み、LRCLK が変わった次のビットを最上位として 16 ビットを取る。
0〜2 ms は離したまま、次の 30 ms は S2、2 ms あけて 50 ms は S1 を押す。

```bash
# WSL2 の bash
iverilog -g2012 -s tb_i2s -o tb 10-i2s-audio-tb.v 10-i2s-audio-top.v 10-i2s-audio-i2s.v \
    ../../08-fpga-board/sim/29-level-meter.v ../../07-serial/sim/12-ws2812.v
vvp tb
```

```text
離している間: 0 でない標本か pa_en = 1 のフレーム 0
  標本 0: 201
  標本 1: 399
  標本 2: 783
  標本 3: 965
  標本 4: 1137
  標本 5: 1447
  標本 6: 1582
  標本 7: 1702
   S2 : フレーム 1406、左右の違い 0、値 -2047〜2047、0 を上へ横切った回数 29、周波数 999.62 Hz
   S1 : フレーム 2344、左右の違い 0、値 -2047〜2047、0 を上へ横切った回数 21、周波数 439.93 Hz
BCLK の周期 666.667〜666.667 ns、1 の幅 333.333〜333.333 ns、LRCLK の周期 21.333〜21.333 us
RGB LED の色の標本 (消・緑・黄系・赤): 96 3841 0 0、色の表の番号の最大 87、WS2812 へ送ったビットの 1 は 6120 回
```

- 読み戻した値は表の値そのもの (201 = 2047 × sin(2π × 1 ÷ 64)、399 が 2 番め、783 が 4 番め)。位相は 1 標本に 1.365 語ぶん進むので、ところどころ 1 語とぶ
- 周波数は、値が負から正へ変わる時刻を直線で埋めて求めた。表の刻みのぶん時刻が揺れるので、28 周期の平均で 999.62 Hz (計算値は 1000.0002 Hz)
- BCLK の 1 の幅は 333 ns で、データシートの下限 15 ns より十分長い
- RGB LED は、始めの離している 2 ms (96 標本) は消え、押してからは緑 (色の表の番号の最大 87 = 振幅 2047)。S2 と S1 の間の 2 ms では消えない

## 合成・配置配線

```bash
# WSL2 の bash
yosys -p "read_verilog -sv top.v i2s_tx.v ws2812.v 29-level-meter.v; synth_gowin -family gw2a -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

書き込み (4 行目) は未実行。

| 見る所 | 結果 (OSS CAD Suite 2026-12-20 の Yosys 0.72+34・nextpnr-himbaechel 0.11.1-218) |
| --- | --- |
| nextpnr の LUT4・ALU・DFF・IOB | 565・146・153・8 (レベルメーターを足す前は Yosys 0.70+16 で 354・44・84・7) |
| ブロック RAM | 0 / 46 (正弦の表は LUT に入った。8-24) |
| 最高の周波数の見積り | 119.85 MHz (27 MHz で PASS。足す前は 188.86 MHz) |
| `top.fs` の大きさ | 4,618,824 バイト |

## 見えるはずの波形

シミュレーションの 1 フレーム (値 1582 = 0x062E を左右に送るフレーム) の変わり目を写した。LRCLK の立ち下がりを 0 s とした。
**これは測る画面ではない。** 54〜56 番ピンはヘッダにも出ている (順に並び 33・30・34。Sipeed のピンの図) が、実機で測っていないので、AD3 をつなぐ図にしていない。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/logic/10-i2s-audio.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 I2S の 1 フレーム。0x062E の最上位ビットは LRCLK が変わった 1 BCLK 後から
device: ad3
time: 2.5us/div
start: -1.5us
sample: 50MHz
signals:
  BCLK: dio0 edges -1.5us=1 -1333.3ns=0 -1000ns=1 -666.7ns=0 -333.3ns=1 0s=0 333.3ns=1 666.7ns=0 1000ns=1 1333.3ns=0 1666.7ns=1 2000ns=0 2333.3ns=1 2666.7ns=0 3000ns=1 3333.3ns=0 3666.7ns=1 4000ns=0 4333.3ns=1 4666.7ns=0 5000ns=1 5333.3ns=0 5666.7ns=1 6000ns=0 6333.3ns=1 6666.7ns=0 7000ns=1 7333.3ns=0 7666.7ns=1 8000ns=0 8333.3ns=1 8666.7ns=0 9000ns=1 9333.3ns=0 9666.7ns=1 10000ns=0 10333.3ns=1 10666.7ns=0 11000ns=1 11333.3ns=0 11666.7ns=1 12000ns=0 12333.3ns=1 12666.7ns=0 13000ns=1 13333.3ns=0 13666.7ns=1 14000ns=0 14333.3ns=1 14666.7ns=0 15000ns=1 15333.3ns=0 15666.7ns=1 16000ns=0 16333.3ns=1 16666.7ns=0 17000ns=1 17333.3ns=0 17666.7ns=1 18000ns=0 18333.3ns=1 18666.7ns=0 19000ns=1 19333.3ns=0 19666.7ns=1 20000ns=0 20333.3ns=1 20666.7ns=0 21000ns=1 21333.3ns=0 21666.7ns=1 22000ns=0 22333.3ns=1 22666.7ns=0 23000ns=1 23333.3ns=0
  LRCLK: dio1 edges -1.5us=1 0s=0 10666.7ns=1 21333.3ns=0
  DIN: dio2 edges -1.5us=1 666.7ns=0 4000ns=1 5333.3ns=0 7333.3ns=1 8000ns=0 8666.7ns=1 10666.7ns=0 14666.7ns=1 16000ns=0 18000ns=1 18666.7ns=0 19333.3ns=1 21333.3ns=0
cursors: [0us, 21333.3ns]
trigger: LRCLK falling at 0s
```

</details>

- 0x062E = 0000 0110 0010 1110。左は 0.667 µs (マイクロ秒) (スロット 1) から、右は 11.333 µs (スロット 17) から、同じ 16 ビットが並ぶ
- 0〜0.667 µs (スロット 0) の 1 は、前のフレームの右の最下位ビット (前の値 1447 = 0x05A7 の末尾の 1)。これが「1 ビット遅れ」
- X1 から X2 までが 1 フレームの 21.333 µs。1/ΔX (Δ はデルタ) が標本の速さの 46 875 Hz

## 見るべき値

計算値とシミュレーションの値。実機で確かめていない。

| 項目 | 見るべき値 | 実機 (聞いて・測って書く) |
| --- | --- | --- |
| S1 を押している間 | 440 Hz の音 (楽器の調律の「ラ」) | |
| S2 を押している間 | 1 kHz の音 | |
| 両方を離す | 音が止まる | |
| RGB LED | 押している間は緑 (−24 dBFS)。離すと暗くなって約 3 秒で消える | |
| BCLK | 1.500 MHz (周期 666.7 ns、デューティ 50 %) | — |
| LRCLK | 46 875 Hz (周期 21.333 µs) | — |
| 音の高さの確かめ | スマートフォンのチューナーのアプリで 440 Hz と出る。水晶のずれ (数十 ppm) は耳でもチューナーでも分からない | |

鳴らないときは、46 875 Hz が IC に受け付けられていない見込みがある。PLL (8-10) で BCLK を 1.536 MHz に近づけて試す。

## シミュレーションでの確かめ

Verilator 5.042 (lint)・Icarus Verilog 12.0 (試験)・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack (Apicula 0.37.dev29) で、
`sim/10-i2s-audio-top.v`・`sim/10-i2s-audio-i2s.v`・`sim/10-i2s-audio.cst`・`sim/10-i2s-audio-tb.v` を通した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`、`top`) | 警告 0 件 | 0 件 | 合った |
| BCLK の周期・1 の幅 | 666.7 ns・333.3 ns | 666.667 ns・333.333 ns (揺れなし) | 合った |
| LRCLK の周期 | 21.333 µs (46 875 Hz) | 21.333 µs | 合った |
| 受け手の読み (1 ビット遅れ) | 表の値が戻る | 201・399・783・965・1137・1447・1582・1702 | 合った |
| 左右の値 | 同じ | 違い 0 | 合った |
| 値の範囲 | −2047〜2047 | 同じ | 合った |
| S2 の周波数 | 1000.0002 Hz (計算値) | 999.62 Hz (0 を横切る時刻から。28 周期の平均) | 近い (表の刻みによる時刻の揺れ) |
| S1 の周波数 | 439.9996 Hz (計算値) | 439.93 Hz (20 周期の平均) | 近い (同上) |
| 離している間 | 0 を送り、PA_EN = 0 | 0 でない標本・PA_EN = 1 のフレームは 0 | 合った |
| 図2 の変わり目 | 0x062E のフレーム | DIN の変わり目の時刻が同じ | 合った |
| 配置配線 | LUT4 354・ALU 44・DFF 84・IOB 7、188.86 MHz | 同じ (周波数は配置のたびに動く) | 合った |
| RGB LED (2026-12-22 に足した) | 押している間は緑、色の表の番号の最大 87 | 緑 3841 標本・黄系と赤 0、最大 87。配置配線は LUT4 565・ALU 146・DFF 153・IOB 8、119.85 MHz | 合った |
| ビットストリーム | 4,618,824 バイト | 同じ | 合った |

確かめていない事: 書き込み、音、46 875 Hz を MAX98357A が受け付けるか、PA_EN と SD_MODE のつながり、ボードのゲインの設定。
スピーカーの穴と 54〜56 番ピンの位置は、Sipeed のピンの図で確かめた (回路図の PDF は見ていない)。

## 出典

自作。DDS の作りは 10-8。

- I2S のピン (PA_EN 51・DIN 54・WS 55・BCK 56) と、1.5 MHz の BCLK: Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の
  [`audio/src/audio.cst`](https://github.com/sipeed/TangNano-20K-example/blob/main/audio/src/audio.cst)・`audio/src/top.v`・`audio/src/audio_drive.v`
- ボードの仕様 (MAX98357A)・`SPEAKER_P` と `SPEAKER_N` の穴の位置・54〜56 番ピンのヘッダの位置: Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html) のピンの図と部品の配置図
- I2S の枠・BCLK と LRCLK の条件・ゲイン・SD_MODE・出力 (4 Ω と 8 Ω の出力・スピーカーのインダクタンス 10 µH より大): Maxim の [MAX98357A / MAX98357B データシート](https://cdn-shop.adafruit.com/product-files/3006/MAX98357A-MAX98357B.pdf) (Adafruit の写し)
- 20K の打ち方: [Apicula](https://github.com/YosysHQ/apicula) の `examples/Makefile`

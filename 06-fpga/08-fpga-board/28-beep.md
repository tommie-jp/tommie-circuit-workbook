---
book: fpga
chapter: 8
id: 8-28
title: スピーカーを鳴らす — 約 440 Hz の矩形波を、ボードのアンプへ送るだけ
tier: 100
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-19
---

# 8-28 スピーカーを鳴らす — 約 440 Hz の矩形波を、ボードのアンプへ送るだけ

> [!WARNING]
> **2026-12-19 に Tang Nano 20K の SRAM へ書き込み、スピーカーが鳴るのを耳で確かめた。音の高さと大きさは測っていない。** Verilog は Verilator の lint を通し、PC のシミュレーションで送る値を読み戻し、
> Yosys・nextpnr・gowin_pack で Tang Nano 20K 向けのビットストリーム作りまで通した。
> 2026-12-19 に実機の試験 (`npm run fpga:hw 8-28`。FPGA の中の BCLK・LRCLK・DIN をシミュレーションと 1 クロックずつ照合) は合格した。
> 「見るべき値」の表の実機の欄のほかは、計算値とシミュレーションの値。

Tang Nano 20K には、スピーカーを鳴らすアンプの IC (MAX98357A) が載っている。この題では、**書き込むとすぐ「ピー」と鳴るだけ**の回路を載せる。
音は約 440 Hz (楽器の調律の「ラ」の近く) の矩形波で、耳に痛くない高さと大きさにしてある。

足す部品はスピーカー 1 個だけで、トランジスタやアンプは要らない。アンプがボードの上にあり、5 V で 8 Ω (オーム) に 1.4 W まで出せるから。
FPGA からアンプへは **I2S** という 3 本の線で、音の値を数のまま送る。I2S の枠の決まりと、正弦波を送る作りは
[15-10](../15-tang-nano/10-i2s-audio.md) で扱う。ここではまず鳴らす。

## まず鳴らす

Verilog は 1 つのファイル (`top.v`) で、49 行。

```verilog
// Tang Nano 20K の最上位。書き込むと、ボードのアンプ (MAX98357A) につないだスピーカーから約 440 Hz の「ピー」が鳴り続ける。
// 音は矩形波: +AMP を HALF 標本、-AMP を HALF 標本、を繰り返す。標本は 46 875 Hz (27 MHz ÷ 18 ÷ 32) なので
// 46 875 ÷ (2 × 53) = 442.2 Hz。アンプへは I2S (BCLK・LRCLK・DIN の 3 本) で、左右に同じ値を送る。
// I2S の枠の決まりは 15-10 (06-fpga/15-tang-nano/10-i2s-audio.md) に書いた
module top #(
    parameter [5:0]  HALF = 6'd53,     // 矩形波の半周期の標本の数
    parameter [15:0] AMP  = 16'd2048   // 振幅。一杯 (32 767) の 1/16。大きくすると音が大きくなる
) (
    input  clk,                        // 4 番ピン。ボードの 27 MHz
    output pa_en,                      // 51 番ピン。アンプを動かす (1 で動く)
    output bclk,                       // 56 番ピン。ビットのクロック 1.5 MHz
    output lrclk,                      // 55 番ピン。0 が左・1 が右。1 周期が 1 標本
    output din                         // 54 番ピン。音の値。最上位ビットから
);
    reg [4:0] cnt;                     // BCLK の 1 周期の中のクロック 0〜17
    reg [4:0] slot;                    // 1 標本 (フレーム) の中の BCLK の番号 0〜31
    reg [5:0] nfr;                     // 半周期の中の標本の番号 0〜HALF-1
    reg       hi;                      // 矩形波の上の半分か
    reg       bq, lr, d;
    initial begin cnt = 5'd0; slot = 5'd0; nfr = 6'd0; hi = 1'b0; bq = 1'b0; lr = 1'b0; d = 1'b0; end

    wire [15:0] value = hi ? AMP : -AMP;           // 2 の補数
    wire [4:0]  ncnt  = (cnt == 5'd17) ? 5'd0 : cnt + 5'd1;
    wire [4:0]  nslot = slot + 5'd1;
    wire [3:0]  bitno = ~(nslot[3:0] - 4'd1);      // スロット 1 で 15 番 (最上位)、16 で 0 番 (最下位)

    always @(posedge clk) begin
        bq <= (ncnt >= 5'd9);                      // BCLK: 9 クロック 0、9 クロック 1。FF から出す (下の注)
        if (cnt == 5'd17) begin                    // BCLK の立ち下がり。次のスロットへ
            cnt  <= 5'd0;
            slot <= nslot;
            lr   <= nslot[4];                      // スロット 0〜15 が左、16〜31 が右
            d    <= value[bitno];                  // 最上位ビットは LRCLK が変わった 1 BCLK 後
            if (nslot == 5'd0) begin               // フレームの頭。半周期を数える
                if (nfr == HALF - 6'd1) begin
                    nfr <= 6'd0;
                    hi  <= ~hi;
                end else
                    nfr <= nfr + 6'd1;
            end
        end else
            cnt <= cnt + 5'd1;
    end

    assign bclk  = bq;
    assign lrclk = lr;
    assign din   = d;
    assign pa_en = 1'b1;
endmodule
```

BCLK は、カウンタを比べた結果をそのままピンに出さず、FF (`bq`) に入れてから出す。比較の組み合わせ回路をピンに直に出すと、カウンタのビットが何本も同時に変わる所でごく短いひげが出ることがあり、アンプがそれを余分なクロックと数えると、ガリガリという雑音になる (8-29 で起きた。15-10 の「i2s_tx.v」の注)。

制約ファイル `top.cst`。ピンの番号は 15-10 と同じ。

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "pa_en" 51;
IO_PORT "pa_en" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "bclk" 56;
IO_PORT "bclk" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "lrclk" 55;
IO_PORT "lrclk" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "din" 54;
IO_PORT "din" IO_TYPE=LVCMOS33 DRIVE=8;
```

合成から書き込みまでは 8-4 と同じ 4 手。

```bash
# WSL2 の bash (top.v と top.cst を置いたフォルダで)
yosys -p "read_verilog top.v; synth_gowin -family gw2a -top top -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

`openFPGALoader -b tangnano20k` は SRAM に書くので、USB を抜くと消えて音も止まる (8-12)。止めたいときは USB-C を抜く。

## 接続時の注意

正しいつなぎ方は 1 通りだけ。

| Tang Nano 20K | ダイナミックスピーカー (4〜8 Ω) |
| --- | --- |
| `SPEAKER_P` (J4 の 1 番。アンプの OUTP) | 一方の線 |
| `SPEAKER_N` (J4 の 2 番。アンプの OUTN) | もう一方の線 |

> [!IMPORTANT]
>
> - **`SPEAKER_N` を GND につながない。** P も N も音に合わせて動く出力 (BTL) で、片方を GND に落とすと出力を短絡する
> - **P と N の間にスピーカーをつなぐ。** スピーカーの 2 本の線に向きは無い (向きを替えても音は同じに聞こえる)
> - **出力に、ふつうの GND 基準のオシロのプローブを直に当てない。** プローブの GND のクリップが出力を GND に短絡する。
>   見るときは差で測る (15-10 の AD3 の 1+ と 1−)

- **選ぶなら 8 Ω・1 W・直径 40 mm くらいのダイナミックスピーカー。** 小さくて扱いやすく、アンプの上限 (8 Ω で 1.4 W) より定格が小さくても、この題の音量 (下の「音の大きさ」の約 6 mW) なら十分に余裕がある

### ダイナミックスピーカーと圧電スピーカーの違い

スピーカーには、コイルで鳴らすダイナミックスピーカーと、圧電素子で鳴らす圧電スピーカー (圧電ブザー・圧電サウンダーとも) がある。
見た目は似ていても、電気から見ると別の部品で、鳴らし方が違う。

| | ダイナミックスピーカー | 圧電スピーカー |
| --- | --- | --- |
| 鳴る仕組み | 磁石の中のコイルに電流を流し、コイルに付いた振動板を動かす | 圧電素子 (セラミックの円板) に電圧をかけると曲がる。その曲がりで金属の板を鳴らす |
| 電気から見ると | 小さな抵抗とコイル | コンデンサ (約 22 nF。品ごとに違う) |
| インピーダンス | **4 Ω か 8 Ω** (公称)。周波数でそれほど変わらない | **高い**。1 kHz で約 6.5 kΩ、周波数が上がると下がる (1 ÷ (2π (パイ) f C))。共振 (4 kHz 前後) で約 200 Ω の谷 |
| 流れる電流 | **大きい**。3.3 V をじかにかけると 8 Ω に 0.41 A で、FPGA のピンでは出せない (アンプが要る)。この題の約 6 mW では実効値で約 28 mA | **小さい**。3.3 V の矩形波で、440 Hz・1 kHz なら 1 mA 以下、共振の 4 kHz でも約 7 mA (実効値)。FPGA のピンでじかに鳴らせる |
| よく鳴る周波数 | **広い**。直径 40 mm で数百 Hz から 10 kHz 以上 (目安)。声も音楽も出せる | **狭い**。共振 (2〜4 kHz の品が多い) の近くだけ大きく鳴る。低い音は小さい |
| 向く使い方 | 声・音楽・正弦波 (15-10) | ピッという知らせの音 (6-19 のタイマーなど) |
| この題のアンプ (MAX98357A) | **つなぐ** | **つながない** |
| 鳴らし方 | FPGA → I2S → アンプ → スピーカー | FPGA のピン → 圧電スピーカー → GND |

- 圧電スピーカーをこのアンプにつながないのは、アンプが出力にフィルタを置かず、スピーカーのコイルで方形波をならす作りだから。
  コイルの無い圧電スピーカーでは、330 kHz の方形波がそのまま素子の容量に流れ込む
- **圧電スピーカーで単純なビープ音だけを鳴らしたいときは、MAX98357A を通さず、FPGA の GPIO から別に鳴らす** (矩形波を出すピンと GND の間にじかにつなぐ)。
  よく鳴るのは共振の近くなので、440 Hz より 2〜4 kHz のほうが大きく聞こえる
- 圧電の値 (22 nF・6.5 kΩ・200 Ω) は、共振 4 kHz の品を仮定した 02-analog-discovery の 6-14
  ([圧電ブザーの共振](../../02-analog-discovery/06-impedance/14-piezo-resonance.md)) の等価回路の計算値。電流はそのモデルに 3.3 V の矩形波の基本波をかけた計算値で、
  測っていない。手元の品の値は、その題の手順で測れる

## 実体配線図

図1 は、ボードをブレッドボードに挿し、スピーカーを `SPEAKER_P` と `SPEAKER_N` の間につないだ図。
電気は USB-C のケーブルで PC から取る (書き込みも同じケーブル)。アンプの電源はボードの上の 5 V。
P と N の線は、どちらも GND でも + でもないので、赤と黒を使わない。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/28-beep.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図1 Tang Nano 20K のアンプにスピーカーをつなぐ
board: full
parts:
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  SP1: speaker b36 b32 8Ω
wires:
  - U1.SPEAKER_P -- a36 orange
  - U1.SPEAKER_N -- a32 blue
```

</details>

- `SPEAKER_P` と `SPEAKER_N` は、ヘッダではなくボードの面の「SPEAKER CONNECTOR」の 2 つの穴 (J4) に出ている (15-10)
- ブレッドボードを使わず、スピーカーの線を J4 に直に付けてもよい

この題は耳で聞くだけなので、AD3 とオシロの図を入れない。出力と I2S の波形を AD3 で見るのは 15-10。

## しくみ

### 音の高さ

27 MHz を 18 で割った 1.5 MHz が BCLK で、32 BCLK で 1 標本 (左 16 ビット・右 16 ビット) になる。標本は 1 秒に 46 875 個。
53 標本ごとに値を +2048 と −2048 で入れ替えるので、1 周期は 106 標本。

| 何を | 計算 | 値 |
| --- | --- | --- |
| 標本の速さ | 27 MHz ÷ 18 ÷ 32 | 46 875 Hz |
| 音の高さ | 46 875 ÷ (2 × 53) | 442.2 Hz |
| 440 Hz との差 | 442.2 ÷ 440 | +0.50 % (+8.7 セント。半音の 1/12 ほどで、耳ではまず分からない) |

`HALF` を替えると高さが変わる。54 で 434.0 Hz、27 で 868.1 Hz (1 オクターブ上)。

### 音の大きさ

ボードの回路図では、アンプの GAIN_SLOT ピンが +5V につながっている。データシートの表で、これはゲイン **6 dB**。
SD_MODE ピンは 0 Ω を通して FPGA の 51 番ピン (`pa_en`) につながり、1 (3.3 V) を出すと**左のチャンネル**を鳴らす (0 でアンプが止まる)。
この題は左右に同じ値を送るので、どちらのチャンネルでも同じ音になる。

- 振幅 2048 の矩形波の実効値は、一杯の正弦波 (データシートのゲインの基準 2.1 dBV) より 21.1 dB 小さい
- 出力は 2.1 + 6 − 21.1 = −13.0 dBV = 0.22 V (実効値)。8 Ω のスピーカーで約 6 mW (計算値)
- 大きくするなら `AMP` を 4096 (+6 dB、約 25 mW) に、小さくするなら 1024 (−6 dB) にする。耳をスピーカーに近づけて試さない
- 矩形波は 3 倍・5 倍…の高調波を含むので、正弦波 (15-10) より「ブザーらしい」音に聞こえる

## シミュレーションでの確かめ

テストベンチ (`sim/28-beep-tb.v`) は、受け手 (MAX98357A) と同じく BCLK の立ち上がりで DIN を読み、50 ms ぶんの標本を数える。

```bash
# WSL2 の bash (sim のフォルダで)
iverilog -g2012 -s tb_beep -o tb 28-beep-tb.v 28-beep-top.v
vvp tb
```

```text
フレーム 2343、左右の違い 0、+2048 と -2048 でない値 0、値 -2048〜2048、pa_en = 0 のフレーム 0
- から + へ変わった回数 22、矩形波の周波数 442.22 Hz、標本の周期 21.333〜21.333 us
```

Verilator 5.053 の lint (`-Wall`) は、ファイル名とモジュール名の違い (DECLFILENAME) のほかは何も言わない。
合成・配置配線 (Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179) の結果は次のとおり。書き込みは未実行。

| 見る所 | 結果 |
| --- | --- |
| LUT4・ALU・DFF・IOB | 46・28・19・5 |
| ブロック RAM | 0 / 46 |
| 最高の周波数の見積り | 238.10 MHz (27 MHz で PASS) |

## 見るべき値

| 項目 | 見るべき値 | 実機 (聞いて・測って書く) |
| --- | --- | --- |
| 書き込んだ直後 | 「ピー」と鳴り続ける | 鳴った (2026-12-19。ダイナミックスピーカーを J4 に)。標本の速さ 46 875 Hz をアンプが受け付けた。音の大きさは聞きやすかった (AMP = 2048) |
| 音の高さ | 442.2 Hz。スマートフォンのチューナーのアプリで「A (ラ)」の +9 セントほど | |
| USB-C を抜く | 音が止まる | |
| 標本の速さ (LRCLK) | 46 875 Hz (周期 21.333 µs (マイクロ秒)) | — |

鳴らないときは、まずスピーカーの 2 本の線が J4 の 2 つの穴に入っているかを見る。それでも鳴らないときは、46 875 Hz がアンプに受け付けられていない見込みがある (15-10 の「見るべき値」の下。PLL (8-10) で BCLK を 1.536 MHz に近づけて試す)。

## 出典

自作。

- アンプのまわり (J4 の 1 番が OUTP・2 番が OUTN、SD_MODE が 0 Ω で 51 番ピン、GAIN_SLOT が +5V、電源が +5V):
  Sipeed の [Tang Nano 20K の回路図 (3923 版)](https://dl.sipeed.com/TANG/Nano_20K/2_Schematic/v3923/Tang_Nano_20K_3923_Schematics.pdf) の 6 枚目「DAC + Audio PA」。
  ほかの版は [回路図のフォルダ](https://dl.sipeed.com/shareURL/TANG/Nano_20K/2_Schematic)
- ゲイン (GAIN_SLOT = VDD で 6 dB)・SD_MODE (High で左)・出力 (5 V で 4 Ω に 2.5 W、8 Ω に 1.4 W。1 % ひずみ)・コイルの要るわけ:
  Maxim の [MAX98357A / MAX98357B データシート](https://cdn-shop.adafruit.com/product-files/3006/MAX98357A-MAX98357B.pdf) (Adafruit の写し)
- I2S のピン (PA_EN 51・DIN 54・WS 55・BCK 56): Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の
  [`audio/src/audio.cst`](https://github.com/sipeed/TangNano-20K-example/blob/main/audio/src/audio.cst)

---
book: fpga
chapter: 16
id: 16-3
title: 受信 — 60 MHz で 6 倍に標本化してマンチェスターを復号し、送信を戻す試験で確かめる
tier: 300
source: 受信回路は番外 5-3 (終端・中点のバイアス・74HC14)。Verilog は自作
board: PF
device: FPGA
hwtest: 2026-12-17
---

# 16-3 受信 — 60 MHz で 6 倍に標本化してマンチェスターを復号し、送信を戻す試験で確かめる

> [!WARNING]
> **この題は実機で組んでいない。** 受信の回路は Verilator で、16-2 の送信の出力を戻して確かめた (クロックを ±1 %・±10 % ずらしても全バイトが合った)。
> 合成・配置配線・ビットストリーム作りまで手元の PC で通した。74HC14 がルータの信号を取りこぼさずに 0/3.3 V に戻せるかは、
> 番外 5-3 と同じく計算だけで、組んで確かめていない。

[16-1](01-link-pulse.md) の基板 (Tang Nano 20K) に、番外 [5-3](../../05-etc/05-ethernet-10base-t/03-rx-front-end.md) の受信回路を足す。
ユニバーサル基板に組む理由 (線の上の信号が 10 MHz) と電源 (USB-C の 5 V、回路は 3.3 V) は 16-1 と同じ。
Tang Nano 9K で組むときは、合成・配置配線の節の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

## ねらい

ルータから来る信号を、**バイトの列**に戻す。仕事は 2 つに分かれる。

1. **電圧を戻す (基板の上)** — 浮いている差動の信号 (±2.5 V) を、FPGA が読める 0/3.3 V の 1 本の線 `RXD` にする。5-3 の回路をそのまま使う
2. **時刻を戻す (FPGA の中)** — `RXD` は相手のクロックで変わる。自分の 60 MHz で見て、どこがビットの真ん中かを見つけ、ビットを取り出してバイトにまとめる

5-4 では 2 を Pico 2 の PIO がした。ここでは 70 行ほどの Verilog にする。**送る側と受ける側のクロックは別の水晶**なので、
同じ 10 Mb/s と言っても少しずれている。ずれていても読める仕組みが、この題の新しい事。

## 6 回見て、真ん中の変わり目だけを拾う

マンチェスター符号は、1 ビット (100 ns) の真ん中で必ず向きが変わる (16-2)。60 MHz で見ると 1 ビットは 6 クロックになる。

| 変わり目の種類 | 前の真ん中の変わり目からの時間 | 60 MHz のクロック数 |
| --- | --- | --- |
| ビットの真ん中 (必ずある) | 100 ns | 6 |
| ビットの境目 (同じ値が続くときだけある) | 50 ns | 3 |

- **前に拾った変わり目から 5 クロック以上たった変わり目だけを拾う。** 3 クロックめの変わり目 (境目) は捨てる
- 拾った変わり目の**向き**がビットの値。上がれば 1 (LOW → HIGH)、下がれば 0
- 拾うたびにクロックを数え直す。だから、相手のクロックとのずれは**1 ビットの中でしか効かない**。
  ずれが 100 ppm なら 1 ビットで 0.01 ns。数え直さなければ、最長のフレーム (約 12,000 ビット) で 120 ns = 1 ビット以上ずれて読めなくなる
- 3 と 6 の間に境 (5) を置いたので、変わり目の時刻が前後に 1 クロック (17 ns) 動いても読み間違えない

プリアンブル (1, 0, 1, 0, …) は境目の変わり目が無く、真ん中の変わり目だけが 100 ns ごとに並ぶ。受ける側はここで自然に真ん中へ合う。
そのあと **SFD (`0xD5`) の 8 ビットの並び**を見つけた所が、バイトの区切りになる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/16-ethernet-10base-t/circuit/03-rx-manchester-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 受信回路の終端と中点のバイアスと 74HC14 の 1 段 (送信の R1・R2 は 16-1 と同じ)
parts:
  J1:
    type: device
    at: 2,5.5
    label: RJ45 (105404)
    pins: [P3, P6, P2, P1]
    turn: mirror
  R3a: resistor 5,3 5,4.25 51
  R3b: resistor 5,4.25 5,5.5 51
  R4: resistor 6.5,2.25 6.5,4.25 1k
  R5: resistor 7,4.25 9,4.25 1k
  V1: vcc 6.5,2.25 3.3V
  G1: ground 9,4.25
  U2A: not 10.5,5.5 74HC14
  R1: resistor 8,7.75 10,7.75 47
  R2: resistor 7.5,8.5 9.5,8.5 47
  U1: tang-nano-20k 14,6 mirror
  G2: ground 12.25,7.25
  LA:
    type: device
    at: 14.5,1.25
    label: AD3 Logic
    pins: [DIO0, DIO1, GND]
  G4: ground 13.25,2.25
wires:
  - J1.P3 -| 3.5,3
  - 3.5,3 -- 5,3
  - J1.P6 -- 5,5.5
  - 5,5.5 -- U2A.in
  - 5,4.25 -- 6.5,4.25
  - 6.5,4.25 -- 7,4.25
  - U2A.out -- 12,5.5
  - U1.IO41 -| 12,5.5
  - U1.IO42 -| 12.5,4.75
  - LA.DIO0 -| 12,5.5
  - LA.DIO1 -| 12.5,4.75
  - LA.GND -| 13.25,2.25
  - U1.IO72 -- 10,7.75
  - U1.IO71 -| 11,8.5
  - 11,8.5 -- 9.5,8.5
  - J1.P2 -| 3.75,7.75
  - 3.75,7.75 -- 8,7.75
  - J1.P1 -| 3.25,8.5
  - 3.25,8.5 -- 7.5,8.5
  - U1.GND26 -- 12.25,7.25
notes:
  - text 4,2.6 small: RX+ (ピン 3)
  - text 4,5.9 small: RX- (ピン 6)
  - text 8.25,3.4 small: 中点 1.65 V
  - text 6,9.25 small: 送信は右から左 (U1 から R1・R2 を通って J1 へ)
  - text 3,10 small left: +3.3V は U1 の 3V3 (PIN 25) から取る。C1 (100 nF) は U2 の電源のそば (図2)
  - text 3,10.5 small left: U2 の PIN 14 (VCC) は 3.3 V、PIN 7 (GND) は GND
  - text 3,11 small left: 使わない入力は 2A・3A を GND に、4A・5A・6A を 3.3 V に
  - text 3,11.5 small left: AD3 Scope は 1+ を RX+、1- を RX- に当てる (GND はつながない)
```

</details>

| 部品 | 値 | 備考 |
| --- | --- | --- |
| R3a・R3b | 51 Ω (オーム) × 2 | 終端 (直列で 102 Ω)。真ん中を中点としてバイアスに使う |
| R4・R5 | 1 kΩ | 3.3 V を 2 つに分け、中点を 1.65 V にする |
| U2 | 74HC14 (3.3 V) | シュミットトリガの NOT。6 回路のうち 1 番め (PIN 1 → 2) だけを使う |
| C1 | 100 nF (セラミック) | U2 の電源のバイパス。図1 には書かず、図2 に置く |
| U1 | Tang Nano 20K | IO41 = `rxd`、IO42 = `rx_active` (測る線)。IO71・IO72 の送信は 16-1 のまま |
| J1・R1・R2 | 16-1 と同じ | RJ45 のピン 3 (RX+)・6 (RX−) を受信に足す |
| BAT・D1 | 16-1 と同じ (単 3 電池 3 本と 1N5819) | PC から離して動かすときの電源 (8-3 の「電池で動かす」) |

- 終端・バイアス・しきい値の余裕は 5-3 の計算のとおり (RX+・RX− は 1.65 V を中心に ±1.25 V、74HC14 のしきい値は 1.9 V と 1.2 V ほど)
- **5-3 と違う所は 1 つ。** 5-3 は RX+ を NOT 2 段に通した。ここは **RX− を NOT 1 段**に通す。RX− は RX+ の逆なので、1 回ひっくり返せば
  RX+ と同じ向きになる。遅れが半分 (約 20 ns) になり、基板では線の跨ぎが 1 か所減る
- 使わない入力を浮かせない。2A・3A は GND に、4A〜6A は 3.3 V につなぐ (基板の上で一番短く済むつなぎ方。GND の線は 12 行、3.3 V の線は 17 行をそのまま通る)
- `rxd` の IO41 と `rx_active` の IO42 は、ボードの上では LCD の FPC の口 (LCD_R4・LCD_R3) にだけつながる。LCD を挿さなければ空いている (16-1 と同じく Sipeed の回路図で読んだ)
- 線が黙っているとき、`RXD` は最後の向きを保つ (74HC14 のヒステリシス)。リンクパルスでは 100 ns ほど H になる (5-3 の図3)

## 実体配線図

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/16-ethernet-10base-t/perfboard/03-rx-manchester-1.svg)

<details><summary>図の元 (perf フェンス)</summary>

```perf
# ユニバーサル基板の実体配線図 (tommie-fence の perf フェンス)
title: 図2 16-1 の基板に受信回路を足す (9×7 cm 横置き、部品面)
board:
  size: 9x7cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
style:
  check: off
parts:
  U1: tang-nano-20k e11
  J1: sip8 h24 r90 105404 blue
  R2: resistor q24 t24 47
  R1: resistor q23 t23 47
  BAT:
    type: device
    at: b-3
    label: 電池 4.5V
    pins: ["-", "+"]
  D1: schottky c2 c6 1N5819
  R3a: resistor k22 n22 51
  R3b: resistor k19 n19 51
  R4: resistor p17 p20 1k
  R5: resistor s18 s14 1k
  U2: dip14 j16 74HC14
  C1: capacitor/ceramic r16 r14 100n
wires:
  # 送信 (16-1 と同じ)
  - h24 -- q24 white
  - t24 -- v24 white
  - v24 -- v11 white
  - h23 -- q23 green
  - t23 -- u23 green
  - u23 -- u11 green
  # RX+ (ピン 3) → R3a
  - h22 -- k22 yellow
  # RX- (ピン 6) → R3b と、I 列を下りて U2 の 1A
  - h19 -- i19 blue
  - i19 -- k19 blue
  - i19 -- i13 blue
  - i13 -- j13 blue
  # 中点: R3a と R3b をつなぎ、R4 (3.3 V から) と R5 (GND へ)
  - n22 -- n20 orange
  - n20 -- n19 orange
  - n20 -- p20 orange
  - p20 -- s20 orange
  - s20 -- s18 orange
  # 3.3 V: 並び 25 (t11) から T 列を上り、17 行で C1・R4 と U2 の VCC・4A・5A・6A へ
  - t11 -- t17 red
  - t17 -- r17 red
  - r17 -- r16 red
  - r17 -- p17 red
  - p17 -- o17 red
  - o17 -- o16 red
  - o17 -- m17 red
  - m17 -- m16 red
  - m17 -- k17 red
  - k17 -- k16 red
  - k17 -- j17 red
  - j17 -- j16 red
  # GND: 並び 26 (s11) から 12 行を左へ、U2 の 7 番と使わない 2A・3A、C1、R5 へ
  - s11 -- s12 black
  - s12 -- s13 black
  - s13 -- s14 black
  - s12 -- r12 black
  - r12 -- r13 black
  - r13 -- r14 black
  - r12 -- p12 black
  - p12 -- p13 black
  - p12 -- n12 black
  - n12 -- n13 black
  - n12 -- l12 black
  - l12 -- l13 black
  # 1Y (RXD) → IO41
  - k13 -- k12 purple
  - k12 -- j12 purple
  - j12 -- j11 purple
  # 電池 (16-1 と同じ)
  - BAT.+ -- c2 red
  - c6 -- c12 red
  - c12 -- e12 red
  - e12 -- e11 red
  - BAT.- -- b2 black
  - b2 -- b13 black
  - b13 -- f13 black
  - f13 -- f11 black
notes:
  - mark j22 yellow
  - mark j19 blue
  - mark j12 purple
  - mark q12 black
  - text l-1 black: 黄の丸 (J22) はオシロの 1+ (RX+)、青の丸 (J19) は 1- (RX-)
  - text l-2 black: 紫の丸 (J12) はロジアナの DIO0 (RXD)、黒の丸 (Q12) は GND
unused: [J1.P4, J1.P5, J1.P7, J1.P8, U2.4, U2.6, U2.8, U2.10, U2.12]
```

</details>

- 受信回路は、送信の 2 本 (24・23 行と U・V 列) に囲まれた内側に置いた。RJ45 のピン 3・6 から近く、`RXD` は 1Y (K13) から 12 行を左へ 1 穴、J 列を下りて IO41 (J11) に入る
- **20K では、どの線も送信の 2 本を跨がない。** 3V3 (並び 25、T 列) と GND (並び 26、S 列) のピンが送信のピン (U・V 列) の内側にあるので、
  3.3 V は T 列を上って 17 行へ、GND は S 列を上って 12 行へ、そのまま内側に入る。電池の線も 16-1 のとおり基板の左に収まる
- U2 は J〜P 列の 16 行 (PIN 14〜8) と 13 行 (PIN 1〜7)。RX− の線は I 列を下り、13 行で 1A (J13) に入る。
  I 列の青の線は、RJ45 のヘッダの P7・P8 の字の上を通るが、ヘッダの穴とはつながない (P7・P8 は使わない)
- 17 行の 3.3 V は、T17 から左へ C1 (R 列)・R4 (P17)・U2 の 6A (K16)・5A (M16)・4A (O16)・VCC (J16) に配る。
  12 行の GND は、S12 から左へ C1 (R14 まで R 列を上る)・U2 の 7 番 (P13)・3A (N13)・2A (L13) に配り、S 列を上って R5 (S14) へも入る
- R5 (S 列の 18〜14 行) は、胴の下を 17 行の 3.3 V の線が通る。抵抗を少し浮かせて載せる (部品で跨ぐ)
- C1 は R 列の 16 行 (3.3 V) と 14 行 (GND) の間。U2 の GND (P13) の 2 穴右で、17 行の 3.3 V の線のすぐ下に置いた
- ロジアナで `RXD` を当てる紫の丸は J12、GND の黒の丸は 12 行の GND の線の Q12 にした
- 部品は新しく 6 個 (抵抗 4・IC 1・コンデンサ 1)。先に 16-1 の送信だけで組んでルータの LED を点けてから、この題の部品を足す
- 周波数は 10 MHz 以下、電圧は 3.3 V、電流は 74HC14 とバイアスの数 mA で、ユニバーサル基板の範囲に入る

## Verilog

`eth_rx.v`。`RXD` を FF で受け、真ん中の変わり目を拾い、SFD を探し、8 ビットごとにバイトを出す。

```verilog
// 10BASE-T の受信。RXD (受信回路が 0/3.3 V に戻した線) を 60 MHz で見て、マンチェスターを復号し、バイトにして出す。
// 1 ビット (100 ns) は 6 クロック。ビットの真ん中の変わり目だけを拾い、その向きがビットの値になる (上がれば 1、下がれば 0)。
// 変わり目を拾うたびに数え直すので、相手のクロックと自分のクロックがずれていても、ずれはビットをまたいで積もらない
module eth_rx #(
    parameter MID_MIN = 4'd5,    // 前に拾った変わり目からこのクロック数より近い変わり目は、ビットの境目として捨てる
    parameter IDLE_AT = 4'd12    // 変わり目がこのクロック数 (200 ns) 来なければ、フレームの終わり
) (
    input            clk,        // PLL の 60 MHz
    input            rst,
    input            rxd,        // クロックと関係なく変わる。中で FF 2 段を通す
    output reg       rx_active,  // SFD を見つけてからフレームの終わりまで 1
    output reg       rx_sof,     // フレームの始まり (SFD の次のクロックで 1 クロックだけ 1)
    output reg [7:0] rx_data,    // 受けたバイト
    output reg       rx_valid,   // rx_data が新しくなったクロックだけ 1
    output reg       rx_eof      // フレームの終わりで 1 クロックだけ 1
);
    reg [2:0] sync;              // rxd を FF 3 段で受ける。[1] が今、[2] が 1 クロック前
    reg [3:0] gap;               // 前に拾った変わり目からのクロック数 (15 で止まる)
    reg [6:0] shift;             // 直前の 7 ビット。新しいビットを上から入れる (先に来たビットが下の桁になる)
    reg [2:0] nbit;

    wire edge_seen = (sync[1] != sync[2]);
    wire mid_edge  = edge_seen && (gap >= MID_MIN);      // ビットの真ん中の変わり目
    wire [7:0] next_shift = {sync[1], shift};

    always @(posedge clk)
        if (rst) begin
            sync      <= 3'b000;
            gap       <= 4'd15;
            shift     <= 7'h00;
            nbit      <= 3'd0;
            rx_active <= 1'b0;
            rx_sof    <= 1'b0;
            rx_data   <= 8'h00;
            rx_valid  <= 1'b0;
            rx_eof    <= 1'b0;
        end else begin
            sync     <= {sync[1:0], rxd};
            rx_sof   <= 1'b0;
            rx_valid <= 1'b0;
            rx_eof   <= 1'b0;

            if (mid_edge)          gap <= 4'd1;
            else if (gap != 4'd15) gap <= gap + 4'd1;

            if (mid_edge) begin
                shift <= next_shift[7:1];
                if (!rx_active) begin
                    if (next_shift == 8'hD5) begin               // プリアンブルの終わりの印 (SFD)
                        rx_active <= 1'b1;
                        rx_sof    <= 1'b1;
                        nbit      <= 3'd0;
                    end
                end else begin
                    nbit <= nbit + 3'd1;
                    if (nbit == 3'd7) begin
                        rx_data  <= next_shift;
                        rx_valid <= 1'b1;
                    end
                end
            end else if (gap == IDLE_AT) begin                   // TP_IDL か、線が黙った
                shift <= 7'h00;                                  // 前のフレームの残りで SFD を見間違えないように消す
                if (rx_active) begin
                    rx_active <= 1'b0;
                    rx_eof    <= 1'b1;
                end
            end
        end
endmodule
```

- `rxd` は自分のクロックと関係なく変わるので、FF を 2 段通してから使う (9 章のメタステーブル)。3 段めは 1 クロック前の値で、今と比べて変わり目を見つける
- `gap` が前に拾った変わり目からのクロック数。`mid_edge` は「変わり目があり、5 クロック以上たっている」のとき 1 になる
- バイトは LSB から来るので、新しいビットを上から入れて右へずらす。8 ビットたまったときの `next_shift` がそのままバイトの値
- 変わり目が 12 クロック (200 ns) 来なければフレームの終わり。フレームの中では 100 ns ごとに必ず変わり目があり、TP_IDL (300 ns の HIGH) では来ない
- リンクパルスは変わり目が 1 つか 2 つ来るだけで、SFD の並びにならない。フレームとは数えない

最上位 `top_rx_20k` は、16-2 の送信 (1 秒ごとに UDP を 1 個) をそのまま残し、`eth_rx` を足す。フレームを 1 個受けるたびにボードの LED (16 番) を反転し、
`rx_active` を IO42 に出す。全文は `sim/03-rx-manchester-20k.v`、制約は `sim/03-rx-manchester-20k.cst`。PLL は 16-1 の `pll60.v` (20K の版) をそのまま使う。

## 送信を戻す試験

実機が無くても、**16-2 の送信の出力を受信の入力へ戻せば**確かめられる。試験台 (`sim/03-rx-manchester-tb.v`) は次のように作った。

- 送る側 (`eth_tx`) と受ける側 (`eth_rx`) に**別々のクロック**を入れ、受ける側の速さを変える
- 受信回路のモデルは 3 行。TX+ が H なら `RXD` は H、TX− が H なら L、どちらも L (アイドル) なら前の値を保つ
- フレームを 2 個送り、間にリンクパルスを挟む。受けたバイトを、送った 60 バイトと 16-2 で確かめた FCS (`83 fb 66 62`) に突き合わせる
- 相手のトランスを通ると、線が黙ったあとに `RXD` が L へ戻る (5-3)。それを真似た場合 (`IDLE_LOW` = 1) も試す

```bash
# WSL2 の bash
verilator --lint-only -Wall eth_rx.v
verilator --binary --timing --top-module tb_rx -GRX_HALF=8250 tb.v eth_tx.v eth_rx.v
./obj_dir/Vtb_rx
```

```text
フレームの終わり: 64 バイト
フレームの終わり: 64 バイト
受けたフレーム 2 個、違ったバイト 0 個、その間のリンクパルス 3 発
```

| 受ける側のクロック (半周期) | 送る側とのずれ | アイドルで L に戻す | 受けたフレーム | 違ったバイト |
| --- | --- | --- | --- | --- |
| 8,333 ps | 0 | しない | 2 個 (64 バイトずつ) | 0 |
| 8,250 ps | 1.0 % 速い | する | 2 個 | 0 |
| 8,417 ps | 1.0 % 遅い | する | 2 個 | 0 |
| 7,500 ps | 11 % 速い | しない | 2 個 | 0 |
| 9,200 ps | 9.4 % 遅い | しない | 2 個 | 0 |

実物のずれは 100 ppm (0.01 %) の桁なので、1 % で読めれば十分な余裕がある。10 % 前後でも読めたのは、境 (5 クロック) が 3 と 6 の間にあるため。
リンクパルス 3 発はフレームと数えられなかった。

## 合成・配置配線

手順は 16-1 と同じ (最上位は `top_rx_20k`、ファイルに `eth_tx.v` と `eth_rx.v` を足す)。書き込みは未実行。

```bash
# WSL2 の bash
yosys -p "read_verilog top_rx_20k.v pll60.v eth_tx.v eth_rx.v; synth_gowin -family gw2a -top top_rx_20k -json rx.json"
nextpnr-himbaechel --json rx.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=rx.cst --freq 60
gowin_pack -d GW2A-18C -o rx.fs pnr.json
```

| 見る所 | 結果 |
| --- | --- |
| nextpnr の使った量 | IOB 7 / 66・LUT4 427 / 20,736・ALU 124 / 15,552・DFF 144 / 15,552・rPLL 1 / 2 |
| 60 MHz の最高の周波数の見積り | 199.40 MHz (PASS at 60.00 MHz) |
| `rx.fs` の大きさ | 4,618,824 バイト |

16-2 から増えたのは LUT4 60・DFF 18。受信は送信よりずっと小さい (この題では受けたバイトをまだ使っていないので、使う回路の分は 16-4 で増える)。

### Tang Nano 9K で組むとき

<details><summary>9K の回路図・実体配線図・ピンの表・最上位と制約・合成の結果 (図4・図5)</summary>

9K (8-2) でも受信回路の部品と値、RJ45 と送信の線は同じである。
違うのは、16-1 の 9K の基板 (16-1 の図7) に足すことと、使うピン、74HC14 の使う回路 (3 番め)、電源の線が送信の 2 本を跨ぐこと。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/16-ethernet-10base-t/circuit/03-rx-manchester-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図4 Tang Nano 9K で組むとき。RX- を NOT 1 段で IO49 へ
parts:
  J1:
    type: device
    at: 2,5.5
    label: RJ45 (105404)
    pins: [P3, P6, P2, P1]
    turn: mirror
  R3a: resistor 5,3 5,4.25 51
  R3b: resistor 5,4.25 5,5.5 51
  R4: resistor 6.5,2.25 6.5,4.25 1k
  R5: resistor 7,4.25 9,4.25 1k
  V1: vcc 6.5,2.25 3.3V
  G1: ground 9,4.25
  U2C: not 10.5,5.5 74HC14
  R1: resistor 8,7.25 10,7.25 47
  R2: resistor 7.5,8.5 9.5,8.5 47
  U1: tang-nano-9k 14,6 mirror
  G2: ground 12.25,9.5
  LA:
    type: device
    at: 14.5,1.25
    label: AD3 Logic
    pins: [DIO0, DIO1, GND]
  G4: ground 13,2.25
wires:
  - J1.P3 -| 3.5,3
  - 3.5,3 -- 5,3
  - J1.P6 -- 5,5.5
  - 5,5.5 -- U2C.in
  - 5,4.25 -- 6.5,4.25
  - 6.5,4.25 -- 7,4.25
  - U2C.out -- 12,5.5
  - U1.IO49 -| 12,5.5
  - U1.IO48 -| 12.5,7.75
  - LA.DIO0 -| 12,5.5
  - LA.DIO1 -| 12.5,7.75
  - LA.GND -| 13,2.25
  - U1.IO31 -| 11,8.25
  - 11,8.25 -- 11,7.25 -- 10,7.25
  - U1.IO32 -- 9.5,8.5
  - J1.P2 -| 3.75,7.25
  - 3.75,7.25 -- 8,7.25
  - J1.P1 -| 3.25,8.5
  - 3.25,8.5 -- 7.5,8.5
  - U1.GND -| 12.25,9.5
notes:
  - text 4,2.6 small: RX+ (ピン 3)
  - text 4,5.9 small: RX- (ピン 6)
  - text 8.25,3.4 small: 中点 1.65 V
  - text 6,9.25 small: 送信は右から左 (U1 から R1・R2 を通って J1 へ)
  - text 3,10 small left: +3.3V は U1 の 3V3 (PIN 25) から取る。C1 (100 nF) は U2 の電源のそば (図2)
  - text 3,10.5 small left: U2 の PIN 14 (VCC) は 3.3 V、PIN 7 (GND) は GND
  - text 3,11 small left: 使わない入力は 1A・2A を RX- に、4A・5A・6A を 3.3 V に
  - text 3,11.5 small left: AD3 Scope は 1+ を RX+、1- を RX- に当てる (GND はつながない)
```

</details>

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/16-ethernet-10base-t/perfboard/03-rx-manchester-2.svg)

<details><summary>図の元 (perf フェンス)</summary>

```perf
# ユニバーサル基板の実体配線図 (tommie-fence の perf フェンス)
title: 図5 Tang Nano 9K の 16-1 の基板に受信回路を足す (9×7 cm 横置き、部品面)
board:
  size: 9x7cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
style:
  check: off
parts:
  U1: tang-nano-9k c11
  J1: sip8 h24 r90 105404 blue
  R2: resistor q24 t24 47
  R1: resistor q23 t23 47
  BAT:
    type: device
    at: ab30
    label: 電池 4.5V
    pins: + -
  D1: schottky ab22 ab18 1N5819
  R3a: resistor k22 n22 51
  R3b: resistor k19 n19 51
  R4: resistor p17 p20 1k
  R5: resistor s18 s14 1k
  U2: dip14 l16 74HC14
  C1: capacitor/ceramic u15 u13 100n
wires:
  # 送信 (16-1 と同じ)
  - h24 -- q24 white
  - t24 -- x24 white
  - x24 -- x11 white
  - h23 -- q23 green
  - t23 -- w23 green
  - w23 -- w11 green
  # RX+ (ピン 3) → R3a
  - h22 -- k22 yellow
  # RX- (ピン 6) → R3b と、K 列を下りて U2 の 1A・2A・3A
  - h19 -- k19 blue
  - k19 -- k12 blue
  - k12 -- l12 blue
  - l12 -- l13 blue
  - l12 -- n12 blue
  - n12 -- n13 blue
  - n12 -- p12 blue
  - p12 -- p13 blue
  # 中点: R3a と R3b をつなぎ、R4 (3.3 V から) と R5 (GND へ)
  - n22 -- n20 orange
  - n20 -- n19 orange
  - n20 -- p20 orange
  - p20 -- s20 orange
  - s20 -- s18 orange
  # 3.3 V: 並び 25 (z11) から 15 行で送信の 2 本を跨ぎ、17 行で U2 の VCC と 4A・5A・6A へ
  - z11 -- z15 red
  - z15 -- u15 red
  - u15 -- u17 red
  - u17 -- q17 red
  - q17 -- q16 red
  - q17 -- p17 red
  - p17 -- o17 red
  - o17 -- o16 red
  - o17 -- m17 red
  - m17 -- m16 red
  - m17 -- l17 red
  - l17 -- l16 red
  # GND: 並び 26 (y11) から 13 行で送信の 2 本を跨ぎ、U2 の 7 番と R5 へ
  - y11 -- y13 black
  - y13 -- u13 black
  - u13 -- s13 black
  - s13 -- r13 black
  - s13 -- s14 black
  # 3Y (RXD) → IO49
  - q13 -- q12 purple
  - q12 -- v12 purple
  - v12 -- v11 purple
  # 電池 (16-1 と同じ): + は D1 を通って 5V (並び 31、t11) へ。- は GND の y13 へ
  - BAT.+ -- ab22 red
  - ab18 -- t18 red
  - t18 -- t11 red
  - y13 -- ac13 black
  - BAT.- -- ac13 black
notes:
  - mark j22 yellow
  - mark j19 blue
  - mark s12 purple
  - mark aa13 black
  - text l-1 black: 黄の丸 (J22) はオシロの 1+ (RX+)、青の丸 (J19) は 1- (RX-)
  - text l-2 black: 紫の丸 (S12) はロジアナの DIO0 (RXD)、黒の丸 (AA13) は GND
unused: [J1.P4, J1.P5, J1.P7, J1.P8, U2.2, U2.4, U2.8, U2.10, U2.12]
```

</details>

| 信号 | 20K のピン (ヘッダの番号) | 9K のピン (ヘッダの番号) |
| --- | --- | --- |
| `rxd` (74HC14 の出力) | IO41 (並び 35) | IO49 (並び 29) |
| `rx_active` | IO42 (並び 36) | IO48 (並び 30) |
| `tx_p`・`tx_m` | IO71・IO72 (並び 23・24) | IO32・IO31 (並び 27・28) |
| `clk` (ボードの 27 MHz) | 4 | 52 |
| `led_lock_n`・`led_rx_n` (ボードの LED) | 15・16 | 10・11 |
| 74HC14 の使う回路 | 1 番め (PIN 1 → 2) | 3 番め (PIN 5 → 6) |

- 9K の図4 では 74HC14 の 3 番め (PIN 5 → 6) を使い、使わない入力は 1A・2A を RX− に、4A〜6A を 3.3 V につなぐ
- 受信回路は、送信の 2 本 (24・23 行と W・X 列) に囲まれた内側に置いた。RJ45 のピン 3・6 から近く、`RXD` は内側の IO49 (V 列) へそのまま下りる
- **電源の 2 本だけが、送信の 2 本を跨ぐ。** 3.3 V (並び 25、Z 列) と GND (並び 26、Y 列) は送信のピンの外側にあるので、
  15 行と 13 行で W・X 列の線を跨いで内側へ入れる (図では半円の跨ぎが 4 か所)。**この 2 本は被覆線にする**
- R5 (S 列の 18〜14 行) は、胴の下を 17 行の 3.3 V の線が通る。抵抗を少し浮かせて載せる (部品で跨ぐ)
- U2 は L〜R 列の 16 行 (PIN 14〜8) と 13 行 (PIN 1〜7)。RX− の線は K 列を下り、12 行で 1A (L 列)・2A (N 列)・3A (P 列) に配る。
  3Y (Q 列) の `RXD` は 12 行を右へ走って V 列で IO49 に入る
- C1 は U 列の 15 行 (3.3 V) と 13 行 (GND) の間。跨いで入ってきた電源のすぐ内側に置いた
- 電池の配線 (AB 列の D1 から 18 行と T 列を通って 5V (T11) へ、AC13 から 13 行を通って Y13 の GND へ) は 16-1 の 9K の基板と同じ。
  電池の線も 18 行で送信の 2 本を、13 行の − で Z 列の 3.3 V を渡る (被覆線)。T 列の赤は電池の約 4.2 V (計算値) の線で、12 行 (`RXD`)・13 行 (GND)・17 行 (3.3 V) の線を渡るだけで、どれともつながない。
  **17 行の 3.3 V の赤と色が同じなので取り違えない** (電池の線は T 列を縦に走る 1 本と 18 行だけ)。`5V` から入れて動くかは確かめていない (8-3)
- ロジアナで `RXD` を当てる紫の丸は S12、GND の黒の丸は電池の − の線の AA13 にした (T12・T13 は電池の線が渡るため)

9K の最上位は `top_rx` (置き場は `sim/03-rx-manchester.v`)、制約は `sim/03-rx-manchester.cst`。`top_rx_20k` と違うのはピンの番号だけ。

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rxd" 49;
IO_PORT "rxd" IO_TYPE=LVCMOS33 PULL_MODE=NONE;
IO_LOC "tx_p" 32;
IO_PORT "tx_p" IO_TYPE=LVCMOS33 DRIVE=24;
IO_LOC "tx_m" 31;
IO_PORT "tx_m" IO_TYPE=LVCMOS33 DRIVE=24;
IO_LOC "rx_active" 48;
IO_PORT "rx_active" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "led_lock_n" 10;
IO_PORT "led_lock_n" PULL_MODE=UP DRIVE=8;
IO_LOC "led_rx_n" 11;
IO_PORT "led_rx_n" PULL_MODE=UP DRIVE=8;
```

9K の合成・配置配線は、機種の名前を替えて打つ (`synth_gowin` の `-family` を外し、`--device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C`、`gowin_pack -d GW1N-9C`)。

| 見る所 | 結果 |
| --- | --- |
| nextpnr の使った量 | IOB 7 / 71・LUT4 427 / 8,640・ALU 124 / 6,480・DFF 144 / 6,480・rPLL 1 / 2 |
| 60 MHz の最高の周波数の見積り | 102.92 MHz (PASS at 60.00 MHz) |

計器の設定と見るべき値は、ピンと LED の番号を上の表で読み替える (ロジアナの紫の丸は S12、黒の丸は AA13)。

</details>

## 計器の設定

計器は Analog Discovery 3。`RXD` と `rx_active` は Logic (3.3 V、125 MS/s)、線路の差動の波形は Scope (差動入力) で見る。

| 項目 | 設定 |
| --- | --- |
| Logic | DIO0 = IO41 (`rxd`。図2 の紫の丸)、DIO1 = IO42 (`rx_active`)、GND = 黒の丸 |
| 標本化 | 125 MS/s (8 ns)。1 シンボル 50 ns に 6 標本 |
| トリガ | DIO1 (`rx_active`) の立ち上がり。位置を右へ寄せて、手前のプリアンブルを見る |
| Scope ch1 | 1+ を RX+ (黄の丸)、1− を RX− (青の丸)。GND はつながない。1 V/div。波形は 5-3 の図4 |

フレームを受けるには、同じルータにつないだ PC から何か送る。ブロードキャストなら何でもよい (たとえば、いない相手への `ping`。PC が ARP の問い合わせを出す)。

### Logic に見えるはずの画面

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/16-ethernet-10base-t/logic/03-rx-manchester.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図3 SFD の最後のビットを拾った所で rx_active が上がる
device: ad3
time: 100ns/div
start: 5.7us
sample: 125MHz
signals:
  rxd: dio0 pattern 10011001100101010101010101 bit 50ns from 5.7us
  rx_active: dio1 pulse 6.4us 10us
cursors: [6.275us, 6.375us]
trigger: rx_active rising at 6.4us
```

</details>

時刻はフレームの頭からの時間。SFD (`0xD5`) は 5.6 µs (マイクロ秒) から 6.4 µs までの 8 ビットで、線の上では 1, 0, 1, 0, 1, 0, 1, 1 と来る。
図3 はその後ろの 7 ビットと、宛先 MAC の頭 (ブロードキャストなら 1 が続く) を見ている。

- 6.0 µs までは 1 と 0 が交互で、変わり目は 100 ns ごと (プリアンブルと同じ)
- **最後の 2 ビットが 1, 1**。同じ値が続くので、間 (6.3 µs) に境目の変わり目が入る。受ける側はこれを捨て、6.35 µs の立ち上がり (真ん中) を拾う
- `rx_active` は、その 3 クロックほど後 (6.4 µs) に上がる。FF 2 段と判定の分の遅れ
- カーソルは最後の 2 ビットの後半 (どちらも H) に置いた。ΔX (Δ はデルタ) = 100 ns が 1 ビット

## 見るべき値

計算値と道具の値。実機で測っていない。

| 何を | 値 | 根拠 |
| --- | --- | --- |
| 1 ビットの長さ (図3 の ΔX) | 100 ns (6 クロック) | 16-2 |
| `rx_active` が上がる時刻 | フレームの頭から 6.4 µs (64 ビット) の少し後 | SFD の最後のビットの真ん中 + 3 クロックほど |
| `rx_active` が H の長さ (64 バイトのフレーム) | 51.4 µs ほど (512 ビット = 51.2 µs と、終わりの判定の 200 ns) | `IDLE_AT` = 12 クロック |
| ボードの LED (16 番) | フレームを 1 個受けるたびに反転 | `led_rx_n` |
| 読めるクロックのずれ | ±1 % で全バイトが合う (±10 % 前後でも合った) | 送信を戻す試験 |
| nextpnr の使った量 | LUT4 427・DFF 144 | 配置配線の出力 |

## 受けないとき

1. **ルータの LED が点いているか** — 点いていなければ 16-1 (送信) に戻る。受信回路を足したときに送信の線を触っていないかも見る
2. **U2 の PIN 14 が 3.3 V、中点が 1.65 V か** — テスターで見る。電源の線 (T 列の 3.3 V、S 列の GND) の付け忘れ・付け違いはここで分かる
3. **`RXD` にリンクパルスが出ているか (図2 の紫の丸)** — ルータは 16 ms ごとにリンクパルスを出す。100 ns ほどの H が見えなければ、終端から 74HC14 までを見る (5-3)
4. **`RXD` は動くが `rx_active` が上がらない** — `RXD` の向きが逆 (RX+ と RX− の入れ違い) だと SFD の並びにならない。RJ45 のピン 3・6 を見る
5. **`rx_active` は上がるが LED が変わらない** — `rx_eof` が出ていない。`IDLE_AT` を見る

## シミュレーションでの確かめ (対象外を含む)

Verilator 5.053・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack (Apicula 0.37.dev29) で、本文と 9K の小節のファイルを走らせた。
置き場は `sim/03-rx-manchester-eth-rx.v` `sim/03-rx-manchester-tb.v` (送信は 16-2 の `sim/02-tx-frame-eth-tx.v`)、
20K は `sim/03-rx-manchester-20k.v` `sim/03-rx-manchester-20k.cst` (PLL は `sim/01-link-pulse-pll60-20k.v`)、9K は `sim/03-rx-manchester.v` `sim/03-rx-manchester.cst`。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`eth_rx.v`、`-Wall`) | 警告 0 件 | 0 件 (`-Wno-DECLFILENAME`) | 合った |
| 同じ速さ (8,333 ps) | 2 個・違い 0 | 2 個 (64 バイトずつ)・違い 0 | 合った |
| 1.0 % 速い・遅い (8,250・8,417 ps)、アイドルで L に戻す・戻さない | 2 個・違い 0 | 4 通りとも 2 個・違い 0 | 合った |
| 11 % 速い・9.4 % 遅い (7,500・9,200 ps) | 2 個・違い 0 | 2 個・違い 0 | 合った |
| リンクパルスをフレームと数えない | 数えない | リンクパルス 3 発、フレーム 2 個 | 合った |
| 20K の nextpnr の使用量 (`GW2AR-LV18QN88C8/I7`) | IOB 7・LUT4 427・ALU 124・DFF 144・rPLL 1 / 2 | 同じ | 合った |
| 20K の 60 MHz の最高の周波数 | 199.40 MHz | 199.40 MHz (PASS at 60.00 MHz。2 回走らせて同じ) | 合った |
| 20K の `rx.fs` | 4,618,824 バイト | 同じ | 合った |
| 9K の nextpnr の使用量 | IOB 7・LUT4 427・ALU 124・DFF 144 | 同じ | 合った |
| 9K の 60 MHz の最高の周波数 | 102.92 MHz | 102.92 MHz (PASS at 60.00 MHz) | 合った |

確かめていない数: 74HC14 の出す `RXD` の実際の形 (遅れ・立ち上がりと立ち下がりの差)、ルータの信号を読めること、図3 の時刻 (実機が要る)。
試験台の受信回路のモデルは理想 (遅れ 0・しきい値の差なし) で、実物の 74HC14 のなまりは入っていない。
20K のピン (IO41・IO42) が LCD の口のほかにつながっていないことは、Sipeed の回路図 (v3921) の字で読んだだけで、実物の基板では確かめていない。

## 出典

受信回路 (終端・中点のバイアス・74HC14) は番外 [5-3](../../05-etc/05-ethernet-10base-t/03-rx-front-end.md) から。NOT を 1 段にして RX− を入れる変更と、Verilog は自作。

参考: [fpga4fun.com の 10BASE-T FPGA interface](https://www.fpga4fun.com/10BASE-T.html) (48 MHz で標本化し、変わり目から数えて次のビットを取る受信の先行例。この題は 60 MHz・6 倍にした)、
[Manchester code — Wikipedia (英語)](https://en.wikipedia.org/wiki/Manchester_code) (IEEE 802.3 の符号の向き)、
[UNH-IOL の 10BASE-T MAU の試験仕様 (v5.1)](https://www.iol.unh.edu/sites/default/files/testsuites/ethernet/CL14_MAU/MAU_Test_Suite_v5.1.pdf) (受信が受ける変わり目の揺れ ±13.5 ns)、
[Sipeed の Tang Nano 20K の回路図 (v3921)](https://dl.sipeed.com/shareURL/TANG/Nano_20K/2_Schematic) (IO41・IO42 が LCD の口のほかにつながらないこと)

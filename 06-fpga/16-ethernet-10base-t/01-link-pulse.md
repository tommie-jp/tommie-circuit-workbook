---
book: fpga
chapter: 16
id: 16-1
title: 60 MHz を作り、リンクパルスを出してルータにリンクさせる — 番外 5-2 の回路の Pico 2 を Tang Nano 20K に替える
tier: 300
source: 回路は番外 5-2 (kingyoPiyo の Pico-10BASE-T の方式) と同じ。Verilog は自作
board: PF
device: FPGA
hwtest: 2026-12-17
---

# 16-1 60 MHz を作り、リンクパルスを出してルータにリンクさせる — 番外 5-2 の回路の Pico 2 を Tang Nano 20K に替える

> [!WARNING]
> **この題は実機で組んでいない。** PLL の設定値は `gowin_pll` で求め、リンクパルスの回路は Verilator で動かし、
> 合成・配置配線・ビットストリーム作りまで手元の PC で通した。書き込みと、ルータがリンクするかの確かめ、AD3 での測定は実行していない。
> 「見るべき値」は計算値と道具の値で、測った値ではない。

番外の工作の第 5 章 ([5-2](../../05-etc/05-ethernet-10base-t/02-tx-link-pulse.md)) は、Raspberry Pi Pico 2 の PIO と抵抗 2 本で 10BASE-T を送った。
この章は同じ回路の Pico 2 を Tang Nano 20K に替え、PIO がしていた仕事を Verilog で書く。
ブレッドボードでなくユニバーサル基板に組むのは 5-2 と同じ理由で、線の上の信号が 10 MHz になるため (ブレッドボードの範囲は 3 MHz まで)。
電源は Tang Nano 20K の USB-C (5 V) から取り、回路は 3.3 V で動く。
Tang Nano 9K で組むときは、合成・配置配線の節の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

## ねらい

最初の題では**フレームを送らない**。何も送っていない間に出し続ける**リンクパルス** (NLP。幅 100 ns、16 ms ごと) だけを出し、
ルータの LAN ポートの LED を点ける。LED が点けば、クロック・ピン・抵抗・RJ45 の配線が合っている。フレームは 16-2 で足す。

新しい事は 2 つ。

1. **60 MHz を PLL で作る。** 10BASE-T はマンチェスター符号で、1 ビット (100 ns) を 2 つのシンボル (50 ns ずつ) で送る。
   要るのは 20 MHz の刻みだが、ボードの 27 MHz からは 20 MHz が作れない (下の表)
2. **リンクパルスをカウンタで作る。** 60 MHz を 3 つに割って 20 MHz の刻み (`sym_en`) にし、シンボルを 320,000 個数えるごとに 2 シンボルだけ H にする

ルータの側は、リンクパルスだけを出す相手を 10BASE-T の半二重の機器とみなしてリンクする (並列検出。5-1)。

## 60 MHz を選ぶわけ

PLL の出力は CLKOUT = 27 MHz × (`FBDIV_SEL` + 1) ÷ (`IDIV_SEL` + 1) で決まり (8-10)、位相を比べる周波数 (PFD = 27 MHz ÷ (`IDIV_SEL` + 1)) は
3 MHz 以上でなければならない。27 と 20 は共通の約数を持たないので、20 MHz の整数倍にするには 27 MHz を 9 で割った 3 MHz から作るしかない。
`gowin_pll -d "GW2AR-18 C8/I7"` に 20 MHz の整数倍を頼んだ結果が次の表。

| 頼んだ周波数 | 作れた周波数 | `IDIV_SEL` | `FBDIV_SEL` | `ODIV_SEL` | PFD | VCO |
| --- | --- | --- | --- | --- | --- | --- |
| 20 MHz | **20.25 MHz** | 3 | 2 | 32 | 6.75 MHz | 648 MHz |
| 40 MHz | **40.5 MHz** | 1 | 2 | 16 | 13.5 MHz | 648 MHz |
| 60 MHz | 60.000 MHz | 8 | 19 | 16 | 3.0 MHz | 960 MHz |
| 80 MHz | **81 MHz** | 0 | 2 | 8 | 27 MHz | 648 MHz |
| 100 MHz | **100.286 MHz** | 6 | 25 | 8 | 3.857 MHz | 802.29 MHz |
| 120 MHz | 120.000 MHz | 8 | 39 | 8 | 3.0 MHz | 960 MHz |

- **ずれずに作れるのは 60 MHz と 120 MHz だけ。** 20.25 MHz は 1.25 % (12,500 ppm) 速い。受ける側の PHY は基準のクロックに ±50 ppm を求める品があり
  (出典の DP83848C)、桁が 2 つ違う
- 60 MHz を選んだ。3 つに割れば送信の 20 MHz になり、16-3 の受信では 1 シンボルを 3 回、1 ビットを 6 回見るクロックになる。
  120 MHz より遅いので、配置配線の余裕も大きい
- **PFD の 3.0 MHz は下限ちょうど**で、余裕が無い (GW2AR-18 のデータシート DS226 の表は 3〜500 MHz。8-10)。LED (下の `led_lock_n`) が点かなければ、ここを疑う
- 9K (GW1NR-9) でも同じ 60 MHz が作れる。違うのは `ODIV_SEL` だけで、9K は 8 (VCO 480 MHz)。20K は VCO の下限が 500 MHz なので 16 (VCO 960 MHz) になる。9K の表は合成・配置配線の節の終わりの小節

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/16-ethernet-10base-t/circuit/01-link-pulse-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 Tang Nano 20K の 2 本のピンと抵抗 2 本でリンクパルスを送る
parts:
  U1: tang-nano-20k 3,6
  R1: resistor 6.5,7 8.5,7 47
  R2: resistor 6.5,8.5 8.5,8.5 47
  J1:
    type: device
    at: 11.5,7.25
    label: RJ45 (105404)
    pins: [P2, P1, P3, P6]
  LA:
    type: device
    at: 8,3.5
    label: AD3 Logic
    pins: [DIO2, DIO0, DIO1, GND]
  SC:
    type: device
    at: 12,9.75
    label: AD3 Scope
    pins: [1-, 1+]
  G1: ground 1.25,9.25
  G2: ground 6.75,5
wires:
  - U1.IO72 -| 5.5,7.75
  - 5.5,7.75 -- 5.5,7 -- 5.75,7
  - 5.75,7 -- 6.5,7
  - U1.IO71 -| 6.25,8
  - 6.25,8 -- 6.25,8.5 -- 6.5,8.5
  - J1.P2 -| 10.25,7
  - 10.25,7 -- 8.5,7
  - 8.5,8.5 -- 9.25,8.5
  - 9.25,8.5 -- 9.75,8.5
  - J1.P1 -| 9.75,8.5
  - U1.IO42 -| 4.5,4.75
  - LA.DIO2 -| 4.5,4.75
  - LA.DIO0 -| 5.75,7
  - LA.DIO1 -| 6.25,8
  - LA.GND -| 6.75,5
  - U1.GND20 -| 1.25,9.25
  - SC.1+ -| 9.25,8.5
  - SC.1- -| 10.25,7
notes:
  - text 4.5,10.75 small left: IO71 が tx_p (TX+)、IO72 が tx_m (TX-)、IO42 が beat
  - text 4.5,11.25 small left: 差動の振幅は 3.3 V の 100 / 194 で 1.70 V (内部抵抗 0 の計算)
```

</details>

| 部品 | 値 | 備考 |
| --- | --- | --- |
| U1 | Tang Nano 20K | IO71 = TX+ (`tx_p`)、IO72 = TX− (`tx_m`)、IO42 = `beat`。20K のヘッダのピンは全部 3.3 V (8-2) |
| R1・R2 | 47 Ω (オーム) | 直列抵抗。5-2 と同じ値で、線路 (100 Ω) との分圧で振幅を決める |
| J1 | 秋月 LAN コネクターDIP化キット ([105404](https://akizukidenshi.com/catalog/g/g105404/)) | ヘッダのピン 1 = TX+、2 = TX−。3・6 (受信) は 16-3 で使う。仕様と導通の確かめ方は 5-1 |
| 電源 | USB-C 5 V → Tang Nano 20K の 3.3 V | 回路は FPGA のピンの 3.3 V で動くので、別の電源は要らない |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | PC から離して動かすときの電源 (8-3 の「電池で動かす」)。リード線を基板の B 列・C 列に半田付けする |
| D1 | 1N5819 (ショットキーダイオード) | USB の 5 V が電池へ流れ込むのを止める (8-3) |

- TX+ と TX− のピンは `DRIVE=24` (24 mA) にする。5-2 の計算では H のピンが 3.3 V ÷ 194 Ω = 17 mA を流すので、8 mA や 16 mA の設定では足りない
- 線路の差動の振幅は、ピンの内部抵抗を 0 とすれば 3.3 V × 100 ÷ 194 = **1.70 V** (5-2 の LTspice と同じ)。
  24 mA の設定の出力の抵抗を 16.7 Ω 以下と見ると (8-17 の見積り)、下の端は 3.3 V × 100 ÷ (194 + 33.4) = **1.45 V**。
  規格の送信の振幅 (2.2〜2.8 V) より低いが、受ける側は 585 mV 以上あれば受ける (出典の UNH-IOL の試験仕様)
- アイドルのときは 2 本とも L で、差動は 0 V。リンクパルスは TX+ だけを 100 ns の間 H にする
- **ピンはボードの上で何もつながっていない物を選んだ。** Sipeed の 20K の回路図 (v3921) では、IO71・IO72・IO41・IO42 はヘッダ (と LCD の口) にしか行かない。
  隣の IO52・IO53 は HDMI の DDC の線で、ボードの上に 2.2 kΩ のプルアップとレベル変換の FET がある。
  ほかにも IO79 は WS2812、IO49 は LCD のバックライトの電源、IO75・IO76・IO86 は USB の石 (BL616。IO75 = ヘッダの並び 03 はその起動の切り替え)、IO51・IO54〜IO56 は音声のアンプにつながる
- **PoE (電源を重畳するスイッチ) にはつながない。** パルストランスが無いので、48 V が FPGA のピンに入る。
  相手は 5-1 で使った「使わなくなったルータ」にし、家の LAN にはつながない (トランスを足すのは番外 5-6)

## 実体配線図

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/16-ethernet-10base-t/perfboard/01-link-pulse-1.svg)

<details><summary>図の元 (perf フェンス)</summary>

```perf
# ユニバーサル基板の実体配線図 (tommie-fence の perf フェンス)
title: 図2 Tang Nano 20K と送信回路のユニバーサル基板 (9×7 cm 横置き、部品面)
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
wires:
  - h24 -- q24 white
  - t24 -- v24 white
  - v24 -- v11 white
  - h23 -- q23 green
  - t23 -- u23 green
  - u23 -- u11 green
  # 電池: + は D1 を通って 5V (並び 40、e11) へ。- は GND39 (並び 39、f11) へ
  - BAT.+ -- c2 red
  - c6 -- c12 red
  - c12 -- e12 red
  - e12 -- e11 red
  - BAT.- -- b2 black
  - b2 -- b13 black
  - b13 -- f13 black
  - f13 -- f11 black
notes:
  - mark u24 orange
  - mark u23 blue
  - text l-1 black: 橙の丸 (U24) はオシロの 1+ (TX+)、青の丸 (U23) は 1- (TX-)
unused: [J1.P3, J1.P4, J1.P5, J1.P6, J1.P7, J1.P8]
```

</details>

- **5-2 の基板は使い回せない。** Tang Nano 20K はピンの 2 列の間が 8 ピッチで、Pico 2 (7 ピッチ) を挿していた場所には挿さらない。
  同じ大きさの基板 (**7×9 cm を横に置いた 9×7 cm**、厚さ 1.6 mm の FR-4) を新しく起こす。
  5×7 cm の基板は横に置いても 24 列で、20K (ピン 20 本と USB-C の張り出しで 22 列分) は載るが、上に RJ45 と受信回路 (16-3) を置く行が足りない
- Tang Nano 20K は USB-C を左にして、ピンを E〜X 列の 3 行と 11 行に挿す。上の 11 行には並び 40〜21 のピンが左から続き、
  **右の端に GND26 (S 列)・3V3 (T 列)・IO72 (U 列)・IO71 (V 列) がまとまる**。左の端は `5V` (E 列、並び 40) と GND39 (F 列、並び 39)
- RJ45 は 5-2 と同じ場所 (ヘッダを H 列の 24〜17 行、キットの基板とジャックは A〜H 列の 16〜25 行)。その範囲には部品も線も置かない
- ピン 1 (H24) の白い線は 24 行を走り、R2 (Q〜T 列) を通って V 列を下り、IO71 (`v11`) へ。
  ピン 2 (H23) の緑の線は 23 行を走り、R1 (Q〜T 列) を通って U 列を下り、IO72 (`u11`) へ。
  **2 本は交差しない** (5-2 は GP16・GP17 の並びのせいで 1 か所跨いだ。FPGA はピンを選べるので、跨がない並びにした)
- **送信の 2 本は、3V3 と GND26 のすぐ右のピンにした。** RJ45 のピン 1・2 (送信) はピン 3・6 (受信) の上にあるので、送信の 2 本は受信回路を
  外から囲む形になる。囲みの内側に 3.3 V と GND のピンが入るので、16-3 で足す受信回路の電源は送信の線を跨がない
- 橙と青の丸 (`u24`・`u23`) が、オシロの 1+ と 1− を当てる所 (抵抗の先 = 線路の側)。ロジアナの DIO0〜DIO2 は Tang Nano 20K の
  IO72・IO71・IO42 (I 列の 11 行) のピンに直接当て、GND は並び 26 のピン (S 列の 11 行)
- 12〜22 行の I〜T 列は空けてある。16-3 の受信回路 (100 Ω の終端と 74HC14) を置く場所
- 電池の配線は 8-3 の「電池で動かす」と同じ考え。電池は基板の下に置き、+ を C2 に入れ、D1 (1N5819。C2 がアノード、帯の側のカソードが C6) を通して
  C 列を上り、12 行を右へ E12、E 列を下りて 5V (E11) へ。電池の − は B2 に入れ、B 列を上って 13 行を右へ F13、F 列を下りて GND39 (F11) へ。
  **どの線とも交わらない** (B・C 列は 20K の USB-C の左に空いている)。
  赤は電池から `5V` までの線だけで、FPGA の IO には引かない (約 4.2 V。計算値)。
  D1 は USB と電池を同時につないだときの逆流止め。`5V` から入れて動くかは確かめていない (8-3)
- Tang Nano 20K の使わないピンは ERC が言い続けるので `style: check: off` で検査を外した。つなぐ 2 本は check のネットリストで確かめた。
  周波数は 10 MHz 以下、電圧は 3.3 V で、ユニバーサル基板の範囲に入る。R1・R2 から RJ45 までの 2 本は短くする

## Verilog

`pll60.v` は `gowin_pll -d "GW2AR-18 C8/I7" -i 27 -o 60 -m pll60 -f pll60.v` の出力のまま (中身は 8-10 の `pll108.v` と同じ形で、
`IDIV_SEL` 8・`FBDIV_SEL` 19・`ODIV_SEL` 16。置き場は `sim/01-link-pulse-pll60-20k.v`)。新しく書くのは `nlp_tx.v` と `top_nlp_20k.v`。
`nlp_tx.v` は 9K と 20K で同じで、ボードで替わるのは PLL の 1 つの値と、最上位のピンの番号だけ。

```verilog
// 60 MHz を 3 つに割って 20 MHz のシンボルの刻みを作り、16 ms ごとにリンクパルス (NLP) を出す。
// シンボルは 2 ビット: 00 = アイドル (差動 0 V)、01 = LOW (TX- が H)、10 = HIGH (TX+ が H)。番外 5-2 と同じ決め
module nlp_tx #(
    parameter INTERVAL_SYM = 320000   // リンクパルスの間隔。320,000 シンボル × 50 ns = 16 ms
) (
    input      clk,      // PLL の 60 MHz
    input      rst,      // 1 のあいだ止める
    output reg tx_p,     // TX+
    output reg tx_m,     // TX-
    output reg beat      // リンクパルスを 32 発出すごとに反転する (LED で約 1 Hz)
);
    reg [1:0]  phase;    // 0, 1, 2。2 のときが 1 シンボルの終わり
    reg [18:0] sym;      // 0 から INTERVAL_SYM - 1 まで
    reg [4:0]  count;    // リンクパルスを数える

    wire       sym_en = (phase == 2'd2);
    wire       last   = (sym == INTERVAL_SYM - 1);
    wire [1:0] symbol = (sym < 19'd2) ? 2'b10 : 2'b00;   // 先頭の 2 シンボル (100 ns) だけ HIGH

    always @(posedge clk)
        if (rst) begin
            phase <= 2'd0;
            sym   <= 19'd0;
            count <= 5'd0;
            beat  <= 1'b0;
            tx_p  <= 1'b0;
            tx_m  <= 1'b0;
        end else begin
            phase <= sym_en ? 2'd0 : phase + 2'd1;
            if (sym_en) begin
                {tx_p, tx_m} <= symbol;
                sym <= last ? 19'd0 : sym + 19'd1;
                if (last) begin
                    count <= count + 5'd1;
                    if (count == 5'd31) beat <= ~beat;
                end
            end
        end
endmodule
```

- `phase` が 60 MHz を 3 つに割り、`sym_en` が 3 クロックに 1 回だけ 1 になる。**クロックを割って別のクロックを作らず、
  同じ 60 MHz のまま「3 回に 1 回だけ動く」ようにする** (クロックイネーブル。9 章)。16-3 の受信も同じ 60 MHz で動かせる
- `tx_p` と `tx_m` は同じクロックのフリップフロップから出すので、2 本の変わり目がそろう。5-2 の PIO の `out pins, 2` に当たる
- シンボルの 2 ビットの決め (`00` `01` `10`) は 5-2 と同じにした。16-2 でフレームを足すとき、`symbol` の式にマンチェスターのシンボルを足すだけで済む
- `beat` は測るための線。リンクパルスの幅 (100 ns) と間隔 (16 ms) は 16 万倍違い、AD3 の Logic では 1 回で両方を撮れない (下の「計器の設定」)

```verilog
// Tang Nano 20K で 16-1 のリンクパルスを出す最上位。top_nlp (9K) と違うのはピンの番号だけ
module top_nlp_20k (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    output tx_p,       // IO71 (ヘッダの並び 23)。R2 (47 Ω) を通って RJ45 のピン 1
    output tx_m,       // IO72 (ヘッダの並び 24)。R1 (47 Ω) を通って RJ45 のピン 2
    output beat,       // IO42 (ヘッダの並び 36)。リンクパルス 32 発ごとに反転する。間隔を測る線
    output led_lock_n, // 15 番ピン。ボードの LED。PLL が locked したら点く
    output led_beat_n  // 16 番ピン。ボードの LED。beat と同じ動きを見る
);
    wire clk60;
    wire locked;
    reg  [1:0] rst_sync = 2'b11;   // locked を 60 MHz の FF 2 段で受けてからリセットに使う

    pll60 pll (.clock_in(clk), .clock_out(clk60), .locked(locked));

    always @(posedge clk60)
        rst_sync <= {rst_sync[0], ~locked};

    nlp_tx nlp (.clk(clk60), .rst(rst_sync[1]), .tx_p(tx_p), .tx_m(tx_m), .beat(beat));

    assign led_lock_n = ~locked;
    assign led_beat_n = ~beat;
endmodule
```

- 20K の LED (15〜20 番) も 0 で点く (8-2) ので、`led_lock_n` と `led_beat_n` は 9K と同じ向きのまま。置き場は `sim/01-link-pulse-20k.v`

制約ファイル `top.cst`。TX の 2 本だけ `DRIVE=24` (GW2AR-18 の LVCMOS33 も 4〜24 mA から選べる。8-17)。置き場は `sim/01-link-pulse-20k.cst`。

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "tx_p" 71;
IO_PORT "tx_p" IO_TYPE=LVCMOS33 DRIVE=24;
IO_LOC "tx_m" 72;
IO_PORT "tx_m" IO_TYPE=LVCMOS33 DRIVE=24;
IO_LOC "beat" 42;
IO_PORT "beat" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "led_lock_n" 15;
IO_PORT "led_lock_n" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "led_beat_n" 16;
IO_PORT "led_beat_n" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
```

### lint とシミュレーション

```bash
# WSL2 の bash
verilator --lint-only -Wall nlp_tx.v
verilator --binary --timing --top-module tb_nlp tb.v nlp_tx.v
./obj_dir/Vtb_nlp
```

`nlp_tx.v` は警告 0 件。PLL の中身はシミュレーションできない (8-10) ので、`nlp_tx` だけを 60 MHz に当たるクロックで動かし、
変わり目の間のクロックを数えた (試験台は `sim/01-link-pulse-tb.v`)。

```text
立ち下がり: 幅 6 クロック
立ち上がり: 前の立ち上がりから 960000 クロック
立ち下がり: 幅 6 クロック
立ち上がり: 前の立ち上がりから 960000 クロック
立ち下がり: 幅 6 クロック
beat の反転: 前の反転から 30720000 クロック (リンクパルス 64 発め)
beat の反転: 前の反転から 30720000 クロック (リンクパルス 96 発め)
TX- が H だったクロックの数: 0
```

60 MHz の 1 クロックは 16.67 ns なので、6 クロックは 100 ns、960,000 クロックは 16 ms、30,720,000 クロックは 512 ms (計算値)。

## 合成・配置配線

8-4 と同じ手順で、機種の名前は 8-25 の「4 手の打ち方」のとおり。配置配線のクロックの指定は PLL の出力の 60 MHz にした。4 行目の書き込みは**未実行**。

```bash
# WSL2 の bash
yosys -p "read_verilog top_nlp_20k.v pll60.v nlp_tx.v; synth_gowin -family gw2a -top top_nlp_20k -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 60
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

| 見る所 | 結果 |
| --- | --- |
| nextpnr の使った量 | IOB 6 / 66・LUT4 82 / 20,736・ALU 46 / 15,552・DFF 30 / 15,552・**rPLL 1 / 2** |
| `pnr.json` の rPLL の設定 | `FCLKIN` 27.0・`IDIV_SEL` 8・`FBDIV_SEL` 19・`ODIV_SEL` 16 |
| 60 MHz の最高の周波数の見積り | 223.11 MHz (PASS at 60.00 MHz) |
| `top.fs` の大きさ | 4,618,824 バイト |

### Tang Nano 9K で組むとき

<details><summary>9K の回路図・実体配線図・ピンの表・PLL の表・最上位と制約・合成の結果 (図6・図7)</summary>

9K (8-2) でも回路と基板の大きさ (9×7 cm 横置き) は同じで、RJ45 と R1・R2 と送信の白と緑の線も同じ穴である。
違うのは Tang Nano 9K の挿す場所と使うピン、電池の置き場所 (右上)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/16-ethernet-10base-t/circuit/01-link-pulse-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図6 Tang Nano 9K で組むとき。IO32・IO31 と抵抗 2 本で送る
parts:
  U1: tang-nano-9k 3,6
  R1: resistor 6.5,7 8.5,7 47
  R2: resistor 6.5,8.5 8.5,8.5 47
  J1:
    type: device
    at: 11.5,7.25
    label: RJ45 (105404)
    pins: [P2, P1, P3, P6]
  LA:
    type: device
    at: 8,3.5
    label: AD3 Logic
    pins: [DIO2, DIO0, DIO1, GND]
  SC:
    type: device
    at: 12,9.75
    label: AD3 Scope
    pins: [1-, 1+]
  G1: ground 4.5,9.75
  G2: ground 6.75,5
wires:
  - U1.IO31 -| 5.5,8.25
  - 5.5,8.25 -- 5.5,7 -- 5.75,7
  - 5.75,7 -- 6.5,7
  - U1.IO32 -| 6.25,8.5
  - 6.25,8.5 -- 6.5,8.5
  - J1.P2 -| 10.25,7
  - 10.25,7 -- 8.5,7
  - 8.5,8.5 -- 9.25,8.5
  - 9.25,8.5 -- 9.75,8.5
  - J1.P1 -| 9.75,8.5
  - U1.IO48 -| 4.5,7.75
  - LA.DIO2 -| 4.5,7.75
  - LA.DIO0 -| 5.75,7
  - LA.DIO1 -| 6.25,8.5
  - LA.GND -| 6.75,5
  - U1.GND -| 4.5,9.75
  - SC.1+ -| 9.25,8.5
  - SC.1- -| 10.25,7
notes:
  - text 4.5,10.75 small left: IO32 が tx_p (TX+)、IO31 が tx_m (TX-)、IO48 が beat
  - text 4.5,11.25 small left: 差動の振幅は 3.3 V の 100 / 194 で 1.70 V (内部抵抗 0 の計算)
```

</details>

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/16-ethernet-10base-t/perfboard/01-link-pulse-2.svg)

<details><summary>図の元 (perf フェンス)</summary>

```perf
# ユニバーサル基板の実体配線図 (tommie-fence の perf フェンス)
title: 図7 Tang Nano 9K と送信回路のユニバーサル基板 (9×7 cm 横置き、部品面)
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
wires:
  - h24 -- q24 white
  - t24 -- x24 white
  - x24 -- x11 white
  - h23 -- q23 green
  - t23 -- w23 green
  - w23 -- w11 green
  # 電池: + は D1 を通って 5V (並び 31、t11) へ。- は GND (並び 26、y11) へ
  - BAT.+ -- ab22 red
  - ab18 -- t18 red
  - t18 -- t11 red
  - y11 -- y13 black
  - y13 -- ac13 black
  - BAT.- -- ac13 black
notes:
  - mark u24 orange
  - mark u23 blue
  - text l-1 black: 橙の丸 (U24) はオシロの 1+ (TX+)、青の丸 (U23) は 1- (TX-)
unused: [J1.P3, J1.P4, J1.P5, J1.P6, J1.P7, J1.P8]
```

</details>

| 信号 | 20K のピン (ヘッダの番号) | 9K のピン (ヘッダの番号) |
| --- | --- | --- |
| `tx_p` (TX+) | IO71 (並び 23) | IO32 (並び 27) |
| `tx_m` (TX−) | IO72 (並び 24) | IO31 (並び 28) |
| `beat` | IO42 (並び 36) | IO48 (並び 30) |
| `clk` (ボードの 27 MHz) | 4 | 52 |
| `led_lock_n`・`led_beat_n` (ボードの LED) | 15・16 | 10・11 |
| `5V` (電池の +) | 並び 40 | 並び 31 |
| GND | 並び 39 (電池)・並び 26 (測る) | 並び 26 |

- Tang Nano 9K は USB-C を左にして、ピンを C〜Z 列の 2 行と 11 行に挿す (図7)。9K はピンの 2 列の間が 9 ピッチで、ピン 24 本と両端の張り出しで 28 列分ある。
  上の 11 行には並び 48〜25 のピンが左から続き、**右の端に IO48 (U 列)・IO49 (V 列)・IO31 (W 列)・IO32 (X 列)・GND (Y 列)・3V3 (Z 列) がまとまる**
- **11 行の D〜K 列 (IO86〜IO79) は 1.8 V のピン**。何もつながない (8-5)。L〜S 列 (IO77〜IO70) は HDMI の口と共用で、これも使わない
- 9K では送信の 2 本 (W・X 列) が、信号のピンのうち一番右になる。囲みの内側の IO48・IO49 を、受信 (16-3) と測る線に残した。
  3V3 と GND のピン (Z・Y 列) は送信のピンの外側にあるので、16-3 で受信回路の電源を入れるときは送信の 2 本を跨ぐ
- 電池は右上に置く。+ を AB22 に入れ、D1 (AB22 がアノード、AB18 がカソード) を通して 18 行を左へ (W・X 列の送信の 2 本を渡るので被覆線にする)、
  T 列を下りて 5V (T11) へ。電池の − は AC13 に入れ、13 行を左へ Y13、Y 列を下りて GND (Y11) へ。
  T 列の 11〜18 行は電池の赤の線が通るので、16-3 の部品はこの列を避ける
- 9K の `pll60.v` は `gowin_pll -d "GW1NR-9 C6/I5" -i 27 -o 60 -m pll60 -f pll60.v` の出力 (`IDIV_SEL` 8・`FBDIV_SEL` 19・`ODIV_SEL` 8、置き場は `sim/01-link-pulse-pll60.v`)。
  PFD の範囲は 3〜400 MHz (GW1NR-9 のデータシート DS117) で、60 MHz の 3.0 MHz はここでも下限ちょうど

9K の `gowin_pll -d "GW1NR-9 C6/I5"` の表。20K の表と違うのは 60・100・120 MHz の `ODIV_SEL` と VCO だけ。

| 頼んだ周波数 | 作れた周波数 | `IDIV_SEL` | `FBDIV_SEL` | `ODIV_SEL` | PFD | VCO |
| --- | --- | --- | --- | --- | --- | --- |
| 20 MHz | **20.25 MHz** | 3 | 2 | 32 | 6.75 MHz | 648 MHz |
| 40 MHz | **40.5 MHz** | 1 | 2 | 16 | 13.5 MHz | 648 MHz |
| 60 MHz | 60.000 MHz | 8 | 19 | 8 | 3.0 MHz | 480 MHz |
| 80 MHz | **81 MHz** | 0 | 2 | 8 | 27 MHz | 648 MHz |
| 100 MHz | **100.286 MHz** | 6 | 25 | 4 | 3.857 MHz | 401.14 MHz |
| 120 MHz | 120.000 MHz | 8 | 39 | 4 | 3.0 MHz | 480 MHz |

9K の最上位 `top_nlp` (置き場は `sim/01-link-pulse.v`)。`nlp_tx` は 1 行も変えない。

```verilog
// 27 MHz を PLL で 60 MHz にし、リンクパルスを IO32 (TX+)・IO31 (TX-) に出す
module top_nlp (
    input  clk,        // 52 番ピン。ボードの 27 MHz
    output tx_p,       // IO32。R2 (47 Ω) を通って RJ45 のピン 1
    output tx_m,       // IO31。R1 (47 Ω) を通って RJ45 のピン 2
    output beat,       // IO48。リンクパルス 32 発ごとに反転する。間隔を測る線
    output led_lock_n, // 10 番ピン。PLL が locked したら点く
    output led_beat_n  // 11 番ピン。beat と同じ動きを LED で見る
);
    wire clk60;
    wire locked;
    reg  [1:0] rst_sync = 2'b11;   // locked を 60 MHz の FF 2 段で受けてからリセットに使う

    pll60 pll (.clock_in(clk), .clock_out(clk60), .locked(locked));

    always @(posedge clk60)
        rst_sync <= {rst_sync[0], ~locked};

    nlp_tx nlp (.clk(clk60), .rst(rst_sync[1]), .tx_p(tx_p), .tx_m(tx_m), .beat(beat));

    assign led_lock_n = ~locked;
    assign led_beat_n = ~beat;
endmodule
```

9K の制約ファイル (置き場は `sim/01-link-pulse.cst`):

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "tx_p" 32;
IO_PORT "tx_p" IO_TYPE=LVCMOS33 DRIVE=24;
IO_LOC "tx_m" 31;
IO_PORT "tx_m" IO_TYPE=LVCMOS33 DRIVE=24;
IO_LOC "beat" 48;
IO_PORT "beat" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "led_lock_n" 10;
IO_PORT "led_lock_n" PULL_MODE=UP DRIVE=8;
IO_LOC "led_beat_n" 11;
IO_PORT "led_beat_n" PULL_MODE=UP DRIVE=8;
```

9K の合成・配置配線は、機種の名前を替えて打つ。

```bash
# WSL2 の bash
yosys -p "read_verilog top_nlp.v pll60.v nlp_tx.v; synth_gowin -top top_nlp -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=top.cst --freq 60
gowin_pack -d GW1N-9C -o top.fs pnr.json
openFPGALoader -b tangnano9k top.fs
```

| 見る所 | 結果 |
| --- | --- |
| nextpnr の使った量 | IOB 6 / 71・LUT4 82 / 8,640・ALU 46 / 6,480・DFF 30 / 6,480・**rPLL 1 / 2** |
| `pnr.json` の rPLL の設定 | `FCLKIN` 27.0・`IDIV_SEL` 8・`FBDIV_SEL` 19・`ODIV_SEL` 8 |
| 60 MHz の最高の周波数の見積り | 133.14 MHz (PASS at 60.00 MHz) |

計器の設定と見るべき値は、ピンと LED の番号を上の表で読み替える (ロジアナの GND は Y11)。

</details>

## 計器の設定

計器は Analog Discovery 3。ピンの H と L は Logic (3.3 V、125 MS/s)、線路の差動の波形は Scope (BNC アダプタ基板、1 MΩ、差動入力) で見る。
どちらも 10 MHz 以下の信号なので範囲に入る。

| 項目 | 設定 |
| --- | --- |
| Logic (幅を見る。図3) | DIO1 = IO71 (`tx_p`)、DIO0 = IO72 (`tx_m`)、GND = Tang Nano 20K の GND (並び 26)。125 MS/s (8 ns)。トリガは DIO1 の立ち上がり |
| Logic (間隔を見る。図4) | DIO2 = IO42 (`beat`)。1 kS/s。トリガは DIO2 の立ち上がり |
| Scope ch1 (図5) | 1+ を R2 の先 (TX+)、1− を R1 の先 (TX−)。GND はつながない。500 mV/div、0 V を下から 1 目盛 |
| Scope のトリガと時間軸 | Normal、ch1 立ち上がり 0.85 V。100 ns/div |

- **幅と間隔は別々に撮る。** AD3 の Logic は 1 本 32,768 標本までなので、125 MS/s で撮れる長さは 262 µs (マイクロ秒)。
  16 ms の間隔を 1 回で撮るには 1 MS/s ほどに下げることになり、そこでは幅 100 ns のパルスが標本の間に落ちる
- そこで間隔は `beat` で測る。`beat` はリンクパルス 32 発ごとに反転するので、周期は 64 発分 = 1.024 s。測った周期を 64 で割れば間隔になる

### Logic に見えるはずの画面

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/16-ethernet-10base-t/logic/01-link-pulse-1.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図3 リンクパルス — tx_p だけが 100 ns の間 H
device: ad3
time: 100ns/div
sample: 125MHz
signals:
  tx_p: dio1 pulse 300ns 100ns
  tx_m: dio0 low
cursors: [350ns, 450ns]
trigger: tx_p rising at 300ns
```

</details>

X1 (350 ns) はパルスの中、X2 (450 ns) はパルスが終わった後に置いた。ΔX (Δ はデルタ) = 100 ns がパルスの幅と同じ長さ。
125 MS/s では 100 ns が 12 か 13 標本で、幅は 8 ns 刻みで読める。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/16-ethernet-10base-t/logic/01-link-pulse-2.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図4 beat はリンクパルス 32 発ごとに反転する — 周期 1.024 s
device: ad3
time: 200ms/div
start: -200ms
sample: 1kHz
signals:
  beat: dio2 clock 0.9765625Hz
cursors: [256ms, 1.28s]
trigger: beat rising at 0s
```

</details>

カーソルは H の真ん中 (立ち上がりから 256 ms 後) に、1 周期あけて置いた。ΔX が周期 (1.024 s) で、64 で割ると 16.0 ms。

### Scope に見えるはずの画面

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/16-ethernet-10base-t/scope/01-link-pulse.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図5 線路のリンクパルス — 幅 100 ns、振幅は内部抵抗 0 の計算で 1.7 V
time: 100ns/div
trigger: ch1 rising 0.85V at -3div
ch1: {wave: pulse 62.5Hz 0.85V offset 0.85V duty 0.000625%, range: 500mV/div, position: -3div}
cursors: [0, 100ns]
measure: [vmax, vmin]
```

</details>

理想の方形で描いた。実物は角が丸く、振幅は 1.45〜1.70 V の間に来る見積り (回路図の節)。
相手のパルストランスを通った後の形 (負に振れてから戻る。5-1) は、ルータの側でしか見えない。

## 見るべき値

計算値と道具の値。実機で測っていない。

| 何を | 値 | 根拠 |
| --- | --- | --- |
| PLL の出力 | 60.000 MHz (PFD 3.0 MHz、VCO 960 MHz。9K は VCO 480 MHz) | `gowin_pll` の出力 |
| ボードの LED (15 番) | PLL が locked してから点く | `led_lock_n = ~locked` |
| ボードの LED (16 番) | 約 1 Hz で点滅 (0.512 s ごとに反転) | `beat` |
| リンクパルスの幅 (図3・図5 の ΔX) | 100 ns (6 クロック) | 試験台の「幅 6 クロック」 |
| リンクパルスの間隔 | 16.0 ms (960,000 クロック)。規格は 16 ms ± 8 ms | 試験台と、図4 の ΔX ÷ 64 |
| `beat` の周期 (図4 の ΔX) | 1.024 s (1/ΔX は 0.977 Hz) | 30,720,000 クロック × 2 |
| 線路の差動の振幅 (図5 の Vmax) | 1.45〜1.70 V (見積り) | 3.3 V × 100 ÷ (194〜227) |
| ルータの LAN ポートの LED | 点く (10 Mb/s、半二重) | 並列検出。リンクパルスを続けて受けてから |
| nextpnr の使った量 | LUT4 82・DFF 30・rPLL 1 / 2 (9K も同じ) | 配置配線の出力 |

実際の周波数と間隔は、ボードの発振器のずれ (ppm) の分だけずれる。ルータの LED が点いても、この題では何も届かない (フレームを送っていない)。

## 動かないとき

上から順に見ると、原因を 1 か所に絞れる。

1. **15 番の LED が点かない** — PLL が locked していない。PFD が下限ちょうどなので、まずここを疑う。
   `pll60.v` を 8-10 の 20K の `pll108.v` (PFD 27 MHz) に替えて LED が点くなら PLL の設定の問題。
   その場合の 60 MHz の作り方 (180 MHz を作って 3 分周の出力 `CLKOUTD3` を使う。PFD 9 MHz) は、この題では試していない
2. **15 番は点くが 16 番が点滅しない** — `nlp_tx` が動いていない。リセット (`rst_sync`) を見る
3. **16 番は点滅するが、図3 のパルスが IO71 に出ない** — 制約ファイルのピンの番号を見る (番号は FPGA のピンの番号。8-5)
4. **IO71 にパルスは出るが、R2 の先 (図5) に出ない** — 抵抗と RJ45 までの配線。RJ45 のピン 1・2 の導通は 5-1 の確かめ方で見る
5. **図5 は出るが、ルータの LED が点かない** — TX+ と TX− の入れ違い (パルスが負になる)、ケーブル、相手のポートが 10 Mb/s を受けるかを見る。
   ここまで合っていて点かなければ振幅の不足を疑い、R1・R2 を 33 Ω に下げる (ピンの電流が増えるので、24 mA の設定のまま)

## シミュレーションでの確かめ (対象外を含む)

Verilator 5.053・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack (Apicula 0.37.dev29)・`gowin_pll` (OSS CAD Suite) で、本文と 9K の小節のファイルを走らせた。
置き場は `sim/01-link-pulse-nlp.v` `sim/01-link-pulse-tb.v`、20K は `sim/01-link-pulse-20k.v` `sim/01-link-pulse-pll60-20k.v` `sim/01-link-pulse-20k.cst`、
9K は `sim/01-link-pulse.v` `sim/01-link-pulse-pll60.v` `sim/01-link-pulse.cst`。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`nlp_tx.v`、`-Wall`) | 警告 0 件 | 0 件 (ファイル名とモジュール名の違いの警告は `-Wno-DECLFILENAME` で外した) | 合った |
| lint (最上位と `pll60.v` を合わせて) | (記載なし) | `pll60.v` に出力の空きの警告 3 件。`rPLL` のモデルが無く MODMISSING で止まる (8-10 と同じ) | 対象外 |
| リンクパルスの幅 | 100 ns | 6 クロック | 合った |
| リンクパルスの間隔 | 16 ms | 960,000 クロック | 合った |
| `beat` の反転の間隔 | 512 ms | 30,720,000 クロック | 合った |
| TX− が H になる | ならない | 0 クロック | 合った |
| `gowin_pll` の表 (GW2AR-18 C8/I7) | 6 行 | 6 行とも同じ (2026-12-14) | 合った |
| 20K の合成 (`-family gw2a`) | (記載なし) | LUT1 15・LUT2 6・LUT3 1・LUT4 14・MUX2_LUT5 9・ALU 42・DFF 30 (DFFR 2・DFFRE 26・DFFS 2)・rPLL 1 | 参考 |
| 20K の nextpnr の使用量 (`GW2AR-LV18QN88C8/I7`) | IOB 6・LUT4 82・ALU 46・DFF 30・rPLL 1 / 2 | 同じ | 合った |
| 20K の `pnr.json` の rPLL の設定 | `IDIV_SEL` 8・`FBDIV_SEL` 19・`ODIV_SEL` 16 | 同じ | 合った |
| 20K の 60 MHz の最高の周波数 | 223.11 MHz | 223.11 MHz (PASS at 60.00 MHz。2 回走らせて同じ) | 合った |
| 20K の `top.fs` | 4,618,824 バイト | 同じ | 合った |
| `gowin_pll` の表 (GW1NR-9 C6/I5、9K の小節) | 6 行 | 6 行とも同じ | 合った |
| 9K の nextpnr の使用量 | IOB 6・LUT4 82・ALU 46・DFF 30・rPLL 1 / 2 | 同じ | 合った |
| 9K の `pnr.json` の rPLL の設定 | `IDIV_SEL` 8・`FBDIV_SEL` 19・`ODIV_SEL` 8 | 同じ | 合った |
| 9K の 60 MHz の最高の周波数 | 133.14 MHz | 133.14 MHz (PASS at 60.00 MHz) | 合った |
| 線路の差動の振幅 (内部抵抗 0) | 1.70 V | 番外 5-2 の LTspice (1.701 V) と同じ回路・同じ値 | 5-2 で確かめ済み |

確かめていない数: 60 MHz が実際に出ること (PLL の中身はシミュレーションできない。`gowin_pll` の一覧では GW2AR-18 は「untested」)、ピンの出力の抵抗と線路の振幅、ルータがリンクすること、AD3 の測定。
20K のピン (IO71・IO72・IO42) がボードの上で何にもつながっていないことは、Sipeed の回路図 (v3921) の字で読んだだけで、実物の基板では確かめていない。

## 出典

回路は [kingyoPiyo/Pico-10BASE-T](https://github.com/kingyoPiyo/Pico-10BASE-T) (MIT License) の方式 (抵抗 47 Ω × 2 で直に送る) を番外 5-2 から引き継いだ。Verilog は自作。

- [fpga4fun.com の 10BASE-T FPGA interface](https://www.fpga4fun.com/10BASE-T.html) — FPGA の 2 本のピンで 10BASE-T を送る先行例。20 MHz のクロックとカウンタでリンクパルスを作る。この題は 27 MHz のボードに合わせて 60 MHz から作り直した
- [GW2AR series of FPGA Products Data Sheet (DS226)](https://cdn.gowinsemi.com.cn/DS226E.pdf) — 20K の PLL の範囲 (PFD 3〜500 MHz・VCO 500〜1250 MHz。8-10) と、LVCMOS33 の出力の強さ (4・8・12・16・24 mA。8-17)
- [GW1NR series of FPGA Products Data Sheet (DS117)](http://cdn.gowinsemi.com.cn/DS117E.pdf) — 9K の PLL の範囲 (PFD 3〜400 MHz・VCO 400〜1200 MHz・CLKOUT 3.125〜600 MHz) と、LVCMOS33 の出力の強さ (4・8・12・16・24 mA)
- [Sipeed の Tang Nano 20K の回路図 (v3921)](https://dl.sipeed.com/shareURL/TANG/Nano_20K/2_Schematic) — ヘッダのピンがボードの上で何につながるか (IO52・IO53 の DDC のプルアップ、IO79 の WS2812、IO49 の LCD のバックライト、IO75・IO76・IO86 の BL616、IO51・IO54〜IO56 の音声)。
  20K のクロック (4 番) と LED (15〜20 番) は Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の制約ファイル (8-25)
- [Apicula](https://github.com/YosysHQ/apicula) の `gowin_pll` — PLL の設定値。データシートと同じ範囲の表を持つ
- [UNH-IOL の 10BASE-T MAU の試験仕様 (v5.1)](https://www.iol.unh.edu/sites/default/files/testsuites/ethernet/CL14_MAU/MAU_Test_Suite_v5.1.pdf) — リンクパルスの間隔 (16 ms ± 8 ms)、送信の振幅 (2.2〜2.8 V)、受信が受ける振幅 (585 mV〜3.1 V)。IEEE 802.3 の 14 節の値を引いた試験の文書で、規格の本文は読んでいない
- [DP83848C のデータシート (Texas Instruments)](https://www.ti.com/lit/ds/symlink/dp83848c.pdf) — PHY が基準のクロックに求める精度 (25 MHz ± 50 ppm) とリンクパルスの幅 (100 ns)

---
book: fpga
chapter: 15
id: 15-8
title: 規模の差を数で見る — 同じ設計を 9K と 20K に合成して比べる
tier: 200
source: 自作
board: BB
device: FPGA
---

# 15-8 規模の差を数で見る — 同じ設計を 9K と 20K に合成して比べる

> [!WARNING]
> **この題は実機で組んでいない。** 4 つの設計を Tang Nano 9K と 20K の両方に向けて、合成・配置配線・ビットストリーム作りまで手元の PC で通した。
> 書き込みと、20K での動作は確かめていない。最高の周波数は道具の見積りで、測った値ではない。

Tang Nano 20K の LUT は 9K の 2.4 倍ある (8-2)。では、同じ回路を載せると何が変わるか。
この題では、これまでの題の設計を 4 つ選び、**Verilog を変えずに**両方のボードへ合成・配置配線して、使った量と最高の周波数を並べる。

分かることを先に書く。

- **使う量 (LUT・フリップフロップ・ブロック RAM の個数) はほとんど同じ。** 回路が同じなら、要る部品の数も同じ。変わるのは器の大きさ (分母) だけ
- **最高の周波数の見積りは 20K が 1.7〜2.0 倍。** 速度の等級が違う
- **そのまま移せない部品がある。** HDMI の差動の出力は、9K と 20K で部品の名前が違う

Analog Discovery 3・Logic の図は入れない (合成と配置配線の報告を比べる題で、測る信号が無い)。実体配線図は、2 つのボードを電池で動かす配線 (図1・図2) だけを描く。

## 比べる 4 つの設計

| 設計 | 元の題 | 何が入っているか |
| --- | --- | --- |
| blink | 8-4 (20K は 8-25) | 24 ビットのカウンタ 1 個 |
| echo | 8-26 | UART の送信と受信 |
| hdmi | 8-19 | PLL・画面の走査・TMDS の符号器 3 つ・10 ビットの並べ直し (OSER10) |
| rv | 11-17 | PicoRV32 (RISC-V の CPU)・4 KB の RAM・UART の送信 |

## 20K への移し方

8-25 で見たとおり、20K はクロック・LED・USB シリアルのピンの番号が違い、ボタンは押すと 1 になる。
9K の最上位を書き直さずに済むよう、**9K の最上位を箱ごと入れて、ボタンだけ反転する包み**を書いた。echo の物を示す (hdmi と rv も同じ形)。

```verilog
// 8-26 のエコー。AD3 へ出す写し (rxd_mon・txd_mon) は 20K ではつながない
module top20k (
    input  clk,        // 4 番ピン。27 MHz
    input  btn,        // 88 番ピン。S1 (押すと 1)
    input  rxd,        // 70 番ピン。PC → FPGA
    output txd,        // 69 番ピン。FPGA → PC
    output err_n       // 15 番ピン。LED (0 で点く)
);
    /* verilator lint_off PINCONNECTEMPTY */
    top u (.clk(clk), .rst_n(~btn), .rxd(rxd), .txd(txd), .err_n(err_n), .rxd_mon(), .txd_mon());
    /* verilator lint_on PINCONNECTEMPTY */
endmodule
```

20K の側の制約ファイルは、ピンの番号を 20K の物に替える。

| 信号 | 9K | 20K |
| --- | --- | --- |
| クロック (27 MHz) | 52 番 | 4 番 |
| ボタン | 4 番 (押すと 0、`PULL_MODE=UP`) | 88 番 (押すと 1、`PULL_MODE=DOWN`) |
| USB シリアル (FPGA → PC・PC → FPGA) | 17 番・18 番 | 69 番・70 番 |
| LED | 10 番から | 15 番から |
| HDMI のクロック (p・n) | 69 番・68 番 | 33 番・34 番 |
| HDMI のデータ 0・1・2 (p・n) | 71・70 / 73・72 / 75・74 番 | 35・36 / 37・38 / 39・40 番 |

rv は、9K ではヘッダへ出していた `uart_tx`・`pin0`・`dbg_trap` (11-17) を、20K ではボードの USB シリアル (69 番) と LED (15 番・16 番) に割り当てた。

### HDMI だけは部品の名前を替える

hdmi は、包みと制約ファイルだけでは通らなかった。配置配線は通るが、ビットストリーム作りで止まる。

```text
Exception: X23Y54/IOBA (tmds_clk_p_OBUF_O) cannot be placed - location is a True LVDS pin
```

差動の出力には 2 種類ある。

| 部品 | 中身 | 制約の `IO_TYPE` | 使うボード |
| --- | --- | --- | --- |
| `ELVDS_OBUF` | ふつうの出力 2 本を逆向きに振って差動に見せる | `LVDS25E` | 9K (8-19) |
| `TLVDS_OBUF` | FPGA の中の差動の出力の回路 | `LVDS25` | 20K |

20K の HDMI の受け口につながるピンは、`TLVDS_OBUF` の側のピンである。Sipeed の 20K の例の制約ファイルも `LVDS25` と書いている。
そこで 20K の側だけ、`top_hdmi` の中の `ELVDS_OBUF` を `TLVDS_OBUF` に書き替えた (ソースの 2 か所、部品は 4 個。ピンの名前 `I`・`O`・`OB` は同じ)。
**Verilog が同じでも、ピンにつながる部品はボードの配線で決まる。** PLL の設定 (`IDIV_SEL` = 2・`FBDIV_SEL` = 13・`ODIV_SEL` = 4) は、
`gowin_pll` で両方の機種に同じ値が出たので、そのまま使った (VCO は 504 MHz。20K の下限 500 MHz のすぐ上)。

書き替えた 20K の HDMI で絵が出るかは**確かめていない**。この題では数を比べるためにビットストリームまで通しただけである。

## 動かす

4 つの設計 × 2 つのボードを 1 本の台本で回す。

```bash
# WSL2 の bash
PICORV32=<picorv32.v の置き場> sh sim/08-size-run.sh
```

1 つぶんの打ち方は 8-4・8-25 と同じ。20K は 3 か所が替わる。

```bash
# WSL2 の bash
yosys -p "read_verilog -DWRAP_ECHO top.v echo_top.v uart_tx.v uart_rx.v wrap20k.v; \
          synth_gowin -family gw2a -top top20k -json echo-20k.json; stat"
nextpnr-himbaechel --json echo-20k.json --write echo-20k-pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
    --vopt cst=echo-20k.cst --freq 27
gowin_pack -d GW2A-18C -o echo-20k.fs echo-20k-pnr.json
```

- `-DWRAP_ECHO` は、包みのファイル (3 つの包みを `ifdef` で分けてある) から echo の物を選ぶ
- 配置配線は、置き方を決める乱数の種 (`--seed`) で結果が動く。台本は種なし・1・2・3 の 4 回を回して、最高の周波数の幅を出す

## 電池で動かす

図1・図2 は、書き込んだあとのボードを単 3 電池 3 本 (4.5 V) で動かす配線。2 つのボードで `5V` と `GND` のピンの位置が違うので、2 枚に分けて描く。
配線の形は同じで、ボードを 10 列から挿し、左の 1〜9 列を電池とダイオードに空ける。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/breadboard/08-size-9k-vs-20k-1.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図1 Tang Nano 9K を単 3 電池 3 本で動かす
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

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/breadboard/08-size-9k-vs-20k-2.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 Tang Nano 20K を単 3 電池 3 本で動かす
board: full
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
  D1: schottky c1 c5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
```

</details>

- 電池の + は 1 列 (`a1`) へ入れ、ショットキーダイオード D<sub>1</sub> (1N5819。`c1` がアノード、帯の側のカソードが `c5`) を通して
  上の + レール (`a5` から) へ。+ レールからボードの `5V` へ赤の線を下ろす (9K は 31 番ピンの 27 列、20K は 40 番ピンの 10 列)。
  電池の − は上の − レールへ、ボードの `GND` も − レールへ (9K は 26 番ピンの 32 列、20K は 39 番ピンの 11 列)
- **D<sub>1</sub> は、USB のケーブルと電池を同時につないだとき、USB の 5 V が電池へ流れ込むのを止める** (01-circuits 11-11 で Pico 2 の VSYS に入れたのと同じ考え)。
  電池の 4.5 V は D<sub>1</sub> で 0.3 V ほど下がり、`5V` には約 4.2 V が入る (計算値)。USB をつなぐと USB の 5 V のほうが高いので、ボードは USB から電気を取る
- USB-C のケーブルは書き込みのとき (図の左) だけ要る
- **`5V` のピンから入れた電気でボードが動くか、4.2 V でボードの中の電源 (3.3 V ほか) が出るかは確かめていない** (ボードの回路図を読めていない)。
  動かないときは、ニッケル水素電池 4 本 (4.8 V) に替えるか、USB-C から給電する
- ブレッドボードを流れるのはボードの電流 (100 mA 前後の見込み。測っていない) だけで、板の範囲 (1 穴 200 mA・全体 500 mA) に収まる

## 見るべき値 — 使った量

nextpnr の `Device utilisation` の数 (種なしの回)。( ) の中は器に対する割合。

| 設計 | ボード | LUT4 | フリップフロップ (DFF) | 桁上げ (ALU) | ブロック RAM | IOB |
| --- | --- | --- | --- | --- | --- | --- |
| blink | 9K | 42 (0.5 %) | 25 (0.4 %) | 26 | 0 | 4 |
| blink | 20K | 40 (0.2 %) | 25 (0.2 %) | 26 | 0 | 3 |
| echo | 9K | 112 (1.3 %) | 75 (1.2 %) | 32 | 0 | 7 |
| echo | 20K | 117 (0.6 %) | 75 (0.5 %) | 32 | 0 | 5 |
| hdmi | 9K | 336 (3.9 %) | 55 (0.8 %) | 178 | 0 | 10 |
| hdmi | 20K | 335 (1.6 %) | 70 (0.5 %) | 178 | 0 | 10 |
| rv | 9K | 2,077 (24.0 %) | 820 (12.7 %) | 398 | 2 (26 個の 7.7 %) | 5 |
| rv | 20K | 2,111 (10.2 %) | 819 (5.3 %) | 398 | 2 (46 個の 4.3 %) | 5 |
| 器の大きさ | 9K | 8,640 | 6,480 | 6,480 | 26 個 | 276 |
| 器の大きさ | 20K | 20,736 | 15,552 | 15,552 | 46 個 | 384 |

- **個数はほぼ同じで、割合が 2.4 分の 1 になる。** LUT4 の差は 1〜5 個 (rv で 34 個、1.6 %)。合成の道具が系列ごとに少し違う組み方を選ぶぶん
- **ALU は 4 つとも同じ数。** 足し算の桁の数は Verilog で決まる
- hdmi のフリップフロップだけ 55 と 70 で 15 個違う。合成の表 (`stat`) の数え方まで追っていないので、理由は**分からない**
- echo と blink の IOB が 20K で少ないのは、AD3 へ出す線 (`rxd_mon`・`txd_mon`・`blink_out`) を 20K ではつないでいないため
- rv の PicoRV32 は、LUT だけで数えると 9K に 4 個、20K に 9 個入る割合 (8,640 ÷ 2,077 と 20,736 ÷ 2,111。配線が混むので、実際に入る数はこれより少ない。見積り)
- hdmi は、表のほかに PLL を 1 個 (20K は 2 個のうち)、OSER10 を 3 個使う

## 見るべき値 — 最高の周波数と .fs

最高の周波数は nextpnr の見積り (`Max frequency`。配線を引いた後の値)。種なし・1・2・3 の 4 回の幅で書く。

| 設計 | 見るクロック | 9K | 20K | 比 (種なしの回) |
| --- | --- | --- | --- | --- |
| blink | 27 MHz | 153〜171 MHz | 276〜303 MHz | 1.78 倍 |
| echo | 27 MHz | 181〜199 MHz | 345〜380 MHz | 1.91 倍 |
| hdmi | 画素の 25.2 MHz | 83〜85 MHz | 144〜158 MHz | 1.73 倍 |
| rv | 27 MHz | 74〜84 MHz | 148〜156 MHz | 1.97 倍 |

| | 9K | 20K |
| --- | --- | --- |
| `.fs` の大きさ (blink・echo・hdmi) | 2,069,320 バイト | 4,618,782 バイト |
| `.fs` の大きさ (rv) | 3,556,680 バイト | 7,261,470 バイト |

- **20K は同じ回路で 1.7〜2.0 倍速い見積りになる。** 型番の末尾が速度の等級で、9K は C6/I5、20K は C8/I7
- 種を替えると、同じボードでも 1 割ほど動く。**1 回の数字で 2 つのボードの優劣や、書き方の良し悪しを決めない** (9-3)
- hdmi の報告に出るのは画素のクロックだけで、その 5 倍の 126 MHz のクロック (OSER10 の速い側) は報告に出ない
- `.fs` は器の全部の設定を書くので、小さい回路 3 つは同じ大きさになる。rv だけ大きいのは、ブロック RAM の中身 (プログラム) の行が足されるため
- どの設計も、27 MHz (hdmi は 25.2 MHz) に対して両方のボードで間に合う。**この 4 つを動かすだけなら 9K で足りる**

## どちらを選ぶか

この題の数から言えるのは次の 3 つ。メモリの違い (9K の PSRAM と 20K の SDRAM) は 15-2・15-3 で扱う。

| 条件 | 向くボード | 根拠 |
| --- | --- | --- |
| この本の第 8〜12 章の回路を動かす | 9K | 一番大きい rv でも LUT の 24 %。図と手順が 9K で書いてある |
| PicoRV32 より大きい CPU や、CPU と周辺をいくつも載せる | 20K | 同じ rv が LUT の 10 % で済む |
| 同じ回路をもっと速いクロックで動かす | 20K | 見積りの最高の周波数が 1.7〜2.0 倍 |

## シミュレーションでの確かめ

`sim/08-size-run.sh` を OSS CAD Suite の Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63・gowin_pack (Apicula 0.35.dev3) で走らせた。
置き場は `sim/08-size-run.sh` (台本)・`sim/08-size-wrap20k.v` (3 つの包み)・`sim/08-size-echo-20k.cst`・`sim/08-size-hdmi-20k.cst`・`sim/08-size-rv-20k.cst`。
設計の原本は元の題の `sim/` の物をそのまま読む (blink の 20K は 8-25 の `sim/25-tang-nano-20k-port-top.v` と `.cst`)。
回路の動きの試験は元の題 (8-4・8-25・8-26・8-19・11-17) にあり、この題では足していない。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`、echo と rv の包み) | (記載なし) | 警告 0 件 (rv は 11-16 の `lint.vlt` で PicoRV32 の中を外す) | 補足 |
| lint (hdmi の包み) | (記載なし) | **掛けていない** (Gowin の部品のモデルが要る。合成が通ることで確かめた) | — |
| 使った量 (8 行) | 上の表 | 同じ (台本の出力を写した) | 合った |
| 最高の周波数 (8 行 × 4 回) | 上の表の幅 | blink 170.97・153.44・167.62・167.79 / 303.49・278.01・283.69・276.09、echo 180.90・181.52・198.81・195.47 / 344.95・350.14・379.94・356.25、hdmi 83.37・84.21・83.02・84.93 / 144.15・148.99・151.98・158.20、rv 75.64・73.84・74.87・83.65 / 148.65・148.26・149.63・156.40 MHz (9K / 20K、種なし・1・2・3) | 合った |
| `.fs` の大きさ | 上の表 | 同じ | 合った |
| 20K の hdmi を `ELVDS_OBUF` のまま | `gowin_pack` が止まる | `cannot be placed - location is a True LVDS pin` で止まった | 合った |
| 20K の hdmi を `TLVDS_OBUF` と `LVDS25` で | 通る | `.fs` ができた (p と n のピンを 1 本ずつ `IO_LOC` で書いた) | 合った |
| PLL の設定 | 両方の機種で同じ | `gowin_pll -d "GW1NR-9 C6/I5"` と `-d "GW2AR-18 C8/I7"` で、27 MHz → 126 MHz に同じ 3 つの値 | 合った |
| 9K の数字と元の題 | 8-4・8-26・11-17 と同じ | blink LUT4 42・170.97 MHz、echo LUT4 112・180.90 MHz、rv LUT4 2,077・75.64 MHz で、元の題の表と同じ | 合った |

確かめていない事: 書き込みと実機の動作 (どちらのボードも)、20K の HDMI に絵が出るか、20K のボタンの向き (8-25)、実機の最高の周波数。

## 出典

自作。設計は 8-4・8-19・8-26・11-17 の原本。PicoRV32 は [YosysHQ/picorv32](https://github.com/YosysHQ/picorv32) (ISC ライセンス)。

- 20K の仕様とピン: Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html) と
  [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の `hdmi/src/hdmi.cst` (HDMI の 33〜40 番ピンと `IO_TYPE=LVDS25`)・`uart/src/top.cst`・`led/blink_leds/src/blink_leds.cst`
- 9K の仕様とピン: Sipeed の [Tang Nano 9K のページ](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html) と [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example)
- 機種の名前の渡し方と、使える部品の表 (`rPLL`・`OSER10`・ブロック RAM): [Apicula](https://github.com/YosysHQ/apicula) の `examples/Makefile` と
  wiki の [Supported primitives](https://github.com/YosysHQ/apicula/wiki/Supported-primitives)
- 道具: [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build)

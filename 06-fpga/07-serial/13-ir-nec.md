---
book: fpga
chapter: 7
id: 7-13
title: 赤外線リモコンの受信
tier: 200
source: 自作
board: BB
device: PICO
hwtest: 2026-12-17
---

# 7-13 赤外線リモコンの受信

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は Verilator の lint を通し、PC のシミュレーションで
> 受光モジュールの出力を真似た波を 8 通り読ませた。Pico 2 への書き込みと、受光モジュール・AD3 での測定はしていない。
> 「見るべき値」はシミュレーションの値と計算値。

テレビやエアコンのリモコンは、赤外線を 38 kHz で点滅させ、その「点滅している時間」と「消えている時間」の長さで値を送る。
受ける側の**受光モジュール** (TSOP38438 など) は、38 kHz の点滅を取り出して、**点滅している間だけ出力を 0** にする (active low)。
この題は、受光モジュールの出力の 0 と 1 の長さを Soft-FPGA で数え、日本で多く使われる **NEC フォーマット**を読む。

7-12 の WS2812 と同じく「時間の長さで値を表す」方式だが、こちらは**受ける側**で、しかも長さが 0.56 ms (ミリ秒) と長い。
13 µs (マイクロ秒) のクロックで 43 回数えられるので、Pico 2 の Soft-FPGA で十分に読める。

## NEC フォーマット

出力 (0 = 光が来ている) で見た形。

| 部分 | 0 の長さ | 1 の長さ | 13 µs のクロック数 (見分ける窓) |
| --- | --- | --- | --- |
| リーダー | 9 ms | 4.5 ms | 0: 692 (615〜769)・1: 346 (308〜385) |
| ビット 0 | 0.5625 ms | 0.5625 ms | 0: 43 (23〜62)・1: 43 (23〜62) |
| ビット 1 | 0.5625 ms | 1.6875 ms | 1: 130 (100〜154) |
| 最後 | 0.5625 ms | — | 32 ビットの後の 1 つ |
| リピート | 9 ms | 2.25 ms、続けて 0 が 0.5625 ms | 1: 173 (154〜192) |

- 32 ビットは **アドレス・アドレスの反転・コマンド・コマンドの反転**の 4 バイトで、それぞれ下位ビットから送る。反転と照らし合わせて誤りを見つける
- ボタンを押し続けると、約 110 ms ごとにリピートが来る (同じボタンが押されたまま、という意味)
- 窓は規格の長さの ±10〜20 % ほどに取った (この題の決め)。リモコンの発振子のずれと、受光モジュールが 0 の長さを変える分 (データシートでは ±5 周期 = ±132 µs) を見込む

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/07-serial/circuit/13-ir-nec.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 受光モジュールの OUT を GP14 へ。GP15 は正しく読めるたびに反転する
parts:
  MCU: pico2 5,7 mirror
  V33: vcc 2,4.2 3.3V
  IR: port 8,10.6
  LED: port 8,11
  G1: ground 9.5,10.2
  U2:
    type: device
    at: 15,7
    label: TSOP38438
    pins: [VS, OUT, GND]
  V33: vcc 12,6 3.3V
  IR: port 12,7
  G2: ground 12,8.4
  AD:
    type: device
    at: 15,11
    label: AD3
    pins: [DIO0, DIO1, GND]
  IR: port 12,10.58
  LED: port 12,11
  G3: ground 12,12.4
wires:
  - MCU.3V3 -| 2,4.2
  - MCU.GP14 |- 8,10.6
  - MCU.GP15 |- 8,11
  - MCU.GND18 -- 9.5,10.2
  - U2.VS -| 12,6
  - U2.OUT |- 12,7
  - U2.GND -| 12,8.4
  - AD.DIO0 |- 12,10.58
  - AD.DIO1 |- 12,11
  - AD.GND -| 12,12.4
style:
  pitch: 1.2
  grid: on
```

</details>

- 同じ名前の端子どうしがつながっている (6-2 と同じ描き方)。受光モジュールは TSOP38438 (Vishay、38 kHz、1 番 OUT・2 番 GND・3 番 VS)
- 電源は Pico 2 の 3V3。TSOP38438 は 2.0〜5.5 V で動き、出力の 1 は内部の 30 kΩ で VS まで引き上げられるので、3.3 V の電源なら GP14 にそのまま入れてよい
- GP15 は読めるたびに反転する出力 (Pico 2 の基板の LED、GP25 にも同じ物を出す)。AD3 は DIO0 で受光モジュールの OUT、DIO1 で GP15 を読む

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | Soft-FPGA を動かす。USB から給電 |
| U2 | TSOP38438 (Vishay。38 kHz の受光モジュール) | 1 | 赤外線を受けて 0 と 1 にする |
| — | NEC フォーマットのリモコン | 1 | 手元のテレビなどのリモコン。NEC でなければ読めない |
| — | ブレッドボード (half、30 列) | 1 | |
| — | ジャンパ線 | 約 9 本 | |
| AD | Analog Discovery 3 | 1 | Logic で OUT と GP15 を読む |

- 電源は教科書の既定の 5 V ではなく **3.3 V** (Pico 2 のピン。0-3)。受光モジュールを 5 V で動かすと出力の 1 が 5 V になり、GP14 に入れられない
- データシートは、電源に揺れが強いときに VS に抵抗とコンデンサを足すよう勧めている。Pico 2 の 3V3 から短くつなぐ、この題では省いた
- NEC フォーマットのリモコンが無ければ、AD3 の Patterns で図3 の波を DIO から作り、受光モジュールを外して GP14 に入れても試せる

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/07-serial/breadboard/13-ir-nec.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図2 TSOP38438 は 26〜28 列。OUT (26 列) から GP14 (23 列) へ
board: half
parts:
  MCU: pico2 @ h5
  U2: sip3 @ f26 TSOP38438
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [GND, DIO1, DIO0]
wires:
  - a9 -- +t9 red
  - +t30 -- +b30 red
  - j22 -- -b22 black
  - i23 -- i26 yellow
  - j27 -- -b27 black
  - j28 -- +b28 red
  - AD.GND -- -b20 black
  - AD.DIO1 -- j24 green
  - AD.DIO0 -- j26 yellow
```

</details>

- `pico2 @ h5` は 0-4 と同じ向き。TSOP38438 は丸いレンズを手前 (外側) に向けて f26〜f28 に挿す。26 列が OUT、27 列が GND、28 列が VS
- 黄の線は OUT (i26) から GP14 (19 番、i23)。AD3 の DIO0 も OUT の列 (j26)、DIO1 は GP15 (20 番、j24)
- 3V3 (36 番、9 列) から上の + レール、30 列で下の + レールへ。VS は下の + レール、GND (18 番、22 列) と TSOP の GND は下の − レールへ
- 信号は数 ms の長さで、ブレッドボードの範囲 (3 MHz 以下) に収まる

## Verilog

全体は `sim/13-ir-nec.v`。0 と 1 の長さを数える所と、1 が終わったときにビットを読む所を載せる。

```verilog
            if (ir != ir_d) begin
                len <= 10'd1;                                   // 変わったら数え直す
                if (ir) begin                                   // 0 (光) が終わった: len は 0 の長さ
                    ...
                end else begin                                  // 1 (光なし) が終わった: len は 1 の長さ
                    case (state)
                        S_DATA:
                            if (in(len, BIT_LO, BIT_HI) || in(len, ONE_LO, ONE_HI)) begin
                                sh   <= {in(len, ONE_LO, ONE_HI), sh[31:1]};   // 下位ビットから来るので右へ送る
                                nbit <= nbit + 6'd1;
                                if (nbit == 6'd31) state <= S_LAST;
                            end else state <= S_IDLE;
```

- 入力は 2 段の FF で受け (9-2)、変わり目ごとにカウンタ `len` を 1 に戻す。変わる直前の `len` が、終わった 0 か 1 の長さ
- 長さは**窓で見分ける** (`in(len, 下限, 上限)`)。ちょうどの値で比べない。どの窓にも入らない長さが来たら、待ち (`S_IDLE`) に戻る
- 32 ビットの後の最後の 0 が終わったとき、アドレスと反転、コマンドと反転を比べ、両方合えば `valid` を 1 クロック出し、`led` を反転する
- `len` は 1023 (13.3 ms) で止める。それより長く変わらなければ待ちに戻る

Verilator の lint は `-Wall -Wno-DECLFILENAME` で警告 0 件。

### Pico 2 のピンの割り当て

組み方は 5-3 と 5-7 (手本は [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4) の `verilator-TD4/main.cpp`)。

| Verilog | Pico 2 | 向き | 設定 |
| --- | --- | --- | --- |
| `clk` | (ピンなし) | — | **13 µs ごと**のタイマ割り込みで 0 → 1 と変えて評価する (5-7) |
| `rst` | (ピンなし) | — | 起動して最初の 1 クロックだけ 1 |
| `ir_n` | GP14 | 入力 | プルアップなし (受光モジュールの中に 30 kΩ がある) |
| `led` | GP15 と GP25 | 出力 | GP25 は Pico 2 の基板の LED |
| `addr`・`cmd`・`valid`・`rep` | (ピンなし) | — | シミュレーションで見るだけ |

## 動かす — PC のシミュレーション

テストベンチ (`sim/13-ir-nec-tb.v`) は受光モジュールの出力を作る。`SCALE` でリモコンの時間を全部ずらし、
`WIDEN` で 0 を長く (1 を同じだけ短く) する。アドレス 0x00 に、コマンド 0x40〜0x47 を送る。

```bash
# WSL2 の bash
verilator --binary --timing --top-module tb_ir 13-ir-nec-tb.v 13-ir-nec.v
./obj_dir/Vtb_ir | grep -v edge
```

```text
    valid: addr 0x00 cmd 0x45 (108.141 ms)
規格どおり: valid 1
    rep (162.454 ms)
    rep (272.447 ms)
リピート: rep 2
    valid: addr 0x00 cmd 0x46 (383.702 ms)
10 % 速い: valid 1
    valid: addr 0x00 cmd 0x47 (528.573 ms)
10 % 遅い: valid 1
    valid: addr 0x00 cmd 0x44 (666.764 ms)
0 が 130 us 長い: valid 1
    valid: addr 0x00 cmd 0x40 (804.693 ms)
0 が 130 us 短い: valid 1
反転が合わない: valid 0
20 % 遅い: valid 0
20 % 速い: valid 0
```

(Verilator 5.042 で実行。`edge` の行は最初のフレームの変わり目で、図3 の元。時刻はシミュレーションの始めから。)

- 時間が ±10 % ずれても、受光モジュールが 0 を ±130 µs 変えても読める
- コマンドの反転が合わない (`0x45` に `0xBB`) フレームは捨てる。±20 % ずれると窓から外れて読めない (リーダーの 0 が 10.8 ms・7.2 ms になり、8〜10 ms の窓の外)
- リピートは 2 回とも `rep` になった

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Logic | DIO0 (OUT)・DIO1 (GP15) を Enable。GND を共通にする (0-4) |
| 時間軸 | 8 ms/div (10 目盛で 80 ms。1 フレームの 67.5 ms と、その後の GP15 の変わり目が入る)。標本化 100 kS/s (0.56 ms に 56 標本) |
| トリガ | DIO0 の立ち下がり (リーダーの始まり)。リモコンのボタンを 1 回押す |

## Logic に見えるはずの画面

シミュレーションの最初のフレーム (アドレス 0x00、コマンド 0x45) の変わり目を写した。リーダーの立ち下がりを 0 s とした。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/07-serial/logic/13-ir-nec.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図3 アドレス 0x00・コマンド 0x45 の 1 フレーム。最後の 0 の後に GP15 が変わる
device: ad3
time: 8ms/div
start: -4ms
sample: 100kHz
signals:
  IR: dio0 edges -4ms=1 0s=0 9000us=1 13500us=0 14062.5us=1 14625us=0 15187.5us=1 15750us=0 16312.5us=1 16875us=0 17437.5us=1 18000us=0 18562.5us=1 19125us=0 19687.5us=1 20250us=0 20812.5us=1 21375us=0 21937.5us=1 22500us=0 23062.5us=1 24750us=0 25312.5us=1 27000us=0 27562.5us=1 29250us=0 29812.5us=1 31500us=0 32062.5us=1 33750us=0 34312.5us=1 36000us=0 36562.5us=1 38250us=0 38812.5us=1 40500us=0 41062.5us=1 42750us=0 43312.5us=1 43875us=0 44437.5us=1 46125us=0 46687.5us=1 47250us=0 47812.5us=1 48375us=0 48937.5us=1 49500us=0 50062.5us=1 51750us=0 52312.5us=1 52875us=0 53437.5us=1 54000us=0 54562.5us=1 56250us=0 56812.5us=1 57375us=0 57937.5us=1 59625us=0 60187.5us=1 61875us=0 62437.5us=1 64125us=0 64687.5us=1 65250us=0 65812.5us=1 67500us=0 68062.5us=1
  LED: dio1 edges -4ms=0 68098.2us=1
cursors: [4.5ms, 41.906ms]
trigger: IR falling at 0s
```

</details>

- 0〜9 ms がリーダーの 0、9〜13.5 ms がリーダーの 1。その後の 0 の短い区切りの間の 1 が、短ければ 0、長ければ 1
- 最初の 8 ビット (13.5〜22.5 ms) は全部短い 1 で、アドレス 0x00。次の 8 ビット (22.5〜40.5 ms) は全部長い 1 で 0xFF (反転)
- コマンドの 8 ビット (40.5〜52.875 ms) は、下位ビットから 1・0・1・0・0・0・1・0 で 0x45。最後の 8 ビットがその反転 0xBA
- GP15 (LED) は最後の 0 が終わった 68.0625 ms から 35.7 µs 後 (68.098 ms) に 1 になる
- X1 (4.5 ms) はリーダーの 0 の真ん中、X2 (41.906 ms) はコマンドの最下位ビットの長い 1 の真ん中 (どちらも変わり目から離した)

## 見るべき値

シミュレーションの値と計算値。実機では測っていない。Logic のカーソルで読み、表に書き加える。

| 見る所 | シミュレーション・計算値 | 実機 (測って書く) |
| --- | --- | --- |
| リーダーの 0・1 | 9 ms・4.5 ms (規格。シミュレーションは規格どおりに作った) | |
| ビットの 0 の長さ | 0.5625 ms (受光モジュールで ±132 µs 変わりうる) | |
| 1 の長さ (ビット 0・1) | 0.5625 ms・1.6875 ms | |
| 1 フレームの長さ | 68.0625 ms (最後の 0 の終わりまで) | |
| 最後の 0 が終わってから GP15 が変わるまで | 35.7 µs (2〜3 クロック) | |
| 読めるずれの範囲 | ±10 % で読め、±20 % で読めない (シミュレーション) | |
| リピートの間隔 | 約 110 ms (規格) | |
| 手元のリモコンのアドレスとコマンド | (測って書く) | |

## シミュレーションでの確かめ

Verilator 5.042 で、`sim/13-ir-nec.v` と `sim/13-ir-nec-tb.v` を走らせた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`、`ir_nec`) | 警告 0 件 | 0 件 | 合った |
| 8 通りのフレームとリピート | 上の出力 | 同じ | 合った |
| 図3 の変わり目 | `edge` の行の時刻 | 同じ時刻・同じ値 | 合った |

実機の Pico 2・受光モジュール・リモコンの組は確かめていない。

## 出典

自作。NEC フォーマットのリーダー・ビット・リピートの長さとバイトの並びは SB-Projects の
[NEC Protocol](https://www.sbprojects.net/knowledge/ir/nec.php) による。受光モジュールのピン・電源の範囲・出力の向き・
0 の長さの変わり方 (±5 周期)・内部の引き上げ (30 kΩ) は Vishay の [TSOP382.., TSOP384.. データシート](https://www.vishay.com/docs/82491/tsop382.pdf)。

参考: [Consumer IR — Wikipedia](https://en.wikipedia.org/wiki/Consumer_IR)

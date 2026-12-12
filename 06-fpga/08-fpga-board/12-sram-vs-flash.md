---
book: fpga
chapter: 8
id: 8-12
title: 電源を切ると消える書き込みと、残る書き込み
tier: 100
source: 自作
board: BB
device: FPGA
---

# 8-12 電源を切ると消える書き込みと、残る書き込み

> [!WARNING]
> **この題は実機で組んでいない。** 書き込みのコマンドの形は openFPGALoader の `--help` と文書で読み、
> ビットストリームの大きさは gowin_pack で作って数えた。**ボードへの書き込みと、電源を入れ直す確かめは実行していない。**
> 「見るべき値」の電源投入から動き出すまでの時間は「測って書く」で、数を決め打ちしていない。

8-4 の `openFPGALoader -b tangnano9k top.fs` は、回路を FPGA に載せるが、**電源を切ると消える**。
USB を抜いて挿し直すと、ボードは書く前の状態に戻る。
この題では、消える書き込みと残る書き込みの違いと、コマンドの形、実機で確かめる手順を並べる。

実体配線図は、下の「実機で確かめる手順」の配線 (8-3 の配線に 1 本足す) を描く。`logic` の図は入れない。
見る値 (電源を入れてから動き出すまでの時間) を決め打ちせず、測って書くため。

## なぜ消えるか

FPGA の中の LUT の表・FF の使い方・配線のスイッチ (8-1) は、**SRAM** という電源を切ると中身を失うメモリに入っている。
`top.fs` を SRAM に書くと、すぐ動く。電源を切ると中身が消えるので、入れ直したときには空に戻る。

残すには、電源を切っても残るメモリ (**フラッシュ**) にも同じ中身を書いておく。電源を入れたとき、FPGA は
フラッシュから中身を読み出して SRAM に入れる。

| 書く所 | 書く速さ | 電源を切ると | 使う場面 |
| --- | --- | --- | --- |
| SRAM | 速い (目安。書く数は「測って書く」) | **消える** | 試しながら直すとき |
| フラッシュ | 遅い (消して書く。目安) | **残る**。電源を入れると自動で動く | 回路が決まったとき |

Sipeed の例の頁は、書き込みの道具の説明で「We'll use download to SRAM as an example」と SRAM を例にして、
「If you need to store firmware with no power, just change Access mode and choose your target .fs file」と、
電源が無いあいだ残すにはアクセスの方式を替える、と書いている。

## コマンド

8-4 で使った書き込みの道具は openFPGALoader。`--help` (v1.1.1) の説明を並べる。

| 指定 | `--help` の説明 | 書き込み先 |
| --- | --- | --- |
| `-m` (`--write-sram`) | write bitstream in SRAM (default: true) | FPGA の SRAM。何も指定しないとこれ |
| `-f` (`--write-flash`) | write bitstream in flash (default: false) | フラッシュ |
| `--external-flash` | select ext flash for device with internal and external storage | 内蔵と外付けの両方のある FPGA で、外付けを選ぶ |
| `--verify` | Verify write operation (SPI Flash only) | 書いたあと読み戻して確かめる (SPI フラッシュだけ) |
| `--detect` | detect FPGA, add -f to show connected flash | FPGA の型番を読む。`-f` を足すとつながったフラッシュも出る |

`-m` `-f` `--dump-flash` は同時に指定できない (`Error: --write-flash, --write-sram and --dump-flash are mutually exclusive`)。

### Tang Nano 9K での書き方 — 資料で確かめられた所と確かめられない所

openFPGALoader の Gowin の頁 (`doc/vendors/gowin.rst`) を読んで、次のとおりだった。

| 言っていること | 内容 |
| --- | --- |
| SRAM (`-m`) | `-b` に書けるボードの名前に `tangnano9k` が入っている (`openFPGALoader -m -b BOARD_NAME *.fs`) |
| フラッシュ (`-f`) | 「Only with Trenz TEC0117, runber, brs-100-gw1nr9 and epm11」。**この一覧に Tang Nano 9K は無い** |
| 外付け SPI フラッシュ | 「`-f` の代わりに `--external-flash` を使うと、MSPI につながった外付けの SPI フラッシュに書ける」 |

- **この題では、Tang Nano 9K に `-f` で書いて残る、とは書けない。** 8-4 の書き込みの節に書いた `-f` が Tang Nano 9K でフラッシュに書くかは、
  上の頁からは確かめられなかった (**未確認**)。実機で `--detect -f` やフラッシュへの書き込みを試して、結果をこの表に書き加える
- 外付けのフラッシュに書く `--external-flash` は、頁にある。Tang Nano 9K の外付け SPI フラッシュは 32 Mbit (8-2)
- 「内蔵のフラッシュ」が Tang Nano 9K の FPGA に載っているかは、この題では確かめていない (**未確認**)

```bash
# WSL2 の bash
# 試しながら直すとき (SRAM。電源を切ると消える)
openFPGALoader -b tangnano9k top.fs

# 外付けの SPI フラッシュに書く (頁にある書き方。残るかは実機で確かめる)
openFPGALoader -b tangnano9k --external-flash --verify top.fs
```

どちらも **未実行**。

## ビットストリームの大きさ

フラッシュに入るかを、gowin_pack で作ったビットストリームの大きさで確かめた。
8-4・8-8・8-9・8-10 の 4 つの回路 (LUT の数も FF の数も違う) を、`-d GW1N-9C` で作った。

| 回路 | `.fs` の大きさ (文字) |
| --- | --- |
| 8-4 の点滅 (`top`) | 2,069,320 |
| 8-23 の TD4 に ROM を足した物 | 2,069,320 |
| 8-9 の押しボタンと 7 セグ | 2,069,320 |
| 8-10 の PLL | 2,069,320 |

- **回路が小さくても大きくても、同じ大きさになる。** 8-4 の 24 ビットのカウンタ 1 つと、8-8 の TD4 とで違いが無い。
  `.fs` は FPGA 全体の設定を並べるので、使わない所の設定 (0 か 1) も入る
- `.fs` は `0` と `1` の文字だけのファイルで、728 行。**改行を除くと 2,068,592 文字 (ビット)** で、バイトにすると約 258 キロバイト (計算値)
- 外付けの SPI フラッシュは 32 Mbit なので、1 つの回路は約 6 % を使う (計算値。8-2 の値と上の数から)
- gowin_pack の `-c` (`--compress`) を付けると、同じ回路で 349,472〜362,784 文字になった (回路で違う)。
  圧縮した `.fs` を openFPGALoader が受けるかは、この題では確かめていない

## 実機で確かめる手順

8-4 の `blink` (1 Hz の点滅) を使う。**未実行**。

| 手順 | すること | 見るもの |
| --- | --- | --- |
| 1 | 8-3 の配線に、Tang Nano 9K の `3V3` (25 番。上の列の 24 列) と AD3 の DIO1 を 1 本足す。Logic は DIO0 (IO38) と DIO1 を Enable | DIO1 が 3.3 V の H |
| 2 | SRAM に書く (`openFPGALoader -b tangnano9k top.fs`) | ボードの LED と DIO0 が 1 Hz で点滅する |
| 3 | 電池を外し、USB を抜いて挿し直す | **LED は点滅しない**。DIO0 は動かない (書く前の状態に戻る) |
| 4 | フラッシュに書く (`--external-flash`。残るかを確かめるのがこの手順) | 書き込みが終わり、LED が点滅する |
| 5 | 電池を外したまま、USB を抜いて挿し直す | 点滅するなら残った。動かなければ、この書き方では残らない |
| 6 | 5 で動いたら、DIO1 の立ち上がりでトリガをかけ、DIO0 の最初の変化までの時間を測る | 下の表 |

手順 5 で動かなかったときは、この題の `--external-flash` の書き方が Tang Nano 9K の中の設定と合っていない。
結果を、書き込みのコマンドの形と一緒にこの題に書き加える。

**電池 (8-3 の「電池で動かす」) をつないでいるときは、手順 3・5・6 の前に外す。** つないだままだと USB を抜いてもボードは電池で動き続け、
電源を入れ直したことにならない。

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 9K (GW1NR-9) | 1 | FPGA ボード。USB-C から給電と書き込み |
| — | ブレッドボード (full、63 列) | 1 | 8-3 は half。DIO1 の線を右へ回す場所が要るので full にした |
| — | ジャンパ線 | 8 本 | GND の 3 本、DIO の 2 本、電池の + の 3 本 |
| — | USB-C のケーブル (データの通る物) | 1 | PC とボード。抜き挿しで電源を入れ直す |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源 (8-3)。**この題の電源の入れ直しでは外す** |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める (8-3) |
| AD | Analog Discovery 3 | 1 | Logic で IO38 と 3V3 を読む |

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/12-sram-vs-flash-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図1 8-3 の配線に、3V3 から DIO1 への線を足す
board: full
parts:
  U1: tang-nano-9k @ b1
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky c26 c29 1N5819 cap=below:1,0
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, GND, DIO1]
wires:
  - BAT.+ -- a26 red
  - BAT.- -- -t33 black
  - a29 -- +t29 red
  - +t18 -- a18 red
  - a23 -- -t23 black
  - -t37 -- -b37 black
  - AD.GND -- -b27 black
  - AD.DIO0 -- j1 green
  - a24 -- AD.DIO1 yellow [v-200, h210, v530]
```

</details>

- 置き方は 8-3 と同じ (`@ b1`)。IO38 (1 番ピン) は `j1` から DIO0 へ、`3V3` (25 番ピン) は上の列の 24 列 (`a24`) から DIO1 へ
- `a24` は GND (23 列) と電池の線 (26 列から) に挟まれている。黄の線はほかの線と交えないよう、`a24` から真上へ出て電池の箱の上を回り、34 列と 35 列の間を下りる
- 電池の − は 33 列の − レールへ (8-3 は 27 列。電池の箱を黄の線の内側へ寄せるため)。上と下の − レールは 37 列でつなぐ
- 電池の配線は 8-3 の「電池で動かす」と同じ。D<sub>1</sub> は USB と電池を同時につないだときの逆流止め。`5V` のピンから入れて動くかは確かめていない
- **この題では、電源を入れ直す手順 (3・5・6) の前に電池を外す** (電池の + のリードを `a26` から抜く)。
  電池がつながっていると、USB を抜いてもボードは電池で動き続け、SRAM の中身も消えない。電源を入れ直したことにならない
- DIO1 に来るのは 3.3 V で、AD3 の DIO の範囲に収まる。+ レール (電池の約 4.2 V) から DIO へは線を引かない

### Tang Nano 20K で組むとき

置き方と電池の配線は 8-3 の図3 と同じで、DIO1 の線を右へ回すため full のブレッドボードにした。
点滅は 8-4 の 20K の形 (`sim/04-blink-flow-20k.v` と `.cst`) で、`blink_out` はヘッダの 1 番 (IO73) に出る。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/12-sram-vs-flash-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図2 20K で組むとき。3V3 は 25 番ピン (25 列)
board: full
parts:
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky b1 b5 1N5819 cap=above
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, GND, DIO1]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - -t34 -- -b34 black
  - AD.GND -- -b27 black
  - AD.DIO0 -- i10 green
  - a25 -- AD.DIO1 yellow [v-18, h130, v355]
```

</details>

| 線 | 9K | 20K |
| --- | --- | --- |
| DIO0 (点滅) | IO38 (1 番ピン、`j1`) | IO73 (1 番ピン、`i10`) |
| DIO1 (電源) | `3V3` (25 番ピン、`a24`) | `3V3_25` (25 番ピン、`a25`) |
| ボードの `5V` / `GND` | 31 番 (`a18`) / 26 番 (`a23`) | 40 番 (`a10`) / 39 番 (`a11`) |

- 20K の 3.3 V は 19 番と 25 番の 2 本。上の列の 25 番を使うと、電池が左にあるので、黄の線は上の帯を右へ渡るだけでほかの線と交わらない。
  20K のボードは 30 列まで覆うので、黄の線は 31 列と 32 列の間を下りる。上と下の − レールは 34 列でつなぐ
- 書き込みのコマンドは `-b tangnano9k` が `-b tangnano20k` に替わる (8-25)。
  **20K のフラッシュへの書き方 (`-f` か `--external-flash` か) は確かめていない。** 20K のフラッシュは 64 Mbit (8-2)
- 20K のビットストリームは 9K より大きい。`sim/04-blink-flow-20k.v` を 8-25 の打ち方で作った `.fs` は 1,358 行・4,618,782 文字で、
  改行を除くと 4,617,424 ビット (約 577 キロバイト。計算値)。64 Mbit のフラッシュの約 7 % (計算値)。8-17 の 20K の回路でも同じ大きさだった

## 計器の設定

実機で確かめるときの設定。

| 計器 | 設定 |
| --- | --- |
| Logic | DIO0・DIO1 を Enable。DIO は 3.3 V。GND を共通にする (0-4) |
| 時間軸 | 100 ms/div (窓 1 s) から始め、動き出す時刻が窓の外なら 500 ms/div (窓 5 s) |
| 標本化 | 1 kS/s (1 ms 刻み。動き出しの時間を ms で読めればよい) |
| トリガ | DIO1 (3V3) の立ち上がり。単発 (Single) で待ってから、USB を挿す |

## 見るべき値

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| SRAM に書いたあと USB を挿し直したときの点滅 | **無い** (SRAM は消える。目安) | 手順 3 で確かめる |
| フラッシュに書いたあと USB を挿し直したときの点滅 | 測って書く | 手順 5 で確かめる |
| 電源を入れてから最初の変化までの時間 | 測って書く (blink の最初の反転は、リセットが解けてから 0.5 s あと。測った値から 0.5 s を引くと動き出すまでの時間) | 手順 6 |
| `.fs` の大きさ | 2,069,320 文字 (回路によらない) | gowin_pack の出力 |
| `.fs` の中身のビット数 | 2,068,592 (改行を除く) | 同上 |
| 外付けフラッシュの使用率 | 約 6 % (計算値) | 上の数と 8-2 の 32 Mbit |

## シミュレーションでの確かめ (対象外)

openFPGALoader の書き込み先 (SRAM とフラッシュ) と `.fs` の大きさの題で、Verilog が無い。確かめには openFPGALoader・gowin_pack
と実機の Tang Nano 9K が要る。この環境には無いので、`--help` の文言と `.fs` の大きさは確かめていない。

20K の `.fs` の大きさだけは、Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63・gowin_pack で 8-4 の 20K の点滅
(`sim/04-blink-flow-20k.v` と `.cst`) を作って数えた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| 20K の `.fs` (`-d GW2A-18C`) | 1,358 行・4,618,782 文字、改行を除いて 4,617,424 | 同じ (配置配線は 27 MHz で PASS)。8-17 の 20K の回路でも同じ大きさ | 合った (書き込みは未実行) |

## 出典

自作。

- コマンドの形と説明 (`-m` `-f` `--external-flash` `--verify` `--detect`): openFPGALoader v1.1.1 (OSS CAD Suite 2026-10-10 に入っている) の `--help`
- Gowin の書き込みの説明 (`-m` の対応ボード、`-f` が Trenz TEC0117・runber・brs-100-gw1nr9・epm11 だけ、`--external-flash`):
  [openFPGALoader](https://github.com/trabucayre/openFPGALoader) の `doc/vendors/gowin.rst`
- SRAM への書き込みを例にしていることと、電源が無いあいだ残すにはアクセスの方式を替えること:
  Sipeed の [Tang Nano 9K の LED の例](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/examples/led.html)
- 外付けの SPI フラッシュ 32 Mbit: 8-2 の表 (Sipeed の [Tang Nano 9K のページ](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html))

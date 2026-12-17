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

8-4 の `openFPGALoader -b tangnano20k top.fs` は、回路を FPGA に載せるが、**電源を切ると消える**。
USB を抜いて挿し直すと、ボードは書く前の状態に戻る。
この題では、消える書き込みと残る書き込みの違いと、コマンドの形、実機で確かめる手順を並べる。
Tang Nano 9K で組むときは、題の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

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

### Tang Nano 20K での書き方 — 資料で確かめられた所と確かめられない所

openFPGALoader の Gowin の頁 (`doc/vendors/gowin.rst`) と `--list-boards` を読んで、次のとおりだった。

| 言っていること | 内容 |
| --- | --- |
| SRAM (`-m`) | `-b` に書けるボードの名前に `tangnano20k` がある (`--list-boards` に `tangnano20k ft2232` の行。8-25) |
| フラッシュ (`-f`) | 「Only with Trenz TEC0117, runber, brs-100-gw1nr9 and epm11」。**この一覧に Tang Nano 20K は無い** |
| 外付け SPI フラッシュ | 「`-f` の代わりに `--external-flash` を使うと、MSPI につながった外付けの SPI フラッシュに書ける」 |

- **この題では、Tang Nano 20K に `-f` で書いて残る、とは書けない。** 8-4 の書き込みの節に書いた `-f` が Tang Nano 20K でフラッシュに書くかは、
  上の頁からは確かめられなかった (**未確認**)。実機で書き込みを試して、結果をこの表に書き加える
- **読む側は手元の 20K で動いた** (2026-12-17)。`openFPGALoader -b tangnano20k --detect -f` はフラッシュの ID (0B 40 17) を答え、
  `--external-flash --dump-flash -o 0 --file-size 8388608 full.bin` は 8 M バイトを約 1 分 14 秒で `full.bin` に写した。**書き込みを試す前に写しておけば、出荷時の中身を戻す元になる** (戻せるかは未確認)。
  どちらも FPGA の SRAM の回路を消すので、動いていた回路は書き直す
- 外付けのフラッシュに書く `--external-flash` は、頁にある。Tang Nano 20K のフラッシュは 64 Mbit (8-2)

```bash
# WSL2 の bash
# 試しながら直すとき (SRAM。電源を切ると消える)
openFPGALoader -b tangnano20k top.fs

# 外付けの SPI フラッシュに書く (頁にある書き方。残るかは実機で確かめる)
openFPGALoader -b tangnano20k --external-flash --verify top.fs
```

どちらも **未実行**。

## ビットストリームの大きさ

フラッシュに入るかを、gowin_pack で作ったビットストリームの大きさで確かめた。
8-4・8-9・8-17 の 20K の 3 つの回路 (LUT の数も FF の数も違う) を、8-25 の打ち方 (`-d GW2A-18C`) で作った。

| 回路 | `.fs` の大きさ (文字) |
| --- | --- |
| 8-4 の点滅 (`top`、`sim/04-blink-flow-20k.v`) | 4,618,824 |
| 8-9 の押しボタンと 7 セグ (`top_btn_seg_20k`) | 4,618,824 |
| 8-17 の駆動の強さ (`top_drive20k`) | 4,618,824 |

- **回路が小さくても大きくても、同じ大きさになる。** 8-4 の 24 ビットのカウンタ 1 つと、8-9 の押しボタンと 7 セグとで違いが無い。
  `.fs` は FPGA 全体の設定を並べるので、使わない所の設定 (0 か 1) も入る
- `.fs` は文字のファイルで、1,360 行。初めの 2 行は注釈 (`//CheckSum` と `//UserCode`)、残りの 1,358 行は `0` と `1` だけである。**注釈と改行を除くと 4,617,424 文字 (ビット)** で、バイトにすると約 577 キロバイト (計算値)
- 20K のフラッシュは 64 Mbit なので、1 つの回路は約 7 % を使う (計算値。8-2 の値と上の数から)
- gowin_pack の `-c` (`--compress`) を付けると、同じ回路で 730,656〜771,952 文字になった (回路で違う)。
  圧縮した `.fs` を openFPGALoader が受けるかは、この題では確かめていない

## 実機で確かめる手順

8-4 の `blink` (1 Hz の点滅) を 20K の形 (`sim/04-blink-flow-20k.v` と `.cst`) で使う。`blink_out` はヘッダの IO73 (並び 01) に出る。**未実行**。

| 手順 | すること | 見るもの |
| --- | --- | --- |
| 1 | 8-3 の配線に、Tang Nano 20K の `3V3_25` (並び 25。上の列の 25 列) と AD3 の DIO1 を 1 本足す。Logic は DIO0 (IO73) と DIO1 を Enable | DIO1 が 3.3 V の H |
| 2 | SRAM に書く (`openFPGALoader -b tangnano20k top.fs`) | ボードの LED と DIO0 が 1 Hz で点滅する |
| 3 | 電池を外し、USB を抜いて挿し直す | **LED は点滅しない**。DIO0 は動かない (書く前の状態に戻る) |
| 4 | フラッシュに書く (`--external-flash`。残るかを確かめるのがこの手順) | 書き込みが終わり、LED が点滅する |
| 5 | 電池を外したまま、USB を抜いて挿し直す | 点滅するなら残った。動かなければ、この書き方では残らない |
| 6 | 5 で動いたら、DIO1 の立ち上がりでトリガをかけ、DIO0 の最初の変化までの時間を測る | 下の表 |

手順 5 で動かなかったときは、この題の `--external-flash` の書き方が Tang Nano 20K の中の設定と合っていない。
結果を、書き込みのコマンドの形と一緒にこの題に書き加える。

**電池 (8-3 の「電池で動かす」) をつないでいるときは、手順 3・5・6 の前に外す。** つないだままだと USB を抜いてもボードは電池で動き続け、
電源を入れ直したことにならない。

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から給電と書き込み |
| — | ブレッドボード (full、63 列) | 1 | DIO1 の線を右へ回すため full にした |
| — | ジャンパ線 | 8 本 | GND の 3 本、DIO の 2 本、電池の + の 3 本 |
| — | USB-C のケーブル (データの通る物) | 1 | PC とボード。抜き挿しで電源を入れ直す |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源 (8-3)。**この題の電源の入れ直しでは外す** |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める (8-3) |
| AD | Analog Discovery 3 | 1 | Logic で IO73 と 3V3 を読む |

## 実体配線図

回路図は 8-3 の図1 (20K の IO73・IO74 を AD3 の DIO0・DIO1 で読む) に、`3V3_25` から DIO1 への線を足した形になる。
この題では DIO1 を IO74 でなく `3V3_25` (並び 25) につなぐ。置き方と電池の配線は 8-3 の図2 と同じで、DIO1 の線を右へ回すため full のブレッドボードにした。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/12-sram-vs-flash-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図1 8-3 の配線に、3V3 (並び 25) から DIO1 への線を足す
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

- 置き方は 8-3 と同じ (`@ b10`)。IO73 (並び 01) は `i10` から DIO0 へ、`3V3_25` (並び 25) は上の列の 25 列 (`a25`) から DIO1 へ
- 20K の 3.3 V は並び 19 と並び 25 の 2 本。上の列の並び 25 を使うと、電池が左にあるので、黄の線は上の帯を右へ渡るだけでほかの線と交わらない。
  20K のボードは 30 列まで覆うので、黄の線は 31 列と 32 列の間を下りる。上と下の − レールは 34 列でつなぐ
- 電池の配線は 8-3 の「電池で動かす」と同じ。D<sub>1</sub> は USB と電池を同時につないだときの逆流止め。`5V` のピンから入れて動くかは確かめていない
- **この題では、電源を入れ直す手順 (3・5・6) の前に電池を外す** (電池の + のリードを `a1` から抜く)。
  電池がつながっていると、USB を抜いてもボードは電池で動き続け、SRAM の中身も消えない。電源を入れ直したことにならない
- DIO1 に来るのは 3.3 V で、AD3 の DIO の範囲に収まる。+ レール (電池の約 4.2 V) から DIO へは線を引かない

### Tang Nano 9K で組むとき

<details><summary>9K の実体配線図・ピンの表・書き込みのコマンド・ビットストリームの大きさ (図2)</summary>

9K (8-2) の回路図は 8-3 の図3 に、`3V3` から DIO1 への線を足した形になる。置き方と電池の配線は 8-3 の図4 と同じ (`@ b10`)。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/12-sram-vs-flash-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図2 9K で組むとき。3V3 は並び 25 (33 列)
board: full
parts:
  U1: tang-nano-9k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky c1 c5 1N5819 cap=above
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, GND, DIO1]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - -t41 -- -b41 black
  - AD.GND -- -b14 black
  - AD.DIO0 -- j10 green
  - a33 -- AD.DIO1 yellow [v-10, h90, v330]
```

</details>

- IO38 (並び 01) は `j10` から DIO0 へ、`3V3` (並び 25) は上の列の 33 列 (`a33`) から DIO1 へ
- 黄の線はほかの線と交えないよう、`a33` からボードの右を回って下りる
- 上と下の − レールは 41 列でつなぐ。
  電源を入れ直す手順の前に、電池の + のリードを `a1` から抜く
- 部品は 20K と同じで、U1 を Sipeed Tang Nano 9K (GW1NR-9) に替える。点滅は 8-4 の 9K の形で、`blink_out` は IO38 に出る

| 線 | 20K | 9K |
| --- | --- | --- |
| DIO0 (点滅) | IO73 (並び 01、`i10`) | IO38 (並び 01、`j10`) |
| DIO1 (電源) | `3V3_25` (並び 25、`a25`) | `3V3` (並び 25、`a33`) |
| ボードの `5V` / `GND` | 並び 40 (`a10`) / 並び 39 (`a11`) | 並び 31 (`a27`) / 並び 26 (`a32`) |

書き込みのコマンドは `-b tangnano20k` が `-b tangnano9k` に替わる。openFPGALoader の Gowin の頁では、`-m` の `-b` に書けるボードの名前に `tangnano9k` が入っている (`openFPGALoader -m -b BOARD_NAME *.fs`)。
`-f` の一覧 (Trenz TEC0117・runber・brs-100-gw1nr9・epm11) に Tang Nano 9K は無く、9K でも `-f` で残るとは書けない (**未確認**)。

```bash
# WSL2 の bash
openFPGALoader -b tangnano9k top.fs
openFPGALoader -b tangnano9k --external-flash --verify top.fs
```

- どちらも **未実行**。Tang Nano 9K の外付け SPI フラッシュは 32 Mbit (8-2)
- 「内蔵のフラッシュ」が Tang Nano 9K の FPGA に載っているかは、この題では確かめていない (**未確認**)

9K のビットストリームは、8-4・8-23・8-9・8-10 の 4 つの回路を `-d GW1N-9C` で作った。

| 回路 | `.fs` の大きさ (文字) |
| --- | --- |
| 8-4 の点滅 (`top`) | 2,069,362 |
| 8-23 の TD4 に ROM を足した物 | 2,069,362 |
| 8-9 の押しボタンと 7 セグ | 2,069,362 |
| 8-10 の PLL | 2,069,362 |

- 9K でも回路によらず同じ大きさ。728 行で、**改行を除くと 2,068,592 文字 (ビット)**、約 258 キロバイト (計算値)
- 32 Mbit の外付けフラッシュの約 6 % (計算値)
- `-c` で圧縮すると 349,472〜362,784 文字になった (回路で違う)

</details>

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
| `.fs` の大きさ | 4,618,824 文字 (回路によらない) | gowin_pack の出力 |
| `.fs` の中身のビット数 | 4,617,424 (注釈と改行を除く) | 同上 |
| フラッシュの使用率 | 約 7 % (計算値) | 上の数と 8-2 の 64 Mbit |

## シミュレーションでの確かめ (対象外)

openFPGALoader の書き込み先 (SRAM とフラッシュ) と `.fs` の大きさの題で、試験台で動かす Verilog が無い。書き込みの確かめには openFPGALoader と
実機の Tang Nano 20K が要る。この環境では書き込んでいないので、`--help` の文言は確かめていない。

`.fs` の大きさは、Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack で 20K の 3 つの回路を作って数えた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| 8-4 の 20K の点滅の `.fs` (`-d GW2A-18C`) | 1,360 行・4,618,824 文字、注釈と改行を除いて 4,617,424 | 同じ (配置配線は 27 MHz で PASS) | 合った (書き込みは未実行) |
| 8-9・8-17 の 20K の回路の `.fs` | 4,618,824 文字 | 同じ | 合った |
| `-c` で圧縮した `.fs` | 730,656〜771,952 文字 | 8-17 が 730,656、8-4 が 737,840、8-9 が 771,952 | 合った |

## 出典

自作。

- コマンドの形と説明 (`-m` `-f` `--external-flash` `--verify` `--detect`): openFPGALoader v1.1.1 (OSS CAD Suite 2026-10-10 に入っている) の `--help`
- Gowin の書き込みの説明 (`-m` の対応ボード、`-f` が Trenz TEC0117・runber・brs-100-gw1nr9・epm11 だけ、`--external-flash`):
  [openFPGALoader](https://github.com/trabucayre/openFPGALoader) の `doc/vendors/gowin.rst`
- SRAM への書き込みを例にしていることと、電源が無いあいだ残すにはアクセスの方式を替えること:
  Sipeed の [Tang Nano 9K の LED の例](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/examples/led.html)
- フラッシュ 64 Mbit (20K)・32 Mbit (9K): 8-2 の表 (Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html) と [Tang Nano 9K のページ](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html))
- ボードの名前 `tangnano20k`: openFPGALoader v1.1.1 の `--list-boards` (8-25)

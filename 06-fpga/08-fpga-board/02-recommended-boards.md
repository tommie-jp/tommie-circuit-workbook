---
book: fpga
chapter: 8
id: 8-2
title: おすすめの FPGA ボード — 規模・出来ること・価格・情報の多さで比べる
tier: 50
source: 自作 (値は各社・各店・Sipeed・Digilent・Lattice の公開ページ。調べた日は 2026-10-05)
board: —
device: FPGA
---

# 8-2 おすすめの FPGA ボード — 規模・出来ること・価格・情報の多さで比べる

第 8 章で使うボードを比べる。この本の図と手順は **Sipeed Tang Nano 20K** で書く。
安く始めたいなら **Tang Nano 9K** でもよい。各題の「Tang Nano 9K で組むとき」の小節 (畳んである) に、9K の図とピンを置く。
ほかのボードでも、ピンの割り当て (8-5) とクロックの周波数を変えれば進める。

> [!NOTE]
> この本は 2026-12 に標準を 9K から 20K に替えた。どの題も本文の図は 20K で、9K は題の終わりの畳んだ「Tang Nano 9K で組むとき」にある。
> 片方のボードにしか無い物 (9K の PSRAM、20K の SDRAM・WS2812 など) を使う題だけは、そのボードだけで書いた。

実体配線図・Analog Discovery 3・`logic` の図は入れない (**組まない題**。信号も測らない)。

値はすべて **2026-10-05** に調べた。価格は動くので「Pico 2 の何倍か」を見る。
Pico 2 は秋月で 990 円 (税込、商品コード 129604)。

## 規模と載っている物

LUT の数は**メーカーで数え方が違う**: Gowin と Lattice は 4 入力の LUT4、
AMD (Xilinx) の Artix-7 は 6 入力の LUT6 で、LUT6 のほうが 1 個で多くの論理を持つ。

| ボード | FPGA と規模 | 載っている物 |
| --- | --- | --- |
| Sipeed Tang Nano 20K (この本の標準) | Gowin GW2AR-18。LUT4 20,736・FF 15,552・ブロック RAM 828 kbit | SDRAM 64 Mbit、HDMI、LED 6 と RGB LED 1、ボタン 2、TF カード、フラッシュ 64 Mbit |
| Sipeed Tang Nano 9K | Gowin GW1NR-9。LUT4 8,640・FF 6,480・ブロック RAM 468 kbit・PLL 2 | 27 MHz の発振器、LED 6、ボタン 2、HDMI、SPI フラッシュ 32 Mbit、PSRAM 64 Mbit、TF カード、USB-JTAG と UART を内蔵 |
| Sipeed Tang Primer 25K (キット) | Gowin GW5A-25。LUT4 23,040・ブロック RAM 1,008 kbit・PLL 6 | コアボードとドックのキット。PMOD 3、USB-A、SDRAM 用の 2×20 ピン、ボタン 2 |
| Gowin RUNBER | Gowin GW1N-UV4。LUT の数は未確認 | 12 MHz の発振器、7 セグ、LED、RGB LED、DIP スイッチ、押しボタン |
| Fomu (Lattice iCE40UP5K) | iCE40UP5K。LUT 5,280 (iCEBreaker のページの値。同じチップ) | 48 MHz の発振器、フラッシュ 2 MB、USB に直に挿す形、タッチパッド 4、RGB LED 1。ピンが少なく、配線の実験には向かない |
| iCEBreaker (Lattice iCE40UP5K) | 同上。ブロック RAM 120 kbit + 1 Mbit | 書き込み器と USB-UART を内蔵 |
| Terasic DE10-Lite | Intel (Altera) MAX 10 10M50DAF484C7G。約 50 k LE | USB-Blaster 内蔵、SDRAM、加速度センサー、VGA、2×20 の GPIO、Arduino 用ヘッダ。スイッチと 7 セグの数は未確認 |
| Digilent Basys 3 | AMD Artix-7 XC7A35T。LUT6 20,800 (5,200 スライス × 4)・ロジックセル 33,280・ブロック RAM 1,800 kbit | スイッチ 16、LED 16、ボタン 5、7 セグ 4 桁、VGA、Pmod 4、USB HID、USB-UART |
| Digilent Arty A7 (秋月の品) | AMD Artix-7 XC7A100T。LUT の数は未確認 | Pmod・Arduino・chipKIT 用のヘッダ。DDR3 とイーサネットの有無は未確認 |

## 価格

商品ページの税込みの値 (DigiKey はページ表示の税抜 24,954 円 + 10 % = 27,449 円)。

| ボード | 店 (商品コード) | 税込み | Pico 2 の何倍 |
| --- | --- | --- | --- |
| Tang Nano 9K | 秋月電子通商 (117448) | 3,780 円 | 3.8 倍 |
| Gowin RUNBER | 秋月電子通商 (116723) | 4,280 円 | 4.3 倍 |
| Fomu PVT1 | スイッチサイエンス (6380) | 5,692 円 | 5.7 倍 |
| Tang Nano 20K | 秋月電子通商 (130974) | 6,280 円 | 6.3 倍 |
| Tang Primer 25K キット | 秋月電子通商 (129610) | 6,280 円 | 6.3 倍 |
| DE10-Lite | DigiKey (P0466) | 27,449 円 | 27.7 倍 |
| Basys 3 | 秋月電子通商 (108634) | 35,100 円 | 35.5 倍 |
| Arty A7 (XC7A100T) | 秋月電子通商 (113488) | 53,710 円 | 54.3 倍 |
| iCEBreaker | 国内の店は未確認 (海外は Crowd Supply で 69 ドル、SparkFun の 84.95 ドルは販売終了) | 未確認 | 未確認 |

秋月の在庫は Tang Nano 9K が 128 個、20K が 71 個、Primer 25K が 41 個。スイッチサイエンスの Tang Primer (旧型) は売り切れ。
**Tang 系の 3 機種 (3,780 円〜6,280 円) は、AMD と Intel の大学向けボードの 1/4 〜 1/14 の値段**。

## 情報の多さ

どれも 1 回だけ数えた**目安**。

- **日本語の記事**: Qiita の API (`/api/v2/items?query="ボード名"`) の `Total-Count`。Zenn (語を絞れない) とブログは数えていない
- **GitHub のリポジトリ**: 検索 API (`search/repositories`、`ボード名 in:name,description`) の `total_count`。別の物も混じる
- **道具**: 開いた道具は nextpnr と Apicula の README の一覧、メーカーの道具 (無料か) は各社のページ

| ボード | Qiita の記事 | GitHub のリポジトリ | Yosys / nextpnr | メーカーの道具 |
| --- | --- | --- | --- | --- |
| Tang Nano 9K | 29 | 399 | 対応 (Apicula の一覧) | Gowin EDA (Standard 版と Education 版)。無償の条件は登録後にしか見えず未確認 |
| Tang Nano 20K | 4 | 227 | 対応 (同上) | 同上 |
| Tang Primer 25K | 8 | 46 | nextpnr は GW5A 系 (Arora V) を挙げる。Apicula のボードの一覧には無い (未確認) | 同上 (Gowin EDA v1.9.9Beta-4 以降が要る) |
| iCEBreaker | 5 (iCEstick は 0) | 2,658 (iCEstick は 148。多すぎて目安にならない) | 対応 (nextpnr の iCE40 は安定版) | iCEcube2。趣味や教育者には Lattice に頼むと無償の許可が出る |
| DE10-Lite | 10 | 739 | nextpnr の一覧に無い | Quartus の無償版かは未確認 |
| Basys 3 | 15 | 1,930 (Basys3 は 1,582) | nextpnr は Xilinx 7 系を**実験段階**として載せる | Vivado WebPACK は無償 (Digilent の資料) |
| Arty A7 | 29 | 301 | 同上 | 未確認 (Vivado は同じ系列) |

- **開いた道具をそのまま使えるのは Gowin (9K・20K) と Lattice iCE40**
- Tang Nano 9K の Qiita の記事は Tang 系で最多だが、「日本語で調べれば出る」程度
- GitHub の数が多いのは AMD と Intel の大学向けボード。ただし 1 台 3〜5 万円

## この本が Tang Nano 20K を選ぶ理由

1. **規模とメモリ**: LUT4 が 9K の 2.4 倍で、SDRAM 64 Mbit がある。主記憶の要る題 (8-27 の LiteX・16-8 の LiteEth) まで、1 枚のボードで通せる
2. **ピンの電圧がそろっている**: ヘッダのピンは全部 3.3 V。9K の 1.8 V のバンク (下の「9K で始めるとき」) を気にしなくてよい
3. **開いた道具**: Yosys と nextpnr (Apicula) で合成から書き込みまで通せる
4. **TD4 の元との縁**: Soft-FPGA-TD4 の元の [simpleTD4](https://github.com/asfdrwe/simpleTD4) は
   初代の Tang Nano (GW1N-1) で動かす手順を README に書いている。同じ Gowin なので Verilog はそのまま載る (8-22)

欠点: **価格**が Pico 2 の 6.3 倍で、9K の 1.7 倍。ヘッダのピンは 40 本で、9K (48 本) より少ない。
**ボードのボタンは押すと 1** で、9K (押すと 0) と逆 (下の表)。5 V は不可 (0-3・8-5)。
**この本の「並び 03」は、ヘッダの端から数えた順番** (図でピンの名前の横に出る 01〜40、9K は 01〜48)。ボードには印字が無く、FPGA のピン番号とも別の数なので、ピンは先に書いた名前 (`IO75`) で探す。
**ヘッダの IO75 (並び 03) は使わない。** ボードの上で書き込みの石 BL616 の起動の切り替え (BOOT) のピンにじかにつながり、10 kΩ で GND へ引き下げてある (Sipeed の回路図 v3921)。電源を入れるときに IO75 が H だと、BL616 が書き換えのモードで立ち上がり、USB で書き込めなくなるおそれがある (回路図から読んだことで、実機では確かめていない)。IO86 (並び 28)・IO76 (並び 38) も BL616 につながるので、この本の 20K の回路では 3 つとも使わない。
IO85 (並び 04)・IO80 (並び 37) は TF カードの差し込み口の D1・D2 に、IO52 (並び 21)・IO53 (並び 22) は HDMI の EDID の線 (ボードの上でプルアップ) につながるので、これらも使わない (同じ回路図)。
**IO26 (並び 11) は、プルアップで受ける入力 (スイッチなど) に使わない。** HDMI の接続検出 (HPD) の線と共用で、ボードの上で 5.1 kΩ を通して GND につながる (回路図 v3923 の R46)。FPGA の中のプルアップはこれに負け、何もつながなくても 0 と読まれることがある (2026-12-17 に実機で確かめた。同じバンクの IO28 を出力に使うと 0、使わないと 1 だった)。出力には使える。プルアップが負ける理屈は [01-circuits 11-2 のおまけ](../../01-circuits/11-microcontrollers/02-pull-up-down/README.md)。

### 9K で始めるとき

9K は Pico 2 の 3.8 倍で、20K より 2,500 円安い。カウンタ・UART・TD4 のような小さな CPU は載る (8-8 で実測)。

- 各題の「Tang Nano 9K で組むとき」の小節を開く。9K の回路図・実体配線図・ピンの対応・制約ファイルがある
- **BANK3 (右の列の IO79〜IO86) は 1.8 V** で、ほかのピンは 3.3 V。3.3 V の部品を BANK3 につながない
- SDRAM が要る題 (15-3・8-27・16-8) は 9K では組めない。9K だけにある PSRAM の題は 15-2

## Tang Nano 9K・20K の情報源

ボードのことで迷ったら、まず次のページを見る。この本の値とピンの番号もここから取った。

| ボード | 公式 (Sipeed) | 秋月電子通商 |
| --- | --- | --- |
| Tang Nano 9K | [Sipeed Wiki の Tang Nano 9K](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)・[TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example) | [Tang Nano 9K (117448)](https://akizukidenshi.com/catalog/g/g117448/) |
| Tang Nano 20K | [Sipeed Wiki の Tang Nano 20K](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)・[TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) | [Tang Nano 20K (130974)](https://akizukidenshi.com/catalog/g/g130974/) |

- **Sipeed Wiki**: 仕様・ピン配置図・回路図・寸法図と、Gowin EDA の入れ方・例の手順。英語版を挙げた
  (URL の `en` を `zh` に替えると中国語版)。ピンの電圧 (9K の 1.8 V のバンク) はここのピン配置図で確かめる。
  日本語版は無いので、載っている物・注意・困ったときを日本語で書き直したのが [おまけ: Sipeed の wiki を日本語で案内する](02-tang-nano-wiki/README.md)
- **TangNano-9K-example / TangNano-20K-example**: Sipeed の例のリポジトリ。制約ファイル (`.cst`) の
  ピンの番号の手本で、8-5 の制約ファイルと 8-25 の 9K と 20K の移し替えはここから写した。
  どの例で何が動くかと、この本の題との対応は [おまけ: Sipeed のサンプル集を読む](02-tang-nano-examples/README.md)
- **秋月電子通商の商品ページ**: 日本語の説明と主な仕様・税込みの価格・在庫。国内で買うときの窓口。
  20K のページにはメーカーの Wiki とデータシートへのリンクもある

> [!CAUTION]
> **9K と 20K はピン互換ではない。** 同じ番号のピンが別の役をする
> (4 番ピンは 9K ではボタン、20K ではクロック)。情報源も、手元のボードのページを見る。
>
> **Verilog はそのままでは載らない。ピンの設定 (制約ファイル `.cst`) を書き替える。**
> 9K の `.cst` のまま 20K に載せると、配置配線は通っても動かない。手順は 8-25。

9K と 20K の違い (詳しい表は 8-25、同じ設計を両方に合成して比べたのは 15-8):

| 項目 | Tang Nano 9K | Tang Nano 20K |
| --- | --- | --- |
| FPGA と道具に渡す名前 | GW1NR-9 (`GW1NR-LV9QN88PC6/I5`) | GW2AR-18 (`GW2AR-LV18QN88C8/I7`) |
| クロック (27 MHz) | 52 番ピン | 4 番ピン |
| ボードの LED (6 個、0 で点く) | 10・11・13〜16 番 | 15〜20 番 |
| 押しボタン | 4 番・3 番。**押すと 0** | 88 番・87 番。**押すと 1** |
| USB シリアル (FPGA → PC・PC → FPGA) | 17 番・18 番 | 69 番・70 番 |
| ヘッダのピンの電圧 | 3.3 V。ただし BANK3 (IO79〜IO86) は 1.8 V | 全部 3.3 V |
| パッケージの中のメモリ | PSRAM 64 Mbit | SDRAM 64 Mbit |
| HDMI の差動の出力 | `ELVDS_OBUF` (`LVDS25E`) | `TLVDS_OBUF` (`LVDS25`) |
| 書き込みの石 | BL702 | BL616 |
| 書き込みの石とつながるヘッダのピン | 調べていない | IO75 (並び 03、BL616 の BOOT)・IO86 (並び 28)・IO76 (並び 38)。この本では使わない |
| ほかの物とつながるので使わないヘッダのピン | 68〜75 番 (HDMI)。ほかに空きがあれば避ける | IO85 (並び 04)・IO80 (並び 37) (TF カード)、IO52 (並び 21)・IO53 (並び 22) (HDMI の EDID、プルアップ) |
| プルアップの入力に使わないヘッダのピン | 調べていない | IO26 (並び 11、HDMI の HPD と共用。ボードの上で 5.1 kΩ を通して GND) |

- **ボタンの向きが逆**なので、リセットの極性を最上位で合わせ、`.cst` の `PULL_MODE` も `UP` から `DOWN` に替える (8-25)
- **HDMI は部品の名前も替える**。ピンの設定だけでは、ビットストリーム作りで止まる (15-8)
- **メモリは別の部品**。PSRAM と SDRAM で読み書きの回路が違うので、9K の PSRAM の回路 (15-2) は 20K では使えない (20K は 15-3)
- 合成・配置配線・ビットストリーム作り・書き込みの 4 手は、機種の名前だけ替える (8-25 の「4 手の打ち方」)

## 見るべき値

買う前に確かめる。

| 確かめること | どこを見るか | 目安 |
| --- | --- | --- |
| ピンの電圧 | 販売店・メーカーの仕様。BANK ごとの電圧 | 3.3 V (1.8 V のバンクがあれば印を付ける) |
| 書き込みの道具 | 開いた道具 (Yosys・nextpnr) が対応するか | 一覧に載るチップ |
| ピンの割り当て | ボードの回路図とピン配置図 | 8-5 の制約ファイルに写せる |
| 国内で買えるか | 店の在庫と税込みの値 | 在庫が 1 個以上 |

## シミュレーションでの確かめ (対象外)

Verilog が無い。LUT・FF の数・値段・付属品はメーカーと店の資料の値で、シミュレーションでは確かめられない。

## 出典

自作。値は次のページで読んだ。

- 20K の IO75 (並び 03) と BL616 の BOOT のつながり: Sipeed の Tang Nano 20K の回路図 v3921 ([写し](https://iot-kmutnb.github.io/blogs/fpga/tang_nano_boards/tang_nano_20k_schematic_v1.3.pdf))
- 20K の IO85 (並び 04) と IO80 (並び 37) が TF カードの差し込み口の D1・D2 (`PIN85_SDIO_D1` ほか)、IO52 (並び 21) と IO53 (並び 22) が HDMI の EDID の線 (`PIN52_EDID_DAT`・`PIN53_EDID_CLK`。ボードの上でプルアップ) につながること: Sipeed の Tang Nano 20K の回路図 v3921
- 20K の IO26 (並び 11) が HDMI の HPD に 2.2 kΩ (R47)、GND に 5.1 kΩ (R46) でつながること: Sipeed の [Tang Nano 20K の回路図 v3923](https://dl.sipeed.com/TANG/Nano_20K/2_Schematic/v3923/Tang_Nano_20K_3923_Schematics.pdf) の 4 ページ
- 価格・在庫: [秋月電子通商](https://akizukidenshi.com/) の商品ページ
  ([Tang Nano 9K](https://akizukidenshi.com/catalog/g/g117448/)・
  [Tang Nano 20K](https://akizukidenshi.com/catalog/g/g130974/)・
  [Tang Primer 25K キット](https://akizukidenshi.com/catalog/g/g129610/)・
  [RUNBER](https://akizukidenshi.com/catalog/g/g116723/)・
  [Basys 3](https://akizukidenshi.com/catalog/g/g108634/)・
  [Arty A7](https://akizukidenshi.com/catalog/g/g113488/))、
  [スイッチサイエンスの Fomu](https://www.switch-science.com/products/6380)、
  [DigiKey の DE10-Lite (P0466)](https://www.digikey.jp/en/products/detail/terasic-inc/P0466/6230089)
- 仕様: [Sipeed Tang Nano 9K](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)・
  [Tang Nano 20K](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)・
  [Tang Primer 25K](https://wiki.sipeed.com/hardware/en/tang/tang-primer-25k/primer-25k.html) の wiki、
  [Digilent の Basys 3 の資料](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Basys-3_Datasheet_0525.pdf)
- 開いた道具: [nextpnr](https://github.com/YosysHQ/nextpnr) と
  [Apicula](https://github.com/YosysHQ/apicula) の README
- メーカーの道具: [Lattice iCEcube2](https://www.latticesemi.com/icecube2)、
  [Gowin のダウンロードページ](https://www.gowinsemi.com/en/support/download_eda/)
- 記事数: [Qiita API v2](https://qiita.com/api/v2/docs)、リポジトリ数: [GitHub の検索 API](https://docs.github.com/ja/rest/search/search)

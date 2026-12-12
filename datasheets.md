# 部品のデータシート (リンク集)

> [!WARNING]
> この本は AI (Claude) が書いたもので、人間の専門家の校正を受けていない。
> 型番の取り違え・リンク切れがありうる。部品を買う前に、売り場の型番とデータシートを自分で見比べてほしい。

教科書の部品表に出る型番のデータシートへのリンク。**確認済**のものは、2026-10-06 に PDF を取得して先頭の型番が合うことを確かめた。**未確認**のものは、メーカーのサイトが機械からの取得を断る、または公式の PDF が見つからないもので、ブラウザで開いて確かめる。

**版**は資料の文書番号と改訂 (TI なら SCLS181H のような番号と改訂の年月)。リンクが切れても、この番号でメーカーのサイトを探し直せる。**控え**は Internet Archive の [Wayback Machine](https://web.archive.org/) に保存した写しで、元のリンクが消えたときに使う。PDF そのものは、著作権がメーカーにあるのでこのリポジトリには置かない。

同じ型番に作り手が何社もある部品 (74HC、2N7000、1N4148 など) は、1 社の資料を代表に置いた。電気的な値は作り手で少し違うので、買った部品の資料で読み直す。

## 確認済

### トランジスタ・FET・サイリスタ

| 型番 | 内容 | 版 | データシート | 控え |
| --- | --- | --- | --- | --- |
| 2N7000 / BS170 | N ch MOSFET (TO-92) | Vishay 70226 Rev. F (2001-07) | [PDF](https://www.vishay.com/docs/70226/70226.pdf)。2N7000 のピンの並びは実物で確かめる: onsemi の 2007 年版の図は S G D、2022 年版の表は D G S で食い違う。この教科書の図のピンの名前は 2007 年版 (S G D) に従う。実物はテスタで確かめる | [Wayback](https://web.archive.org/web/20260326171844/https://www.vishay.com/docs/70226/70226.pdf) |
| 2SC3355 / 2SC3355L | 高周波 NPN (fT 7 GHz) | NEC P10355EJ3V1DS00 (第 3 版) | [PDF](https://static.chipdip.ru/lib/225/DOC000225164.pdf) | [Wayback](https://web.archive.org/web/20261006192755/https://static.chipdip.ru/lib/225/DOC000225164.pdf) |
| 2N5109 | 高周波 NPN (TO-39、fT 1.2 GHz。広帯域帰還アンプ) | Advanced Power Technology 2N5109 Rev. - (2004-06) | [PDF](https://www.electrokit.com/upload/product/40325/40325109/2N5109_REV.pdf)。ピンは 1 E・2 B・3 C (出っ張りの隣が 1)。缶がどのピンとつながるかは書かれていないので、実物はテスタで確かめる | — |
| 2N3866 / 2N3866A | 高周波 NPN (TO-39、fT 500 / 800 MHz。小電力の送信) | Central Semiconductor 2N3866 series R2 (2010-09-15) | [PDF](https://www.triopak.fi/files/product/Central%20Semiconductor/2N3866_series.pdf)。TO-39 の外形図で 1 E・2 B・3 C。缶の接続は書かれていないので、実物はテスタで確かめる | — |
| IRF9540 | P ch パワー MOSFET | Vishay 91078 Rev. C (2021-08) | [PDF](https://www.vishay.com/docs/91078/91078.pdf) | [Wayback](https://web.archive.org/web/20260430150732/https://www.vishay.com/docs/91078/91078.pdf) |

### ダイオード

| 型番 | 内容 | 版 | データシート | 控え |
| --- | --- | --- | --- | --- |
| 1N4148 | 小信号スイッチング | Vishay 81857 Rev. 1.6 (2024-11) | [PDF](https://www.vishay.com/docs/81857/1n4148.pdf) | [Wayback](https://web.archive.org/web/20260910063119/https://www.vishay.com/docs/81857/1n4148.pdf) |
| 1SS154 | 高周波ショットキー (UHF〜S バンドの検波、SC-59) | 東芝 2007-11-01 (秋月の控え) | [PDF](https://akizukidenshi.com/goodsaffix/1SS154.pdf) | — |
| 1N5817 / 1N5818 / 1N5819 | ショットキー | Vishay 88525 (2020-07) | [PDF](https://www.vishay.com/docs/88525/1n5817.pdf) | [Wayback](https://web.archive.org/web/20260926233424/https://www.vishay.com/docs/88525/1n5817.pdf) |
| 1N4001〜1N4007 | 整流 | Vishay 88503 (2020-04) | [PDF](https://www.vishay.com/docs/88503/1n4001.pdf) | [Wayback](https://web.archive.org/web/20260926191906/https://www.vishay.com/docs/88503/1n4001.pdf) |

### オペアンプ・コンパレータ・アナログ IC

| 型番 | 内容 | 版 | データシート | 控え |
| --- | --- | --- | --- | --- |
| LM358 | 2 回路オペアンプ (LM158 / LM258 と共通) | SLOS068AB (2024-10) | [PDF](https://www.ti.com/lit/ds/symlink/lm358.pdf) | [Wayback](https://web.archive.org/web/20261004161810/https://www.ti.com/lit/ds/symlink/lm358.pdf) |
| TL071 / TL072 | JFET 入力オペアンプ | SLOS080W (2025-07) | [PDF](https://www.ti.com/lit/ds/symlink/tl071.pdf) | [Wayback](https://web.archive.org/web/20261004150708/https://www.ti.com/lit/ds/symlink/tl071.pdf) |
| MCP6002 | レール to レール オペアンプ | DS20001733L | [PDF](https://ww1.microchip.com/downloads/en/DeviceDoc/MCP6001-1R-1U-2-4-1-MHz-Low-Power-Op-Amp-DS20001733L.pdf) | [Wayback](https://web.archive.org/web/20261004005311/https://ww1.microchip.com/downloads/en/DeviceDoc/MCP6001-1R-1U-2-4-1-MHz-Low-Power-Op-Amp-DS20001733L.pdf) |
| LM393 | 2 回路コンパレータ | SLCS005AH (2025-04) | [PDF](https://www.ti.com/lit/ds/symlink/lm393.pdf) | [Wayback](https://web.archive.org/web/20261006194001/https://www.ti.com/lit/ds/symlink/lm393.pdf) |
| LM386 | 低電圧のオーディオ電力増幅 | SNAS545D (2023-08) | [PDF](https://www.ti.com/lit/ds/symlink/lm386.pdf) | [Wayback](https://web.archive.org/web/20261001143649/https://www.ti.com/lit/ds/symlink/lm386.pdf) |
| NE555 | タイマー IC | SLFS022K (2026-03) | [PDF](https://www.ti.com/lit/ds/symlink/ne555.pdf) | [Wayback](https://web.archive.org/web/20261006194200/https://www.ti.com/lit/ds/symlink/ne555.pdf) |
| TA7642 (UTC 7642) | AM ラジオ IC (TO-92。互換品の資料。東芝の原本は見つからない) | Unisonic QW-R110-015.C (2018) | [PDF](https://www.kyohritsu.com/eclib/PDF/7/7642.pdf)。旧版 QW-R110-015,A は [秋月の写し](https://akizukidenshi.com/goodsaffix/UTC7642.pdf)。2026-12-06 に両方を開いて確かめた: TO-92 のピンは 1 GND・2 入力・3 出力 (.C の表)、VCC 1.2 / 1.3 / 1.6 V、静止電流 0.14 / 0.20 / 0.30 mA、絶対最大 6 V、入力抵抗 3 MΩ、試験回路と応用回路 (100 kΩ・0.01 µF・RAGC 1〜1.5 kΩ・1.5 V) | — |

### 電源 IC

| 型番 | 内容 | 版 | データシート | 控え |
| --- | --- | --- | --- | --- |
| 7805 (LM340 系) | 5 V 三端子レギュレータ | SNOSBT0L (2016-09) | [PDF](https://www.ti.com/lit/ds/symlink/lm340.pdf) | [Wayback](https://web.archive.org/web/20261006194223/https://www.ti.com/lit/ds/symlink/lm340.pdf) |
| LM317 | 可変の三端子レギュレータ | SLVS044Z (2025-04) | [PDF](https://www.ti.com/lit/ds/symlink/lm317.pdf) | [Wayback](https://web.archive.org/web/20261004184150/https://www.ti.com/lit/ds/symlink/lm317.pdf) |
| LM1117 | LDO | SNOS412Q (2023-01) | [PDF](https://www.ti.com/lit/ds/symlink/lm1117.pdf) | [Wayback](https://web.archive.org/web/20261006194346/https://www.ti.com/lit/ds/symlink/lm1117.pdf) |
| AMS1117 | LDO (3.3 V) | 記載なし | [PDF](http://www.advanced-monolithic.com/pdf/ds1117.pdf) | [Wayback](https://web.archive.org/web/20261004164730/http://www.advanced-monolithic.com/pdf/ds1117.pdf) |
| MC34063 | スイッチングレギュレータ IC | SLLS636N (2015-01) | [PDF](https://www.ti.com/lit/ds/symlink/mc34063a.pdf) | [Wayback](https://web.archive.org/web/20261006194433/https://www.ti.com/lit/ds/symlink/mc34063a.pdf) |
| LM2596 | 降圧スイッチングレギュレータ | SNVS124G (2023-03) | [PDF](https://www.ti.com/lit/ds/symlink/lm2596.pdf) | [Wayback](https://web.archive.org/web/20261004013103/https://www.ti.com/lit/ds/symlink/lm2596.pdf) |
| TP4056 | リチウムイオン充電 IC | 記載なし | [PDF](https://dlnmh9ip6v2uc.cloudfront.net/datasheets/Prototyping/TP4056.pdf) | — |

### ロジック IC

| 型番 | 内容 | 版 | データシート | 控え |
| --- | --- | --- | --- | --- |
| 74HC00 | NAND | SCLS181H (2021-08) | [PDF](https://www.ti.com/lit/ds/symlink/sn74hc00.pdf) | [Wayback](https://web.archive.org/web/20261006195112/https://www.ti.com/lit/ds/symlink/sn74hc00.pdf) |
| 74HC02 | NOR | SCLS076G (2020-12) | [PDF](https://www.ti.com/lit/ds/symlink/sn74hc02.pdf) | — |
| 74HC04 | インバータ | SCLS078H (2021-04) | [PDF](https://www.ti.com/lit/ds/symlink/sn74hc04.pdf) | [Wayback](https://web.archive.org/web/20261006195353/https://www.ti.com/lit/ds/symlink/sn74hc04.pdf) |
| 74HC08 | AND | SCLS081J (2025-02) | [PDF](https://www.ti.com/lit/ds/symlink/sn74hc08.pdf) | [Wayback](https://web.archive.org/web/20261006195600/https://www.ti.com/lit/ds/symlink/sn74hc08.pdf) |
| 74HC32 | OR | SCLS200F (2021-04) | [PDF](https://www.ti.com/lit/ds/symlink/sn74hc32.pdf) | [Wayback](https://web.archive.org/web/20261006195703/https://www.ti.com/lit/ds/symlink/sn74hc32.pdf) |
| 74HC86 | XOR | SCLS100F (2021-04) | [PDF](https://www.ti.com/lit/ds/symlink/sn74hc86.pdf) | [Wayback](https://web.archive.org/web/20261006195735/https://www.ti.com/lit/ds/symlink/sn74hc86.pdf) |
| 74HC14 | シュミットトリガのインバータ | SCLS085L (2025-02) | [PDF](https://www.ti.com/lit/ds/symlink/sn74hc14.pdf) | — |
| 74HC74 | D フリップフロップ | SCLS094F (2021-06) | [PDF](https://www.ti.com/lit/ds/symlink/sn74hc74.pdf) | [Wayback](https://web.archive.org/web/20261006200013/https://www.ti.com/lit/ds/symlink/sn74hc74.pdf) |
| 74HC161 | 4 ビットカウンタ (同期、非同期クリア) | SCLS297D (2003-09) | [PDF](https://www.ti.com/lit/ds/symlink/sn74hc161.pdf) | [Wayback](https://web.archive.org/web/20261006200055/https://www.ti.com/lit/ds/symlink/sn74hc161.pdf) |
| 74HC163 | 4 ビットカウンタ (同期クリア) | SCLS298D (2003-10) | [PDF](https://www.ti.com/lit/ds/symlink/sn74hc163.pdf) | [Wayback](https://web.archive.org/web/20261006200156/https://www.ti.com/lit/ds/symlink/sn74hc163.pdf) |
| 74HC138 | 3 線→8 線デコーダ | SCLS107G (2021-10) | [PDF](https://www.ti.com/lit/ds/symlink/sn74hc138.pdf) | [Wayback](https://web.archive.org/web/20261006111054/https://www.ti.com/lit/ds/symlink/sn74hc138.pdf) |
| 74HC154 | 4 線→16 線デコーダ | Nexperia Rev. 10 (2024-08) | [PDF](https://assets.nexperia.com/documents/data-sheet/74HC_HCT154.pdf) | [Wayback](https://web.archive.org/web/20261006200256/https://assets.nexperia.com/documents/data-sheet/74HC_HCT154.pdf) |
| 74HC194 | 4 ビットシフトレジスタ | SCHS164G (2006-05) | [PDF](https://www.ti.com/lit/ds/symlink/cd74hc194.pdf) | [Wayback](https://web.archive.org/web/20260923170717/https://www.ti.com/lit/ds/symlink/cd74hc194.pdf) |
| 74HC245 | バスバッファ | SCLS131F (2022-08) | [PDF](https://www.ti.com/lit/ds/symlink/sn74hc245.pdf) | [Wayback](https://web.archive.org/web/20260923015019/https://www.ti.com/lit/ds/symlink/sn74hc245.pdf) |
| 74HC4051 | 8 チャネル アナログマルチプレクサ | SCHS122O (2026-01) | [PDF](https://www.ti.com/lit/ds/symlink/cd74hc4051.pdf) | [Wayback](https://web.archive.org/web/20261012102112/https://www.ti.com/lit/ds/symlink/cd74hc4051.pdf) |
| 74HC283 | 4 ビット全加算器 | SCHS176E (2022-07) | [PDF](https://www.ti.com/lit/ds/symlink/cd74hc283.pdf) | [Wayback](https://web.archive.org/web/20261006200944/https://www.ti.com/lit/ds/symlink/cd74hc283.pdf) |
| 74HC595 | シフトレジスタ (ラッチ付き) | SCLS041J (2021-10) | [PDF](https://www.ti.com/lit/ds/symlink/sn74hc595.pdf) | — |
| CD4011 | NAND (CMOS 4000 系) | SCHS021D (2003-09) | [PDF](https://www.ti.com/lit/ds/symlink/cd4011b.pdf) | [Wayback](https://web.archive.org/web/20260828011251/https://www.ti.com/lit/ds/symlink/cd4011b.pdf) |
| CD4013 | D フリップフロップ | SCHS023E (2016-09) | [PDF](https://www.ti.com/lit/ds/symlink/cd4013b.pdf) | [Wayback](https://web.archive.org/web/20261006201449/https://www.ti.com/lit/ds/symlink/cd4013b.pdf) |
| CD4017 | ジョンソンカウンタ | SCHS027C (2004-02) | [PDF](https://www.ti.com/lit/ds/symlink/cd4017b.pdf) | [Wayback](https://web.archive.org/web/20260924161200/https://www.ti.com/lit/ds/symlink/cd4017b.pdf) |
| CD4040 | 12 段バイナリカウンタ | SCHS030D (2003-12) | [PDF](https://www.ti.com/lit/ds/symlink/cd4040b.pdf) | [Wayback](https://web.archive.org/web/20261006222955/https://www.ti.com/lit/ds/symlink/cd4040b.pdf) |
| CD4069UB | インバータ | SCHS054E (2019-01) | [PDF](https://www.ti.com/lit/ds/symlink/cd4069ub.pdf) | — |
| CD4070B | XOR | SCHS055E (2003-09) | [PDF](https://www.ti.com/lit/ds/symlink/cd4070b.pdf) | — |
| CD4071B | OR | SCHS056D (2003-08) | [PDF](https://www.ti.com/lit/ds/symlink/cd4071b.pdf) | — |
| CD4081B | AND | SCHS057C (2003-09) | [PDF](https://www.ti.com/lit/ds/symlink/cd4081b.pdf) | — |

### ドライバ・変換

| 型番 | 内容 | 版 | データシート | 控え |
| --- | --- | --- | --- | --- |
| ULN2003A | 7 回路のダーリントンドライバ | SLRS027T (2025-03) | [PDF](https://www.ti.com/lit/ds/symlink/uln2003a.pdf) | — |
| L293D | モータドライバ (H ブリッジ) | SLRS008D (2016-01) | [PDF](https://www.ti.com/lit/ds/symlink/l293d.pdf) | — |
| MCP3008 | 10 ビット 8 ch ADC (SPI) | DS21295D (2008-12) | [PDF](https://cdn-shop.adafruit.com/datasheets/MCP3008.pdf) | — |
| Si5351 | I2C のクロック発生器 | Rev. 1.3 | [PDF](https://www.skyworksinc.com/-/media/Skyworks/SL/documents/public/data-sheets/Si5351-B.pdf) | — |

### センサー・モジュール・マイコン

| 型番 | 内容 | 版 | データシート | 控え |
| --- | --- | --- | --- | --- |
| LM35 | アナログ温度センサー | SNIS159H (2017-12) | [PDF](https://www.ti.com/lit/ds/symlink/lm35.pdf) | — |
| TMP36 | アナログ温度センサー | Rev. E | [PDF](https://cdn-learn.adafruit.com/assets/assets/000/010/131/original/TMP35_36_37.pdf) | — |
| MCP9808 | I2C 温度センサー | DS25095A (2011-10) | [PDF](https://ww1.microchip.com/downloads/en/DeviceDoc/25095A.pdf) | [Wayback](https://web.archive.org/web/20260829185052/http://ww1.microchip.com/downloads/en/DeviceDoc/25095A.pdf) |
| LM75 | I2C 温度センサー | SNIS153D (2015-10) | [PDF](https://www.ti.com/lit/ds/symlink/lm75b.pdf) | — |
| DS18B20 | 1-Wire 温度センサー | REV 042208 | [PDF](https://cdn-shop.adafruit.com/datasheets/DS18B20.pdf) | — |
| HC-SR04 | 超音波距離モジュール | 記載なし | [PDF](https://cdn.sparkfun.com/datasheets/Sensors/Proximity/HCSR04.pdf) | — |
| SG90 | マイクロサーボ | 記載なし | [PDF](https://www.friendlywire.com/projects/ne555-servo-safe/SG90-datasheet.pdf) | — |
| nRF24L01+ | 2.4 GHz トランシーバ | Rev. 1.0 | [PDF](https://www.sparkfun.com/datasheets/Components/SMD/nRF24L01Pluss_Preliminary_Product_Specification_v1_0.pdf) | — |
| RP2350 | マイコン (Raspberry Pi Pico 2 の石) | build 80d627281ed5 | [PDF](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf) | — |
| Raspberry Pi Pico 2 | ボード | build d4e0f1799616 | [PDF](https://datasheets.raspberrypi.com/pico/pico-2-datasheet.pdf) | — |
| HC-49 系の水晶 | 水晶振動子 (例: Abracon ABL) | REVISED 03-31-23 | [PDF](https://www.abracon.com/Resonators/ABL.pdf) | — |

### コネクタ・モジュール

| 型番 | 内容 | 版 | データシート | 控え |
| --- | --- | --- | --- | --- |
| AE-RJ-45-LAN-DIP-A (秋月 105404) | LAN コネクターDIP化キットの基板。25.36 × 15 mm、8 ピンを 2.54 mm の 1 列に出す | 記載なし | [PDF](https://akizukidenshi.com/goodsaffix/AE-RJ-45-LAN-DIP-A.pdf)。基板の穴加工図・パターン図・実装参考図の 9 ページだけで、ピンの番号と電気の仕様は書かれていない。ヘッダ 1〜8 番とジャックの 1〜8 番の対応は、組む前にテスターで確かめる | — |
| AE-pulse-DIP_K (秋月 109374) | パルストランス内蔵モジュラージャックDIP化キット。中は TAIMAG RJLD-260YC1 (10/100BASE-TX、絶縁 2,250 V DC)。基板は 22.1 × 22.1 mm、CN1・CN2 の 6 ピンずつを 2 列に出す (06-fpga 16-8 と番外 5-6 で使う) | 記載なし | [PDF](https://akizukidenshi.com/goodsaffix/AE-pulse-DIP_RJLD-260YC1.pdf)。RJLD-260YC1 の資料に、キットの Board Pin Assign (部品面から見て CN1 は 1 番から GREEN-C・GREEN-A・TD−・TD+・RD−・RD+、CN2 は YELLOW-C・YELLOW-A・GND・GND・TD-TCT・RD-TCT) が付く。列の間 (約 20.3 mm) と基板の中心のずれは写真からの目安 | — |

### トランス

| 型番 | 内容 | 版 | データシート | 控え |
| --- | --- | --- | --- | --- |
| ST-75 (SANSUI ST シリーズ) | トランジスタ用小型トランス (ドライバートランス)。10 kΩ : 600 Ω (中点付き)、巻数比 4.15:1、直流抵抗 420 Ω / 21 Ω (±20 %)。01-circuits の 6-1 で使う | 記載なし (「参考資料」、秋月の控え。PDF の更新日 2015-07-31) | [PDF](https://akizukidenshi.com/goodsaffix/st.pdf)。ST シリーズ全機種の規格表で、ST-75 の行とリード線識別図 C (10 kΩ 側 = 赤・緑、600 Ω 側 = 白・黒 (中点)・緑) を見た。リード線の太さと、巻線のインダクタンスは書かれていない | [Wayback](https://web.archive.org/web/20260308225219/https://akizukidenshi.com/goodsaffix/st.pdf) |

## 未確認 (ブラウザで開いて確かめる)

| 型番 | 内容 | 探し方 |
| --- | --- | --- |
| 2SC1815 / 2SA1015 | NPN / PNP の小信号トランジスタ (東芝。製造中止で、互換品を使う) | 東芝 (toshiba-semicon-storage.com) の製品ページ。互換品は各社の 2SC1815 相当品の資料 |
| 2SC2120 / 2SA950 | NPN / PNP の小信号トランジスタ | 東芝の旧品。[alldatasheet.com](https://www.alldatasheet.com/) で型番検索 |
| 2N3904 | NPN の小信号トランジスタ | onsemi・Diodes・Nexperia の各社の資料 (型番で検索) |
| 2N5064 | サイリスタ (SCR) | onsemi の 2N5060 系の資料 (型番で検索) |
| 3SK291 | デュアルゲート MOSFET (東芝) | [electronicsdatasheets.com の資料](https://www.electronicsdatasheets.com/download/101912.pdf?format=pdf)。東芝の製品ページ (toshiba-semicon-storage.com の 3SK291) でも見られる |
| 1SS108 / 1SV149 / 1N5231B ほか | 検波・可変容量・ツェナー | 型番で [alldatasheet.com](https://www.alldatasheet.com/) を検索 |
| SA612A | 平衡ミキサ + 局発 IC | NXP の資料 (公式の URL は移動した。型番で検索) |
| LMF501T | AM ラジオ IC (三ツ美電機。TA7642 と同じ使い方の 3 ピン IC) | 型番で [alldatasheet.com](https://www.alldatasheet.com/) を検索。ピンの並びは入手した個体の資料で確かめる |
| SFU455B | セラミックフィルタ 455 kHz (村田) | 村田製作所 (murata.com) の SFU 系の資料 |
| 7905 | −5 V 三端子レギュレータ | TI の LM79xx・onsemi の MC7900 の資料 (型番で検索) |
| AD9833 / ADF4350 | DDS / PLL シンセサイザ | Analog Devices (analog.com) の製品ページ |
| DS3231 | RTC (I2C) | Analog Devices (analog.com) の製品ページ |
| GL5528 | CdS 光センサー | メーカーの資料 (型番で検索) |
| DHT11 / MT3608 | 温湿度センサー / 昇圧モジュール | 型番で検索 |

## 計器

| 計器 | 版 | 資料 | 控え |
| --- | --- | --- | --- |
| Analog Discovery 3 の仕様 | 記載なし | [Specifications (PDF、TestEquity のミラー)](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf) | — |
| Analog Discovery 3 のリファレンスマニュアル | 記載なし | [Reference Manual (PDF、同ミラー)](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf) | — |
| WaveForms | — | [Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual) (digilent.com は機械からは 403。ブラウザで開く) | — |
| tinySA | — | [Specification](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.Specification) | — |

## 保守

- 題に新しい部品を足したら、ここへ 1 行足す。リンクは PDF を取得して先頭の型番を見てから書く
- 行を足したら、版 (表紙かページの下の文書番号と改訂) を書き、`https://web.archive.org/save/<元の URL>` を開いて Wayback に保存し、保存先を控えの列に書く。版の記載がない資料は「記載なし」と書く
- digilent.com・analog.com・onsemi・alldatasheet は機械からの取得を断ることがある。ミラーの PDF を使うか、未確認の表に回す

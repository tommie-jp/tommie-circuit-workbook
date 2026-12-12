# 回路の教科書

> [!WARNING]
> この教科書は AI (Claude) が書いたもので、人間の専門家の校正を受けていない。
> 回路・数値・手順が間違っている可能性がある。組む前に自分で確かめてほしい。

直流の基本から実用回路まで、第 0〜12 章と、道具の章の第 13 章、ラジオの続きの第 14 章。1 題は回路図 (` ```circuit `) に、
ブレッドボードの実体配線図 (` ```breadboard `) と、Analog Discovery 3 で見える波形 (` ```scope `) を並べて、
読んだ回路をそのまま組んで確かめられるようにする。作品にする第 12 章は perfboard の実体配線図も付ける。

- **印**: 古 = 知っておきたい古典の回路、今 = 今の定番。古典の隣に今の等価物を置く
  (例: LM3909 の隣に自動点滅 LED)
- **扱わないもの**: 真空管と、商用電源 (AC 100 V) に直に繋ぐ回路。
  トランスの実験は 12 V 前後の AC アダプタか信号発生器の出力で行う
- **電源は 5 V が既定**。トランスの実験は 12 V 前後の AC アダプタ、レギュレータの入力は 9〜12 V、
  リレーとモータは部品の定格。それ以外で 5 V を外すときは題に理由を書く
- 章の順は読む順。0 が道具、1〜5 が幹 (これで回路が読める)、6〜7 が力の扱い、
  8〜9 が入力と電波、10〜11 がデジタル、12 が仕上げ
- **13 は道具の章** (電源装置 — 定電圧・定電流の使い方)。第 1 章より前に読んでもよい。
  電源装置そのものが題材なので、13 の題は「電源は 5 V が既定」の外で、電圧を題ごとに決める。
  0-6 (安定化電源とファンクションジェネレータ) は第 13 章の入口で、電源装置の使い方の続きは 13-1〜13-3
- **14 は第 9 章の続き** (I/Q と直接変換)。90° ずらした 2 本 (I と Q) で受ける回路を、RC-CR の 90° (14-1) から
  IQ 中波ラジオ (14-7) まで順に組む。第 9 章の 9-10 スーパーヘテロダインと 9-12 バランスドミキサーを読んでから進む

## この本の読み方

- **最初は「必須」の題だけを章の順に読む**。必須の 50 題で、回路図を読み、ブレッドボードに組み、
  計器で確かめる流れが一通り身に付く。慣れたら同じ章の「入門」の題へ進む
- 目次の **段** は題の難しさの層。必須 ⊂ 入門 ⊂ 中級 ⊂ 発展 の入れ子で、中級は書き足していく途中。
  発展は Pico 2 のプログラムが要る題 (9-16・9-17・14-6・14-7)
- 目次の **基板** は組む基板。BB = ブレッドボード、PF = ユニバーサル基板 (perfboard)、
  CB = 銅張り基板、空欄 = 回路図だけの題
- 1 題の中の順は、説明 → 回路図 → 実体配線図 → 計器の設定 → 見るべき値。
  組んだら「見るべき値」と比べて、合っていれば成功
- 以下の「使える範囲」「標準の計器」「標準の部品」は、この本の題が守っている決まり。
  部品や計器をそろえるときの目安にもなる

## 基板ごとの使える範囲 (この教科書の制限基準)

図に描く基板は、次の範囲に収まる回路だけを載せる。数字は安全側に決めた**目安で、実測はしていない**。
範囲に収まるかを疑われる題には、収まる理由を本文に書く。範囲を超える回路は、次の基板へ移す。

| | ブレッドボード | perfboard (ユニバーサル基板) | copper-board (銅張り基板) |
| --- | --- | --- | --- |
| 電圧 | 定常 12 V (DC / AC 実効値) 以下、ピーク 20 V 以下 | 同じ | 定常 12 V 以下 |
| 電流 | 1 穴を通る線ごとに定常 200 mA・ピーク 300 mA 以下。**基板全体で 500 mA 以下** | 1 本の線・ランドごとに定常 500 mA・ピーク 1 A 以下。基板全体で 2 A 以下 | 電力 100 mW 以下 (送信は微弱無線局の範囲)。線・島の幅 3 mm 以上、電流 500 mA 以下、温度上昇 10 ℃ 以下、溝 0.3 mm 以上 |
| 周波数 | 基板の上に組む回路が **3 MHz 以下** | 10 MHz 以下 (1 MHz 以下が無難。10 MHz までは短い配線・良好な GND・デカップリングの単純な回路) | 10 MHz 超〜1 GHz |
| 標準の基板 | `half` → `full` → full + half → full + full (`mini` は避ける) | 5×7 → 7×9 → 9×15 → 10×15 → 12×18 cm | FR-4・1.6 mm・両面 1 oz。5×7 → 7×10 → 10×15 → 10×20 → 12×18 → 15×20 → 20×30 cm |

- 基板の外のモジュールの中の高周波 (DDS の発振・2.4 GHz の無線) は数えない。基板を通るのが SPI や電源だけならよい
- 測定の掃引が範囲を超えるとき (VNA で 100 MHz まで測るなど) は、超える部分は基板の浮遊容量を含む目安、と題に書く
- 商用電源 (AC 100 V) は、どの基板でも扱わない
- **周波数の制限で銅張り基板にする回路でも、低周波の音声増幅部・電源部は、可能なら perfboard に分ける** (増幅段を含むとき)。基板ごとに図を分け、分けた理由を題に書く
- **どの題にも、特に理由がなければ実体配線図・Analog Discovery 3・オシロの図を入れる** (理由になることはCONTRIBUTING.md の「書き方」)。ブレッドボードを使わないときは、使わない理由を題に書く (周波数が 3 MHz を超える・電流が範囲を超える・作品として残す、など)。perfboard や copper-board を使う題も同じ

**トランジスタ・FET の標準と周波数の範囲** (この教科書の目安。データシートの fT・容量から決めた値で、実測はしていない)

| 優先 | 部品 | 使い方 | 周波数の範囲 |
| --- | --- | --- | --- |
| 1 | 2SC1815 (NPN・TO-92・fT 最小 80 MHz) | 増幅 (AF・IF・AM の RF) | 8 MHz 以下 (fT の 1/10) |
| 1 | 2SC1815 | 発振・検波・スイッチ | 27 MHz 以下 (fT の 1/3)。80 MHz 前後は使わない |
| 2 | 2N7000 (N ch MOSFET・TO-92) | スイッチ・ドライバ (PWM・LED・リレー) | 100 kHz 以下が標準、最大 1 MHz |
| 2 | 2N7000 | アナログ増幅 | 1 MHz 以下。RF には使わない |
| 3 | 2SC3355L (NPN・TO-92・fT 典型 7 GHz。ピンは平らな面から左から B・E・C) | 30〜110 MHz の発振・増幅 | 1 GHz 以下。第 2 候補は 2N3904 (電流が小さいと fT が下がる) |

- 増幅は fT の 1/10 (電流増幅率が約 10 残る)、発振・スイッチは fT の 1/3 (約 3 残る) が上限の目安
- 上の範囲の外で使う題は、部品を替えるか、使う理由を題に書く

**部品の形と周波数の範囲** (この教科書の目安。リード付き部品は本体とリードで ESL ≈ 5 nH (03-nanovna 4-7 の 7 nH/cm で穴 2 つぶん)、チップ 1608 は ≈ 0.5 nH と見積もり、**自己共振周波数 (SRF) の 1/4 以下** (値のずれ +7 %) を使える範囲とした。計算値で、実測はしていない)

| 部品 | 3 MHz 以下 | 3〜30 MHz | 30〜300 MHz | 300 MHz〜1 GHz |
| --- | --- | --- | --- | --- |
| 抵抗 (リード、1/4 W 炭素皮膜・金属皮膜) | 使える | 使える。50 Ω 系の終端・アッテネータは金属皮膜でリードを最短に (5 nH は 30 MHz で j0.9 Ω) | リード最短で使える。5 nH は 300 MHz で j9 Ω になるので、100 MHz を超える 50 Ω 系はチップが無難 | チップ (03-nanovna 4-20) |
| セラミックコンデンサ (リード、ディスク・積層) | 使える。0.1 µF の SRF は約 11 MHz (03-nanovna 4-2) | 330 pF 以下 (10 MHz なら 2.7 nF 以下) | 100 MHz で 28 pF、300 MHz で 3 pF 以下にしかならない → チップ | チップ 1608・1005 (1 GHz で 3 pF 以下) |
| フィルムコンデンサ (リード) | 使える (音声・時定数) | 使わない。セラミック (CH / C0G) に替える | 使わない | 使わない |
| 電解コンデンサ | 値として使う (時定数・フィルタ) のは 100 kHz 以下。電源のデカップリングはセラミックと並列で (03-nanovna 4-3) | デカップリングのみ。セラミックと並列 | 同左 | 同左 |
| コイル (アキシアル、カラーコード) | 47 µH 以下が無難。100 µH は 03-nanovna 4-4 の方法で SRF を測ってから | 1 µH 以下 (10 MHz なら 4.7 µH 以下)。Q 40〜60。例: 78FR33K (Q 40 @ 25 MHz、SRF 335 MHz)・78FR56K (SRF 245 MHz) | 100 nH 以下なら 100 MHz まで (リードの 5 nH が値の 5 %)。上は空芯かチップ | 使わない |
| コイル (トロイダル、手巻き) | FT37-61 (十数 MHz まで)。チョーク・トランスは FT37-43 (03-nanovna 4-14) | T37-2 (2〜30 MHz、A<sub>L</sub> 4.0 nH/回²)。Q はアキシアルの 2〜3 倍が目安 | T37-6 (10〜50 MHz、A<sub>L</sub> 3.0 nH/回²) まで。上は空芯 | 使わない → 空芯か線路 |
| コイル (空芯、手巻き) | 巻数が多すぎて不向き | 使える。φ6 mm に 0.5 mm 線を 10 回で 0.33〜0.46 µH (巻きの長さ 8〜5 mm)。間隔で 2 割動くので VNA で詰める | 標準。φ5〜6 mm に数回〜10 回 | 1〜3 回、または基板のパターン (03-nanovna 7-18) |
| チップ部品 (1608 / 2012 の R・C・L) | 使えるが利点が無い (ユニバーサル基板には変換基板が要る) | 同左。チップの L は Q 20〜50 でアキシアルと同等以下 | 銅張り基板に直付けで標準 (03-nanovna 4-17) | 標準 |
| トランジスタの外形 | TO-92 | TO-92 | TO-92 でリード最短 (2SC3355L は TO-92 で 1 GHz まで) | TO-92 (2SC3355L) か SOT-23。GHz は MMIC (03-nanovna 8-6) |

- 帯域の区切りは基板の表と合わせてある: 3 MHz 以下がブレッドボード、10 MHz までが perfboard に組む回路、それより上は銅張り基板。
  03-nanovna の perfboard + 端面 SMA の治具は 30 MHz まで信じられる (03-nanovna 3-6) ので、3〜30 MHz のフィルタ (6-1) はその治具に組む
- 「使える」は値がずれないという意味。デカップリングは |Z| が小さければよいので、SRF の近くでもかまわない (03-nanovna 4-2)
- 表の外の使い方をする題は、SRF か Q を測った図 (03-nanovna 4-2・4-4) か、使う理由を題に書く
- 根拠の例: [Bourns 78F series のデータシート](https://www.bourns.com/docs/Product-Datasheets/78F_series.pdf) (アキシアルの Q・SRF)、
  03-nanovna 6-1 の「寄生成分を入れた比べ」(アキシアル・手巻き・チップを LTspice で比べた表)

## 標準の計器と選び方 (この教科書)

この教科書の標準は、作者が持っていて、広く使われている次の機種にする (機種の仕様の数字は、確認できたものだけを本文に書く)。

| 種類 | 標準 | 理由 |
| --- | --- | --- |
| スペクトラムアナライザ | tinySA Ultra ZS405 | 作者が持っている。広く使われている |
| VNA | LiteVNA64 | 同上 |
| USB 計測器 (オシロ・波形発生器・電源) | Analog Discovery 3 (AD3) | 同上。三相電源の確認には、AD を 2 台使う測り方も紹介する |

### どの計器で確かめるか

| 確かめたいもの | 計器 | 範囲 |
| --- | --- | --- |
| 時間の波形が大事 (形・立ち上がり・包絡線・パルス) | Analog Discovery のオシロ | 10 MHz 以下 |
| スペクトルが大事 (搬送波・高調波・像・側帯波) | 10 MHz 以下は Analog Discovery、それより上は tinySA | tinySA は通常モードで 100 kHz〜800 MHz |
| S11・S21・インピーダンス・SWR・LOGMAG・位相・Smith | VNA | 機種の周波数範囲 |
| 直流の電圧・電流・抵抗 | テスター。電源は Analog Discovery の Supplies | |

- RF の出力は、オシロと tinySA の両方で確かめる。10 MHz を超える出力の波形は、教科書のオシロでは見えないので、tinySA のスペクトルで確かめる
- 波形とスペクトルの両方が大事な題は、10 MHz 以下なら両方を載せる
- 入力インピーダンスの違いを書く。Analog Discovery は 1 MΩ で回路にほとんど負荷をかけない。tinySA と VNA は 50 Ω なので、高インピーダンスの節点には直接つなげない
- 入力の上限を書く。tinySA Ultra の入力は絶対最大 +6 dBm、推奨は +0 dBm 以下、直流は ±5 V までで、超えるときは SMA の減衰器を先に挟む
- 電波を出す題は、アンテナから出さず、同軸ケーブルで直接つなぐか、近くの短い線で拾う。微弱無線局の範囲を守る
- 各題の「計器の設定」の頭に、選んだ計器と理由を 1 行書く
- 図の種類との対応: 波形は scope、スペクトルは spectrum、S パラメータは vna

## 標準の部品・マイコン・言語 (この教科書)

「安価で、入手性が良く、広く使われている」リード品を標準にする。値段と販売状況は、確認できたものだけを本文に書く。

| 種別 | 標準 (第 1) | 第 2 | 使い方の範囲 |
| --- | --- | --- | --- |
| 小信号ダイオード | 1N4148 | | 汎用のスイッチ・クリッパ。100 V・200 mA |
| 整流ダイオード | 1N4007 | | 1 A・1000 V |
| ショットキー | 1N5819 | | 1 A・40 V |
| ツェナー | 0.5 W 品 (5.1 V ほか) | | 定電圧の基準 |
| 検波ダイオード | 1N60 (ゲルマニウム) | ショットキー (SBD) | 1N60 は 30 MHz 以下 (AM・短波)。SBD は 30 MHz〜1 GHz。どちらも目安 |
| オペアンプ | LM358 (2 回路・DIP-8) | MCP6002 (レール to レール) | 5 V 単電源。GBW 約 1 MHz (ゲイン 100 で 10 kHz 以下)、出力は Vcc より約 1.5 V 低い所まで、スピーカーは直接駆動できない |
| オペアンプ (音声) | TL072 | | ± の電源が要る |
| コンパレータ | LM393 | | オープンコレクタ出力 |
| LED | 5 mm 砲弾型の赤・緑・黄・白 | | 5〜10 mA で使う |
| 抵抗 | 1/4 W 炭素皮膜 ±5 % E24 | 金属皮膜 ±1 % | 電力が大きいときは 1/2〜1 W 品 |
| セラミックコンデンサ | 積層セラミック 0.1 µF・50 V (X7R) | | デカップリング。高周波の小容量は NP0/C0G |
| 電解コンデンサ | アルミ 16 V か 25 V | | 耐圧は電源電圧の 2 倍以上。タンタルは使わない |
| フィルムコンデンサ | 0.01〜1 µF | | 音声のカップリング |
| タイマー | NE555 (DIP-8) | | |
| ロジック | 74HC シリーズ | CD4000 系 | 5 V で使う |
| レギュレータ | 78L05・7805 | LDO | |
| リレー | G5V-1 (5 V) | | コイル電流は約 30 mA (2 回路の G5V-2 は約 100 mA) |
| **マイコン** | **Raspberry Pi Pico 2** | | 3.3 V |

- **言語は、第 1 が C / C++、第 2 が MicroPython。教科書のプログラムは、両方の言語を併記するのが標準**
- 標準の外の部品を使う題は、使う理由を題に書く

<!-- toc:start -->

必須・入門・中級・発展は計画の数で、入れ子で数える (入門は必須を含み、中級は入門を含み、発展は全部)。
済 は書き終えた題の数。書き終えた題は link になっている。

| 章 | 題名 | 必須 | 入門 | 中級 | 発展 | 済 |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | 測定と道具 | 3 | 6 | 10 | 10 | 10 |
| 1 | 基本 — 直流と受動部品 | 5 | 10 | 17 | 17 | 17 |
| 2 | トランジスタ — BJT と FET | 6 | 12 | 21 | 21 | 21 |
| 3 | 発振とタイマー | 5 | 9 | 16 | 16 | 16 |
| 4 | OP アンプ | 5 | 11 | 20 | 20 | 20 |
| 5 | 電源 | 5 | 10 | 18 | 18 | 18 |
| 6 | トランスとコイル | 2 | 5 | 10 | 10 | 10 |
| 7 | パワー | 3 | 7 | 14 | 14 | 14 |
| 8 | センサー | 5 | 10 | 20 | 20 | 20 |
| 9 | RF — ラジオと送信 | 4 | 14 | 25 | 27 | 27 |
| 10 | ロジック | 4 | 8 | 20 | 20 | 15 |
| 11 | マイコンと現代の定番 | 2 | 6 | 13 | 13 | 13 |
| 12 | 実用回路 — 作品 | 1 | 3 | 10 | 10 | 10 |
| 13 | 電源装置 — 定電圧・定電流の使い方 | 0 | 3 | 8 | 8 | 8 |
| 14 | I/Q と直接変換 — 90° の 2 本で受ける | 0 | 1 | 6 | 10 | 10 |
| **計** | | **50** | **115** | **228** | **234** | **229** |

## 第 0 章 測定と道具

| # | 題 | 段 | 印 | 基板 |
| --- | --- | --- | --- | --- |
| 0-1 | [テスターで電圧・電流・抵抗を測る — 分圧回路を相手に](00-measure/01-multimeter.md) | 必須 | | BB |
| 0-2 | [ブレッドボードの導通と回路図の読み方 — 同じ列、レール、ネット](00-measure/02-continuity.md) | 必須 | | BB |
| 0-3 | [オシロスコープで波形を見る — 555 の出力を PC オシロ / AD3 で](00-measure/03-oscilloscope.md) | 必須 | 今 | BB |
| 0-4 | [自作テスター — 分流器と倍率器](00-measure/04-shunt-multiplier.md) | 入門 | 古 | BB |
| 0-5 | [hFE チェッカー](00-measure/05-hfe-checker.md) | 入門 | 古 | BB |
| 0-6 | [安定化電源とファンクションジェネレータ — 電流制限を掛けて実験する](00-measure/06-bench-supply-limiting.md) | 入門 | 今 | BB |
| 0-7 | [テブナン等価を測って確かめる](00-measure/07-thevenin.md) | 中級 | | BB |
| 0-8 | [コンデンサ容量計 — ブリッジで測る](00-measure/08-capacitance-bridge.md) | 中級 | 古 | BB |
| 0-9 | [周波数カウンタ (CMOS)](00-measure/09-frequency-counter.md) | 中級 | | BB |
| 0-10 | [ロジックプローブと音で聞く検出器](00-measure/10-logic-probe.md) | 中級 | 古 | BB |

## 第 1 章 基本 — 直流と受動部品

| # | 題 | 段 | 印 | 基板 |
| --- | --- | --- | --- | --- |
| 1-1 | [LED を点ける — 抵抗で電流を決める](01-basics/01-led.md) | 必須 | | BB |
| 1-2 | [直列・並列と分圧](01-basics/02-series-parallel.md) | 必須 | | BB |
| 1-3 | [コンデンサの充放電 — RC 時定数を LED で見る](01-basics/03-rc-charge.md) | 必須 | | BB |
| 1-4 | [ダイオードの向きと順方向電圧 — LED の色で比べる](01-basics/04-diode-direction.md) | 必須 | | BB |
| 1-5 | [RC ローパス・ハイパス](01-basics/05-rc-filter.md) | 必須 | | BB |
| 1-6 | [ポテンショメータで分圧 (電位差計)](01-basics/06-potentiometer-divider.md) | 入門 | | BB |
| 1-7 | [ホイートストンブリッジ](01-basics/07-wheatstone-bridge.md) | 入門 | 古 | BB |
| 1-8 | [コンデンサの直列・並列と時定数の比較](01-basics/08-cap-series-parallel.md) | 入門 | | BB |
| 1-9 | [ダイオードのクリッパとクランパ](01-basics/09-diode-clipper-clamper.md) | 入門 | | BB |
| 1-10 | [倍電圧 — ダイオードとコンデンサで (コッククロフト)](01-basics/10-cockcroft-walton.md) | 中級 | 古 | BB |
| 1-11 | [LC 共振 — 直列と並列](01-basics/11-lc-resonance.md) | 中級 | | BB |
| 1-12 | [保護素子 — ヒューズ・PTC・バリスタ](01-basics/12-protection-devices.md) | 中級 | | BB |
| 1-13 | [ツェナーで基準電圧](01-basics/13-zener-reference.md) | 中級 | | BB |
| 1-14 | [じゃがいも電池・レモン電池](01-basics/14-lemon-battery.md) | 中級 | 古 | BB |
| 1-15 | [熱電対 — 2 種の金属で電圧](01-basics/15-thermocouple.md) | 中級 | 古 | BB |
| 1-16 | [電球の非線形 — 抵抗の温度係数](01-basics/16-lamp-nonlinear.md) | 中級 | | BB |
| 1-17 | [RC フィルタを Spectrum と VNA で見る — 計器の選び方](01-basics/17-rc-filter-spectrum-vna.md) | 入門 | | BB |

## 第 2 章 トランジスタ — BJT と FET

| # | 題 | 段 | 印 | 基板 |
| --- | --- | --- | --- | --- |
| 2-1 | [トランジスタスイッチ (LED)](02-transistors/01-transistor-switch.md) | 必須 | | BB |
| 2-2 | [エミッタフォロア](02-transistors/02-emitter-follower.md) | 必須 | | BB |
| 2-3 | [エミッタ接地増幅 (自己バイアス)](02-transistors/03-common-emitter.md) | 必須 | | BB |
| 2-4 | [ダーリントン — 指で触れて点く](02-transistors/04-darlington-touch.md) | 必須 | | BB |
| 2-5 | [MOSFET スイッチ (2N7000、ロジックレベル)](02-transistors/05-mosfet-switch.md) | 必須 | 今 | BB |
| 2-6 | [差動増幅](02-transistors/06-differential-amp.md) | 必須 | | BB |
| 2-7 | [カレントミラー](02-transistors/07-current-mirror.md) | 入門 | | BB |
| 2-8 | [コレクタ帰還バイアスと分圧バイアスの比較](02-transistors/08-bias-comparison.md) | 入門 | | BB |
| 2-9 | [JFET の定電流](02-transistors/09-jfet-current-source.md) | 入門 | | BB |
| 2-10 | [プッシュプル (B 級) とクロスオーバー歪](02-transistors/10-push-pull.md) | 入門 | | BB |
| 2-11 | [PNP のハイサイドスイッチ](02-transistors/11-pnp-high-side.md) | 入門 | | BB |
| 2-12 | [カスコード](02-transistors/12-cascode.md) | 中級 | | |
| 2-13 | [シュミットトリガ (Tr 2 石)](02-transistors/13-schmitt-2tr.md) | 中級 | 古 | |
| 2-14 | [定電流源 — Tr + ツェナー / 2 石](02-transistors/14-constant-current.md) | 中級 | | |
| 2-15 | [2 段増幅と負帰還](02-transistors/15-two-stage-feedback.md) | 中級 | | |
| 2-16 | [A 級パワーアンプ (スピーカーを鳴らす)](02-transistors/16-class-a-amp.md) | 中級 | | |
| 2-17 | [MOSFET のゲート駆動 — ゲート抵抗・プルダウン・ミラー容量](02-transistors/17-mosfet-gate-drive.md) | 中級 | 今 | |
| 2-18 | [IGBT スイッチ](02-transistors/18-igbt-switch.md) | 中級 | 今 | |
| 2-19 | [フォトカプラで絶縁](02-transistors/19-photocoupler.md) | 中級 | 今 | |
| 2-20 | [サイリスタ・トライアックの点弧 (低圧 AC)](02-transistors/20-thyristor-triac-trigger.md) | 中級 | 古 | |
| 2-21 | [エミッタ抵抗を分ける — バイアスと利得を別々に決める](02-transistors/21-split-emitter.md) | 入門 | | BB |

## 第 3 章 発振とタイマー

| # | 題 | 段 | 印 | 基板 |
| --- | --- | --- | --- | --- |
| 3-1 | [非安定マルチバイブレータ — LED 交互点滅](03-oscillators/01-astable-multivibrator.md) | 必須 | 古 | BB |
| 3-2 | [555 非安定 — LED 点滅](03-oscillators/02-555-astable.md) | 必須 | | BB |
| 3-3 | [555 単安定 — タイマー](03-oscillators/03-555-monostable.md) | 必須 | | BB |
| 3-4 | [弛張発振 — Tr 2 石でブザー](03-oscillators/04-relaxation-oscillator-buzzer.md) | 必須 | 古 | BB |
| 3-5 | [水晶発振 — CMOS インバータ + 水晶](03-oscillators/05-crystal-oscillator.md) | 必須 | | BB |
| 3-6 | [555 の PWM — ボリュームで LED 調光](03-oscillators/06-555-pwm.md) | 入門 | | BB |
| 3-7 | [ウィーンブリッジ — OP アンプで正弦波](03-oscillators/07-wien-bridge.md) | 入門 | 古 | BB |
| 3-8 | [シュミット CMOS (40106) の RC 発振](03-oscillators/08-schmitt-rc-oscillator.md) | 入門 | | BB |
| 3-9 | [単安定 (Tr 2 石)](03-oscillators/09-transistor-monostable.md) | 中級 | 古 | |
| 3-10 | [コルピッツ](03-oscillators/10-colpitts.md) | 中級 | 古 | |
| 3-11 | [移相発振 (RC 3 段)](03-oscillators/11-phase-shift.md) | 中級 | 古 | |
| 3-12 | [555 を 2 段 — サイレン](03-oscillators/12-555-siren.md) | 中級 | | |
| 3-13 | [VCO — 555 の 5 番ピン](03-oscillators/13-555-vco.md) | 中級 | | |
| 3-14 | [LM3909 (古典) と自動点滅 LED (現代) を並べる](03-oscillators/14-lm3909-flasher.md) | 中級 | 古/今 | |
| 3-15 | [リングオシレータ (インバータ 3 段)](03-oscillators/15-ring-oscillator.md) | 中級 | | |
| 3-16 | [シュミット発振の出力を調べる — 方形波の高調波と LED の電流](03-oscillators/16-schmitt-square-spectrum.md) | 入門 | | BB |

## 第 4 章 OP アンプ

| # | 題 | 段 | 印 | 基板 |
| --- | --- | --- | --- | --- |
| 4-1 | [ボルテージフォロア](04-opamps/01-voltage-follower.md) | 必須 | | BB |
| 4-2 | [非反転増幅](04-opamps/02-non-inverting-amp.md) | 必須 | | BB |
| 4-3 | [反転増幅](04-opamps/03-inverting-amp.md) | 必須 | | BB |
| 4-4 | [比較器 — CdS でしきい値](04-opamps/04-comparator-cds.md) | 必須 | | BB |
| 4-5 | [加算 (ミキサー)](04-opamps/05-summing-amp.md) | 必須 | | BB |
| 4-6 | [積分器](04-opamps/06-integrator.md) | 入門 | | BB |
| 4-7 | [差動増幅](04-opamps/07-differential-amp.md) | 入門 | | BB |
| 4-8 | [シュミットトリガ (ヒステリシス)](04-opamps/08-schmitt-trigger.md) | 入門 | | BB |
| 4-9 | [微分器](04-opamps/09-differentiator.md) | 入門 | | BB |
| 4-10 | [アクティブ ローパス (サレンキー)](04-opamps/10-sallen-key-lowpass.md) | 入門 | | BB |
| 4-11 | [単電源での使い方 — 仮想 GND、レール to レール](04-opamps/11-single-supply.md) | 入門 | 今 | BB |
| 4-12 | [精密整流とピークホールド](04-opamps/12-precision-rectifier.md) | 中級 | | |
| 4-13 | [計装アンプ (OP アンプ 3 つ)](04-opamps/13-instrumentation-amp.md) | 中級 | | |
| 4-14 | [電流→電圧 (トランスインピーダンス、フォトダイオード)](04-opamps/14-transimpedance.md) | 中級 | | |
| 4-15 | [電圧→電流 (定電流 LED ドライバ)](04-opamps/15-led-current-driver.md) | 中級 | | |
| 4-16 | [ハイパス・バンドパス](04-opamps/16-highpass-bandpass.md) | 中級 | | |
| 4-17 | [コンパレータ IC (LM393、オープンコレクタ)](04-opamps/17-lm393-open-collector.md) | 中級 | 今 | |
| 4-18 | [ウィンドウコンパレータ](04-opamps/18-window-comparator.md) | 中級 | | |
| 4-19 | [三角波・方形波発生器 (積分 + シュミット)](04-opamps/19-triangle-square-generator.md) | 中級 | | |
| 4-20 | [帰還の安定性 — 容量負荷と位相補償](04-opamps/20-capacitive-load.md) | 中級 | | |

## 第 5 章 電源

| # | 題 | 段 | 印 | 基板 |
| --- | --- | --- | --- | --- |
| 5-1 | [半波・全波・ブリッジ整流と平滑 (低圧 AC)](05-power-supplies/01-rectifier-filter.md) | 必須 | | BB |
| 5-2 | [ツェナー + Tr のシリーズレギュレータ](05-power-supplies/02-zener-series-regulator.md) | 必須 | 古 | BB |
| 5-3 | [3 端子レギュレータ (7805)](05-power-supplies/03-three-terminal-regulator.md) | 必須 | | BB / PF |
| 5-4 | [LDO — USB 5 V → 3.3 V](05-power-supplies/04-ldo-usb.md) | 必須 | 今 | BB / PF |
| 5-5 | [昇圧 — Joule thief](05-power-supplies/05-joule-thief.md) | 必須 | 古 | BB |
| 5-6 | [降圧スイッチング (MC34063 かモジュール)](05-power-supplies/06-buck-converter.md) | 入門 | 今 | BB |
| 5-7 | [チャージポンプ — 555 で負電圧](05-power-supplies/07-charge-pump-negative.md) | 入門 | | BB |
| 5-8 | [Li-ion 充電 (TP4056 モジュール) と保護](05-power-supplies/08-liion-charging.md) | 入門 | 今 | BB |
| 5-9 | [逆接続保護 — ダイオード / P-MOSFET](05-power-supplies/09-reverse-polarity-protection.md) | 入門 | 今 | BB |
| 5-10 | [定電流 (LM317)](05-power-supplies/10-lm317-constant-current.md) | 中級 | | |
| 5-11 | [昇圧スイッチング (MT3608)](05-power-supplies/11-mt3608-boost.md) | 中級 | 今 | |
| 5-12 | [電池残量チェッカー](05-power-supplies/12-battery-checker.md) | 中級 | | |
| 5-13 | [ソーラー + スーパーキャパシタ](05-power-supplies/13-solar-supercap.md) | 中級 | 今 | |
| 5-14 | [リップルとデカップリングの実測](05-power-supplies/14-ripple-decoupling.md) | 中級 | | |
| 5-15 | [電源の保護 — ヒューズ・PTC・TVS](05-power-supplies/15-ptc-tvs-protection.md) | 中級 | | |
| 5-16 | [負電源 (ICL7660)](05-power-supplies/16-icl7660-negative.md) | 中級 | | |
| 5-17 | [電流制限 (フォールドバック)](05-power-supplies/17-foldback-current-limit.md) | 中級 | | |
| 5-18 | [モバイルバッテリーの自動 OFF を避ける — ダミー負荷と間欠パルス](05-power-supplies/18-powerbank-keepalive.md) | 入門 | 今 | BB |

## 第 6 章 トランスとコイル

| # | 題 | 段 | 印 | 基板 |
| --- | --- | --- | --- | --- |
| 6-1 | [トランスの基本 — 低圧 AC で昇圧・降圧・絶縁](06-transformers/01-transformer-basics.md) | 必須 | | BB |
| 6-2 | [コイルの逆起電力 — 切った瞬間に LED が光る、フライバックダイオード](06-transformers/02-back-emf.md) | 必須 | | BB |
| 6-3 | [自作トランス — 巻数比を測る](06-transformers/03-diy-transformer.md) | 入門 | 古 | BB |
| 6-4 | [センタータップと全波整流](06-transformers/04-center-tap-rectifier.md) | 入門 | | BB |
| 6-5 | [磁界を聞く — コイル + 音](06-transformers/05-listen-to-magnetic-field.md) | 入門 | 古 | BB |
| 6-6 | [フライバックコンバータ (小型)](06-transformers/06-flyback.md) | 中級 | 今 | |
| 6-7 | [インダクタの飽和](06-transformers/07-inductor-saturation.md) | 中級 | | |
| 6-8 | [相互誘導と極性 (ドット)](06-transformers/08-mutual-dot.md) | 中級 | | |
| 6-9 | [電流トランス](06-transformers/09-current-transformer.md) | 中級 | | |
| 6-10 | [ワイヤレス給電 — 共振コイルで LED](06-transformers/10-wireless-power.md) | 中級 | 今 | |

## 第 7 章 パワー

| # | 題 | 段 | 印 | 基板 |
| --- | --- | --- | --- | --- |
| 7-1 | [リレー駆動 — Tr + フライバックダイオード](07-power/01-relay-driver.md) | 必須 | | BB |
| 7-2 | [DC モータの PWM (MOSFET)](07-power/02-motor-pwm.md) | 必須 | 今 | BB |
| 7-3 | [H ブリッジ — 正転・逆転](07-power/03-h-bridge.md) | 必須 | | BB |
| 7-4 | [ステッピングモータ (ULN2003)](07-power/04-stepper-motor.md) | 入門 | | BB |
| 7-5 | [サーボ — パルス幅で角度](07-power/05-servo-pulse-angle.md) | 入門 | 今 | BB |
| 7-6 | [パワー LED の定電流](07-power/06-power-led-constant-current.md) | 入門 | 今 | PF |
| 7-7 | [ハイサイドとローサイド](07-power/07-high-side-low-side.md) | 入門 | | BB |
| 7-8 | [ゲートドライバ IC](07-power/08-gate-driver.md) | 中級 | 今 | |
| 7-9 | [ブラシレスの原理 (3 相、簡略)](07-power/09-bldc-3phase.md) | 中級 | 今 | |
| 7-10 | [ソレノイド](07-power/10-solenoid.md) | 中級 | | |
| 7-11 | [電子負荷](07-power/11-electronic-load.md) | 中級 | | |
| 7-12 | [熱設計 — 放熱と温度の実測](07-power/12-thermal.md) | 中級 | | |
| 7-13 | [トライアックの位相制御 (低圧 AC)](07-power/13-triac-phase.md) | 中級 | 古 | |
| 7-14 | [ソリッドステートリレー (フォトトライアック)](07-power/14-ssr.md) | 中級 | 今 | |

## 第 8 章 センサー

| # | 題 | 段 | 印 | 基板 |
| --- | --- | --- | --- | --- |
| 8-1 | [CdS で暗くなると点く](08-sensors/01-cds.md) | 必須 | | BB |
| 8-2 | [サーミスタで温度アラーム](08-sensors/02-thermistor-alarm.md) | 必須 | | BB |
| 8-3 | [タッチスイッチ (人体)](08-sensors/03-touch-switch.md) | 必須 | 古 | BB |
| 8-4 | [マイクで音に反応](08-sensors/04-mic.md) | 必須 | | BB |
| 8-5 | [赤外線 LED とフォトトランジスタ — 遮光検出](08-sensors/05-photointerrupter.md) | 必須 | | BB |
| 8-6 | [人感 (PIR モジュール)](08-sensors/06-pir.md) | 入門 | 今 | BB |
| 8-7 | [超音波 (HC-SR04)](08-sensors/07-ultrasonic.md) | 入門 | 今 | BB |
| 8-8 | [ホール素子 (磁石)](08-sensors/08-hall-sensor.md) | 入門 | | BB |
| 8-9 | [水位・土壌湿度 (電極)](08-sensors/09-water-level-electrodes.md) | 入門 | 古 | BB |
| 8-10 | [温度センサー IC (LM35 / TMP36)](08-sensors/10-temperature-ic.md) | 入門 | 今 | BB |
| 8-11 | [リードスイッチ](08-sensors/11-reed-switch.md) | 中級 | | BB |
| 8-12 | [圧電 (ノック)](08-sensors/12-piezo-knock.md) | 中級 | | BB |
| 8-13 | [加速度 (モジュール)](08-sensors/13-accelerometer.md) | 中級 | 今 | BB |
| 8-14 | [静電容量タッチ — 発振周波数の変化](08-sensors/14-capacitive-touch.md) | 中級 | 今 | BB |
| 8-15 | [ロータリーエンコーダ](08-sensors/15-rotary-encoder.md) | 中級 | | BB |
| 8-16 | [湿度 (DHT)](08-sensors/16-dht11.md) | 中級 | 今 | BB |
| 8-17 | [気圧 (I2C)](08-sensors/17-bmp280-i2c.md) | 中級 | 今 | BB |
| 8-18 | [太陽電池を光センサーに](08-sensors/18-solar-cell-sensor.md) | 中級 | | BB |
| 8-19 | [フォトダイオードの短絡電流](08-sensors/19-photodiode.md) | 中級 | | BB |
| 8-20 | [LED を受光素子に](08-sensors/20-led-light-sensor.md) | 中級 | 古 | BB |

## 第 9 章 RF — ラジオと送信

| # | 題 | 段 | 印 | 基板 |
| --- | --- | --- | --- | --- |
| 9-1 | [LC 同調 — 共振を LED で見る](09-rf/01-lc-resonance.md) | 必須 | | BB |
| 9-2 | [ゲルマラジオ](09-rf/02-crystal-radio.md) | 必須 | 古 | BB |
| 9-3 | [1 石ラジオ — トランジスタの高周波増幅とダイオード検波](09-rf/03-one-transistor-radio.md) | 必須 | 古 | BB |
| 9-4 | [FM 送信機 (1 石)](09-rf/04-fm-transmitter.md) | 入門 | 古 | CB |
| 9-5 | [1 石レフレックスラジオ](09-rf/05-reflex-radio.md) | 入門 | 古 | BB |
| 9-6 | [超再生 FM ラジオ](09-rf/06-superregen-fm.md) | 入門 | 古 | CB |
| 9-7 | [AM 変調 — 555 の搬送波を音声で振る](09-rf/07-am-modulation.md) | 必須 | | BB |
| 9-8 | [ラジオ IC (LMF501T / TA7642)](09-rf/08-radio-ic.md) | 入門 | | BB |
| 9-9 | [2 石ラジオ — 高周波増幅 + 低周波増幅](09-rf/09-two-transistor-radio.md) | 中級 | 古 | BB |
| 9-10 | [スーパーヘテロダイン (6 石、IF 455 kHz)](09-rf/10-superheterodyne.md) | 中級 | 古 | BB |
| 9-11 | [ダイオード検波とトランジスタ検波の比較](09-rf/11-detector-comparison.md) | 中級 | | BB |
| 9-12 | [バランスドミキサー](09-rf/12-balanced-mixer.md) | 中級 | | BB |
| 9-13 | [FM 復調 — スロープ検波](09-rf/13-fm-slope-detector.md) | 中級 | 古 | BB |
| 9-14 | [27 MHz の送信機 (トイラジコン)](09-rf/14-27mhz-rc-toy.md) | 中級 | 古 | CB / PF |
| 9-15 | [アンテナ — ダイポールとループ、SWR](09-rf/15-antenna-dipole-loop.md) | 中級 | | CB |
| 9-16 | [DDS モジュール — Pico 2 で 7 MHz を出して tinySA で見る](09-rf/16-dds-sdr-module.md) | 発展 | 今 | BB |
| 9-17 | [2.4 GHz モジュール (nRF24) と Pico 2](09-rf/17-nrf24-pico.md) | 発展 | 今 | BB |
| 9-18 | [FM 送信機を AD の信号発生器で変調する — マイクの代わりに 1 kHz を入れる](09-rf/18-fm-transmitter-wavegen.md) | 入門 | 古 | CB |
| 9-25 | [AGC — 強い局で音量が跳ねないように利得を自動で下げる](09-rf/25-agc.md) | 中級 | | BB |
| 9-26 | [送信のファイナルを並列にする — エミッタバラスト抵抗で電流をそろえる (2N3866)](09-rf/26-parallel-final-ballast.md) | 中級 | | PF |
| 9-27 | [FM 送信機の石と基板 — 2SC3355 と銅張り基板を選ぶ理由、発振周波数が下がる見積もり](09-rf/27-fm-transmitter-parts-and-board.md) | 入門 | 古 | CB |
| 9-28 | [FM 送信機の搬送波と高調波を tinySA で見る](09-rf/28-fm-transmitter-tinysa.md) | 入門 | 古 | CB |
| 9-29 | [AM 変調を測る — 音声の通り道とスペアナの側波](09-rf/29-am-modulation-measure.md) | 入門 | | BB |
| 9-30 | [超再生 FM ラジオの発振を tinySA で見る — クエンチの側波と同調の範囲](09-rf/30-superregen-fm-tinysa.md) | 入門 | 古 | CB |
| 9-31 | [27 MHz の受信機 (トイラジコン) — 同調・検波・コンパレータで LED を点ける](09-rf/31-27mhz-rc-toy-receiver.md) | 中級 | 古 | CB / PF |
| 9-32 | [LC 共振の電流の波 — 共振の前後の位相、発生器の出力抵抗、LED を輪に入れない理由](09-rf/32-lc-resonance-phase.md) | 入門 | | BB |
| 9-33 | [電子レンジの検知器 — 2.45 GHz をダイオードで検波し、50/60 Hz の断続を増幅して LED を点ける](09-rf/33-microwave-oven-detector.md) | 中級 | 今 | CB / PF |

## 第 10 章 ロジック

| # | 題 | 段 | 印 | 基板 |
| --- | --- | --- | --- | --- |
| 10-1 | [ゲートの基本 — スイッチと LED で AND / OR / NOT](10-logic/01-basic-gates.md) | 必須 | | BB |
| 10-2 | [RS ラッチ (NAND)](10-logic/02-rs-latch.md) | 必須 | | BB |
| 10-3 | [半加算器と全加算器 (XOR + AND)](10-logic/03-adders.md) | 必須 | | BB |
| 10-4 | [バイナリカウンタ (4 bit、4040)](10-logic/04-binary-counter.md) | 必須 | | BB |
| 10-5 | [D フリップフロップ (4013) と T フリップフロップ](10-logic/05-d-flip-flop.md) | 入門 | | BB |
| 10-6 | [シフトレジスタ (74HC595)](10-logic/06-shift-register.md) | 入門 | 今 | BB |
| 10-7 | [7 セグメントとデコーダ (4511)](10-logic/07-seven-segment.md) | 入門 | | |
| 10-8 | [4 bit 加算器 (74HC283)](10-logic/08-four-bit-adder.md) | 入門 | | |
| 10-9 | [チャタリング除去 — RC + シュミット](10-logic/09-debounce.md) | 中級 | | |
| 10-10 | [ジョンソンカウンタ (4017) — LED 順送り](10-logic/10-johnson-counter.md) | 中級 | | |
| 10-11 | 4 bit ALU もどき — 加算と減算 (2 の補数) (05-etc の 1-2 へ移した) | 中級 | | |
| 10-12 | CPU もどき — レジスタ + 加算器 + クロック (05-etc の 1-4 へ移した) | 中級 | | |
| 10-13 | メモリ — フリップフロップ 4 bit (05-etc の 1-3 へ移した) | 中級 | | |
| 10-14 | プログラムカウンタ (05-etc の 1-1 が担う) | 中級 | | |
| 10-15 | [トランジスタで作るゲート (RTL / DTL)](10-logic/15-rtl-dtl.md) | 中級 | 古 | |
| 10-16 | [オープンドレインと配線 AND、プルアップ](10-logic/16-open-drain.md) | 中級 | | |
| 10-17 | [レベル変換 (3.3V ↔ 5V)](10-logic/17-level-shift.md) | 中級 | 今 | |
| 10-18 | [I2C バスの電気 — プルアップと容量](10-logic/18-i2c-pullup.md) | 中級 | 今 | |
| 10-19 | [電子サイコロ (4017 + 555)](10-logic/19-dice.md) | 中級 | 古 | |
| 10-20 | 4 ビット CPU のようなもの — カウンタとメモリと命令 (05-etc の 1-1 へ移した) | 中級 | | BB |

## 第 11 章 マイコンと現代の定番

| # | 題 | 段 | 印 | 基板 |
| --- | --- | --- | --- | --- |
| 11-1 | [Pico 2 の L チカ](11-microcontrollers/01-pico-blink.md) | 必須 | 今 | BB |
| 11-2 | [ボタン入力とプルアップ](11-microcontrollers/02-button-pullup.md) | 必須 | 今 | BB |
| 11-3 | [ADC で CdS を読む](11-microcontrollers/03-adc-cds.md) | 入門 | 今 | BB |
| 11-4 | [PWM で LED 調光とサーボ](11-microcontrollers/04-pwm-led-servo.md) | 入門 | 今 | BB |
| 11-5 | [I2C センサー (温度)](11-microcontrollers/05-i2c-temperature.md) | 入門 | 今 | BB |
| 11-6 | [SPI (シフトレジスタ / 表示)](11-microcontrollers/06-spi-shift-register.md) | 中級 | 今 | |
| 11-7 | [UART — Pico 2 台で通信](11-microcontrollers/07-uart-two-picos.md) | 中級 | 今 | |
| 11-8 | [割り込みとロータリーエンコーダ](11-microcontrollers/08-rotary-encoder-irq.md) | 中級 | 今 | |
| 11-9 | [モータドライバ (DRV8833)](11-microcontrollers/09-drv8833-motor.md) | 中級 | 今 | |
| 11-10 | [Pico 2 W で しきい値を通知](11-microcontrollers/10-pico2w-threshold-notify.md) | 中級 | 今 | |
| 11-11 | [USB 給電と電源設計 (VSYS / VBUS)](11-microcontrollers/11-usb-vsys-power.md) | 中級 | 今 | |
| 11-12 | [デカップリングとグラウンド](11-microcontrollers/12-decoupling-ground.md) | 中級 | 今 | |
| 11-13 | [サーボの角度を PWM のパルス幅で決める](11-microcontrollers/13-pwm-servo.md) | 入門 | 今 | BB |

## 第 12 章 実用回路 — 作品

| # | 題 | 段 | 印 | 基板 |
| --- | --- | --- | --- | --- |
| 12-1 | [おやすみタイマー — 555 単安定 + MOSFET](12-projects/01-goodnight-timer.md) | 必須 | | BB / PF |
| 12-2 | [人感ライト — PIR + CdS + MOSFET](12-projects/02-motion-light.md) | 入門 | 今 | PF |
| 12-3 | [水漏れ・水位アラーム](12-projects/03-water-alarm.md) | 入門 | | PF |
| 12-4 | [電子ホタル — フェードイン・アウト](12-projects/04-electronic-firefly.md) | 中級 | | PF |
| 12-5 | [ドアチャイム / メロディ IC](12-projects/05-door-chime-melody.md) | 中級 | 古 | PF |
| 12-6 | [インターホン (LM386)](12-projects/06-intercom-lm386.md) | 中級 | | PF |
| 12-7 | [電池チェッカー](12-projects/07-battery-checker.md) | 中級 | | PF |
| 12-8 | [植物の水やりアラーム](12-projects/08-plant-watering-alarm.md) | 中級 | 古 | PF |
| 12-9 | [LED イルミネーション (4017)](12-projects/09-led-illumination-4017.md) | 中級 | | PF |
| 12-10 | [ソーラーガーデンライト](12-projects/10-solar-garden-light.md) | 中級 | 今 | PF |

## 第 13 章 電源装置 — 定電圧・定電流の使い方

| # | 題 | 段 | 印 | 基板 |
| --- | --- | --- | --- | --- |
| 13-1 | [定電圧 (CV) で使う — 電圧を決めて電流制限を掛ける](13-bench-supply/01-cv-mode.md) | 入門 | | BB |
| 13-2 | [定電流 (CC) で使う — 抵抗なしで LED を光らせる](13-bench-supply/02-cc-mode.md) | 入門 | | BB |
| 13-3 | [CV と CC の切り替わりを負荷で見る](13-bench-supply/03-cv-cc-crossover.md) | 入門 | | BB |
| 13-4 | [±電源を作る — 2 ch の直列と GND の取り方](13-bench-supply/04-dual-supply-series.md) | 中級 | | |
| 13-5 | [並列と直列で電流・電圧を足す](13-bench-supply/05-parallel-series.md) | 中級 | | |
| 13-6 | [出力の内部抵抗と負荷変動](13-bench-supply/06-output-resistance.md) | 中級 | | |
| 13-7 | [電流制限で回路を守る — 短絡・逆接続・起動時の突入電流](13-bench-supply/07-inrush-short-reverse.md) | 中級 | | |
| 13-8 | [定電流で充電する — NiMH と、やってはいけない Li-ion](13-bench-supply/08-nimh-cc-charge.md) | 中級 | | |

## 第 14 章 I/Q と直接変換 — 90° の 2 本で受ける

| # | 題 | 段 | 印 | 基板 |
| --- | --- | --- | --- | --- |
| 14-1 | [RC-CR で 90° を作る — 1 本の正弦から I と Q](14-iq/01-rc-cr-quadrature.md) | 入門 | | BB |
| 14-2 | [I/Q ミキサー — RF が LO の上か下かを知る](14-iq/02-iq-mixer.md) | 中級 | | BB |
| 14-3 | [イメージ除去 — 位相法 (Hartley)](14-iq/03-image-reject-hartley.md) | 中級 | 古 | BB |
| 14-4 | [SSB を作る — 位相法の送信側](14-iq/04-ssb-phasing.md) | 中級 | 古 | BB |
| 14-5 | [Tayloe 検波器 — 74HC4052 で I/Q を音にする (直接変換)](14-iq/05-tayloe-detector.md) | 中級 | 今 | BB |
| 14-6 | [I/Q をマイコンで読む — Pico 2 の ADC で位相と大きさを計算する](14-iq/06-iq-pico2-adc.md) | 発展 | 今 | BB |
| 14-7 | [IQ 中波ラジオ — バーアンテナと 74HC4052 と Pico 2 で NHK を聞く](14-iq/07-iq-mw-radio.md) | 発展 | 今 | BB |
| 14-8 | [IQ 中波ラジオのプログラム — PIO の LO と DMA の ADC で AM を復調する](14-iq/08-iq-mw-radio-program.md) | 発展 | 今 | BB |
| 14-9 | [イメージ除去の深さ — Spectrum で抑圧を読み、VR1 で合わせる](14-iq/09-image-reject-depth.md) | 中級 | 古 | BB |
| 14-10 | [IQ 中波ラジオの選択度 — 前置の同調と I のスペクトルで隣の局を見る](14-iq/10-iq-mw-radio-selectivity.md) | 発展 | 今 | BB |

<!-- toc:end -->

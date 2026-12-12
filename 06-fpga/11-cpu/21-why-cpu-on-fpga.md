---
book: fpga
chapter: 11
id: 11-21
title: FPGA に CPU を載せる意味 — 遅いマイコンにならないか、定番のコア、載せない応用
tier: 300
source: 自作 (速さと規模の数は 8-2・11-17・11-18・15-8 の値。コアの特徴は各リポジトリの README、2026-12-12 に読んだ)
board: —
---

# 11-21 FPGA に CPU を載せる意味 — 遅いマイコンにならないか、定番のコア、載せない応用

この題は実体配線図・Analog Discovery 3・オシロの図を付けない。組まない題 (前の題の数を並べて比べる読み物) だから。

11-13〜11-17 では PicoRV32 を FPGA に載せた。ここで出る疑問は「FPGA に CPU を載せても、遅いマイコンになるだけではないか」である。
答えを先に書く。

- **マイコンとして比べれば、そのとおり遅くて高い。** LED を光らせる・センサを読むだけなら Pico 2 を使う
- 意味が出るのは 2 つ。**周辺回路を自分で書ける**ことと、**CPU そのものを中まで見て変えられる**こと
- FPGA がいちばん強いのは、**CPU を載せずに回路だけで処理する**とき。CPU は、回路で書くと面倒な逐次の処理を任せるために載せる

## マイコンと比べる

Tang Nano 20K に PicoRV32 を載せた物と、Pico 2 を、この本の数で並べる。

| | Tang Nano 20K + PicoRV32 | Pico 2 | 数の出所 |
| --- | --- | --- | --- |
| 値段 | 6,280 円 | 990 円 | 8-2 (2026-10-05 の値) |
| クロック | ボードの 27 MHz。配置配線の見積りでは最高 148〜156 MHz | 150 MHz | 15-8・11-18 |
| 1 命令のクロック | 4〜7 (blink の平均は 5.0) | 1〜2 と仮定 (確かめていない) | 11-16・11-18 |
| 1 秒の命令の数 | 540 万 (27 MHz での計算値) | 0.75 億〜1.5 億 (見積り。測っていない) | 11-17・11-18 |
| 周辺 | 自分で書いた分だけ (11-17 は UART の送信と出力ピン 1 本) | UART・SPI・I2C・ADC・PWM・PIO・USB が最初からある | — |
| CPU の数 | 入るだけ。PicoRV32 は LUT の 10 % | Cortex-M33 が 2 個と Hazard3 が 2 個 (同時に使えるのは 2 個) | 15-8 |

- 値段は 6.3 倍で、速さは 14〜28 分の 1 (見積り)
- PLL でクロックを 148 MHz まで上げたとしても、148 MHz ÷ 5.0 = 約 3000 万命令/s で、Pico 2 の見積りの 2.5〜5 分の 1 にとどまる
  (148 MHz は nextpnr の見積りで、その速さで動かして確かめてはいない)
- 遅い理由は 2 つ。FPGA の配線は LUT とスイッチを通るので専用の IC より遅いことと、PicoRV32 が 1 命令を何クロックにも分ける作りであること (11-13)

同じ機械語を速く回すことだけが目的なら、FPGA に CPU を載せる理由は無い。

## 意味が出る所 1 — 周辺回路を自分で書ける

マイコンの周辺は、IC を作った時に決まった数と形しか無い。FPGA では、CPU の隣に好きな回路を好きな数だけ置ける。

| できること | 例 | マイコンで難しい理由 |
| --- | --- | --- |
| クロック単位でタイミングが決まる出力 | HDMI (8-19・15-4。画素のクロック 25.2 MHz と、その 5 倍の 126 MHz) | 1 画素は約 40 ns。プログラムの 1 命令ずつでは間に合わない |
| マイコンに無い数・形の周辺 | UART を 10 本、PWM を 50 本、独自の順序で動くバス | 周辺の数は IC で決まっている |
| CPU の忙しさに左右されない動作 | WS2812 (15-1)・I2S の音 (15-10) | 回路は全部が同時に動く。割り込みで波形が揺れることが無い |
| 重い計算だけを回路に出す | リバーシの合法手と裏返し (12-1) を回路にし、段取りを UART と CPU に任せる (12-2) | 64 マスを 1 クロックで見る並列の計算は、CPU では 1 マスずつになる |

規模の感覚は 15-8 の表で分かる。20K の LUT 20,736 個のうち、PicoRV32 と枠は 2,111 個 (10.2 %)、HDMI の回路は 335 個 (1.6 %)。
**CPU を載せても、器の 9 割が周辺のために残る。**

分担の定番は次の形である。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/11-cpu/plantuml/21-why-cpu-on-fpga.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 CPU は遅い段取り、回路は速い仕事。CPU はレジスタを読み書きするだけ

rectangle "FPGA" {
  rectangle "CPU\n(PicoRV32 など)\n設定・メニュー・通信" as CPU #FFF8E1
  rectangle "バス\n番地で分ける" as BUS #E6F4EA
  rectangle "メモリ\nプログラムとデータ" as MEM #E6F4EA
  rectangle "UART\n115 200 bps" as UART #E8F0FE
  rectangle "映像の回路\n画素ごと (25.2 MHz)" as VID #E8F0FE
  rectangle "計算の回路\n1 クロックで並列に" as ACC #E8F0FE
}
rectangle "PC の端末" as PC
rectangle "モニタ" as MON

CPU --> BUS
BUS --> MEM
BUS --> UART
BUS --> VID : 設定のレジスタ
BUS --> ACC : 入力と結果のレジスタ
UART --> PC
VID --> MON : HDMI
@enduml
```

</details>

- 11-13 の枠 (`rv_frame`) が、この図の「バス」と「メモリ」と「UART」に当たる。番地を 1 つ足せば、自分の回路を CPU から読み書きできる
- CPU は遅くてよい。画素や波形の時間は回路が守り、CPU は 1 秒に数回〜数千回、設定を書き換えるだけだから

## 意味が出る所 2 — CPU そのものが題材になる

できあいのマイコンの CPU は、中の信号を見られず、変えられない。FPGA の CPU は Verilog なので、読めて、直せて、波形で見られる。

| すること | この本の題 |
| --- | --- |
| 命令を足す・削る | 11-5 (TD4 に命令を足す)・11-14・11-15 (4 命令と 8 命令の RV32I を自作する) |
| バスの信号をクロックごとに見る | 11-2 (TD4)・14-4 (PDP-11 の 1 命令のバスサイクル) |
| 昔の機械を回路ごと再現する | 11-7〜11-9 (6502 の Apple-I、8080 の CP/M)・11-12 (6502 を FPGA に)・第 14 章 (PDP-11 の UNIX V6) |
| OS が動く所を CPU の中から見る | 第 13 章 (RISC-V の Linux。システムコール・割り込み・レジスタ) |

この使い方では、速さは目的でない。第 13 章の Linux はシェルまで 3.3 億クロックかかるが、見たいのは「何クロックめに何が起きたか」である。

## 定番のコア

今の定番は **RISC-V** である。命令セットの仕様が公開されていて使用料が要らず、基本の RV32I は命令が 40 個ほどと小さく (11-14 は 4 個、11-15 は 8 個から始めた)、
GCC がそのまま使える (11-13)。

数は各リポジトリの README の値で、**FPGA の系列が違う** (AMD の 7 シリーズは LUT6、Gowin は LUT4)。Tang Nano での数ではないので、桁の目安として読む。

| コア | 言語 | README の説明と数 | 向く用途 |
| --- | --- | --- | --- |
| PicoRV32 | Verilog | RV32I〜RV32IMC を選べる。7 シリーズで LUT 750〜2000、平均 4 クロック/命令、0.516 DMIPS/MHz。ISC ライセンス。2026-09-08 に保存 (読むだけ) のリポジトリになった | 最初の 1 個。小さな制御。ファイル 1 つで差せる |
| FemtoRV | Verilog | RISC-V の仕様から直に書いた読みやすい最小の設計。いちばん小さい版 (quark、RV32I) は注釈つきで 400 行。BSD-3-Clause | CPU の作りを学ぶ。教材 (learn-fpga) と組になっている |
| VexRiscv | SpinalHDL | 2〜5 段以上のパイプライン。ほぼ全部がプラグインで選べる。Artix-7 で、小さい構成が 0.52 DMIPS/MHz・LUT 504、大きい構成 (RV32IM) が 1.21 DMIPS/MHz・LUT 1840。Linux が動く。MIT | 速さが要る SoC、Linux。LiteX の標準の CPU |
| NEORV32 | VHDL | マイコン級の CPU と、マイコンに似た SoC (UART・SPI・I2C・GPIO・PWM・タイマーなど) が一式。BSD-3-Clause | マイコンの代わりにそのまま使う |
| SERV | Verilog | 1 ビットずつ計算する (ビットシリアル)。「世界最小の RISC-V CPU」。Artix-7 で LUT 125、iCE40 で 198。ISC | とにかく小さくしたい。1 個の FPGA に何十個も置く |

- **DMIPS/MHz** は、クロック 1 MHz あたりの仕事の量 (Dhrystone という試験プログラムでの値)。PicoRV32 の 0.516 と VexRiscv の大きい構成の 1.21 では、同じクロックで 2.3 倍違う
- 小ささと速さは引き換えになる。SERV は LUT が PicoRV32 の数分の 1 で、32 ビットの足し算に 32 クロックかける
- RISC-V のほかに、FPGA のメーカーが配るコア (AMD の MicroBlaze、Altera の Nios V など) と、昔の CPU の再現 (この本では 11-7 の 6502、11-9 の 8080、第 14 章の PDP-11) がある。
  メーカーのコアは道具と周辺が一体だが、その会社の FPGA でしか使えない。Gowin のコアは**この題では確かめられなかった**

## Tang Nano 20K に載せるなら

20K は LUT4 が 20,736 個で、パッケージの中に 64 Mbit (8 MB) の SDRAM を持つ (15-3)。表のどのコアも規模では入る。

| 目的 | すすめるコア | 根拠 | この本で確かめたか |
| --- | --- | --- | --- |
| まず 1 個動かす | PicoRV32 | 11-13 の枠にそのまま差せる。20K で LUT 2,111 個、27 MHz で間に合う | 合成と配置配線まで (11-17・15-8)。書き込んで動かしてはいない |
| CPU を自分で作る | 11-14・11-15 の自作の RV32I から。進んだら FemtoRV の教材 | 教材の対応ボードの一覧に Tang Nano 9K がある (20K は載っていない) | 自作の CPU はシミュレーションまで。FemtoRV は試していない |
| Linux まで行く | LiteX + VexRiscv | LiteX のボードの定義に `sipeed_tang_nano_20k` があり、内蔵の SDRAM を使う (既定のクロックは 48 MHz)。linux-on-litex-vexriscv の「試して対応しているボード」の一覧にも載っている | **試していない** |
| 昔のゲーム機 | NESTang (ファミコンの再現) | Tang Nano 20K が対応ボード。カードからの読み込みとメニューは RISC-V のソフトコアが受け持つ (意味が出る所 1 の分担の実例) | **試していない** |

- 第 13 章の Linux は別のコア (RV64GC の mmRISC-2) を PC とブラウザで回す題で、20K には載せていない。64 ビットで MMU つきのコアは、20K の規模に入るか確かめていない
- 「試していない」の行は、リポジトリの記載を読んだだけである。版が進むと対応が変わるので、始める前に対応ボードの一覧を見る

## CPU を載せない応用

FPGA らしい使い方は、CPU 無しで回路だけが働く形である。どれも「クロック単位のタイミング」か「たくさんの並列」が要る。

| 分野 | 典型 | この本の題 |
| --- | --- | --- |
| 映像 | HDMI・VGA の信号、画面の合成、回路だけのゲーム | 8-19・15-4・15-5・12-3 (Pong) |
| 信号処理 | FIR フィルタ、DDS、ΔΣ の DAC、CORDIC | 10-7〜10-11・12-5 |
| 計測 | ロジックアナライザ、周波数カウンタ、時間差の測定 | 8-16・12-6 |
| 速い・変わった通信 | プロトコルの変換、多チャンネルの同時取り込み、10BASE-T の送り | 第 7 章・第 16 章 |
| タイミングの厳しい駆動 | WS2812、LED マトリクス、モーターの PWM とエンコーダの計数 | 15-1・7-12 |
| グルーロジック | 74 シリーズ数十個の置き換え、時計 | 11-4・12-4 |

- 1972 年の Pong は CPU の無い回路だった (12-7)。FPGA の回路だけのゲームは、その作りをそのまま書ける
- 回路で書くと面倒なのは、手順が長く、分かれ道が多い処理 (文字列の解釈、メニュー、ファイルシステム)。ここから先を CPU に任せる

## 見るべき値

| 見る物 | 値 | 出所 |
| --- | --- | --- |
| 値段の比 | Tang Nano 20K は Pico 2 の 6.3 倍 | 8-2 |
| 速さの比 | 27 MHz の PicoRV32 は 540 万命令/s。Pico 2 の見積りの 14〜28 分の 1 | 11-17・11-18 (Pico 2 の側は測っていない) |
| CPU の大きさ | PicoRV32 と枠で 20K の LUT の 10.2 % | 15-8 |
| 周辺の大きさ | HDMI の回路で 20K の LUT の 1.6 % | 15-8 |
| コアの効率の幅 | 0.516 DMIPS/MHz (PicoRV32) 〜 1.21 DMIPS/MHz (VexRiscv の大きい構成) | 各 README |

## シミュレーションでの確かめ (対象外)

この題には Verilog が無い。速さと規模の数は前の題で確かめた値 (出所の列) の引き写しで、コアの特徴は README の記載である。
Pico 2 の命令の数は 11-18 の見積りのままで、測ると表の比は変わる。

## 出典

自作。コアの特徴と数は次のページで読んだ (2026-12-12)。

- [PicoRV32](https://github.com/YosysHQ/picorv32) (YosysHQ。命令セット・LUT・平均のクロック・DMIPS/MHz・ライセンス・保存の日付)
- [learn-fpga](https://github.com/BrunoLevy/learn-fpga) (Bruno Levy。FemtoRV の説明と行数) と、その教材
  [From Blinker to RISC-V](https://github.com/BrunoLevy/learn-fpga/tree/master/FemtoRV/TUTORIALS/FROM_BLINKER_TO_RISCV) (対応ボードの一覧)
- [VexRiscv](https://github.com/SpinalHDL/VexRiscv) (SpinalHDL。パイプラインの段・構成ごとの DMIPS/MHz と LUT・Linux)
- [NEORV32](https://github.com/stnolting/neorv32) (Stephan Nolting。SoC の周辺の一覧)
- [SERV](https://github.com/olofk/serv) (Olof Kindgren。ビットシリアル・LUT の数)
- [LiteX のボードの定義 sipeed_tang_nano_20k.py](https://github.com/litex-hub/litex-boards/blob/master/litex_boards/targets/sipeed_tang_nano_20k.py) (SDRAM と既定のクロック) と
  [linux-on-litex-vexriscv](https://github.com/litex-hub/linux-on-litex-vexriscv) (対応ボードの一覧)
- [NESTang](https://github.com/nand2mario/nestang) (nand2mario。対応ボードと、メニューに RISC-V のソフトコアを使うこと)
- 20K の LUT と SDRAM: Sipeed の [Tang Nano 20K の wiki](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)

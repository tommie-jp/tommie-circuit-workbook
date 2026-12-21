# FPGA の教科書

> [!WARNING]
> この教科書は AI (Claude) が書いたもので、人間の専門家の校正を受けていない。
> 回路・数値・手順が間違っている可能性がある。組む前に自分で確かめてほしい。

**書きかけ。** 必須 50 は全部書けている。入門・中級は第 11 章 (CPU を作る) の 11-12 までと第 12 章 (作品)・第 13 章 (Linux を起こす)・第 14 章 (UNIX V6 を起こす)・第 15 章 (Tang Nano のボードの部品) の 15-10 まで・第 16 章 (10BASE-T) を書き終えた (11-13〜11-18 の RISC-V と 15-11・15-12 は計画だけ)。ほかの章の残りは計画 `plan.yaml` の題名だけ (下の目次の「済」)。
第 5 章から先の Pico 2・Tang Nano の題は**実機で組んでいない**。PC のシミュレーションと
ビルド・合成で確かめた範囲で、実機で測る数は「測って書く」として空けてある。題名と並びはこれから変わる。

1 本の Verilog を **ブラウザ → Raspberry Pi Pico 2 → 実物の FPGA** の 3 つの所で動かし、
同じ信号を Analog Discovery 3 の Logic で測って比べる。第 0〜16 章。

- **Soft-FPGA** は、Verilog を [Verilator](https://veripool.org/guide/latest/) で C++ にして、
  FPGA の無い所で回路を計算で真似る方式。ブラウザで内部の信号を見る
  [soft-fpga](https://github.com/tommie-jp/soft-fpga) (第 4 章) と、Pico 2 のピンから電圧を出す
  [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4) (第 5 章) の 2 つを使う
- **ブラウザで動くページの一覧は [soft-fpga のトップページ](https://tommie-jp.github.io/soft-fpga/?lang=jp)**。
  カウンタ・信号機・UART・TD4・6502・8080・PDP-11・Pong と、第 13 章の RISC-V の Linux (別リポジトリ) が 1 つの表に並ぶ。
  WEB の題からは、それぞれのページへ直にリンクする
- **読む順は 3 つの山**: 第 0〜3 章は Verilog を書いて PC の中で確かめる (買う物は無い)。
  第 4〜7 章は Soft-FPGA で動かす (Pico 2)。第 8〜12 章は実物の FPGA と応用
- **ボードが先に届いたら 8-3 だけ先に読める**。[8-3](08-fpga-board/03-tang-nano-20k-first-test.md) は道具を入れ、出荷時の動き・書き込み器・LED とボタンを確かめる題で、
  第 0〜7 章で作った物を使わない
- **道具の名前で迷ったら [0-12](00-tools/12-fpga-tool-roles.md)**。Yosys・nextpnr・gowin_pack・openFPGALoader・Verilator などの役割と、エラーをどの道具が言ったかを 1 題にまとめた
- **実物の FPGA の道**: 8 → 9 → 10 → 15 → 16 → 11 の FPGA の題 (11-12・11-17) → 12。第 15・16 章は番号が後ろだが、第 11〜14 章を読まずに進める。
  第 8 章を入門だけ読むなら 8-1〜8-13 → 8-22〜8-26 (8-14〜8-21 は中級)
- **機種の印は動かす所**: SIM = PC の Verilator だけ、WEB = ブラウザの soft-fpga、
  PICO = Pico 2 の Soft-FPGA、FPGA = 実物の FPGA。印の無い題は組まない題
- **第 13 章は Linux**。既製の RV64GC のコア ([mmRISC-2](https://github.com/munetomo-maruyama/mmRISC-2)) の RTL を Verilator で回して
  Linux を起こし、起動を済ませた状態をブラウザで読み戻して、シェルの裏で動く CPU の中を見る。道具は
  [soft-fpga-riscv-linux](https://github.com/tommie-jp/soft-fpga-riscv-linux)。買う物は無い (PC とブラウザだけ)
- **第 14 章は UNIX V6**。既製の PDP-11 のコア ([cpus-pdp11](https://github.com/lisper/cpus-pdp11)) の RTL を同じ道で回して
  1975 年の UNIX V6 を起こし、バスサイクル・MMU・システムコール・プロセスの切り替えを Logic Analyzer で見る。道具は
  [soft-fpga](https://github.com/tommie-jp/soft-fpga) の `examples/09-pdp11`。買う物は無い (PC とブラウザだけ)
- **第 15 章は Tang Nano のボードに載っている部品**。9K の PSRAM・SPI フラッシュ・TF カード・液晶の受け口と、
  20K の SDRAM・RGB LED・クロック生成 IC・I2S のアンプを回路から使う。**第 8〜10 章の後に読める** (番号は後ろだが、第 11〜14 章は要らない)。
  9K と 20K のどちらかにしか無い部品の題は、そのボードだけで書く。20K の題はボードの上の部品だけで動かし、ブレッドボードを使わない。
  Sipeed の例との対応は [8-2 のおまけ](08-fpga-board/02-tang-nano-examples/README.md)
- **第 16 章は 10BASE-T**。番外 (05-etc) の第 5 章の回路 (5-2 の送信・5-3 の受信) の Pico 2 を Tang Nano 20K に替えて、
  リンクパルスから UDP エコーまでを回路だけで作る。Pico 2 の PIO と Verilog を同じ回路で読み比べる章。最後の 16-7 で FLP バーストを出して全二重を名乗る。
  16-1〜16-7 は 9K でも組める (各題の畳んだ小節)。16-8 では同じ仕事を LiteX の LiteEth に任せ、SDRAM を使うので 20K だけで、
  パルストランス入りの RJ45 キットで ping・Etherbone・TFTP 起動を試す (8-27 の後)。
  **第 8〜10 章の後に読める**。外の回路は、どの題もまだ組んでいない。
  16-5 だけは、FPGA の中の動きを実機で確かめた
- **テストの種類ごとの、分かること・分からないこと**は [8-4 のおまけ](08-fpga-board/04-test-levels/README.md) の表にまとめた。シミュレータ、実機の外の回路なし、外の回路ありを比べる
- **FPGA のボードが要るのは第 8 章から**。どれを買うかは 8-2 で比べ、届いたら 8-3 で確かめる
  (この本の図と手順は Sipeed Tang Nano 20K で書く。安い Tang Nano 9K で組むときは、各題の畳んだ「Tang Nano 9K で組むとき」を開く。
  片方のボードにしか無い物を使う題は、そのボードだけで書いた)
- **電源は 3.3 V** (Pico 2 の 3V3、FPGA のピン)。教科書の既定の 5 V から外すのは、
  Pico 2 も FPGA もピンに 5 V を入れると壊れるため (0-3)
- **Tang Nano 20K のヘッダのピンは全部 3.3 V**。9K で組むときは、右の列の `IO79`〜`IO86` が 1.8 V
  (BANK3。ほかの IO は 3.3 V) なので、3.3 V の回路をこの 8 本につながない (0-3・8-2)
- **計器は AD3 の Logic・Patterns・Protocol**。ほかの冊で全題に入れるオシロの図 (`scope`) は、
  この冊ではロジックアナライザの図 (`logic`) にする。SIM と WEB の題は組まないので、
  実体配線図と AD3 を入れない
- **基板の印**: BB = ブレッドボード、— = 基板を使わない。ブレッドボードに出す信号は 3 MHz 以下
  (FPGA の中の速いクロックは分周してから出す。8-13)
- **Soft-FPGA のクロックは回路の規模で変わる**。測り方 (5-5)、規模との関係 (5-6)、
  一定に固定する方法 (5-7)、精密にする方法 (5-11・5-12) を第 5 章に置く
- **時計とタイマーの筋**: 1 Hz の点滅 (2-7) → ストップウォッチの秒 (2-9) → 99 秒タイマー (6-7、Pico 2 で動かすのは 6-17) →
  時計 (12-4)。12-4 では同じ時計の 1 日のずれを Pico 2 と FPGA で比べる。
  Pico 2 で動かすタイマーは、クロックを固定する 5-7 より後に置く
- **ほかの冊に任せた題**: 電子サイコロは [01-circuits 10-19](../01-circuits/10-logic/19-dice.md)、
  ロータリーエンコーダは [8-15](../01-circuits/08-sensors/15-rotary-encoder.md)・[11-8](../01-circuits/11-microcontrollers/08-rotary-encoder-irq.md)、
  ALU は [05-etc 1-2](../05-etc/01-cpu/02-alu-like.md)、
  周波数カウンタは [01-circuits 0-9](../01-circuits/00-measure/09-frequency-counter.md) にある

<!-- toc:start -->

必須・入門・中級・発展は計画の数で、入れ子で数える (入門は必須を含み、中級は入門を含み、発展は全部)。
済 は書き終えた題の数。書き終えた題は link になっている。

| 章 | 題名 | 必須 | 入門 | 中級 | 発展 | 済 |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | 道具と準備 | 5 | 8 | 12 | 12 | 12 |
| 1 | 組み合わせ回路を Verilog で書く | 7 | 12 | 17 | 17 | 17 |
| 2 | 順序回路 | 7 | 11 | 19 | 19 | 19 |
| 3 | シミュレーションと検証 | 4 | 8 | 16 | 16 | 16 |
| 4 | Soft-FPGA ブラウザ編 | 4 | 8 | 15 | 15 | 15 |
| 5 | Soft-FPGA Pico 2 編 | 6 | 21 | 27 | 27 | 27 |
| 6 | 状態機械 | 3 | 12 | 19 | 19 | 19 |
| 7 | 通信 (UART・SPI・I2C) | 3 | 10 | 19 | 19 | 19 |
| 8 | 実物の FPGA | 7 | 23 | 39 | 40 | 40 |
| 9 | タイミング | 2 | 6 | 15 | 15 | 15 |
| 10 | メモリと演算 | 2 | 4 | 13 | 13 | 13 |
| 11 | CPU を作る | 0 | 3 | 13 | 22 | 22 |
| 12 | 作品 | 0 | 0 | 0 | 10 | 10 |
| 13 | Linux を起こす — RISC-V の RTL を PC とブラウザで回す | 0 | 0 | 0 | 12 | 12 |
| 14 | UNIX V6 を起こす — PDP-11 の RTL をブラウザと PC で回す | 0 | 0 | 0 | 13 | 13 |
| 15 | Tang Nano のボードの部品を使う — 9K の PSRAM・20K の SDRAM・液晶・TF カード | 0 | 0 | 11 | 12 | 10 |
| 16 | 10BASE-T を FPGA で — 番外 第 5 章の回路を Tang Nano 20K に移し、UDP まで回路で | 0 | 0 | 0 | 8 | 8 |
| **計** | | **50** | **126** | **235** | **289** | **287** |

## 第 0 章 道具と準備

| # | 題 | 段 | 基板 | 機種 |
| --- | --- | --- | --- | --- |
| 0-1 | [FPGA と Soft-FPGA の違い — 回路を並べる物と、回路を計算で真似る物](00-tools/01-fpga-vs-soft-fpga.md) | 必須 | — | |
| 0-2 | [道具を入れる — Verilator と Pico SDK を Docker で](00-tools/02-install-tools-docker.md) | 必須 | — | SIM |
| 0-3 | [3.3 V の決まり — Pico 2 と FPGA のピンに 5 V を入れない](00-tools/03-voltage-rule-3v3.md) | 必須 | BB | PICO |
| 0-4 | [AD3 の Logic をつなぐ — DIO を 3.3 V にして GND を共通に](00-tools/04-ad3-logic-connect.md) | 必須 | BB | PICO |
| 0-5 | [最初の 1 本 — ブラウザの soft-fpga でカウンタの波形を見る](00-tools/05-first-counter-web.md) | 必須 | — | WEB |
| 0-6 | [波形を見る道具 — VCD と波形ビューア](00-tools/06-waveform-viewer.md) | 入門 | — | SIM |
| 0-7 | [Verilator の lint で書き間違いを見つける](00-tools/07-verilator-lint.md) | 入門 | — | SIM |
| 0-8 | [Windows (MSYS2) で道具を入れる](00-tools/08-msys2-windows.md) | 中級 | — | SIM |
| 0-9 | [Debug Probe で Pico 2 に書き込み、UART のログを見る](00-tools/09-debug-probe-uart.md) | 中級 | BB | PICO |
| 0-10 | [開いた道具で FPGA を合成する — Yosys と nextpnr](00-tools/10-open-synthesis.md) | 中級 | BB | FPGA |
| 0-11 | [CI で回帰を回す — GitHub Actions で Verilator の試験](00-tools/11-ci-regression.md) | 中級 | — | SIM |
| 0-12 | [FPGA の道具の役割 — Yosys・nextpnr・gowin_pack・openFPGALoader は何をするか](00-tools/12-fpga-tool-roles.md) | 入門 | — | |

## 第 1 章 組み合わせ回路を Verilog で書く

| # | 題 | 段 | 基板 | 機種 |
| --- | --- | --- | --- | --- |
| 1-1 | [assign で AND・OR・NOT — 論理図と Verilog を並べる](01-combinational/01-assign-gates.md) | 必須 | — | SIM |
| 1-2 | [module と port — 回路を箱にして呼ぶ](01-combinational/02-module-port.md) | 必須 | — | SIM |
| 1-3 | [ビットの束 — 幅のある信号と連結・切り出し](01-combinational/03-bit-vectors.md) | 必須 | — | SIM |
| 1-4 | [マルチプレクサ — 条件演算子で 2 つから 1 つを選ぶ](01-combinational/04-multiplexer.md) | 必須 | — | SIM |
| 1-5 | [always @(*) と case — デコーダ](01-combinational/05-case-decoder.md) | 必須 | — | SIM |
| 1-6 | [半加算器と全加算器](01-combinational/06-adders.md) | 必須 | — | SIM |
| 1-7 | [4 ビットの加算器 — 全加算器を 4 つ並べるのと + 演算子を比べる](01-combinational/07-adder4.md) | 必須 | — | SIM |
| 1-8 | [7 セグメントのデコーダ](01-combinational/08-seg7-decoder.md) | 入門 | — | SIM |
| 1-9 | [比較器 — 一致と大小](01-combinational/09-comparator.md) | 入門 | — | SIM |
| 1-10 | [プライオリティエンコーダ](01-combinational/10-priority-encoder.md) | 入門 | — | SIM |
| 1-11 | [符号付きの数 — 2 の補数と signed](01-combinational/11-signed.md) | 入門 | — | SIM |
| 1-12 | [parameter と generate — 幅を変えられる部品](01-combinational/12-parameter-generate.md) | 入門 | — | SIM |
| 1-13 | [ラッチを作ってしまう書き方 — else の無い if](01-combinational/13-latch-if.md) | 中級 | — | SIM |
| 1-14 | [バレルシフタ](01-combinational/14-barrel-shifter.md) | 中級 | — | SIM |
| 1-15 | [桁上げ先見の加算器 — リップルと段数を比べる](01-combinational/15-carry-lookahead.md) | 中級 | — | SIM |
| 1-17 | [3 ステートと双方向のピン (inout)](01-combinational/17-tristate-inout.md) | 中級 | — | SIM |
| 1-18 | [function と localparam で書き直す](01-combinational/18-function-localparam.md) | 中級 | — | SIM |

## 第 2 章 順序回路

| # | 題 | 段 | 基板 | 機種 |
| --- | --- | --- | --- | --- |
| 2-1 | [D フリップフロップ — always @(posedge clk)](02-sequential/01-d-flip-flop.md) | 必須 | | SIM |
| 2-2 | [ノンブロッキング代入 — ブロッキング代入との違いを波形で見る](02-sequential/02-nonblocking.md) | 必須 | | SIM |
| 2-3 | [リセット — 同期と非同期](02-sequential/03-reset.md) | 必須 | | SIM |
| 2-4 | [2 進カウンタ](02-sequential/04-binary-counter.md) | 必須 | | WEB |
| 2-5 | [クロックイネーブル — クロックを分けずに遅く動かす](02-sequential/05-clock-enable.md) | 必須 | | SIM |
| 2-6 | [シフトレジスタ](02-sequential/06-shift-register.md) | 必須 | | SIM |
| 2-7 | [分周して LED を 1 Hz で点滅させる](02-sequential/07-blink-1hz.md) | 必須 | | WEB |
| 2-8 | [アップダウンカウンタとロード](02-sequential/08-updown-load.md) | 入門 | — | SIM |
| 2-9 | [10 進カウンタと桁上げ — ストップウォッチの秒を 2 桁の 7 セグに](02-sequential/09-decimal-counter.md) | 入門 | — | WEB |
| 2-10 | [立ち上がりの検出 — 1 クロックのパルスを作る](02-sequential/10-edge-detect.md) | 入門 | — | SIM |
| 2-11 | [PWM — カウンタと比較器](02-sequential/11-pwm.md) | 入門 | — | SIM |
| 2-12 | [リングカウンタとジョンソンカウンタ](02-sequential/12-ring-johnson.md) | 中級 | — | SIM |
| 2-13 | [LFSR — 擬似乱数](02-sequential/13-lfsr.md) | 中級 | — | WEB |
| 2-14 | [グレイコードのカウンタ](02-sequential/14-gray-counter.md) | 中級 | — | SIM |
| 2-15 | [7 セグのダイナミック点灯](02-sequential/15-dynamic-7seg.md) | 中級 | BB | PICO |
| 2-17 | [分周した信号をクロックに使わない理由](02-sequential/17-divided-clock.md) | 中級 | — | SIM |
| 2-18 | [初期値 — initial とリセットの違い](02-sequential/18-initial-reset.md) | 中級 | — | SIM |
| 2-19 | [パイプライン — 長い組み合わせをレジスタで切る](02-sequential/19-pipeline.md) | 中級 | — | SIM |
| 2-20 | [7 セグのゴースト — 桁を替える間に消す時間を入れる](02-sequential/20-seven-seg-ghost.md) | 中級 | BB | PICO |

## 第 3 章 シミュレーションと検証

| # | 題 | 段 | 基板 | 機種 |
| --- | --- | --- | --- | --- |
| 3-1 | [テストベンチ — クロックとリセットを C++ から与える](03-simulation/01-testbench.md) | 必須 | — | SIM |
| 3-2 | [波形を書き出して読む](03-simulation/02-waveform.md) | 必須 | — | SIM |
| 3-3 | [期待値と比べる — 自分で合否を言うテストベンチ](03-simulation/03-self-check.md) | 必須 | — | SIM |
| 3-4 | [全部の入力を試す — 加算器の全数検査](03-simulation/04-exhaustive.md) | 必須 | — | SIM |
| 3-5 | [$display でログを出す](03-simulation/05-display.md) | 入門 | — | SIM |
| 3-6 | [Verilog で書くテストベンチと Icarus Verilog](03-simulation/06-icarus-testbench.md) | 入門 | — | SIM |
| 3-7 | [cocotb — Python で試験を書く](03-simulation/07-cocotb.md) | 入門 | — | SIM |
| 3-8 | [assert — 起きてはいけないことを書く](03-simulation/08-assert.md) | 入門 | — | SIM |
| 3-9 | [乱数で試す](03-simulation/09-random.md) | 中級 | — | SIM |
| 3-10 | [カバレッジ — 試していない行を見つける](03-simulation/10-coverage.md) | 中級 | — | SIM |
| 3-11 | [X と Z — 2 値のシミュレータと 4 値のシミュレータ](03-simulation/11-x-and-z.md) | 中級 | — | SIM |
| 3-12 | [同じ時刻の中の順番とレース](03-simulation/12-race.md) | 中級 | — | SIM |
| 3-13 | [参照モデルと突き合わせる — C++ のモデルと RTL](03-simulation/13-ref-model.md) | 中級 | — | SIM |
| 3-14 | [プロトコルの E2E 回帰 — UART の字を流して確かめる](03-simulation/14-uart-e2e.md) | 中級 | — | SIM |
| 3-15 | [形式検証の入口 — カウンタの性質を証明する](03-simulation/15-formal.md) | 中級 | — | SIM |
| 3-16 | [シミュレーションの速さを測る — 1 秒に何クロックか](03-simulation/16-sim-speed.md) | 中級 | — | SIM |

## 第 4 章 Soft-FPGA ブラウザ編

| # | 題 | 段 | 基板 | 機種 |
| --- | --- | --- | --- | --- |
| 4-1 | [soft-fpga の仕組み — Verilog → Verilator → Emscripten → ブラウザ](04-soft-fpga-web/01-how-soft-fpga-works.md) | 必須 | — | WEB |
| 4-2 | [カウンタの 8 ビットをロジックアナライザの画面で見る](04-soft-fpga-web/02-counter-logic-screen.md) | 必須 | — | WEB |
| 4-3 | [自分の Verilog に差し替えてビルドする](04-soft-fpga-web/03-own-verilog-build.md) | 必須 | — | WEB |
| 4-4 | [信号機の状態機械 — 今の状態が図で光る](04-soft-fpga-web/04-traffic-fsm.md) | 必須 | — | WEB |
| 4-5 | [見たい信号を外へ引き出す — 最上位の薄いラッパ](04-soft-fpga-web/05-probe-wrapper.md) | 入門 | — | WEB |
| 4-6 | [UART のループバックを波形で見る](04-soft-fpga-web/06-uart-loopback.md) | 入門 | — | WEB |
| 4-7 | [ボタンとスイッチを画面に付ける — JS から入力を与える](04-soft-fpga-web/07-screen-switches.md) | 入門 | — | WEB |
| 4-8 | [リングバッファと TypedArray — 毎クロック JS を呼ばない](04-soft-fpga-web/08-ring-buffer-typedarray.md) | 中級 | — | WEB |
| 4-9 | [Web Worker で回す — 画面を止めない](04-soft-fpga-web/09-web-worker.md) | 中級 | — | WEB |
| 4-10 | [メモリが伸びるとビューが切れる](04-soft-fpga-web/10-memory-growth-views.md) | 中級 | — | WEB |
| 4-11 | [6502 の内部を見る — マイクロシーケンサとバス](04-soft-fpga-web/11-6502-microsequencer-bus.md) | 中級 | — | WEB |
| 4-12 | [8080 と CP/M — I/O のバスを見る](04-soft-fpga-web/12-8080-cpm-io-bus.md) | 中級 | — | WEB |
| 4-13 | [GitHub Pages に載せる](04-soft-fpga-web/13-github-pages.md) | 中級 | — | WEB |
| 4-14 | [命令エミュレータに無い信号 — T ステートを数える](04-soft-fpga-web/14-count-t-states.md) | 中級 | — | WEB |
| 4-15 | [中の信号を C++ から直に読む — Verilator の版で変わる名前](04-soft-fpga-web/15-read-internal-signal.md) | 入門 | — | SIM |

## 第 5 章 Soft-FPGA Pico 2 編

| # | 題 | 段 | 基板 | 機種 |
| --- | --- | --- | --- | --- |
| 5-1 | [Pico 2 で Verilog を動かす仕組み — Verilator の C++ を Pico SDK でビルドする](05-soft-fpga-pico/01-verilator-on-pico.md) | 必須 | — | PICO |
| 5-2 | [カウンタを Pico 2 で回して LED を点ける](05-soft-fpga-pico/02-counter-led.md) | 必須 | BB | PICO |
| 5-3 | [Verilog の入出力を GPIO につなぐ — 入力を読み、eval し、出力を書く](05-soft-fpga-pico/03-gpio-io.md) | 必須 | BB | PICO |
| 5-4 | [DIP スイッチと LED で AND・OR を確かめる](05-soft-fpga-pico/04-dip-and-or.md) | 必須 | BB | PICO |
| 5-5 | [Soft-FPGA のクロックを測る — 1 クロックに何 µs かかるか](05-soft-fpga-pico/05-clock-measure.md) | 入門 | BB | PICO |
| 5-6 | [回路の規模でクロックは変わる — カウンタと TD4 で比べる](05-soft-fpga-pico/06-clock-vs-size.md) | 入門 | BB | PICO |
| 5-7 | [クロックを固定する — タイマ割り込みで一定の間隔で回す](05-soft-fpga-pico/07-clock-timer.md) | 必須 | BB | PICO |
| 5-8 | [4 ビット CPU の TD4 を動かす — DIP スイッチで入力、LED で出力](05-soft-fpga-pico/08-td4.md) | 必須 | BB | PICO |
| 5-9 | [固定できるクロックの上限 — いちばん重い 1 クロックより長い周期を選ぶ](05-soft-fpga-pico/09-clock-limit.md) | 入門 | BB | PICO |
| 5-10 | [クロックの周期のばらつき (ジッタ) を測る](05-soft-fpga-pico/10-clock-jitter.md) | 入門 | BB | PICO |
| 5-11 | [精密なクロック — PWM のハードウェアで刻み、その割り込みで回す](05-soft-fpga-pico/11-clock-pwm.md) | 入門 | BB | PICO |
| 5-12 | [水晶の精度を測る — 1 Hz を出して AD3 で ppm を見る](05-soft-fpga-pico/12-crystal-ppm.md) | 入門 | BB | PICO |
| 5-13 | [Verilator のランタイムを Pico で通す — 削る所と差し替える所](05-soft-fpga-pico/13-runtime-trim.md) | 入門 | — | PICO |
| 5-14 | [USB シリアルで内部の信号を出す](05-soft-fpga-pico/14-usb-serial.md) | 入門 | BB | PICO |
| 5-15 | [7 セグと押しボタンを付ける](05-soft-fpga-pico/15-seg7-button.md) | 入門 | BB | PICO |
| 5-16 | [ブラウザと Pico 2 で同じ Verilog を動かして波形を比べる](05-soft-fpga-pico/16-browser-vs-pico.md) | 入門 | BB | PICO |
| 5-18 | [外から来るクロックで 1 歩ずつ動かす](05-soft-fpga-pico/18-ext-clock-step.md) | 中級 | BB | PICO |
| 5-19 | [2 つのコアで回す — コア 1 を eval 専用にする](05-soft-fpga-pico/19-dual-core.md) | 中級 | BB | PICO |
| 5-20 | [速い所を PIO に任せる — UART の送信](05-soft-fpga-pico/20-pio-uart-tx.md) | 中級 | BB | PICO |
| 5-21 | [最適化で何倍速くなるか](05-soft-fpga-pico/21-optimize-speed.md) | 中級 | BB | PICO |
| 5-22 | [結線の表でゲートを真似る — Verilog を使わない方式](05-soft-fpga-pico/22-gate-netlist.md) | 中級 | — | PICO |
| 5-23 | [Pico SDK で通す手順を選ぶ — もう 1 つの手順と thread_local の置き場](05-soft-fpga-pico/23-build-choice-tls.md) | 入門 | — | PICO |
| 5-24 | [回路の規模を数える — yosys の合成と、PC で回した 1 クロック](05-soft-fpga-pico/24-size-yosys-pc.md) | 入門 | — | SIM |
| 5-25 | [TD4 で入力を使う — DIP スイッチの値に 1 を足して LED に出す](05-soft-fpga-pico/25-td4-input.md) | 入門 | BB | PICO |
| 5-26 | [$display・$finish・$readmemh を Pico で使う — ビルドして確かめ、ROM は initial に埋める](05-soft-fpga-pico/26-system-tasks.md) | 入門 | — | PICO |
| 5-27 | [7 セグと押しボタンを確かめる — エミュレータで数え方、実機で電流と跳ね](05-soft-fpga-pico/27-seg7-button-measure.md) | 入門 | BB | PICO |
| 5-28 | [学習ボードをブレッドボードで組む — 7 セグ 4 桁・LED 8 個・スイッチ 8 個](05-soft-fpga-pico/28-learning-board-bb.md) | 中級 | BB | PICO |

## 第 6 章 状態機械

| # | 題 | 段 | 基板 | 機種 |
| --- | --- | --- | --- | --- |
| 6-1 | [状態機械の書き方 — 状態のレジスタと、次の状態の case](06-state-machines/01-fsm-template.md) | 必須 | — | SIM |
| 6-2 | [信号機 — 青・黄・赤と歩行者ボタン](06-state-machines/02-traffic-light-pico.md) | 必須 | BB | PICO |
| 6-3 | [押しボタンのチャタリングを取る](06-state-machines/03-debounce.md) | 必須 | BB | PICO |
| 6-4 | [系列検出 — 1011 を見つける (ムーアとミーリー)](06-state-machines/04-sequence-detector.md) | 入門 | — | WEB |
| 6-5 | [状態の符号 — 2 進・ワンホット・グレイ](06-state-machines/05-state-encoding.md) | 入門 | — | SIM |
| 6-6 | [時間を持つ状態機械 — 長押しと短押し](06-state-machines/06-long-short-press.md) | 入門 | — | SIM |
| 6-7 | [99 秒タイマー — 設定・計数・鳴るの 3 状態、0 でブザー](06-state-machines/07-timer-99s.md) | 入門 | — | SIM |
| 6-8 | [状態機械とデータパスを分ける — 掛け算を足し算の繰り返しで](06-state-machines/08-datapath-multiplier.md) | 入門 | — | SIM |
| 6-9 | [自動販売機](06-state-machines/09-vending.md) | 中級 | — | WEB |
| 6-10 | [valid と ready の受け渡し](06-state-machines/10-valid-ready.md) | 中級 | — | SIM |
| 6-11 | [定義していない状態から戻る](06-state-machines/11-undefined-state.md) | 中級 | — | SIM |
| 6-12 | [ROM で状態機械を作る — マイクロプログラム](06-state-machines/12-microprogram.md) | 中級 | — | SIM |
| 6-13 | [時報の状態遷移を Verilog に移す — 440 Hz を 3 回数えて 880 Hz](06-state-machines/13-time-signal.md) | 中級 | BB | PICO |
| 6-14 | [キーパッドの走査](06-state-machines/14-keypad-scan.md) | 中級 | BB | PICO |
| 6-15 | [文字の LCD を初期化する手順](06-state-machines/15-lcd-init.md) | 中級 | BB | PICO |
| 6-17 | [99 秒タイマーを Pico 2 で動かす — Soft-FPGA の主ループとクロックの固定](06-state-machines/17-timer-99s-pico.md) | 入門 | BB | PICO |
| 6-18 | [長押しと短押しを Pico 2 で動かす — ボタン 1 つと LED 3 個](06-state-machines/18-long-short-press-pico.md) | 入門 | BB | PICO |
| 6-19 | [99 秒タイマーを組む — 7 セグ 2 個の直結と圧電サウンダ](06-state-machines/19-timer-99s-wiring.md) | 入門 | BB | PICO |
| 6-20 | [合成して回路の大きさを数える — 状態の符号と、制御器・データパスの分け方](06-state-machines/20-synthesis-size.md) | 入門 | — | SIM |

## 第 7 章 通信 (UART・SPI・I2C)

| # | 題 | 段 | 基板 | 機種 |
| --- | --- | --- | --- | --- |
| 7-1 | [UART の送信 — ボーレートの分周とシフトレジスタ](07-serial/01-uart-tx.md) | 必須 | BB | PICO |
| 7-2 | [UART の受信 — 16 倍で刻んでビットの真ん中を読む](07-serial/02-uart-rx.md) | 必須 | BB | PICO |
| 7-3 | [AD3 の Protocol で UART の字を読む](07-serial/03-uart-protocol.md) | 必須 | BB | PICO |
| 7-4 | [SPI のマスタ](07-serial/04-spi-master.md) | 入門 | — | SIM |
| 7-5 | [I2C のマスタ — 温度センサーを読む](07-serial/05-i2c-master-temperature.md) | 入門 | — | SIM |
| 7-6 | [ボーレートのずれは何 % まで許されるか](07-serial/06-baud-tolerance.md) | 入門 | — | SIM |
| 7-7 | [エコーバック — 受けた字を返す](07-serial/07-echo.md) | 入門 | BB | PICO |
| 7-8 | [SPI のスレーブ — 74HC595 を真似る](07-serial/08-spi-slave-595.md) | 中級 | BB | PICO |
| 7-9 | [I2C のスレーブ](07-serial/09-i2c-slave.md) | 中級 | BB | PICO |
| 7-10 | [FIFO を挟む — 受信の取りこぼしを防ぐ](07-serial/10-fifo-echo.md) | 中級 | BB | PICO |
| 7-11 | [テキストのプロトコルを解く — RUP](07-serial/11-rup.md) | 中級 | BB | PICO |
| 7-12 | [WS2812 — 800 kHz のタイミングを作る](07-serial/12-ws2812.md) | 中級 | BB | FPGA |
| 7-13 | [赤外線リモコンの受信](07-serial/13-ir-nec.md) | 中級 | BB | PICO |
| 7-15 | [マンチェスタ符号](07-serial/15-manchester.md) | 中級 | BB | PICO |
| 7-16 | [CRC を回路で計算する](07-serial/16-crc.md) | 中級 | — | SIM |
| 7-17 | [Soft-FPGA の UART は何 bps まで出るか](07-serial/17-uart-max-bps.md) | 中級 | BB | PICO |
| 7-18 | [SPI のマスタを Pico 2 に載せる — 74HC595 の LED と AD3 で見る](07-serial/18-spi-master-pico.md) | 入門 | BB | PICO |
| 7-19 | [I2C の温度センサーを Pico 2 で読む — LM75 を組んで AD3 で見る](07-serial/19-i2c-temperature-pico.md) | 入門 | BB | PICO |
| 7-20 | [ボーレートのずれを Pico 2 で作り、AD3 で読めるかを見る](07-serial/20-baud-skew-pico.md) | 入門 | BB | PICO |

## 第 8 章 実物の FPGA

| # | 題 | 段 | 基板 | 機種 |
| --- | --- | --- | --- | --- |
| 8-1 | [FPGA の中身 — LUT とフリップフロップと配線](08-fpga-board/01-lut-ff-routing.md) | 必須 | — | |
| 8-2 | [おすすめの FPGA ボード — 規模・出来ること・価格・情報の多さで比べる](08-fpga-board/02-recommended-boards.md) | 必須 | — | FPGA |
| 8-3 | [Tang Nano 20K が届いたら — 道具を入れ、出荷時の動き・書き込み器・LED とボタンを確かめる](08-fpga-board/03-tang-nano-20k-first-test.md) | 必須 | BB | FPGA |
| 8-4 | [LED の点滅 — 合成・配置配線・書き込みの一巡り](08-fpga-board/04-blink-flow.md) | 必須 | BB | FPGA |
| 8-5 | [ピンの割り当て — 制約ファイル](08-fpga-board/05-constraints.md) | 必須 | BB | FPGA |
| 8-6 | [Pico 2 で動かした同じ Verilog を FPGA で動かす](08-fpga-board/06-same-verilog-on-fpga.md) | 必須 | BB | FPGA |
| 8-7 | [Soft-FPGA と FPGA の速さを AD3 で比べる](08-fpga-board/07-speed-soft-vs-fpga.md) | 必須 | BB | FPGA |
| 8-8 | [合成の報告を読む — LUT とフリップフロップの数](08-fpga-board/08-synth-report.md) | 入門 | — | FPGA |
| 8-9 | [押しボタンと 7 セグをつなぐ](08-fpga-board/09-button-seg7.md) | 入門 | BB | FPGA |
| 8-10 | [PLL でクロックを作る](08-fpga-board/10-pll.md) | 入門 | BB | FPGA |
| 8-11 | [ブロック RAM](08-fpga-board/11-block-ram.md) | 入門 | — | FPGA |
| 8-12 | [電源を切ると消える書き込みと、残る書き込み](08-fpga-board/12-sram-vs-flash.md) | 入門 | BB | FPGA |
| 8-13 | [ブレッドボードに出す信号は 3 MHz まで — 速いクロックは分周して出す](08-fpga-board/13-divide-for-breadboard.md) | 入門 | BB | FPGA |
| 8-14 | [LUT 1 個に何が入るか — 4 入力の関数](08-fpga-board/14-lut4-function.md) | 中級 | — | FPGA |
| 8-15 | [桁上げの専用の回路](08-fpga-board/15-carry-chain.md) | 中級 | — | FPGA |
| 8-16 | [FPGA の中にロジックアナライザを入れる](08-fpga-board/16-internal-la.md) | 中級 | BB | FPGA |
| 8-17 | [ピンの駆動の強さと立ち上がりを波形で見る](08-fpga-board/17-drive-strength.md) | 中級 | BB | FPGA |
| 8-18 | [開いた道具とメーカーの道具で結果を比べる](08-fpga-board/18-open-vs-vendor.md) | 中級 | BB | FPGA |
| 8-19 | [HDMI に絵を出す](08-fpga-board/19-hdmi.md) | 中級 | BB | FPGA |
| 8-20 | [5 V の回路とつなぐ — レベル変換](08-fpga-board/20-level-shift.md) | 中級 | BB | FPGA |
| 8-21 | [配置を図で見る](08-fpga-board/21-placement.md) | 中級 | BB | FPGA |
| 8-22 | [TD4 を FPGA で動かす — TD4.v を変えずに、分周した 5 Hz をクロックに](08-fpga-board/22-td4-on-fpga.md) | 入門 | BB | FPGA |
| 8-23 | [使われないレジスタは合成で消える — TD4 の 17 ビットが 12 個になる理由](08-fpga-board/23-unused-registers.md) | 入門 | — | FPGA |
| 8-24 | [ROM の初期値を $readmemh で入れる — ブロック RAM に入れるか LUT にするか](08-fpga-board/24-rom-readmemh.md) | 入門 | — | FPGA |
| 8-25 | [ボードを替える — 20K の点滅を 9K に移す。同じ Verilog で、機種と制約ファイルとボタンの向きだけ替える](08-fpga-board/25-port-to-9k.md) | 入門 | BB | FPGA |
| 8-26 | [ボードの USB シリアルで PC と話す — 7-7 のエコーを 27 MHz・115 200 bps で](08-fpga-board/26-usb-uart.md) | 入門 | BB | FPGA |
| 8-27 | [LiteX で SoC を組む — 模擬で BIOS を起こし、自分の C を serialboot で載せる](08-fpga-board/27-litex-soc.md) | 発展 | — | SIM |
| 8-28 | [スピーカーを鳴らす — 約 440 Hz の矩形波を、ボードのアンプへ送るだけ](08-fpga-board/28-beep.md) | 入門 | BB | FPGA |
| 8-29 | [ボタンで鳴らす — 起動のピピピ・押している間だけ鳴る・LED で状態を見せる](08-fpga-board/29-beep-button.md) | 入門 | BB | FPGA |
| 8-30 | [オルゴール — 音の高さと長さの表を BSRAM に置き、15 曲を順に鳴らす](08-fpga-board/30-melody.md) | 入門 | BB | FPGA |
| 8-31 | [打った字をモールス符号で鳴らす — USB シリアルから受けて 15 WPM、キークリックフィルタ付き](08-fpga-board/31-morse.md) | 入門 | BB | FPGA |
| 8-32 | [有名な電文と交信の例をモールス符号で鳴らす — 例の表 (ROM)・S2 で切り替え・RGB LED](08-fpga-board/32-morse-examples.md) | 入門 | BB | FPGA |
| 8-33 | [音にエンベロープを掛ける — 位相の足し算で高さを作り、鳴り始めと減り方をつける](08-fpga-board/33-envelope.md) | 中級 | BB | FPGA |
| 8-34 | [S2 で音量を替える — 6 dB おきの 5 段、短押しと長押しを分ける](08-fpga-board/34-volume.md) | 中級 | BB | FPGA |
| 8-35 | [残響と飽和 — 遅らせた音を戻す輪を 2 本、足した値は 16 ビットの端で止める](08-fpga-board/35-reverb.md) | 中級 | BB | FPGA |
| 8-36 | [和音を鳴らす — 1 つの回路を 4 声部に使い回し、原曲の伴奏を重ねる](08-fpga-board/36-chord.md) | 中級 | BB | FPGA |
| 8-37 | [波形の表で音色を作る — 倍音を足した 1 周期を 256 語に、間は線形補間](08-fpga-board/37-wave-table.md) | 中級 | BB | FPGA |
| 8-38 | [弦をはじく音 — Karplus-Strong の輪で、ギター・チェンバロ・ハープ・琴](08-fpga-board/38-karplus-strong.md) | 中級 | BB | FPGA |
| 8-39 | [FM 音源 — 正弦の表を 2 回引いて、ピアノ・オルゴール・木琴・鐘](08-fpga-board/39-fm.md) | 中級 | BB | FPGA |
| 8-40 | [8 声部のオルガン — 音栓で旋律と低音をオクターブに重ね、15 曲を豪華にする](08-fpga-board/40-grand.md) | 中級 | BB | FPGA |

## 第 9 章 タイミング

| # | 題 | 段 | 基板 | 機種 |
| --- | --- | --- | --- | --- |
| 9-1 | [セットアップとホールド — クロックの前後で動かしてはいけない時間](09-timing/01-setup-hold.md) | 必須 | — | SIM |
| 9-2 | [外から来る信号はフリップフロップ 2 段で受ける](09-timing/02-sync-two-ff.md) | 必須 | BB | FPGA |
| 9-3 | [最高の動作周波数 — タイミングの報告を読む](09-timing/03-fmax-report.md) | 入門 | — | FPGA |
| 9-4 | [伝搬の遅れを測る — インバータを並べたリングオシレータ](09-timing/04-ring-oscillator.md) | 入門 | BB | FPGA |
| 9-5 | [グリッチ — 組み合わせの出力に出る細いパルス](09-timing/05-glitch.md) | 入門 | BB | FPGA |
| 9-6 | [メタステーブルを見る](09-timing/06-metastable.md) | 中級 | BB | FPGA |
| 9-7 | [クロックをまたぐ 1 ビット](09-timing/07-cdc-bit.md) | 中級 | — | FPGA |
| 9-8 | [クロックをまたぐバス — グレイコードと非同期 FIFO](09-timing/08-async-fifo.md) | 中級 | — | FPGA |
| 9-9 | [タイミングの制約を書く](09-timing/09-timing-constraints.md) | 中級 | — | FPGA |
| 9-10 | [パイプラインで最高の周波数を上げる](09-timing/10-pipeline-fmax.md) | 中級 | — | FPGA |
| 9-11 | [リセットの解除をクロックに合わせる](09-timing/11-reset-sync.md) | 中級 | — | FPGA |
| 9-13 | [外の IC とのセットアップ — 入出力の遅れ](09-timing/13-io-delay.md) | 中級 | BB | FPGA |
| 9-14 | [Soft-FPGA にタイミングはあるか — 計算の順と遅れ](09-timing/14-soft-fpga-timing.md) | 中級 | BB | PICO |
| 9-15 | [リングオシレータのモデル — 遅れの無いシミュレーションでは発振しない](09-timing/15-ring-oscillator-model.md) | 入門 | — | SIM |
| 9-16 | [配線の遅れつきのシミュレーション — 配置配線の結果を PC で動かし、最高の周波数を当てる](09-timing/16-ev-sim.md) | 中級 | — | SIM |

## 第 10 章 メモリと演算

| # | 題 | 段 | 基板 | 機種 |
| --- | --- | --- | --- | --- |
| 10-1 | [ROM — 配列と $readmemh](10-memory-arithmetic/01-rom-readmemh.md) | 必須 | — | SIM |
| 10-2 | [RAM — クロックに合わせて読み書きする](10-memory-arithmetic/02-ram.md) | 必須 | — | SIM |
| 10-3 | [FIFO](10-memory-arithmetic/03-fifo.md) | 入門 | — | SIM |
| 10-4 | [掛け算 — 演算子と、シフトと加算の繰り返し](10-memory-arithmetic/04-multiplier.md) | 入門 | — | SIM |
| 10-5 | [固定小数点](10-memory-arithmetic/05-fixed-point.md) | 中級 | — | SIM |
| 10-6 | [割り算](10-memory-arithmetic/06-divider.md) | 中級 | — | SIM |
| 10-7 | [FIR フィルタ](10-memory-arithmetic/07-fir.md) | 中級 | BB | FPGA |
| 10-8 | [DDS — 位相を足し続けて正弦波を作る](10-memory-arithmetic/08-dds.md) | 中級 | BB | FPGA |
| 10-9 | [1 ビットの ΔΣ DAC — RC で均して AD3 のスペクトルで見る](10-memory-arithmetic/09-delta-sigma.md) | 中級 | BB | FPGA |
| 10-10 | [PWM の DAC とひずみ](10-memory-arithmetic/10-pwm-dac.md) | 中級 | BB | FPGA |
| 10-11 | [CORDIC](10-memory-arithmetic/11-cordic.md) | 中級 | — | SIM |
| 10-13 | [読み口と書き口が別の RAM](10-memory-arithmetic/13-dual-port-ram.md) | 中級 | — | FPGA |
| 10-14 | [64 ビットで盤面を持つ — ビットボードの演算](10-memory-arithmetic/14-bitboard.md) | 中級 | — | SIM |

## 第 11 章 CPU を作る

| # | 題 | 段 | 基板 | 機種 |
| --- | --- | --- | --- | --- |
| 11-1 | [TD4 の構成 — 4 ビットのレジスタ・加算器・ROM](11-cpu/01-td4-architecture.md) | 入門 | — | WEB |
| 11-2 | [TD4 の命令を 1 つずつ波形で追う](11-cpu/02-td4-trace.md) | 入門 | — | WEB |
| 11-3 | [TD4 のプログラムを書く — タイマー](11-cpu/03-td4-timer.md) | 中級 | BB | PICO |
| 11-4 | [TD4 を 74 シリーズの IC で組んだ物と比べる](11-cpu/04-td4-vs-74hc.md) | 中級 | — | |
| 11-5 | [TD4 に命令を足す](11-cpu/05-td4-add-instructions.md) | 中級 | — | SIM |
| 11-6 | [アセンブラを作る](11-cpu/06-assembler.md) | 中級 | — | SIM |
| 11-7 | [6502 を読む — Apple-I の wozmon を動かす](11-cpu/07-wozmon.md) | 中級 | — | WEB |
| 11-8 | [6502 で Integer BASIC を動かす](11-cpu/08-integer-basic.md) | 発展 | — | WEB |
| 11-9 | [8080 で CP/M 2.2 を動かす](11-cpu/09-cpm22.md) | 発展 | — | WEB |
| 11-10 | [割り込み](11-cpu/10-interrupt.md) | 中級 | — | SIM |
| 11-11 | [自分の 8 ビット CPU を設計する](11-cpu/11-cpu8-design.md) | 中級 | — | SIM |
| 11-12 | [6502 を実物の FPGA に載せる](11-cpu/12-6502-fpga.md) | 中級 | BB | FPGA |
| 11-13 | [C を RV32I の機械語にして PicoRV32 で Hello を出す — CPU を差し替えられる枠を作る](11-cpu/13-riscv-hello-picorv32.md) | 発展 | — | SIM |
| 11-14 | [4 命令の RV32I を自作する — ADDI・LBU・SW・BEQ だけで Hello を出す](11-cpu/14-rv4-four-instructions.md) | 発展 | — | SIM |
| 11-15 | [自作の RV32I を 8 命令に広げる — GCC の出した Hello を動かす](11-cpu/15-rv8-gcc-hello.md) | 発展 | — | SIM |
| 11-16 | [PicoRV32 を Pico 2 の Soft-FPGA で動かす — 1 秒に何命令か測る](11-cpu/16-picorv32-soft-fpga.md) | 発展 | BB | PICO |
| 11-17 | [PicoRV32 を実物の FPGA に載せる — 同じ機械語を Soft-FPGA と比べる](11-cpu/17-picorv32-fpga.md) | 発展 | BB | FPGA |
| 11-18 | [Pico 2 の中の RISC-V (Hazard3) で同じ機械語を走らせる](11-cpu/18-hazard3-same-code.md) | 発展 | BB | PICO |
| 11-19 | [TD4 の中をブラウザの画面に出す — ハーネスにレーンを足す](11-cpu/19-td4-browser-lanes.md) | 入門 | — | WEB |
| 11-20 | [6502 の FPGA を PC で確かめる — UART のピンの試験台と合成](11-cpu/20-6502-fpga-verify.md) | 中級 | — | FPGA |
| 11-21 | [FPGA に CPU を載せる意味 — 遅いマイコンにならないか、定番のコア、載せない応用](11-cpu/21-why-cpu-on-fpga.md) | 発展 | — | |
| 11-22 | [TD4 を JTAG で止めて中を見る — 1 命令ずつ進め、レジスタとプログラムを書き換える](11-cpu/22-td4-jtag-debugger.md) | 中級 | — | FPGA |

## 第 12 章 作品

| # | 題 | 段 | 基板 | 機種 |
| --- | --- | --- | --- | --- |
| 12-1 | [リバーシのアクセラレータ — 合法手と裏返しを回路で](12-projects/01-reversi-accel.md) | 発展 | — | SIM |
| 12-2 | [リバーシを UART で PC と対戦させる](12-projects/02-reversi-uart.md) | 発展 | BB | PICO |
| 12-3 | [Pong — ゲートだけで動くゲーム](12-projects/03-pong.md) | 発展 | — | WEB |
| 12-4 | [時計 — 27 MHz を数えて時分秒を 4 桁の 7 セグに出し、時報で合わせる](12-projects/04-clock.md) | 発展 | BB | FPGA |
| 12-5 | [DDS の信号発生器](12-projects/05-dds.md) | 発展 | BB | FPGA |
| 12-6 | [小さいロジックアナライザを作る](12-projects/06-logic-analyzer.md) | 発展 | BB | FPGA |
| 12-7 | [Pong とテレビの画面 — 1972 年の回路の規模と NTSC の走査](12-projects/07-pong-tv-ntsc.md) | 発展 | — | |
| 12-8 | [リバーシを PC から指す — play.py で対戦し、200 局で回路と C を突き合わせる](12-projects/08-reversi-play-pc.md) | 発展 | BB | PICO |
| 12-9 | [リバーシの UART を Logic で読む — 読み下しの足し方と状態の 3 本](12-projects/09-reversi-uart-logic.md) | 発展 | BB | PICO |
| 12-10 | [Pong の信号を Logic Analyzer で見る — 遊んでいる最中にトリガーで止める](12-projects/10-pong-logic-analyzer.md) | 発展 | — | WEB |

## 第 13 章 Linux を起こす — RISC-V の RTL を PC とブラウザで回す

| # | 題 | 段 | 基板 | 機種 |
| --- | --- | --- | --- | --- |
| 13-1 | [ブラウザで RISC-V の Linux に触る — 保存した所から BusyBox のシェル](13-linux/01-browser-linux-shell.md) | 発展 | — | WEB |
| 13-2 | [Verilator で Linux を起こす — シェルまで 3.3 億クロック、約 14 分](13-linux/02-verilator-linux-boot.md) | 発展 | — | SIM |
| 13-3 | [起動の記録を読む — OpenSBI・カーネル・init・シェルの区切り](13-linux/03-read-boot-log.md) | 発展 | — | SIM |
| 13-4 | [--timing を外して時計を C++ で回す — クロック単位で同じ動き](13-linux/04-clock-in-cpp.md) | 発展 | — | SIM |
| 13-5 | [UART の受信をモデルに足す — 打った字がシェルに届くまで](13-linux/05-uart-rx.md) | 発展 | — | SIM |
| 13-6 | [モデルを保存して読み戻す — --savable と、続けた場合との一致](13-linux/06-save-restore.md) | 発展 | — | SIM |
| 13-7 | [保存ファイルを小さくする — 336 MB が gzip で 8.3 MB](13-linux/07-shrink-state.md) | 発展 | — | SIM |
| 13-8 | [Wasm で回す — PC の約 0.9 倍の速さ](13-linux/08-wasm.md) | 発展 | — | WEB |
| 13-9 | [打鍵から割り込みまでを波形で見る](13-linux/09-key-to-interrupt.md) | 発展 | — | WEB |
| 13-10 | [ls が U モードで動く所を見る — システムコールと sret](13-linux/10-ls-user-mode.md) | 発展 | — | WEB |
| 13-11 | [レジスタの欄 — 書き戻しの記録から x0〜x31 を組み立てる](13-linux/11-register-panel.md) | 発展 | — | WEB |
| 13-12 | [init からシェルまでの待機 — SD の読みの後で次の tick まで寝る](13-linux/12-init-to-shell-wait.md) | 発展 | — | SIM |

## 第 14 章 UNIX V6 を起こす — PDP-11 の RTL をブラウザと PC で回す

| # | 題 | 段 | 基板 | 機種 |
| --- | --- | --- | --- | --- |
| 14-1 | [ブラウザで PDP-11 の UNIX V6 に触る — rkunix から login、ls まで](14-unix-v6/01-browser-unix-v6.md) | 発展 | — | WEB |
| 14-2 | [PC で UNIX V6 を起こす — Verilator のモデルを端末で回し、SIMH と比べる](14-unix-v6/02-verilator-unix-v6.md) | 発展 | — | SIM |
| 14-3 | [起動を追う — ブート ROM・ブロック 0・カーネル・最初のユーザーモード](14-unix-v6/03-boot-trace.md) | 発展 | — | SIM |
| 14-4 | [1 命令のバスサイクル — フェッチから書き込みまでを istate で読む](14-unix-v6/04-bus-cycle-istate.md) | 発展 | — | WEB |
| 14-5 | [as と nm・od で自分の命令を捕まえる — 小さいループを波形で見る](14-unix-v6/05-as-db-loop.md) | 発展 | — | WEB |
| 14-6 | [式トリガー — 信号の式が成り立ったクロックで止める](14-unix-v6/06-expr-trigger.md) | 発展 | — | WEB |
| 14-7 | [システムコールの入口 — trap 命令からカーネルへ入り、rtt で戻る](14-unix-v6/07-syscall-trap.md) | 発展 | — | SIM |
| 14-8 | [MMU — 8 枚のページでカーネルとユーザーを分ける](14-unix-v6/08-mmu-pages.md) | 発展 | — | SIM |
| 14-9 | [時計の割り込みと RK11 の転送 — 60 Hz の刻みとディスクの読み](14-unix-v6/09-clock-rk11.md) | 発展 | — | SIM |
| 14-10 | [swtch — 「You are not expected to understand this」を波形で見る](14-unix-v6/10-swtch.md) | 発展 | — | SIM |
| 14-11 | [SETD — C のプログラムの最初の命令は無視されるトラップ](14-unix-v6/11-setd-trap.md) | 発展 | — | SIM |
| 14-12 | [ed と cc で Hello を作る — 1975 年の C コンパイラを通す](14-unix-v6/12-ed-cc-hello.md) | 発展 | — | WEB |
| 14-13 | [CPU を試験する — 命令の試験・起動の試験・SIMH との突き合わせ](14-unix-v6/13-cpu-tests.md) | 発展 | — | SIM |

## 第 15 章 Tang Nano のボードの部品を使う — 9K の PSRAM・20K の SDRAM・液晶・TF カード

| # | 題 | 段 | 基板 | 機種 |
| --- | --- | --- | --- | --- |
| 15-1 | [20K のボードの RGB LED (WS2812) を光らせる — 7-12 の回路を 27 MHz で](15-tang-nano/01-ws2812-onboard.md) | 中級 | BB | FPGA |
| 15-2 | [9K の PSRAM を読み書きする — パッケージの中の 64 Mbit のメモリ](15-tang-nano/02-psram-9k.md) | 中級 | BB | FPGA |
| 15-3 | [20K の SDRAM を読み書きする — 初期化・リフレッシュ・CAS レイテンシ](15-tang-nano/03-sdram-20k.md) | 中級 | BB | FPGA |
| 15-4 | [フレームバッファ — 160 × 120 の絵をブロック RAM に置いて HDMI に出す](15-tang-nano/04-framebuffer-hdmi.md) | 中級 | BB | FPGA |
| 15-5 | [40 ピンの RGB 液晶に出す — 480 × 272 を 9 MHz のドットクロックで](15-tang-nano/05-rgb-lcd.md) | 中級 | BB | FPGA |
| 15-6 | [SPI フラッシュからデータを読む — 書き込みに使うフラッシュを回路から読む](15-tang-nano/06-spi-flash-read.md) | 中級 | BB | FPGA |
| 15-7 | [TF カードを SPI モードで読む — 初期化と 1 ブロック 512 バイト](15-tang-nano/07-tf-card-spi.md) | 中級 | BB | FPGA |
| 15-8 | [規模の差を数で見る — 同じ設計を 9K と 20K に合成して比べる](15-tang-nano/08-size-9k-vs-20k.md) | 中級 | BB | FPGA |
| 15-9 | [20K のクロック生成 IC (MS5351) で周波数を変え、FPGA の中で数える](15-tang-nano/09-ms5351-clock.md) | 中級 | BB | FPGA |
| 15-10 | [20K の I2S アンプで音を出す — 正弦波の表を 46.875 kHz (約 48 kHz) で送る](15-tang-nano/10-i2s-audio.md) | 中級 | BB | FPGA |
| 15-11 | RISC-V を 20K に載せ、SDRAM を主記憶にする | 発展 | — | FPGA |
| 15-12 | 9K に 1.14 インチの SPI 液晶をつなぐ — 初期化のコマンドと 240 × 135 の色の帯 | 中級 | BB | FPGA |

## 第 16 章 10BASE-T を FPGA で — 番外 第 5 章の回路を Tang Nano 20K に移し、UDP まで回路で

| # | 題 | 段 | 基板 | 機種 |
| --- | --- | --- | --- | --- |
| 16-1 | [60 MHz を作り、リンクパルスを出してルータにリンクさせる — 番外 5-2 の回路の Pico 2 を Tang Nano 20K に替える](16-ethernet-10base-t/01-link-pulse.md) | 発展 | PF | FPGA |
| 16-2 | [フレームを 1 個送る — マンチェスターと CRC-32 を回路で作り、FCS をシミュレーションで確かめる](16-ethernet-10base-t/02-tx-frame.md) | 発展 | PF | FPGA |
| 16-3 | [受信 — 60 MHz で 6 倍に標本化してマンチェスターを復号し、送信を戻す試験で確かめる](16-ethernet-10base-t/03-rx-manchester.md) | 発展 | PF | FPGA |
| 16-4 | [フレームを読み下す — 宛先の MAC と CRC を回路で調べ、ヘッダを USB シリアルに出す](16-ethernet-10base-t/04-rx-header.md) | 発展 | PF | FPGA |
| 16-5 | [ARP と ping に答える — 状態機械だけで IP アドレスを持たせる](16-ethernet-10base-t/05-arp-ping.md) | 発展 | PF | FPGA |
| 16-6 | [UDP エコー — 受けたデータグラムをそのまま送り返す](16-ethernet-10base-t/06-udp-echo.md) | 発展 | PF | FPGA |
| 16-7 | [FLP バーストで全二重を名乗る — オートネゴシエーションの Ack まで](16-ethernet-10base-t/07-flp-autoneg.md) | 発展 | PF | FPGA |
| 16-8 | [LiteEth を 20K に載せる — トランス入りの RJ45 で絶縁し、ping・Etherbone・TFTP 起動](16-ethernet-10base-t/08-liteeth.md) | 発展 | PF | FPGA |

<!-- toc:end -->

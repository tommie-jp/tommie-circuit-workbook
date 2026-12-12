---
book: fpga
chapter: 14
id: 14-2
title: PC で UNIX V6 を起こす — Verilator のモデルを端末で回し、SIMH と比べる
tier: 300
source: 自作 (道具は tommie-jp/soft-fpga、MIT。CPU の RTL は Brad Parker の cpus-pdp11 で、ライセンスの記載は無く著作権表示だけがある。比べる相手の SIMH は Robert M. Supnik ほかのシミュレータ。ディスクには UNIX V6 (Caldera の 2002 年のライセンス) が入っている。どれもこの題には写さない)
board: —
device: SIM
---

# 14-2 PC で UNIX V6 を起こす — Verilator のモデルを端末で回し、SIMH と比べる

この題は実体配線図と Analog Discovery 3 とオシロの図を付けない。PC の中で動く組まない題で、組む物が無いから。

> [!NOTE]
> この題の数は、公開リポジトリの 391e29d を取ってきてビルドし、公開ページのディスクを読ませて取った (2026-11-22、`sim/02-native-run.sh` と `sim/02-simh-run.py`)。
> PC は Core Ultra 9 285K、Verilator 5.042、g++ 13.3、SIMH V3.8-1 である。実物の FPGA のボードでは動かしていない。秒は PC で変わる。

14-1 では、ブラウザの中で動く UNIX V6 に触った。この題では、同じ RTL を PC の端末で回す。
ブラウザを通さないので、ビルドから起動までを 1 つずつ確かめられ、試験のスクリプトも流せる。

そのうえで、同じディスクを PDP-11 のシミュレータ [SIMH](http://simh.trailing-edge.com/) でも起こして比べる。
SIMH は命令の単位で計算し、Verilator のモデルはクロックの単位で計算する。同じ V6 が同じ答えを出すことと、速さが 2 桁違うことを見る。

この題では、

1. 公開リポジトリから端末版 `pdp11_sim` をビルドする
2. ディスクイメージを置いて起動し、login してコマンドを打つ
3. スクリプトで流して、区切りごとのクロックと PC の秒を測る
4. 同じディスクを SIMH で起こして、答えと速さを比べる

をする。

## コアの素性

CPU の RTL は Brad Parker の [cpus-pdp11](https://github.com/lisper/cpus-pdp11) である。
作者の[説明](https://www.heeltoe.com/download/pdp11/README.html)によると、ねらいは次のとおりだった。

- Verilog で書き、200 ドルより安い FPGA のボード (Digilent の S3BOARD) に載せる
- PDP-11/34 か 11/44 のように振る舞い、RT-11 と BSD を起動する
- マイクロコードもパイプラインも使わず、命令を直接デコードする単純な作りにする

作者は、先に C で書いた動作のモデルを SIMH と 1 サイクルずつ突き合わせて直し、それから Verilog に書き直している。この題の最後で SIMH と比べるのは、同じやり方の小さな追試である。

soft-fpga が使うのは、これに手を入れた版 (サブモジュールの d915d19) である。`rtl/` の Verilog は 35 ファイル 9,916 行あり、主な 5 つを表に並べる。

| ファイル | 行数 | 中身 |
| --- | --- | --- |
| `pdp11.v` | 2,157 | CPU の本体。命令のデコードと、命令を進める状態機械 (14-4) |
| `execute.v` | 1,258 | 演算と条件コード |
| `rk_regs.v` | 874 | ディスクの制御器 RK11 (14-9) |
| `mmu.v` | 721 | メモリ管理 (14-8) |
| `bootrom.v` | 526 | ブートのプログラムを Verilog の表で持つ ROM (14-3) |

元のリポジトリからの主な変更は、`cc` がバスエラーで落ちる不具合の修正 (トラップの優先順位と MMU のページ長の扱い) と、観測用の信号の追加である。
元のリポジトリにライセンスの記載は無い。ソースに著作権表示があり、作者は説明の中で「誰でも見て使えるように出した」と書いている。

## ビルドの道

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/14-unix-v6/plantuml/02-verilator-unix-v6.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 端末版のビルド — RTL を Verilator で C++ にし、端末とディスクの口を C++ で足す

rectangle "cpus-pdp11 の rtl/\n(35 ファイル 9,916 行)" as RTL #FFF8E1
rectangle "test_top_wasm.v\nトップ。観測用の信号を足す" as TOP #FFF8E1
rectangle "wasm_uart.v\nコンソールの UART の代わり。\nDPI で C++ を呼ぶ" as UART #FFF8E1
rectangle "Verilator 5\n(Verilog を C++ に)" as VL #E3F2FD
rectangle "生成された C++\n(8 ファイル 15,709 行)" as GEN #E3F2FD
rectangle "main_linux.cpp\n端末の入出力・自動の rkunix・\n終了の合図・試験のスクリプト" as MAIN #E6F4EA
rectangle "ide_v5.cpp / ram_v5.cpp\nディスクと主記憶のモデル" as IDE #E6F4EA
rectangle "pdp11_sim\n(384 kB)" as BIN #E6F4EA
rectangle "unix_v6_rk05.dsk\n(IDEIMAGE で渡す。\n動かすと書き換わる)" as DSK #FFF8E1

RTL --> VL
TOP --> VL
UART --> VL
VL --> GEN
GEN --> BIN : g++ -O2
MAIN --> BIN
IDE --> BIN
BIN <--> DSK : 読み書き
@enduml
```

</details>

- ブラウザ版 (14-1) との違いは、Emscripten の代わりに g++ を使うことと、ページの代わりに `main_linux.cpp` が端末につなぐことだけである。RTL とトップの Verilog は同じファイルを使う
- コンソールの UART は RTL のままでは回さない。`wasm_uart.v` が DPI (Verilog から C の関数を呼ぶ仕組み) で `dpi_tty_putc` と `dpi_tty_getc` を呼び、字を直接やり取りする。ボーレートの待ち時間が無いので、字の出入りが速い
- Verilator には `--cc --no-timing` を渡す。`--no-timing` は 13-4 と同じで、クロックを C++ の側で 0 と 1 に振る
- 実物のボードでは、RK11 の裏に IDE のディスクをつなぐ。`ide_v5.cpp` はその IDE のディスクのモデルで、`IDEIMAGE` のファイルを開いて直接読み書きする

## 手順

### ビルドして起動する

```bash
# WSL2 の bash
git clone https://github.com/tommie-jp/soft-fpga.git
cd soft-fpga
git submodule update --init vendor/cpus-pdp11
bash scripts/build-host-09.sh          # Verilator と g++。2 本作って 15 秒ほど
curl -o examples/09-pdp11/disk/unix_v6_rk05.dsk \
  https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/disk/unix_v6_rk05.dsk
cp examples/09-pdp11/disk/unix_v6_rk05.dsk ~/unix_v6_rk05.orig.dsk   # 元を取っておく
./doPDP11-unix-v6.sh
```

ディスクイメージはリポジトリに入っていない。ここでは公開ページが配っている物を取ってくる。TUHS の配布物から作る手順は、リポジトリの
[disk/README.md](https://github.com/tommie-jp/soft-fpga/blob/main/examples/09-pdp11/disk/README.md) にある。

起動すると、800 万クロック待ってからプログラムが自分で `rkunix` と打つ。`login:` が出たら小文字で `root` と打つ。

```text
[pdp11] disk: …/examples/09-pdp11/disk/unix_v6_rk05.dsk
[pdp11] running (~. to quit)...
@rkunix

login: root
# ls /
bin
dev
(略)
usr
# date
Fri Aug 15 00:13:55 EDT 1975
# sync
# ~.
[pdp11] done at t=41383838 cycles
```

- 終わるときは、`sync` と打ってから、行の頭で `~` と `.` を続けて打つ。ssh と同じ決まりである。Ctrl-C は PC の側では受けず、V6 に割り込みの字として届く
- 動かすとディスクイメージが書き換わる。login しただけでも md5 が変わった (login の記録が書かれる)。同じ数を取り直すときは、取っておいた元を写して使う

### スクリプトで流して測る

`pdp11_sim` に `--v6-script <ファイル>` を付けると、端末の代わりにスクリプトが字を打つ。スクリプトは 1 行に 1 つの指示を書く。

```text
wait @
send rkunix\r
expect login:
send root\r
expect #
send ls /\r
expect usr
expect #
```

`wait` と `expect` は字が出るまで待ち、出たら 40 万クロック空回しして次へ進む。`expect` は時間切れなら失敗で終わる。全部通ると、最後に `PASS` と reset からのクロック `t=` を出す。
リポジトリの `examples/09-pdp11/tests/v6-scripts/` に、`ls`・`ed`・`as`・`cc` などを確かめるスクリプトが 13 本ある (14-13)。

この題のスクリプトは、段を 1 つずつ延ばした 5 本を作って流し、段ごとの `t=` と秒を出す。ディスクは毎回、渡したファイルの写しを使う。

```bash
# WSL2 の bash
sh <教科書>/06-fpga/14-unix-v6/sim/02-native-run.sh . ~/unix_v6_rk05.orig.dsk
```

```text
ブート ROM の @              t=    986048   0.31 秒  3.14 M クロック/秒
login:                   t=  14175916   4.62 秒  3.07 M クロック/秒
root で最初の #              t=  17366313   5.73 秒  3.03 M クロック/秒
ls / の後の #               t=  20416798   6.68 秒  3.06 M クロック/秒
date の後の #               t=  22014966   7.17 秒  3.07 M クロック/秒
```

### SIMH で同じディスクを起こす

```bash
# WSL2 の bash
sudo apt install simh
python3 <教科書>/06-fpga/14-unix-v6/sim/02-simh-run.py ~/unix_v6_rk05.orig.dsk
```

手で動かすなら、`pdp11` と打って次のように進める。SIMH を止めるのは Ctrl-E で、`sim>` に戻ったら `quit` と打つ。

```text
PDP-11 simulator V3.8-1
sim> set cpu 11/40
Disabling XQ
sim> attach rk0 unix_v6_rk05.dsk
sim> boot rk0
@rkunix

login: root
#
```

スクリプトは、login して `ls /` と `date` を打ち、`ed` で 4 行の `hello.c` を作って `cc` で通す (ここは 14-12 の内容)。

## 読めること

### 区切りごとのクロック

| 段 | `t=` | 字が出たクロック (40 万を引く) | PC の秒 |
| --- | --- | --- | --- |
| `@` | 986,048 | 約 59 万 | 0.31 秒 |
| `login:` | 14,175,916 | 約 1,378 万 | 4.6 秒 |
| `root` で最初の `#` | 17,366,313 | 約 1,697 万 | 5.7 秒 |
| `ls /` の後の `#` | 20,416,798 | 約 2,002 万 | 6.7 秒 |
| `date` の後の `#` | 22,014,966 | 約 2,161 万 | 7.2 秒 |

- 同じスクリプトと同じディスクなら、`t=` は毎回同じになる (2 回流して 5 段とも一致)
- 14-1 の Node の数 (`login:` が 1,392 万) と 14 万クロック違うのは、字を打つ間隔が違うためである。端末版のスクリプトは 1 字 9,000 クロック、14-1 の Node のスクリプトは 1 字 3 万クロックで打つ
- 速さは 1 秒に約 307 万クロックだった。14-1 の基準 3.33 MHz の 92% で、ブラウザ (2.2 MHz) の 1.4 倍である。同じ Wasm を Node で回すと 1 秒に約 260 万クロックだった (`login:` まで 5.3 秒)
- 手で動かす対話のモードでは、`login:` まで 9.5 秒かかった。`rkunix` を打つのが 800 万クロック後になる分と、1 クロックごとに標準入力を読む分で遅くなると見ているが、切り分けていない

### SIMH との比べ

| 見る所 | Verilator のモデル (端末版) | SIMH V3.8-1 (`set cpu 11/40`) |
| --- | --- | --- |
| 計算の単位 | クロック。1 命令に 5〜数十クロック (14-4) | 命令 |
| ブートの `@` | ブート ROM (`bootrom.v`) が出す | `boot rk0` がディスクの先頭のブロックを読んで出す |
| `ls /` の答え | 11 行 (`bin` から `usr`) | 同じ 11 行 |
| login の直後の `date` | `Fri Aug 15 00:13:53 EDT 1975` | `Fri Aug 15 00:13:34 EDT 1975` |
| `cc hello.c` でできる `a.out` | 1,190 バイト。`Hello, World!` を出す | 1,190 バイト。`Hello, World!` を出す |
| `cc hello.c` にかかる時間 | 約 2,500 万クロック。PC で約 8 秒 | 0.3 秒 (打つ時間を含む) |
| V6 の時計の進み | 60 万クロックで 1 秒。PC の時計の約 5 倍の速さ | PC の時計と同じ (`date` 2 回の間が 3 秒) |
| 中の信号 | 全部見える (14-4 から) | レジスタとメモリを `examine` で読む |
| `cc` の後の `cat hello.c` | 中身が化ける | 同じように化ける |

- 同じディスクから、同じ答えと同じ大きさの `a.out` が出る。命令の意味の水準では、RTL は SIMH と同じ機械として振る舞っている。命令ごとの試験は 14-13 で扱う
- `date` の秒が違うのは、V6 の時計の進む速さが違うためである。どちらも、ディスクのスーパーブロックに残っていた時刻 (00:13:32) から時計を始める。`date` を打った時、SIMH では 2 秒、Verilator のモデルでは 21 秒進んでいた
- SIMH は `cc` を 0.3 秒で終える。Verilator のモデルは約 8 秒かかる。SIMH の速さを測ってはいないが、この 1 例で 25 倍以上の差がある
- 最後の行は不具合である。ただし RTL の不具合ではない。SIMH でも同じ所で同じように化けるので、原因はディスクイメージの側にある。中身は 14-12 で追う

2 つの道具は役目が違う。V6 の上でプログラムを書いて試すだけなら SIMH が速い。バスに何が出るか、MMU のレジスタがいつ変わるか、割り込みがどのクロックで入るかを見るには、クロックの単位で計算する RTL のモデルが要る。次の題から先は後者を使う。

## 見るべき値

公開リポジトリの 391e29d (cpus-pdp11 は d915d19) をビルドした `pdp11_sim` と、SIMH V3.8-1 (Ubuntu 24.04 の `simh` 3.8.1-6.1) に、公開ページのディスク (md5 `75669c34…`) を読ませた (2026-11-22)。

| 見る所 | 値 | 種類 |
| --- | --- | --- |
| ビルド | `pdp11_sim` と診断用の 2 本で 15.4 秒。`pdp11_sim` は 384,472 バイト | 動かして確かめた |
| RTL と生成された C++ | Verilog 35 ファイル 9,916 行、C++ 8 ファイル 15,709 行 | 動かして確かめた |
| `login:` の段の `t=` | 14,175,916 クロック、4.6 秒 | 動かして確かめた |
| `ls /` の段の `t=` | 20,416,798 クロック、6.7 秒 | 動かして確かめた |
| 速さ | 1 秒に約 307 万クロック | 動かして確かめた (PC で変わる) |
| 対話のモードの `login:` | 9.5 秒 | 動かして確かめた (1 回) |
| `~.` での終了 | `[pdp11] done at t=… cycles` と出て終わる | 動かして確かめた |
| SIMH の `ls /`・`a.out` の大きさ・`Hello, World!` | Verilator のモデルと同じ | 動かして確かめた |
| SIMH の `cc hello.c` | 0.3 秒 | 動かして確かめた (打つ時間を含む) |
| Verilator のモデルの `cc hello.c` | 約 2,500 万クロック。307 万クロック/秒で約 8 秒 | クロックは 14-12 で数えた。秒は計算値 |
| V6 の時計と PC の時計の比 | 約 5 倍 (307 万 ÷ 60 万) | 計算値 |
| SIMH の 1 秒あたりの命令数 | 測っていない | 確かめていない |
| 元の cpus-pdp11 (手を入れる前) での起動 | 試していない | 確かめていない |

## シミュレーションでの確かめ

`sim/02-native-run.sh` と `sim/02-simh-run.py` を回した (2026-11-22)。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| 5 段の `t=` | 表のとおり | 2 回流して 5 段とも同じ | 合った |
| 字が出たクロック | `t=` から 40 万を引く | `@` は 586,048。14-1 の Node の 59 万 (1 万の刻み) と合う | 合った (計算) |
| 速さ | 約 307 万クロック/秒 | 5 段で 3.03〜3.14 M クロック/秒 | 合った |
| ディスクが書き換わる | login だけで md5 が変わる | `75669c34…` が `91f9bbe2…` に変わった | 合った |
| SIMH の端末の字 | `ls /` 11 行、`a.out` 1,190 バイト、`Hello, World!` | 同じ | 合った |
| `date` の差 | 00:13:53 と 00:13:34 | 同じ | 合った |
| `date` と起動の時刻の差 | SIMH で 2 秒、Verilator のモデルで 21 秒 | スーパーブロックの時刻を PC から読むと 00:13:32 (`sim/12-freelist.py`) | 合った |
| `cc` の後の `hello.c` | 両方で化ける | 両方で、4 行の代わりに読めない字が出た | 合った |
| 対話のモードが遅いわけ | 切り分けていない | 測っていない | 対象外 |
| 図 | plantuml のブロック図 1 枚 | 計器の画面の図は無い | 対象外 |

## 出典

自作。

- 道具: [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT) の
  [scripts/build-host-09.sh](https://github.com/tommie-jp/soft-fpga/blob/main/scripts/build-host-09.sh) と
  [examples/09-pdp11/cxx/main_linux.cpp](https://github.com/tommie-jp/soft-fpga/blob/main/examples/09-pdp11/cxx/main_linux.cpp)
- CPU の RTL: Brad Parker の [cpus-pdp11](https://github.com/lisper/cpus-pdp11) と、作者の説明 [Scalar FPGA PDP-11 in Verilog](https://www.heeltoe.com/download/pdp11/README.html)。ライセンスの記載は無く、ソースに著作権表示 (2009〜2010) がある。手を入れた版は [tommie-jp/cpus-pdp11](https://github.com/tommie-jp/cpus-pdp11)
- [Verilator](https://veripool.org/guide/latest/) (LGPL-3.0 または Artistic-2.0)
- [SIMH](http://simh.trailing-edge.com/) (Robert M. Supnik ほか)。Ubuntu の `simh` のパッケージを使った
- UNIX V6: [The Unix Heritage Society の V6 のツリー](https://www.tuhs.org/cgi-bin/utree.pl?file=V6)。Caldera International の 2002 年の[ライセンス](https://www.tuhs.org/Archive/Caldera-license.pdf)で公開されている

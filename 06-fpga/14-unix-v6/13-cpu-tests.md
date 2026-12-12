---
book: fpga
chapter: 14
id: 14-13
title: CPU を試験する — 命令の試験・起動の試験・SIMH との突き合わせ
tier: 300
source: 自作 (道具と試験の枠は tommie-jp/soft-fpga、MIT。CPU の RTL と命令の試験は Brad Parker の cpus-pdp11 で、ライセンスの記載は無く著作権の表示だけがある。診断のプログラムは DEC の MAINDEC、比べる相手は SIMH (MIT 形式のライセンス)。動いているのは UNIX 第 6 版で、Caldera が 2002 年に出した BSD 形式のライセンスで公開されている。どれもこの題には写さない)
board: —
device: SIM
---

# 14-13 CPU を試験する — 命令の試験・起動の試験・SIMH との突き合わせ

この題は実体配線図と Analog Discovery 3 とオシロの図を付けない。PC の中で動く組まない題で、組む物が無いから。

> [!NOTE]
> この題の数は、soft-fpga の 391e29d を別の場所に取り出し、PC 用のモデルをビルドし直して取った (2026-11-22、Verilator 5.042、g++ 13.3、Node 24.14、SIMH V3.8-1)。
> UNIX の筋書きの試験には、公開ページのディスクを使った。命令の試験と診断の一部は、ハーネスに 1 行足した写しで回している (どの数がどちらかは表に書く)。
> ブラウザの画面の試験 (Playwright) は回していない。実物の FPGA のボードでは動かしていない。

この章のコアは既製の RTL で、自分で書いた物ではない。11 章では CPU を 1 命令ずつ作りながら試験を足したが、ここでは「出来上がった CPU が正しいか」を外から確かめることになる。
[soft-fpga](https://github.com/tommie-jp/soft-fpga) には、そのための試験が 5 つの層で入っている。この題では 5 つを今日の版で回し、結果を表にする。

回してみると、5 つのうち 2 つは、合格と出ていても CPU の命令を 1 つも試していなかった。
命令の試験と診断のモードは、渡したプログラムを走らせずに「止まったので合格」と言っていた。止まらないプログラムを渡しても合格になる。
この題の主題は、試験の結果よりも、**試験が本当に試しているかを確かめる手順**の方にある。

## 試験の 5 つの層

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/14-unix-v6/plantuml/13-cpu-tests.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 試験の 5 つの層 — 下ほど小さく速い。上ほど広く、どこが悪いかは言わない

rectangle "5. 信号の試験 (vitest)\nWasm のモデルで UNIX を起こし、ring とレジスタを読む。7 ファイル 378 件" as L5 #E3F2FD
rectangle "4. UNIX の筋書き (--v6-script)\nUNIX を起こして字を送り、返る字を待つ。13 本" as L4 #E3F2FD
rectangle "3. MAINDEC の診断 (--diag)\nDEC が PDP-11/34 のために作った診断のプログラム。5 本" as L3 #FFF8E1
rectangle "2. 命令の試験 (--run-test)\nコア付属の小さなプログラム。HALT まで走らせる。18 本" as L2 #FFF8E1
rectangle "1. Verilator の lint\nRTL の文法と書き方の検査" as L1 #E6F4EA
rectangle "SIMH\n別の人が作った PDP-11 の\nシミュレータ。答え合わせの相手" as SIMH #FFFFFF

L1 -up-> L2
L2 -up-> L3
L3 -up-> L4
L4 -up-> L5
SIMH -left-> L2 : 止まる番地を比べる
SIMH -left-> L3 : 出る字を比べる
@enduml
```

</details>

- 黄色の 2 つが、今日の版ではプログラムを走らせていなかった層である
- 4 と 5 は UNIX を丸ごと動かす。CPU に誤りがあれば、どこかでカーネルかコマンドが転ぶ。ただし転んだ所から誤りの場所までは遠い
- [SIMH](https://github.com/simh/simh) は、RTL とは別に書かれた PDP-11 のシミュレータである。同じプログラムを両方に入れて、結果が同じかを見る

## 手順

要る物は Verilator (5 系)・g++・Node (22 以上)・SIMH の PDP-11 (`pdp11`。Debian と Ubuntu では `apt install simh`) である。

```bash
# WSL2 の bash
git clone --recurse-submodules https://github.com/tommie-jp/soft-fpga.git
cd soft-fpga
bash scripts/build-host-09.sh          # PC 用のモデル pdp11_sim を作る (約 16 秒)
bash scripts/test-pdp11-basic.sh       # 2. 命令の試験
bash scripts/test-pdp11-diags.sh       # 3. MAINDEC の診断
curl -LO https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/disk/unix_v6_rk05.dsk
IDEIMAGE=$PWD/unix_v6_rk05.dsk bash scripts/test-pdp11-v6.sh    # 4. UNIX の筋書き (約 2 分 20 秒)
(cd examples/09-pdp11/tests && npm install && npx vitest run)     # 5. 信号の試験 (約 26 秒)
bash <教科書>/06-fpga/14-unix-v6/sim/13-halt-pc.sh .              # 命令の試験を SIMH と比べる
```

`13-halt-pc.sh` は、命令の試験 18 本と、止まらないプログラム 1 本を、RTL のモデルと SIMH の両方で 0500 番地 (8 進) から走らせる。HALT で止まった時の PC を並べて比べる。
止まらないプログラムは `br .` (自分へ飛ぶ命令、000777) の 1 語だけで、どちらでも時間切れになるのが正しい。

## 読めること

### 「19 本とも合格」の中身

`test-pdp11-basic.sh` は 0.3 秒で終わり、`PASS=19 FAIL=0 SKIP=2` と言う。合格の決まりは「HALT で止まれば合格、5000 万クロック止まらなければ不合格」である。
ところが、1 本ずつ出力を読むと、18 本とも同じ所で止まっている。

```text
[pdp11] HALT at pc=000002  t=18800
[pdp11] PASS
```

3 語しか無い `test0` と 30 語ある `test1` が、同じ時刻に同じ番地で止まることは無い。`13-halt-pc.sh` で SIMH と並べると、食い違いがはっきり出る。

| 試験 | 語数 | RTL (公開の版) | SIMH | RTL (1 行足した写し) |
| --- | --- | --- | --- | --- |
| `test0` | 3 | 000002 | 000506 | 000506 |
| `test1` | 30 | 000002 | 000550 | 000550 |
| `test5` | 25 | 000002 | 000562 | 000562 |
| `test8` | 29 | 000002 | 000002 | 000002 |
| `test13` (`mul`) | 11 | 000002 | 000526 | 000526 |
| `test17` (モードと `trap`) | 20 | 000002 | 000536 | 000536 |
| `br .` (止まらない) | 1 | 000002 (合格と出る) | 時間切れ | 時間切れ |
| 18 本と `br .` の計 19 本 | — | SIMH と同じは 1 本 | — | SIMH と同じは 19 本 |

公開の版の RTL は、どのプログラムを渡しても 0 番地の HALT で止まる。止まらないはずの `br .` も「合格」になる。プログラムは走っていない。

原因はハーネスと RTL の間にある。ハーネスは、走り始める番地 (`initial_pc`) を C++ から 0500 に書いてからリセットを掛ける。
RTL の側には、同じ変数をブート ROM の番地 173000 にする `initial` の文がある。Verilator のモデルは、`initial` の文を最初の `eval()` で実行する。
ハーネスが書くのは最初の `eval()` より前なので、書いた 0500 は 173000 で上書きされる。CPU はブート ROM から始まり、試験のモードではディスクが無いので、0 番地の 0 (HALT) に行き着く。行き着くまでの道筋は見ていない。

確かめるために、取り出した写しのハーネスで、番地を書く行の前に `top->eval();` を 1 行足した (`--run-test` と `--diag` の 2 か所)。
足した写しでは、`br .` が 14 秒かけて時間切れになり、18 本は SIMH と同じ番地で止まる。`test8` は PC を行き先にする `mov` を並べた試験で、SIMH でも 0 番地の HALT で止まる。
これで、18 本については「RTL と SIMH が同じ番地で止まる」と言える。レジスタの中身までは比べていない (ハーネスが出さない)。
18 本が使う命令は `mov`・`add`・`sub`・`cmp`・`inc`・`clr`・`bne`・`jsr`・`rts`・`rti`・`mul`・`trap` など 15 種類ほどで、PDP-11 の命令の一部である。

### MAINDEC の診断

`test-pdp11-diags.sh` も、公開の版では 5 本とも 0.1 秒で「合格」になる。出力は 5 本とも `HALT #1 at pc=000002`、`after 18800 cycles` で、命令の試験と同じ理由で走っていない。
1 行足した写しで回し、同じ診断を SIMH (付属の `.simh.script`) でも回すと、次のようになる。

| 診断 | 中身 | RTL (1 行足した写し) | SIMH | 読み |
| --- | --- | --- | --- | --- |
| FKAAC0 | 11/34 の基本の命令 | `END PASS`、040002 で止まる (10.7 万クロック) | `END PASS`、040002 | 同じ。通った |
| FKACA0 | EIS (`mul`・`div`・`ash`・`ashc`) | `END PASS`、040002 で止まる (5.7 万クロック) | `END PASS`、040002 | 同じ。通った |
| FKTGC0 | 命令と I/O を混ぜて回す | `*` を 1 つ出し、040002 で止まる (240 万クロック) | `*` を 1 つ出し、040002 | 同じ |
| FKABD0 | トラップ | 題名を出し、010626 で止まる。`END PASS` は出ない | 題名を出し、013206 で止まる | 止まる番地が違う |
| FKTHB0 | メモリ管理 | 誤りを 1 つ報告 (`SR1 DID NOT READ ALL ZEROS`) して `END PASS #1` | 誤りをいくつも報告し続ける | RTL は 1 つ落ちる。SIMH は答え合わせに使えない |

- FKAAC0 と FKACA0 は、RTL が診断の言う合格 (`END PASS`) を出し、SIMH と同じ番地で止まる。基本の命令と EIS は、DEC の診断を通った
- FKABD0 は、RTL が SIMH より手前で止まる。SIMH の側の台本は、診断の 013172〜013224 番地の 14 語を 0 に書き換えてそこで止めている。RTL に渡す `.mem` にはその書き換えが入っていない。RTL が 010626 の手前の HALT で止まった理由は調べていない
- FKTHB0 の `SR1` は MMU の状態のレジスタの 1 つである。UNIX V6 が使わない所かどうかは確かめていない。V6 は 14-8 の通りに動いている
- ハーネスは、1 行足した後も 5 本とも「合格」と言う。FKABD0 のように `END PASS` を出さずに止まっても、FKTHB0 のように誤りを報告しても、合格になる。診断のモードは、合格の決まりも直す必要がある

### EIS はある、FPU は無い

コアは EIS (拡張命令) の `mul`・`div`・`ash`・`ashc` を持つ。RTL には逐次の乗算器・除算器・シフタが入っている。
確かめたのは上の 2 つである。`mul` を 2 回使う `test13` が SIMH と同じ番地で止まり、FKACA0 が `END PASS` を出した。
FPU は無い。RTL の不正命令の判定は、上位 4 ビットが 17 (8 進) の命令を全部トラップにしている。C のプログラムの最初の `setd` がトラップになる (14-11) のは、このためである。

### UNIX の筋書き

`--v6-script` は、UNIX を起こして台本の字を送り、返る字を待つ。台本は `wait`・`send`・`expect`・`timeout` を並べた文で、`expect` の字が時間内に出なければ不合格になる。
13 本は `ls`・`cat` と `grep`・`wc` と `sort`・ファイルの操作・`ed`・`diff` と `tr`・`who` と `ps`・`as`・`db`・`ptrace`・システムコール・速い入力・`cc` を 1 本ずつ試す。
公開ページのディスクで 13 本とも通り、2 分 17 秒かかった。試験は毎回ディスクの写しの上で走るので、元のディスクは書き換わらない。

この層が本当に落ちるかも確かめた。`01-ls.v6` の最後の `expect` を、出るはずの無い字に替えると、14 秒で不合格になる。

```text
[v6-script] TIMEOUT (#12) expect: NO-SUCH-STRING-zzz
[v6-script] FAIL (11/12 directives, t=42620167)
```

`cc-hello.v6` は、`printf("V6CC-%d\n", 6*7)` を `cc` に通して `V6CC-42` が出るのを待つ。`cc` が順に呼ぶ `c0`・`c1`・`c2`・`as`・`ld` が全部動かないと通らない。
soft-fpga は、UNIX で `cc` がバスエラーで落ちる誤りをコアに見つけて直している (MMU の打ち切りとバスエラーの優先の順)。この 1 本が、その直しの見張りになっている。
`expect` が見るのは、直前の `send` を送り終えた所から後の出力だけである。前のコマンドの出力に同じ字があっても、それには合わない。

### 信号の試験

5 つめの層は、Wasm のモデル (14-10 と 14-11 で使った物) を [vitest](https://vitest.dev/) から動かす。UNIX を起こし、ring (4-8) とレジスタの値を期待と比べる。

| ファイル | 件数 | 見る物 |
| --- | --- | --- |
| `signals/boot-signals` | 7 | 起動の間の PC・レジスタ・PSW・MMU・ring |
| `trigger/trigger-expr` | 268 | 式トリガー (14-6) の式の読みと評価 |
| `swtch/swtch-sswap` | 14 | `swtch` の `aretu` の前後 (14-10) |
| `setd/setd-trap` | 17 | SETD のトラップ (14-11) |
| `ksym/ksym` | 16 | カーネルの名前の表の読み |
| `v6fs/v6fs` | 32 | ディスクのファイルシステムの読み書き |
| `la-label-tooltip` | 24 | Logic Analyzer の行の名前と説明 |
| 計 | 378 | 26 秒で全部通った |

CPU そのものを見るのは `boot-signals`・`swtch`・`setd` の 38 件で、残りは画面の側の部品の試験である。
`swtch` と `setd` の試験は、14-10 と 14-11 の表の数 (止まった番地、積まれた語、1477 クロック) をそのまま期待に持っている。CPU の動きが 1 クロックでも変われば落ちる。

### lint

Verilator の lint を soft-fpga の文書のオプションで掛けると (コアの RTL の場所だけ足した)、警告が 3 つ出て、エラーで終わる。
3 つとも `CASEINCOMPLETE` (case 文に書かれていない場合がある) で、コアの端末・時計・スイッチのレジスタのファイルにある。ビルドのスクリプトは、この警告を止めるオプションを付けている。

## 見るべき値

soft-fpga の 391e29d を取り出してビルドした (2026-11-22)。「写し」は、ハーネスに `top->eval();` を 2 か所足した物。

| 見る所 | 値 | 種類 |
| --- | --- | --- |
| `test-pdp11-basic.sh` (公開の版) | `PASS=19 FAIL=0 SKIP=2`、0.3 秒 | 動かして確かめた |
| 公開の版で 18 本が止まる所 | 18 本とも PC = 000002、t = 18800 | 動かして確かめた |
| 公開の版に `br .` を渡す | 合格と出る (PC = 000002) | 動かして確かめた |
| 写しに `br .` を渡す | 5000 万クロックで時間切れ (14 秒) | 動かして確かめた |
| 写しで 18 本が止まる PC | 18 本とも SIMH と同じ | 動かして確かめた |
| `test-pdp11-diags.sh` (公開の版) | `PASS=5 FAIL=0`、0.1 秒。5 本とも PC = 000002、18800 クロック | 動かして確かめた |
| FKAAC0・FKACA0 (写し) | `END PASS`、040002 で止まる。SIMH と同じ | 動かして確かめた |
| FKABD0 (写し) | 010626 で止まる。SIMH は 013206 | 動かして確かめた。理由は確かめていない |
| FKTHB0 (写し) | 誤り 1 つ (`SR1 DID NOT READ ALL ZEROS`、74 万クロック) | 動かして確かめた。理由は確かめていない |
| ROM の試験 `sdiag` | `Hello world!` が出て合格 (2285 クロック) | 動かして確かめた |
| UNIX の筋書き 13 本 | 13 本とも合格、2 分 17 秒 | 動かして確かめた (公開ページのディスク) |
| わざと落とした筋書き | 不合格 (4262 万クロック、14 秒) | 動かして確かめた |
| 信号の試験 | 7 ファイル 378 件とも合格、26 秒 | 動かして確かめた |
| lint | `CASEINCOMPLETE` の警告 3 つ | 動かして確かめた |
| PC 用のモデルのビルド | 16 秒 (2 つ) | 動かして確かめた |
| ブラウザの画面の試験 (Playwright、6 件) | 回していない | 確かめていない |
| 18 本のレジスタの中身が SIMH と同じか | 比べていない | 確かめていない |
| 割り込みと端末の試験 (`inttest`・`ttytest`) | スクリプトは飛ばす。写しでは 60 秒で止まらなかった | 確かめていない |

## シミュレーションでの確かめ

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| 命令の試験の表 (公開の版) | 19 本のうち SIMH と同じは 1 本 (`test8`) | `13-halt-pc.sh` で `same=1 different=18` | 合った |
| 命令の試験の表 (写し) | 19 本とも SIMH と同じ | `same=19 different=0` | 合った |
| 原因 (`initial` の文が上書きする) | `top->eval();` を足すと走る | 足した写しで `br .` が時間切れになり、18 本の止まる番地が変わった | 合った |
| ブート ROM から 0 番地の HALT までの道筋 | 見ていない | 波形を追っていない | 対象外 |
| 診断の表 | 5 行 | RTL の出力と SIMH の出力を読んで比べた | 合った |
| FPU が無い | 17xxxx は全部トラップ | RTL の不正命令の判定を読んだ。14-11 で `setd` のトラップを見た | 合った (読んだ) |
| 筋書き・信号の試験・lint | 表のとおり | 同じ | 合った |
| 公開の版の試験の結果は、ビルドし直さなくても同じか | 同じ | リポジトリの手元にあったビルド済みのモデルでも、PC = 000002・t = 18800 | 合った |

## 出典

自作。試験の層の分け方は、soft-fpga の文書 [PDP-11 CPU テスト仕様書](https://github.com/tommie-jp/soft-fpga/blob/main/docs/09-PDP11/40-cpu-テスト計画.md) に沿った。結果は取り直した物で、文書の表 (どの層も合格) とは違う所がある。

- 試験の枠・筋書き・信号の試験: [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT) の `scripts/` と [`examples/09-pdp11/tests`](https://github.com/tommie-jp/soft-fpga/tree/main/examples/09-pdp11/tests)
- CPU の RTL と命令の試験 ([`tests/basic`](https://github.com/lisper/cpus-pdp11/tree/master/tests/basic))・診断の写し ([`tests/diags`](https://github.com/lisper/cpus-pdp11/tree/master/tests/diags)): Brad Parker の [cpus-pdp11](https://github.com/lisper/cpus-pdp11)。soft-fpga は手を入れた[写し](https://github.com/tommie-jp/cpus-pdp11)を使う
- 診断のプログラム: DEC の MAINDEC (PDP-11/34 用の FKAAC0・FKABD0・FKACA0・FKTHB0・FKTGC0)
- 比べた相手: [SIMH](https://github.com/simh/simh) の PDP-11 (V3.8-1、Ubuntu のパッケージ)
- `initial` の文と `eval()` の関係: [Verilator の手引き](https://veripool.org/guide/latest/)

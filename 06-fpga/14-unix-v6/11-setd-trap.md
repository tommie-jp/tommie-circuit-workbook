---
book: fpga
chapter: 14
id: 14-11
title: SETD — C のプログラムの最初の命令は無視されるトラップ
tier: 300
source: 自作 (道具とページは tommie-jp/soft-fpga、MIT。CPU の RTL は Brad Parker の cpus-pdp11 で、ライセンスの記載は無く著作権の表示だけがある。動いているのは UNIX 第 6 版で、Caldera が 2002 年に出した BSD 形式のライセンスで公開されている。RTL はこの題に写さず、UNIX のソースは数行だけ引く)
board: —
device: SIM
---

# 14-11 SETD — C のプログラムの最初の命令は無視されるトラップ

この題は実体配線図と Analog Discovery 3 とオシロの図を付けない。PC の中で動く組まない題で、組む物が無いから。

> [!NOTE]
> この題の数は、soft-fpga (391e29d) の試験用の Wasm のモデルを Node で回して取った (2026-11-22、`sim/11-setd-trap.mjs`)。
> 試験用のモデルが埋め込むディスクは、公開ページのディスクと中身が違う。カーネル `/rkunix` と `ls`・`units` は 2 つのディスクで同じ物である (`sim/10-compare-disks.mjs`)。実行ファイルを数えた 112 個は、試験用のディスクの数である。
> ブラウザの画面は今日開いていない。実物の FPGA のボードでは動かしていない。

V6 で `ls` を打つと、`ls` は最初の 1 命令でトラップを起こす。カーネルは 131 命令を使ってそれを調べ、何もせずに戻す。C で書かれたコマンドは、どれも実行のたびにこれをしている。
理由は、カーネルの `trap.c` のコメントに書いてある。

> If illegal instructions are not being caught and the offending instruction is a SETD, the trap is ignored.
> This is because C produces a SETD at the beginning of every program which will trap on CPUs without 11/45 FPU.

コメントは 3 つのことを言っている。

1. C は、どのプログラムの先頭にも SETD を置く
2. FPU (浮動小数点の演算装置) の無い CPU では、SETD はトラップになる
3. プログラムが不正命令を捕まえていなければ、カーネルはそのトラップを無視する

この章のコアには FPU が無いので、コメントの言う CPU に当たる。この題では、3 つを順に確かめる。3 の裏にあたる「捕まえているプログラム」も見る。

## SETD を置く所と、受ける所

SETD は FPU (FP11) の命令で、命令語は 170011 である。以後の演算を倍精度で行うように FP11 を切り替える。
置いているのは、C のプログラムの入口 `crt0.s` である ([`s4/crt0.s`](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/source/s4/crt0.s))。`cc` は、どのプログラムにもこの入口を先頭につなぐ。

```asm
start:
    setd
    mov  sp,r0
```

受けるのは、カーネルの `trap()` である ([`ken/trap.c`](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/sys/ken/trap.c))。

```c
    case 1+USER: /* illegal instruction */
        if(fuiword(pc-2) == SETD && u.u_signal[SIGINS] == 0)
            goto out;
        i = SIGINS;
```

`pc` は、トラップの時に CPU が積んだ戻り先で、問題の命令の次を指す。`fuiword(pc-2)` は、ユーザーの空間からその 1 語前、つまり問題の命令を読む。
それが SETD で、プロセスが不正命令のシグナル SIGINS を捕まえていなければ、`goto out` でシグナルを送る所を飛ばす。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/14-unix-v6/plantuml/11-setd-trap.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 SETD のトラップの 2 つの道 — 捕まえていなければ次の命令へ、捕まえていればハンドラへ

rectangle "ユーザー\nSETD (170011) をフェッチ" as U0 #E3F2FD
rectangle "CPU\nベクタ 010 から PC と PS を読み、\n元の PS と PC をカーネルスタックに積む" as CPU #FFF8E1
rectangle "カーネル trap()\nfuiword(pc-2) で命令を読み直す\nu.u_signal[SIGINS] を見る" as K #E6F4EA
rectangle "ls (crt0)\nrtt で SETD の次の命令へ\n1477 クロック・131 命令" as LS #E3F2FD
rectangle "カーネル psignal()・psig()\n元の PS と PC をユーザーのスタックに書き、\n戻り先を fptrap にする" as SIG #E6F4EA
rectangle "units (fcrt0)\nfptrap が SETD を処理し、\nrti で SETD の次の命令へ" as UN #E3F2FD

U0 --> CPU : 命令を解けない
CPU --> K : trap の入口
K --> LS : SIGINS が 0\n(捕まえていない)
K --> SIG : SIGINS に fptrap の番地\n(捕まえている)
SIG --> UN : rtt
@enduml
```

</details>

## 手順

### PC で数える

要る物は Node (22 以上) と [soft-fpga](https://github.com/tommie-jp/soft-fpga) の写しである。ビルドは要らない (14-10 と同じ)。

```bash
# WSL2 の bash
git clone https://github.com/tommie-jp/soft-fpga.git
node <教科書>/06-fpga/14-unix-v6/sim/11-setd-trap.mjs soft-fpga
```

スクリプトは次の順に動く。全部で 10 秒ほどかかる。

1. ディスクの `/bin`・`/usr/bin`・`/etc` にある実行ファイルを全部読み、最初の命令で分ける。V6 の実行ファイルは 16 バイトのヘッダで始まり、そのすぐ後が 0 番地の命令である
2. 0 番地で命令語 170011 をフェッチしたクロックにトリガーを掛け、`ls /usr/sys` を走らせる。発火の後も 1600 サンプル採ってから止まるので、トラップの始まりから終わりまでが ring (4-8) に入る
3. 同じトリガーのまま `cat /etc/ttys` を走らせ、発火しないことを見る
4. トリガーを 007100 番地 (`units` の中の `fptrap` の入口) に掛け直し、`units` を走らせる

### ブラウザで見る

[公開ページ](https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/)では、Trigger のプリセットに同じ 2 つがある。

1. root で入り、プリセット `V6 crt0: SETD at user 0 (trap ignored)` を選んで Set を押す。端末で `ls` を打つと、一覧が出る前に止まる
2. Logic Analyzer の行を `VA`・`Data`・`WR`・`RD`・`PC`・`Mode`・`TRAP`・`SP` にすると、下の表の読み書きが波形で追える
3. `units` の側は、プリセット `V6 units: fptrap entry (SIGINS caught)` を使う

## 読めること

### C のコマンドは SETD で始まる

`od` で `ls` の先頭を見ると、ヘッダの 8 語の次が 170011 である。

```text
# od /bin/ls
0000000 000410 010400 001050 002366 000000 000000 000000 000001
0000020 170011 010600 011046 005720 010066 000002 004767 000010
```

3 つのディレクトリの実行ファイル 112 個は、最初の命令で 3 つに分かれる。

| 最初の命令 | 個数 | 例 | 入口 |
| --- | --- | --- | --- |
| `setd` (170011) | 79 | `ls`・`sh`・`date`・`cc`・`ed` | `crt0.s` |
| `sys signal; 4; fptrap` の次に `setd` | 6 | `units`・`cdb`・`prof`・`sa`・`typo`・`ac` | `fcrt0.s` |
| そのほか | 27 | `cat`・`as`・`mkdir`・`nroff`・`db` | アセンブラで書かれたコマンド |

`cat` の最初の命令は 012605 (`mov (sp)+,r5`) で、SETD のトリガーを掛けたまま `cat /etc/ttys` を走らせても発火しない。
コメントの「every program」は、C で書かれたプログラム全部のことである。主張の 1 は合っている。

### トラップの入口

`ls /usr/sys` を走らせると、0 番地のフェッチで発火する。命令語 170011 がバスに出たクロックを T = 0 として、入口の 25 クロックを図にする。
図は 1 クロックを 1 µs (マイクロ秒) と置いた仮の目盛である。ring の記録は 1 クロックに 1 サンプルなので、図の変わり目はどれもクロックの境にある (標本化の検査は付けていない)。`SETD` は、図のために T = 0 のクロックに置いた行で、トリガーが発火するのはこの立ち上がりである (画面では `VA` と `Data` の行で読む)。カーソルの名札と重なるので、図にトリガーの印は出していない。`User` は `Mode` がユーザーの間 1 になる。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/14-unix-v6/logic/11-setd-trap.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 SETD のフェッチから 20 クロックでカーネルの最初の命令 — ベクタを 2 語読み、PS と PC を積む
device: generic
window: 30us
start: -5us
signals:
  SETD: dio0 pulse 0 1us
  RD: dio1 edges -5us=0 -4us=1 -2us=0 -1us=1 1us=0 3us=1 5us=0 7us=1 9us=0 10us=1 12us=0 19us=1 21us=0 24us=1
  WR: dio2 edges -5us=0 13us=1 15us=0 16us=1 18us=0
  TRAP: dio3 pulse 2us 1us
  User: dio4 edges -5us=0 -2us=1 6us=0
cursors: [0.5us, 20.5us]
```

</details>

| T [クロック] | 番地 | モード | 起きたこと |
| --- | --- | --- | --- |
| 0 (X1) | 000000 | ユーザー | 命令語 170011 がバスに出る (トリガー) |
| 2 | — | ユーザー | `TRAP` が 1 クロック立つ。CPU は 170011 を解けない |
| 6 | — | カーネル | `Mode` がカーネルに替わる |
| 8 | 000010 | カーネル | ベクタの 1 語め 000320 を読む。新しい PC になる |
| 11 | 000012 | カーネル | ベクタの 2 語め 000341 を読む。新しい PS になる |
| 14 | 141776 | カーネル | 元の PS 170004 をカーネルスタックに積む |
| 17 | 141774 | カーネル | 元の PC 000002 をカーネルスタックに積む |
| 20 (X2) | 000320 | カーネル | `trap` の入口の最初の命令 016766 がバスに出る |

- ベクタは 010 番地で、不正命令と予約命令のトラップが使う。主張の 2 のとおりである
- 2 語めの 000341 は、割り込みの優先度 7 の PS (000340) に 1 を足した値である。入口のアセンブラはこの下位を取り出して `trap()` に渡す。`case 1+USER` の 1 がこれに当たる
- 積まれた PC は 000002 である。SETD は 1 語の命令なので、戻り先は次の命令を指す
- T = 3 と T = 4 にも 2 番地の読みが 1 つある (図の `RD`)。次の命令を読みかけた分と見ているが、RTL では確かめていない
- T = −4 から −2 の読みは、`exec` から戻る `rtt` が PS を取り出している所である。そこで `Mode` がユーザーになり、`ls` が始まる

### SETD かを確かめて、戻る

システムコールの入口からの道筋は 14-7 と同じなので、この題で要る所だけを並べる。

| T [クロック] | 番地 | モード | 起きたこと |
| --- | --- | --- | --- |
| 248 | 021536 | カーネル | C の `trap()` に入る。それまでは入口のアセンブラがレジスタを積んでいる |
| 638 | 000000 | ユーザー | `fuiword(pc-2)` がユーザーの 0 番地から 170011 を読む |
| 713 | 022000 | カーネル | `trap()` に戻り、読んだ語を 170011 と比べる命令をフェッチ |
| 738 | 140352 | カーネル | `u.u_signal[SIGINS]` を読む。値は 000000 |
| 762 | 022734 | カーネル | `out:` の `issig()` に入る |
| 999 | 014610 | カーネル | `setpri()` に入る |
| 1467 | 000522 | カーネル | `rtt` をフェッチ |
| 1472 | 141774 | カーネル | PC 000002 を取り出す |
| 1475 | 141776 | カーネル | PS 170004 を取り出す |
| 1477 | 000002 | ユーザー | 2 番地の `mov sp,r0` (010600) のフェッチが始まる |

- T = 638 では、`Mode` が 3 クロックだけユーザーになる。`fuiword` の中身は `mfpi` という命令で、カーネルのまま、前のモードの空間を読む (14-8)。読むのは T = 0 でフェッチしたのと同じ語である
- `u.u_signal[SIGINS]` は 0 だった。`ls` は SIGINS を捕まえていないので、条件が 2 つとも成り立つ。通ったルーチンに `psignal` と `psig` は無い
- T = 14 と T = 17 で積んだ 2 語が、T = 1475 と T = 1472 でそのまま戻る。ユーザーの SP は前も後も 177754 で、ユーザーのスタックには何も積まれていない
- `ls` から見ると、SETD は何もしない命令として 1 つ進んだだけである。主張の 3 のとおりである

その間にカーネルは 131 命令を実行し、1477 クロックを使った。次の `mov sp,r0` は 8 クロックで終わる。
T = 1426 にも `Mode` が 1 クロックだけユーザーになる所がある。入口のアセンブラが、ユーザーの SP を戻す命令 (`mtpi sp`) を実行している。

### 捕まえているプログラムでは無視されない

主張の 3 には「捕まえていなければ」という条件が付いている。この条件が要る理由は、もう 1 つの入口 `fcrt0.s` にある ([`s4/fcrt0.s`](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/source/s4/fcrt0.s))。

```asm
start:
    sys  signal; 4; fptrap
    setd
```

`cc -f` で作ったプログラムは、`crt0.s` の代わりにこの入口を持つ。`fptrap` は、FP11 の命令を 1 つずつソフトウェアで実行するルーチンである。
最初の `sys signal; 4; fptrap` で SIGINS のハンドラに登録しておき、FP11 の命令がトラップになるたびに呼んでもらう。FPU の無い機械で浮動小数点を使うプログラムは、こうして動く。
この時に SETD を無視すると、`fptrap` は倍精度への切り替えを知らないまま動くことになる。だからカーネルは、SIGINS を捕まえているプロセスには SETD のトラップもそのまま届ける。

単位を換算する `units` がこの入口を使う。`fptrap` の入口 (007100 番地の `dec reenter`) で止めると、ユーザーの SP は 177760 で、先頭の 2 語は 000010 と 170004 である。
トラップの前の SP は 177764 だった。2 語を積んだのはカーネルの `psig()` で、CPU が割り込みで積むのと同じ 2 語を、ユーザーのスタックの上に作っている。
SETD のフェッチ (6 番地) を T = 0 として並べる。割り込みが間に入らなかった回の値である。

| T [クロック] | 番地 | モード | 起きたこと |
| --- | --- | --- | --- |
| 0 | 000006 | ユーザー | 命令語 170011 がバスに出る |
| 638 | 000006 | ユーザー | `fuiword(pc-2)` が 170011 を読む |
| 738 | 140352 | カーネル | `u.u_signal[SIGINS]` を読む。値は 007100 |
| 805 | 022644 | カーネル | `psignal()` に入る |
| 1372 | 023144 | カーネル | `psig()` に入る |
| 2019 | 177762 | ユーザー | 元の PS 170004 をユーザーのスタックに書く |
| 2265 | 177760 | ユーザー | 元の PC 000010 をユーザーのスタックに書く |
| 2412 | 141774 | カーネル | カーネルスタックの戻り先を 007100 に書き換える |
| 2997 | 000522 | カーネル | `rtt` をフェッチ |
| 3008 | 007100 | ユーザー | `fptrap` の `dec reenter` をフェッチ |
| 3184 | 000006 | ユーザー | `fptrap` が、戻り先の 1 語前から 170011 を読む |
| 3335 | 007502 | ユーザー | 倍精度の印を立てる `bis` をフェッチ |
| 3517 | 007636 | ユーザー | `rti` をフェッチ |
| 3527 | 000010 | ユーザー | 10 番地の `mov sp,r0` のフェッチが始まる。SP は 177764 に戻る |

- T = 738 までは `ls` の時と 1 クロックも違わない。分かれるのは `u.u_signal[SIGINS]` の値で、ここでは `fptrap` の番地 007100 が入っている
- `rtt` が取り出す PC は、T = 2412 で書き換えられた 007100 である。戻った先は SETD の次ではなく、ハンドラになった
- `fptrap` はカーネルと同じやり方で、止まった命令を自分で読む。SETD の処理は、自分の持つ状態の語に倍精度の印を立てる 1 命令である
- 最後の `rti` はユーザーモードで実行され、`psig()` が積んだ 2 語を取り出して 10 番地へ戻る
- カーネルの中が 263 命令で 3008 クロック、`fptrap` の中が 47 命令で 519 クロック。合わせて 3527 クロックで、`ls` の 2.4 倍かかる

`psig()` は、SIGINS のハンドラだけは呼んだ後も登録を消さない。`units` が実行する FP11 の命令は、どれもこの道を通る。

第 7 版の `trap.c` にも、同じコメントと同じ判定が残っている ([`trap.c`](https://github.com/dspinellis/unix-history-repo/blob/Research-V7/usr/sys/sys/trap.c))。`crt0.s` も `setd` で始まる ([`csu`](https://github.com/dspinellis/unix-history-repo/tree/Research-V7/usr/src/libc/csu))。
この作りでは、FPU のある機械でも無い機械でも、同じ `ls` がそのまま動く。代わりに、FPU の無い機械は C のコマンドを走らせるたびに 1 回、無視するだけのトラップを通る。

## 見るべき値

soft-fpga の 391e29d の試験用の Wasm のモデルを Node 24.14 で回した (2026-11-22)。番地は 8 進、T は SETD の命令語がバスに出たクロックからの数。

| 見る所 | 値 | 種類 |
| --- | --- | --- |
| `/bin`・`/usr/bin`・`/etc` の実行ファイル | 112 個。`setd` で始まる 79、`fcrt0` の 6、そのほか 27 | 動かして確かめた (試験用のディスク) |
| `/bin/ls` の 0 番地の語 | 170011 | 動かして確かめた |
| `TRAP` が立つクロック | T = 2 (1 クロック) | 動かして確かめた |
| ベクタ 010 の 2 語 | 000320 (T = 8)・000341 (T = 11) | 動かして確かめた |
| カーネルスタックに積む 2 語 | 170004 (T = 14)・000002 (T = 17) | 動かして確かめた |
| カーネルの最初の命令がバスに出る | T = 20 | 動かして確かめた |
| `fuiword` の読み直し | T = 638、値 170011 | 動かして確かめた |
| `u.u_signal[SIGINS]` (`ls`) | 000000 (T = 738) | 動かして確かめた |
| 2 番地へ戻る (`ls`) | T = 1477、カーネルで 131 命令 | 動かして確かめた |
| ユーザーの SP (`ls`) | 前も後も 177754 | 動かして確かめた |
| `cat /etc/ttys` | トリガーは発火しない | 動かして確かめた |
| `u.u_signal[SIGINS]` (`units`) | 007100 | 動かして確かめた |
| `fptrap` の入口でのユーザーのスタック | SP 177760、000010 と 170004 | 動かして確かめた |
| `fptrap` に入る・10 番地へ戻る (`units`) | T = 3008・T = 3527 (カーネル 263 命令、`fptrap` 47 命令) | 動かして確かめた |
| 割り込みが入った回の `units` | `fptrap` まで 3578〜3593 クロック (カーネル 312〜313 命令) | 動かして確かめた |
| 1 クロックの時間と、1477 クロックの秒数 | 測っていない | 確かめていない |

- ユーザーの SP の 177754 は `ls /usr/sys` と打った時の値である。引数はスタックに積まれるので、打ち方を変えるとこの値は変わる
- `units` は、打ってから SETD までの間に割り込みが入る回が多い。スクリプトは `units` の前に 5 万クロック空回しして、入らない回を取っている。空回しを 0・10 万・15 万・20 万・25 万クロックにした 5 回は、どれも割り込みが入った
- 同じ手順で 2 回回すと、出力は 1 字も変わらない

## シミュレーションでの確かめ

`sim/11-setd-trap.mjs` を soft-fpga の 391e29d に当てて回した (Node 24.14、2026-11-22)。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| 実行ファイルの数え | 79・6・27 (計 112) | 同じ | 合った |
| 入口の表の T と値 | 0・2・6・8・11・14・17・20 | 同じ (1 クロックごとの記録で確かめた) | 合った |
| 図2 の `RD`・`WR`・`TRAP`・`User` の変わり目 | 図のとおり | 1 クロックごとの記録と同じ | 合った |
| 図2 の読み値 | X1 = 0.5 µs、X2 = 20.5 µs、ΔX (Δ はデルタ) = 20 µs (仮の目盛で 20 クロック) | `check` の読み値と同じ | 合った |
| `ls` の戻りの表 | 248・638・713・738・762・999・1467・1472・1475・1477 | 同じ | 合った |
| `ls` のカーネルの命令数 | 131 | 同じ。`psignal`・`psig` は通らない | 合った |
| `units` の表 | 0〜3527 の 14 行 | 同じ | 合った |
| `fptrap` の命令数とクロック | 47 命令・519 クロック | 同じ | 合った |
| 3527 ÷ 1477 | 2.4 倍 | 2.39 | 合った (計算) |
| soft-fpga の試験 `tests/setd` | 17 件 | 17 件とも通った | 合った |
| ブラウザでの手順 (プリセット) | 手順のとおり | ブラウザが要る。プリセットの名前は soft-fpga のソースで確かめた | 対象外 |
| コアに FPU が無いこと | 17xxxx の命令は全部トラップ | RTL の不正命令の判定を読んだ。FP11 の命令を 1 つずつ試してはいない | 合った (読んだ) |

## 出典

自作。題材と観測の手順は、soft-fpga の文書 [C プログラムの最初の命令は無視される不正命令](https://github.com/tommie-jp/soft-fpga/blob/main/docs/09-PDP11/28-setd-the-trap-is-ignored.md) に沿い、数は取り直した。

- 道具・ページ・試験 (`examples/09-pdp11/tests/setd`): [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT)。公開ページは <https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/>
- CPU の RTL: Brad Parker の [cpus-pdp11](https://github.com/lisper/cpus-pdp11)
- UNIX 第 6 版のソース: [TUHS の V6 の木](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/sys/ken/trap.c) (`ken/trap.c`・`ken/sig.c`・`s4/crt0.s`・`s4/fcrt0.s`)。[Caldera の 2002 年のライセンス](https://www.tuhs.org/Archive/Caldera-license.pdf)で公開されている
- 第 7 版のソース: [dspinellis/unix-history-repo](https://github.com/dspinellis/unix-history-repo/blob/Research-V7/usr/sys/sys/trap.c) の Research-V7 の枝

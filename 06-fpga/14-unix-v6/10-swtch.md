---
book: fpga
chapter: 14
id: 14-10
title: swtch — 「You are not expected to understand this」を波形で見る
tier: 300
source: 自作 (道具とページは tommie-jp/soft-fpga、MIT。CPU の RTL は Brad Parker の cpus-pdp11 で、ライセンスの記載は無く著作権の表示だけがある。動いているのは UNIX 第 6 版で、Caldera が 2002 年に出した BSD 形式のライセンスで公開されている。RTL はこの題に写さず、UNIX のソースは数行だけ引く)
board: —
device: SIM
---

# 14-10 swtch — 「You are not expected to understand this」を波形で見る

この題は実体配線図と Analog Discovery 3 とオシロの図を付けない。PC の中で動く組まない題で、組む物が無いから。

> [!NOTE]
> この題の数は、soft-fpga (391e29d) の試験用の Wasm のモデルを Node で回して取った (2026-11-22、`sim/10-swtch-sswap.mjs`)。
> 試験用のモデルが埋め込むディスクは、公開ページのディスクと中身が違う。カーネル `/rkunix` と `cc` は 2 つのディスクで同じ物なので (`sim/10-compare-disks.mjs`)、番地は公開ページでも同じになる。
> ブラウザの画面は今日開いていない。実物の FPGA のボードでは動かしていない。

UNIX 第 6 版 (V6) のカーネルには、よく引かれるコメントが 1 つある。プロセスを切り替える関数 `swtch()` の終わりに書かれた `You are not expected to understand this.` である。
このコメントは、次の 3 つの文で紹介されることが多い。

1. この関数は前のスタックフレームを復元し、`return` が別の関数から戻る
2. PDP-11 の C コンパイラがレジスタを保存するやり方に頼っていた
3. Dennis Ritchie は後に、この作りが根本から壊れていたと書いた

この題では、本物の V6 のカーネルをコメントの下の 1 行の手前で止め、3 つの文をレジスタとスタックの値で確かめる。
確かめる途中で、この 1 行はディスクが CPU より十分に遅い時にだけ働くことも分かる。

## コードと 3 つの関数

コメントの下にあるのは次の 4 行である ([`ken/slp.c`](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/sys/ken/slp.c))。

```c
    if(rp->p_flag&SSWAP) {
        rp->p_flag =& ~SSWAP;
        aretu(u.u_ssav);
    }
```

`rp` はこれから動かすプロセスである。そのプロセスに `SSWAP` の印が付いていれば、印を消して `aretu(u.u_ssav)` を呼ぶ。
`swtch()` はこのすぐ後で `return(1)` する。

`aretu` と、その仲間の `savu`・`retu` は、アセンブラで書かれた短い関数である ([`conf/m40.s`](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/sys/conf/m40.s))。

| 関数 | すること |
| --- | --- |
| `savu(a)` | 今の SP と R5 を、`a` の指す 2 語に書く |
| `retu(p)` | KISA6 を `p` に書き換えて u 領域を切り替え、`u.u_rsav` の 2 語を SP と R5 に読む |
| `aretu(a)` | u 領域はそのままで、`a` の指す 2 語を SP と R5 に読む |

保存するのは SP と R5 の 2 つだけで、PC は保存しない。R5 は C のフレームポインタである。
u 領域は、プロセスごとのカーネルのスタックと `user` 構造体を置く 1 KB の区画で、カーネルの 140000 番地に見える (14-8)。
`u.u_rsav` はその先頭の 140000 番地、`u.u_ssav` は 140336 番地にある。番地はどれも 8 進で書く。

## なぜ 2 つめの置き場が要るのか

`SSWAP` が付く場面の 1 つは、`fork` の本体の `newproc()` でメモリが足りなかった時である。
子を置く場所が無いので、親は自分のメモリをそのままスワップの区画へ書き出す。書き出された写しが子になる。この時、次の順で事が進む。

1. `newproc` が `savu(u.u_rsav)` と `savu(u.u_ssav)` を呼ぶ。2 か所に、`newproc` のフレームの SP と R5 が入る
2. `newproc` は `xswap` を呼び、`xswap` は `swap` を呼ぶ。`swap` はディスクに書き込みを頼み、終わるまで `sleep` で待つ
3. `sleep` は `swtch` を呼ぶ。`swtch` は最初に `savu(u.u_rsav)` をするので、親の `u.u_rsav` は `swtch` のフレームの値に変わる
4. ディスクが親のメモリを読み、スワップの区画に書く

実物のディスクは遅いので、3 は 4 より先に済む。ディスクに書かれた子の `u.u_rsav` は、親が待つために積んだフレームを指している。
子がそこから動き出すと、とうに済んだ書き込みを待ってしまう。
そこで、3 で変わらない `u.u_ssav` にも同じ値を取っておき、子に `SSWAP` の印を付ける。子が初めて動く時、`swtch` は印を見て SP と R5 を `u.u_ssav` の値に替える。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/14-unix-v6/plantuml/10-swtch.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 子の u 領域のカーネルスタック — aretu は SP と R5 を、親が積んだ 4 つのフレームの下へ移す

rectangle "u.u_rsav (140000)\nSP 141576・R5 141606" as RSAV #FFF8E1
rectangle "u.u_ssav (140336)\nSP 141672・R5 141712" as SSAV #E6F4EA

rectangle "カーネルスタック (番地の小さい方が上)" {
  rectangle "swtch のフレーム  R5 141606\n戻り先 sleep+170" as F1 #FFF8E1
  rectangle "sleep のフレーム  R5 141622\n戻り先 swap+212" as F2 #FFF8E1
  rectangle "swap のフレーム  R5 141640\n戻り先 xswap+126" as F3 #FFF8E1
  rectangle "xswap のフレーム  R5 141662\n戻り先 newproc+372" as F4 #FFF8E1
  rectangle "newproc のフレーム  R5 141712\n戻り先 fork+46" as F5 #E6F4EA
  rectangle "fork のフレーム  R5 141726\n戻り先 trap1+26" as F6 #FFFFFF
}

F1 -[hidden]down-> F2
F2 -[hidden]down-> F3
F3 -[hidden]down-> F4
F4 -[hidden]down-> F5
F5 -[hidden]down-> F6
RSAV -right-> F1 : retu が読む
SSAV -right-> F5 : aretu が読む
@enduml
```

</details>

- 黄色の 4 つは、親がディスクを待つために積んだフレームである。子は `sleep` も `swap` も呼んでいないのに、メモリごと写ったので持っている
- 図の番地は、下の「読めること」で測った値

`SSWAP` を付ける所は、ほかに 2 つある。メモリを広げる `expand()` と、`exec` が共有のテキストを読み込む `xalloc()` である。
`sh`・`ls`・`cc` のような共有のテキストのコマンドは `exec` のたびに `xalloc()` の道を通る。この題で見るのは、コメントの言う形になる `newproc()` の道である。

## 手順

### PC で数える

要る物は Node (22 以上) と、[soft-fpga](https://github.com/tommie-jp/soft-fpga) の写しだけである。試験用の Wasm のモデルはリポジトリに入っているので、ビルドは要らない。

```bash
# WSL2 の bash
git clone https://github.com/tommie-jp/soft-fpga.git
node <教科書>/06-fpga/14-unix-v6/sim/10-swtch-sswap.mjs soft-fpga
```

スクリプトは次の順に動く。全部で 25 秒ほどかかる。

1. V6 を起こして root で入り、メモリが足りなくなるプログラム `swp.c` を `cat` で作って `cc` に通す。16000 バイトずつ広げたプロセスを `fork` で 8 個に増やすと、主記憶の置き場が尽きる (RTL の主記憶は 8 進で 600000 番地まで、192 KB)

   ```c
   main(){ int i; sbrk(16000); for(i=0;i<3;i++) fork(); sleep(4); }
   ```

2. RK11 の転送の前に 4096 クロックの待ちを足す (14-9 の「RK seek」と同じ設定)
3. 016000 番地で命令語 142762 をフェッチしたクロックにトリガーを掛ける。そこにあるのは `bicb $10,1(r2)` で、C の `rp->p_flag =& ~SSWAP` に当たる。`SSWAP` が付いている時しか通らない命令である
4. `a.out` を走らせ、トリガーで止める。ring (4-8) に残った 1 クロックごとの記録から、SP・R5 とバスの読み書きを並べる
5. 待ちを 0 に戻して同じ事をする
6. もう一度止めてから、トリガーを 035004 番地 (`fork+46`) に付け替え、戻った先でレジスタを読む

### ブラウザで見る

[公開ページ](https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/)でも同じ所で止められる。画面の作りは 14-1、トリガーは 14-6 を見る。

1. root で入り、上の `swp.c` を `cat >swp.c` で作って `cc swp.c` に通す。公開ページのディスクでも `cc` が通って `a.out` が走ることは、PC のモデルで確かめた
2. Logic Analyzer の「RK seek」を `4K clk (1.2 ms)` にする
3. Trigger のプリセットから `V6 swtch: SSWAP path (aretu u_ssav)` を選んで Set を押す
4. 端末で `a.out` を走らせる。止まったら Stack / Memory の欄で R5 の鎖を読む

2 と 3 は `swp.c` を作った後にする。先に掛けると、ログインや `cc` の `exec` が通る `xalloc()` の道で止まる。

## 読めること

### 止めた瞬間のスタック

止まった時、`retu` は済んでいて、SP は 141576、R5 は 141606 である。子の `u.u_rsav` の 2 語と同じ値になっている。
V6 の C は、関数の入口で `(R5)` に呼んだ側の R5 を、`2(R5)` に戻り先を置く。R5 から鎖をたどると、呼び出しの履歴が読める。

| R5 | 戻り先 | どの関数のフレームか |
| --- | --- | --- |
| 141606 | 014442 (`sleep+170`) | `swtch` |
| 141622 | 045716 (`swap+212`) | `sleep` |
| 141640 | 020510 (`xswap+126`) | `swap` |
| 141662 | 016420 (`newproc+372`) | `xswap` |
| 141712 | 035004 (`fork+46`) | `newproc` |
| 141726 | 022534 (`trap1+26`) | `fork` |

動いているのは生まれたばかりの子で、ディスクは待っていない。それでも上の 4 行がある。前の節の 3 と 4 の順が、スタックにそのまま残っている。
このまま `return` すれば、戻り先は `sleep+170` になる。

### aretu の前後

016000 番地のフェッチを T = 0 として、クロックで並べる。

| T [クロック] | 番地 | 起きたこと | SP | R5 |
| --- | --- | --- | --- | --- |
| 0 | 016000 | `bicb $10,1(r2)` をフェッチ (トリガー) | 141576 | 141606 |
| 30 | 141576 | 引数 140336 (`u.u_ssav` の番地) をスタックに書く | 141576 | 141606 |
| 33 | 016012 | `jsr pc,*$_aretu` をフェッチ | 141576 | 141606 |
| 41 | 141574 | 戻り先 016016 を積む | 141574 | 141606 |
| 98 | 140336 | `u.u_ssav` の 1 語め 141672 を読む | **141672** | 141606 |
| 109 | 140340 | 2 語め 141712 を読む | 141672 | **141712** |
| 141 | 016016 | `swtch` に戻り、`mov $1,r0` をフェッチ | 141672 | 141712 |

- 2 語を読むだけで、SP は 141576 から 141672 へ、R5 は 141606 から 141712 へ移る
- `aretu` は `jmp (r1)` で `swtch` の続きへ戻るので、PC は `swtch` の中のままである。関数は同じで、フレームだけが `newproc` の物に替わった
- T = 141 の R5 から鎖をたどると、`fork+46`・`trap1+26`・`trap+560` と続く。親が積んだ 4 つのフレームは履歴から消えている

### return(1) が fork へ戻る

`return(1)` は `jmp cret` になる。`cret` は、V6 の C のどの関数も出口で使う共通の後始末で、レジスタも戻り先も R5 を基準に取り出す。

| T [クロック] | 読む番地 | 読んだ値 | 入る先 |
| --- | --- | --- | --- |
| 175 | 141710 | 063154 | R4 |
| 186 | 141706 | 063230 | R3 |
| 197 | 141704 | 057722 | R2 |
| 216 | 141712 | 141726 | R5 (`fork` のフレーム) |
| 227 | 141714 | 035004 | PC (`fork+46`) |

T = 231 で、CPU は 035004 番地の `tst r0` をフェッチする。`fork` の中で `newproc()` を呼んだすぐ後の命令で、R0 は 1 である。
`swtch` を呼んだのは `fork` ではないのに、`swtch` の `return(1)` は、`newproc` が `fork` に 1 を返した形になった。1 つめの文のとおりである。
親の側は、`newproc` の終わりの `return(0)` で同じ番地へ戻る。`fork` は R0 が 1 なら子、0 なら親として先へ進む。

この戻り方が通るのは、V6 の C コンパイラがどの関数にも同じ形のフレームを作るからである。
どの関数も入口で同じ `csv` を呼び、R4・R3・R2 を R5 のすぐ下に同じ順で積む。出口は同じ `cret` で、R5 だけを頼りに 3 つのレジスタと戻り先を取り出す。
だから、R5 を別の関数のフレームに向けてから `return` すれば、その関数の `return` として通用する。2 つめの文が言うのはこの決まりである。

### ディスクが速いと、何も起きない

転送の前の待ちを 0 に戻して同じ事をすると、`aretu` の前後で値が変わらない。

| 転送の前の待ち | `u.u_rsav` | `u.u_ssav` | `aretu` の前 (SP・R5) | `aretu` の後 (SP・R5) |
| --- | --- | --- | --- | --- |
| 4096 クロック | 141576・141606 | 141672・141712 | 141576・141606 | 141672・141712 |
| 0 | 141672・141712 | 141672・141712 | 141672・141712 | 141672・141712 |

待ちが 0 の時、このモデルの RK11 は、書き込みを頼まれるとすぐに転送を始める。
`u.u_rsav` は u 領域の先頭の 2 語なので、親の `swtch` が書き換える前にディスクへ出てしまう。前の節の 3 と 4 の順が入れ替わり、2 つの置き場が同じ値になる。
それでも戻る先は `fork+46` で、R0 は 1 である。`aretu(u.u_ssav)` は呼ばれるが、何も変えない。

実物の RK05 は、ヘッドの移動と円盤の回転の待ちを合わせて平均 70 ms ほどかかる (14-9)。
モデルの 4096 クロックは、画面の表示では 1.2 ms に当たる。それだけの待ちで順が実物と同じになり、この 1 行が働く。
`aretu(u.u_ssav)` は、ディスクが CPU よりずっと遅いことを前提にした 1 行である。

### Ritchie が後に書いたこと

Dennis Ritchie は、後年のページ [Odd Comments and Strange Doings in Unix](https://9p.io/who/dmr/odd.html) でこのコメントを取り上げている。
コメントは「これは試験に出ません」(This won't be on the exam) のつもりで書いた、と Ritchie は言う。
続けて、`savu` と `retu` でプロセスを入れ替える仕組みは根本から壊れていた (fundamentally broken) と書いている。
前のスタックフレームに切り替え、状態を保存したのとは別の関数で戻りのコードを実行する作りだったからである。
PDP-11 のコンパイラでは、戻りのコードがどの関数でも同じだったので動いた。Interdata のコンパイラでは、保存するレジスタによって戻りのコードが変わった。
Ritchie と Steve Johnson が初めて別の機種へ移した時、この部分は「試験に出た」。2 人は 1 週間ほど悩んだ末に、仕組みを作り直した。3 つめの文はこの話である。

上の表でも、`swtch` の `cret` は `newproc` のフレームを片付けている。関数ごとにフレームの形が違うコンパイラでは、R4・R3・R2 の置き場も戻り先の位置も合わない。

第 7 版では、3 つの関数が `save` と `resume` に替わった ([`m40.s`](https://github.com/dspinellis/unix-history-repo/blob/Research-V7/usr/sys/40/m40.s))。`setjmp` と `longjmp` と同じ形で、別の関数の `return` には頼らない。あのコメントも無くなった。
`u_ssav` と `SSWAP` は第 7 版にも残っている。`swtch` は終わりに `resume(p->p_addr, n? u.u_ssav: u.u_rsav)` を呼ぶ ([`slp.c`](https://github.com/dspinellis/unix-history-repo/blob/Research-V7/usr/sys/sys/slp.c))。
作り直したのはフレームの切り替え方で、置き場を 2 つ持つ作りは残った。

## 見るべき値

soft-fpga の 391e29d の試験用の Wasm のモデルを Node 24.14 で回した (2026-11-22)。番地は 8 進、T は 016000 番地のフェッチからのクロック数。

| 見る所 | 値 | 種類 |
| --- | --- | --- |
| `swtch` の入口 015562 の語 | 004567 (`jsr r5,csv`) | 動かして確かめた |
| 止めた時の SP・R5 (待ち 4096) | 141576・141606 (`u.u_rsav` と同じ) | 動かして確かめた |
| 止めた時の R5 の鎖 | `sleep`・`swap`・`xswap`・`newproc`・`fork`・`trap1` | 動かして確かめた |
| `u.u_ssav` の 2 語 | 141672・141712 | 動かして確かめた |
| SP が替わるクロック | T = 98 の読みの後 (141576 → 141672) | 動かして確かめた |
| R5 が替わるクロック | T = 109 の読みの後 (141606 → 141712) | 動かして確かめた |
| `swtch` に戻るクロック | T = 141 (016016 番地のフェッチ) | 動かして確かめた |
| `cret` が読む 5 語 | 063154・063230・057722・141726・035004 | 動かして確かめた |
| `fork+46` のフェッチ | T = 231、R0 = 1、SP 141716、R5 141726 | 動かして確かめた |
| 待ち 0 の時の `aretu` の前後 | SP・R5 とも変わらない (141672・141712) | 動かして確かめた |
| `fork+46` のトリガーで止めた時 | R0 = 1、SP 141716、R5 141726 | 動かして確かめた |
| 公開ページのディスクで `cc swp.c` と `a.out` | 通る。`a.out` は 568 バイト | PC のモデルで確かめた |
| 4096 クロックの待ちの時間 | 1.2 ms | 画面の表示の値。確かめていない |
| 待ち 0 の時、親の `swtch` が `u.u_rsav` を書き換えるまでのクロック | 測っていない | 確かめていない |

- 同じ手順で 2 回回すと、出力は 1 字も変わらない。KISA6 (u 領域の場所) の値は、ディスクの中身が違えば変わる
- T = 0 から T = 231 の間に割り込みは入らなかった。`aretu` は終わりに割り込みの禁止を解くので、時計の割り込み (14-9) がここに入る回もあり得る。その時は T = 141 より後の数が延びる
- 待ち 0 の回は、T の数が 4096 の回より 18〜27 クロック大きい (`swtch` に戻るのが T = 159、`fork+46` のフェッチが T = 258)。バスの読み書きの間が延びている所があるが、理由は確かめていない

## シミュレーションでの確かめ

`sim/10-swtch-sswap.mjs` を soft-fpga の 391e29d に当てて回した (Node 24.14、2026-11-22)。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| 止めた時の SP・R5 と `u.u_rsav` | 141576・141606 | 同じ | 合った |
| R5 の鎖の 6 段 | 表のとおり | 同じ | 合った |
| `aretu` の前後の表の T | 0・30・33・41・98・109・141 | 同じ | 合った |
| `cret` の表の T と値 | 175・186・197・216・227 | 同じ | 合った |
| 戻り先 | `fork+46` (035004)、R0 = 1 | 同じ | 合った |
| 待ち 0 の回 | `u.u_rsav` = `u.u_ssav`、前後で変わらない | 同じ | 合った |
| `fork+46` のトリガー | SP = `u.u_ssav` の R5 + 4 (141716)、R5 = その番地の中身 (141726) | 同じ | 合った |
| soft-fpga の試験 `tests/swtch` | 14 件 | 14 件とも通った | 合った |
| カーネルと `cc` が 2 つのディスクで同じ | 同じ | `/rkunix`・`/bin/cc`・`/lib/c0` の md5 が一致 | 合った |
| ブラウザでの手順 (プリセット・Stack / Memory の欄) | 手順のとおり | ブラウザが要る。プリセットの名前は soft-fpga のソースで確かめた | 対象外 |
| Ritchie のページと第 7 版のソース | 本文のとおり | ページと `slp.c`・`m40.s` を読んで確かめた | 合った (読んだ) |

## 出典

自作。題材と観測の手順は、soft-fpga の文書 [「You are not expected to understand this」を Logic Analyzer で見る](https://github.com/tommie-jp/soft-fpga/blob/main/docs/09-PDP11/27-swtch-You-are-not-expected-to-understand-this.md) に沿い、数は取り直した。

- 道具・ページ・試験 (`examples/09-pdp11/tests/swtch`): [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT)。公開ページは <https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/>
- CPU の RTL: Brad Parker の [cpus-pdp11](https://github.com/lisper/cpus-pdp11)。soft-fpga は、RK11 に待ちを足すなどの手を入れた[写し](https://github.com/tommie-jp/cpus-pdp11)を使う
- UNIX 第 6 版のソース: [TUHS の V6 の木](https://www.tuhs.org/cgi-bin/utree.pl?file=V6/usr/sys/ken/slp.c) (`ken/slp.c`・`conf/m40.s`)。[Caldera の 2002 年のライセンス](https://www.tuhs.org/Archive/Caldera-license.pdf)で公開されている
- Ritchie の説明: [Odd Comments and Strange Doings in Unix](https://9p.io/who/dmr/odd.html)
- 第 7 版のソース: [dspinellis/unix-history-repo](https://github.com/dspinellis/unix-history-repo/blob/Research-V7/usr/sys/sys/slp.c) の Research-V7 の枝

---
book: fpga
chapter: 3
id: 3-12
title: 同じ時刻の中の順番とレース
tier: 200
source: 自作
board: —
device: SIM
---

# 3-12 同じ時刻の中の順番とレース

実物のフリップフロップは、クロックの立ち上がりで **一斉に** 入力を取り込む。
シミュレータは 1 台の CPU で動くので、同じ時刻に起きることも、実際には 1 つずつ順に計算する。
その順番によって答えが変わる書き方をすると、シミュレータや版を替えただけで結果が変わる。これを **レース** (競合) と呼ぶ。

この題では、2 段のシフトレジスタを `=` と `<=` で書いたものと、テストベンチが立ち上がりと同じ時刻に入力を変えるものを、
Icarus Verilog と Verilator で動かし、答えが割れる所を見る。

この題は組まない題で、実体配線図と Analog Discovery 3 は付けない。PC の中だけで動かす (`device: SIM`)。

## 説明

- `always @(posedge clk)` が 2 つあると、同じ立ち上がりで 2 つとも動く。**どちらが先に動くかは、規格 (IEEE 1800) が決めていない**
- `=` (ブロッキング代入) は、その場で値を書き換える。先に動いた `always` が書いた新しい値を、後の `always` が読んでしまうことがある
- `<=` (ノンブロッキング代入) は、右辺をその場で読み、書き込みは同じ時刻の計算が一通り終わってから行う。
  全部の `always` が古い値を読むので、順番に関わらず実物の「一斉に取り込む」と同じ答えになる (2-2)
- テストベンチと回路の間にも同じことが起きる。テストベンチが立ち上がりと同じ時刻に入力を `=` で変えると、
  回路が古い値と新しい値のどちらを読むかは決まらない
- 決まり: **順序回路は `<=`、組み合わせ回路は `=`。テストベンチは、立ち上がりから離れた時刻 (立ち下がりや `#1` のあと) に入力を変える**

## 論理図

図 1 は、テストベンチ `tb_race` が並べた 3 つのシフトレジスタだ。どれも `d → q1 → q2` の 2 段で、書き方だけが違う。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/03-simulation/plantuml/12-race.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 同じ d を 3 つの 2 段シフトレジスタに入れる。書き方だけが違う

rectangle "テストベンチ\ntb_race\n(d を変える時刻を選べる)" as TB #FFF8E1
rectangle "shift_blk\n= で q1 → q2 の順" as BLK #E6F4EA
rectangle "shift_blk_rev\n= で q2 → q1 の順" as REV #E6F4EA
rectangle "shift_nb\n<= で書く" as NB #E6F4EA
rectangle "$display\n立ち上がりの 1 ns あと" as OUT

TB --> BLK : clk, d
TB --> REV : clk, d
TB --> NB : clk, d
BLK --> OUT : q1, q2
REV --> OUT : q1, q2
NB --> OUT : q1, q2
@enduml
```

</details>

## Verilog

全体は `sim/12-race.v`。3 つの違う所だけを並べる。

```verilog
// shift_blk: = で書いた。always の順は q1 が先
always @(posedge clk) q1 = d;
always @(posedge clk) q2 = q1;

// shift_blk_rev: 同じ 2 行を、順だけ入れ替えた
always @(posedge clk) q2 = q1;
always @(posedge clk) q1 = d;

// shift_nb: <= で書いた
always @(posedge clk) q1 <= d;
always @(posedge clk) q2 <= q1;
```

Verilator の lint (`-Wall`) は、`=` の 2 つに `BLKSEQ` (順序回路の中のブロッキング代入) を 2 か所ずつ出し、`shift_nb` には何も出さなかった。
lint はこの書き方を見つけられる。

## テストベンチ

全体は `sim/12-race-tb.v`。`d` に 1, 0, 0, 1, 0, 1, 1, 0 を順に入れる。`d` を変える時刻を、走らせるときの引数で 3 通りに選べる。

```verilog
// tb_race.v (抜き出し)
for (i = 0; i < 8; i = i + 1) begin
    if (tbnb) begin
        @(posedge clk) d <= pat[i];     // +tbnb  : 立ち上がりで <=
    end else if (tbrace) begin
        @(posedge clk) d = pat[i];      // +tbrace: 立ち上がりで = (レース)
    end else begin
        @(negedge clk) d = pat[i];      // 引数なし: 立ち下がりで = (安全)
    end
end

always @(posedge clk) begin             // 立ち上がりの 1 ns あとに表示する
    #1;
    $display("%2d ns d=%b  blk q1q2=%b%b  rev q1q2=%b%b  nb q1q2=%b%b",
             $time, d, a1, a2, b1, b2, c1, c2);
end
```

クロックは 10 ns 周期で、5 ns・15 ns・25 ns … に立ち上がる。表示は 6 ns・16 ns … で、立ち上がりの計算が全部終わったあとの値だ。

## 動かす

```bash
# WSL2 の bash
iverilog -g2012 -Wall -o a.vvp 12-race.v tb_race.v
vvp -n a.vvp ; vvp -n a.vvp +tbrace ; vvp -n a.vvp +tbnb
verilator --binary --timing -Wno-fatal --top-module tb_race 12-race.v tb_race.v
./obj_dir/Vtb_race ; ./obj_dir/Vtb_race +tbrace ; ./obj_dir/Vtb_race +tbnb
```

### 回路の中のレース (引数なし)

`d` は立ち下がりで変えるので、テストベンチの側にレースは無い。Icarus Verilog 12.0 の出力の前半は次のとおり。

```text
 6 ns d=0  blk q1q2=0x  rev q1q2=00  nb q1q2=0x
16 ns d=1  blk q1q2=11  rev q1q2=10  nb q1q2=10
26 ns d=0  blk q1q2=01  rev q1q2=00  nb q1q2=01
36 ns d=0  blk q1q2=00  rev q1q2=00  nb q1q2=00
46 ns d=1  blk q1q2=10  rev q1q2=11  nb q1q2=10
```

- `nb` は正しい 2 段だ。16 ns で q1 が 1 になり、q2 は 1 つ前の q1 (0) を持つ。26 ns に q2 が 1 になる
- `blk` は 16 ns に `11` になった。q2 が **同じ立ち上がりで書かれたばかりの q1** を読み、2 段が 1 段に潰れた
- 順を入れ替えた `rev` は 16 ns では正しいが、26 ns・46 ns で潰れた (`00`・`11`)。
  **行の順を入れ替えても直らない**。Icarus の中の順番は、立ち上がりごとに変わった
- 6 ns から 86 ns までの 9 回で、`nb` と違ったのは `blk` が 2 回 (16・56 ns)、`rev` が 4 回 (26・46・66・86 ns)

Verilator 5.042 では、3 つとも 9 回全部が `nb` と同じ (正しい 2 段) になった。Verilator は `=` の読み書きの順を自分で並べ替える。
**同じ Verilog が、Icarus では間違い、Verilator では正しく動く**。片方のシミュレータでしか試さないと、どちらかで見落とす。

### テストベンチと回路の間のレース

`+tbrace` (立ち上がりで `=`) と `+tbnb` (立ち上がりで `<=`) で、正しい `nb` の q1 が、その立ち上がりで変えた新しい `d` を読んだかを数えた。

| d を変える所 | Icarus Verilog 12.0 | Verilator 5.042 |
| --- | --- | --- |
| 立ち下がりで `=` (引数なし) | 前の立ち下がりの d を読む (9 回とも) | 同じ |
| 立ち上がりで `=` (`+tbrace`) | 新しい d と古い d が混ざる。q1 は 1,1,0,0,0,0,1,1,0 (新しい d は 1,0,0,1,0,1,1,0,0) | 9 回とも新しい d |
| 立ち上がりで `<=` (`+tbnb`) | 9 回とも古い d (引数なしと同じ q1q2) | 9 回とも新しい d |

- `+tbrace` の Icarus は、同じ回路・同じテストベンチなのに、立ち上がりごとに古い値と新しい値を読み分けた。これがテストベンチのレースだ
- `<=` で変えると、規格の順番 (ノンブロッキングの書き込みは、その時刻の計算が一通り終わってから) どおりなら、回路は古い d を読む。
  Icarus はそうなった。Verilator 5.042 は新しい d を読んだ。**立ち上がりの時刻に入力を変える限り、道具で答えが割れる**
- 立ち下がりで変える書き方だけが、両方で同じ答えになった。3-8 の `#1` も同じ考えだ

## 計器の設定

組まない題なので、計器は使わない。引数なし (立ち下がりで `d` を変える) で Icarus を走らせた VCD から、15 ns 〜 85 ns を
ロジックアナライザの画面と同じ形の図 2 に描く。実機で測った波形ではない。15 ns より前は q2 が X なので省いた。
カーソル X1 (16 ns) は `blk` が潰れた所、X2 (26 ns) は `rev` が潰れた所に置いた。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/03-simulation/logic/12-race.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 = のシフトレジスタは Icarus で潰れる (blk 16 ns・rev 26 ns)
device: generic
start: 15ns
window: 70ns
axis: ns
signals:
  clk: edges 15ns=1 20ns=0 25ns=1 30ns=0 35ns=1 40ns=0 45ns=1 50ns=0 55ns=1 60ns=0 65ns=1 70ns=0 75ns=1 80ns=0 85ns=1
  d: edges 15ns=1 20ns=0 40ns=1 50ns=0 60ns=1 80ns=0
  blk_q1: edges 15ns=1 25ns=0 45ns=1 55ns=0 65ns=1 85ns=0
  blk_q2: edges 15ns=1 35ns=0 75ns=1
  rev_q1: edges 15ns=1 25ns=0 45ns=1 55ns=0 65ns=1 85ns=0
  rev_q2: edges 15ns=0 45ns=1 85ns=0
  nb_q1: edges 15ns=1 25ns=0 45ns=1 55ns=0 65ns=1 85ns=0
  nb_q2: edges 15ns=0 25ns=1 35ns=0 55ns=1 65ns=0 75ns=1
cursors: [16ns, 26ns]
```

</details>

## 見るべき値

| 見る所 | d | blk q1q2 | rev q1q2 | nb q1q2 (正しい) |
| --- | --- | --- | --- | --- |
| 16 ns (X1) | 1 | **11** | 10 | 10 |
| 26 ns (X2) | 0 | 01 | **00** | 01 |
| 46 ns | 1 | 10 | **11** | 10 |
| 56 ns | 0 | **00** | 01 | 01 |

- 太字が、正しい `nb` と違う所。どちらも q2 が q1 と同じ値になっている (2 段が 1 段に潰れた)
- Verilator では 4 行とも `nb` の列と同じになった

## シミュレーションでの確かめ

Icarus Verilog 12.0 と Verilator 5.042 で、`sim/12-race.v` と `sim/12-race-tb.v` を、引数なし・`+tbrace`・`+tbnb` の 3 通りずつ走らせ直した。
図 2 は Icarus の引数なしの回に `+vcd` を付けて書いた VCD から読んだ。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint | `shift_blk`・`shift_blk_rev` に `BLKSEQ` が 2 つずつ、`shift_nb` は無し | 同じ | 合った |
| Icarus・引数なし | `blk` は 16・56 ns、`rev` は 26・46・66・86 ns で `nb` と違う | 同じ | 合った |
| Verilator・引数なし | 3 つとも 9 回 `nb` と同じ | 同じ | 合った |
| Icarus・`+tbrace` の nb q1 | 1,1,0,0,0,0,1,1,0 | 同じ | 合った |
| Icarus・`+tbnb` | 引数なしと同じ q1q2 (表示の d だけが違う) | 同じ | 合った |
| Verilator・`+tbrace`・`+tbnb` | nb q1 が 1,0,0,1,0,1,1,0,0 (新しい d) | 同じ (2 つの出力は同じ) | 合った |
| 図 2 | VCD の変化の時刻 | 一致 (`check` のカーソルの読みも表と一致) | 合った |

## 出典

自作。同じ時刻の中の順番 (能動の処理とノンブロッキングの書き込みの順) は IEEE 1800-2017 の 4 章 (スケジューリング) による。

参考: [Icarus Verilog のドキュメント](https://steveicarus.github.io/iverilog/)、[Verilator のマニュアル](https://www.verilator.org/guide/latest/)

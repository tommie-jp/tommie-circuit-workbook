---
book: fpga
chapter: 2
id: 2-18
title: 初期値 — initial とリセットの違い
tier: 200
source: 自作
board: —
device: SIM
hwtest: 2026-12-17
---

# 2-18 初期値 — initial とリセットの違い

2-1 で見たとおり、フリップフロップは何もしなければ最初の値が決まっていない。最初の値を決める方法は 2 つある。

- **初期値** (`initial r = 4'd5;`): FPGA に回路を書き込んだ直後の値を決める。FPGA の多くは、書き込みのときに各フリップフロップの値も一緒に入れられるので、合成できる。ただし効くのは**書き込みの 1 回だけ**で、動いている途中に戻すことはできない。ASIC (専用の LSI) やディスクリートの 74HC では合成できない
- **リセット** (`if (rst) r <= 4'd5;`、2-3): `rst` を 1 にすれば、**いつでも何度でも**戻せる。そのかわり、`rst` を作る回路か外のボタンが要る

もう 1 つの違いはシミュレータの側にある。何も決めないフリップフロップの最初の値を、シミュレータがどう扱うかが道具ごとに違う。
Icarus Verilog (4 値) は `x` (わからない) にし、Verilator (2 値) は既定で 0 にする。0 から始まって動いたように見えても、実物で同じとは限らない。

この題では、最初の値の決め方だけが違う 3 つのカウンタを並べて、3 つのシミュレータの設定で回し、合成した結果も見る。
最後に、初期値でリセットを作る形 (パワーオンリセット) を書く。

組まない題なので、実体配線図と Analog Discovery 3 は入れない。

## 論理図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/02-sequential/plantuml/18-initial-reset.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 3 つのカウンタは +1 を数えるだけ。最初の値は、ctr_init が書き込みのときの初期値、ctr_rst が rst で決める

rectangle "clk" as CLK
rectangle "ctr_none\n(決めない)" as N #FCE8E6
rectangle "ctr_init\n(初期値 5。書き込みのときだけ)" as I #FFF8E1
rectangle "por\n(初期値 0 から 8 まで数える)" as P #FFF8E1
rectangle "rst_ext\n(外から、途中で 1 回)" as X
rectangle "OR" as OR #E6F4EA
rectangle "ctr_rst\n(rst が 1 なら 5)" as R #FFF8E1

CLK --> N
CLK --> I
CLK --> P
CLK --> R
P --> OR : rst_por (最初の 8 クロック)
X --> OR
OR --> R : rst
@enduml
```

</details>

## Verilog

```verilog
// 何も決めない
module ctr_none (
    input        clk,
    output [3:0] q
);
    reg [3:0] r;
    assign q = r;
    always @(posedge clk)
        r <= r + 4'd1;
endmodule

// 初期値だけ (FPGA に書き込んだ直後の値)
module ctr_init (
    input        clk,
    output [3:0] q
);
    reg [3:0] r;
    initial r = 4'd5;            // FPGA では書き込んだ直後の値になる
    assign q = r;
    always @(posedge clk)
        r <= r + 4'd1;
endmodule

// 同期リセット (2-3)。rst が 1 の立ち上がりで、いつでも 5 に戻る
module ctr_rst (
    input        clk,
    input        rst,
    output [3:0] q
);
    reg [3:0] r;
    assign q = r;
    always @(posedge clk)
        if (rst) r <= 4'd5;
        else     r <= r + 4'd1;
endmodule
```

- `initial` はテストベンチで刺激を書くのにも使う (2-1 の `initial begin … end`)。回路の中に書いた `initial r = 定数;` は、FPGA の合成では初期値として読まれる。`#` の遅れや `$display` を含む `initial` は合成されない
- `reg [3:0] r = 4'd5;` と宣言に書いても同じ意味だが、Verilator の `-Wall` は `PROCASSINIT` (宣言の初期値と always の代入が同じ変数) の警告を出す。この冊では `initial` の文に分けて書く

初期値でリセットを作る形 (パワーオンリセット)。

```verilog
// 書き込んだ直後から 8 クロックのあいだ rst を 1 にする
module por (
    input  clk,
    output rst
);
    reg [3:0] n;
    initial n = 4'd0;
    assign rst = ~n[3];
    always @(posedge clk)
        if (!n[3]) n <= n + 4'd1;
endmodule
```

`n` だけを初期値で決め、残りの回路はふつうのリセットで書く。リセットのボタンが無いボードでも、書き込んだ直後に必ず 1 回リセットが掛かる。
12-4 の時計はこの形で始まる。外から来るボタンのリセットを足すなら、`rst_por` と OR にする (9-11 でクロックに合わせる)。

## 動かす

テストベンチ (`sim/18-initial-reset-tb.v`) は、3 つのカウンタと `por` を同じ `clk` で回す。`ctr_rst` の `rst` は `rst_por | rst_ext` で、`rst_ext` は 122〜128 µs (マイクロ秒) に 1 回だけ 1 にする (125 µs の立ち上がりに掛かる)。
立ち上がりの 1 µs 後ごとに 3 つの値を出す。同じテストベンチを 3 通りに回した。

```bash
# WSL2 の bash
# 1. Icarus Verilog (4 値。決まらない値は x)
iverilog -g2012 -o a.out initial_reset.v tb_initial_reset.v && vvp a.out
# 2. Verilator の既定 (2 値。決まらない値は 0)
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_initial_reset initial_reset.v tb_initial_reset.v
./obj_dir/Vtb_initial_reset
# 3. Verilator で、決まらない値を乱数にする (種を 1・2・3 と変えて 3 回)
verilator --x-initial unique --timescale 1us/1ns --binary --timing --top-module tb_initial_reset initial_reset.v tb_initial_reset.v
./obj_dir/Vtb_initial_reset +verilator+rand+reset+2 +verilator+seed+1
```

lint (`--lint-only -Wall`、モジュールごと) は 4 つとも警告 0 件だった。4 つのモジュールを 1 つのファイルに置いたので、頭に `/* verilator lint_off DECLFILENAME */` を書いた。
出力の頭 (1 µs、最初の立ち上がりの前) と、外からのリセットの前後を抜き出す。

```text
1. Icarus Verilog
t=1 none=xxxx init=0101 rst=xxxx (start)
t=6 none=xxxx init=0110 rst=0101 (rst_por=1 rst_ext=0)
t=116 none=xxxx init=0001 rst=1001 (rst_por=0 rst_ext=0)
t=126 none=xxxx init=0010 rst=0101 (rst_por=0 rst_ext=1)
2. Verilator の既定
t=1000 none=0000 init=0101 rst=0000 (start)
t=6000 none=0001 init=0110 rst=0101 (rst_por=1 rst_ext=0)
t=116000 none=1100 init=0001 rst=1001 (rst_por=0 rst_ext=0)
t=126000 none=1101 init=0010 rst=0101 (rst_por=0 rst_ext=1)
3. Verilator、乱数 (種 1・2・3 の最初の行)
t=1000 none=1000 init=0101 rst=0011 (start)
t=1000 none=1011 init=0101 rst=0000 (start)
t=1000 none=1010 init=0101 rst=0001 (start)
```

## シミュレーションの波形

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/02-sequential/logic/18-initial-reset.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 INIT は 5 から数え、RST は 125 us の外のリセットで 5 に戻る
device: generic
time: 16us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0 105us=1 110us=0 115us=1 120us=0 125us=1 130us=0 135us=1 140us=0 145us=1 150us=0 155us=1 160us=0
  RST_POR: edges 0s=1 75us=0
  RST_EXT: edges 0s=0 122us=1 128us=0
  I0: edges 0s=1 5us=0 15us=1 25us=0 35us=1 45us=0 55us=1 65us=0 75us=1 85us=0 95us=1 105us=0 115us=1 125us=0 135us=1 145us=0 155us=1
  I1: edges 0s=0 5us=1 25us=0 45us=1 65us=0 85us=1 105us=0 125us=1 145us=0
  I2: edges 0s=1 25us=0 65us=1 105us=0 145us=1
  I3: edges 0s=0 25us=1 105us=0
  R0: edges 0s=0 5us=1 85us=0 95us=1 105us=0 115us=1 135us=0 145us=1 155us=0
  R1: edges 0s=0 85us=1 105us=0 135us=1 155us=0
  R2: edges 0s=0 5us=1 105us=0 125us=1 155us=0
  R3: edges 0s=0 105us=1 125us=0 155us=1
buses:
  Init: I3..I0 dec
  Rst: R3..R0 dec
cursors: [2us, 130us]
```

</details>

Verilator の既定の設定で書き出した波形である。`ctr_none` は描いていない (シミュレータの設定で値が変わるため。上の出力を見る)。

## 見るべき値 (シミュレーションを実行して得た値)

| カウンタ | 最初の立ち上がりの前 (Icarus / Verilator 既定 / 乱数) | 125 µs の外からのリセットの後 |
| --- | --- | --- |
| `ctr_none` | `x` / 0 / 種で変わる (8・11・10) | 数え続ける (`x` のまま / 13) |
| `ctr_init` | 3 つとも 5 | 戻らない (2) |
| `ctr_rst` | `x` / 0 / 種で変わる (3・0・1)。5 µs の立ち上がりで 3 つとも 5 | 5 に戻る |

- カーソル X1 = 2 µs で Init = 5・Rst = 0、X2 = 130 µs で Init = 2・Rst = 5。`ctr_init` は 125 µs の `rst_ext` に関係なく数え続け、`ctr_rst` だけが 5 に戻った
- `ctr_rst` は `rst_por` が 1 の 75 µs まで 5 に止まり、85 µs から 6・7・8 と数える。`por` は 5〜75 µs の 8 回の立ち上がりで `n` を 8 にし、`rst_por` を 0 にした
- `ctr_none` は、Icarus Verilog では最後まで `x` だった。`x + 1` も `x` だからである。Verilator の既定では 0 から数えて普通に動いて見え、乱数にすると始まりの値が種ごとに変わった。3 番目の設定で回すと、最初の値に頼った書き間違いが見つかる (3-11)
- Icarus Verilog の `ctr_init` は `x` にならなかった。4 値のシミュレータでも `initial` の値はそのまま入る

### 合成の結果 (Yosys 0.70+16 の `synth_gowin`)

| モジュール | フリップフロップ | 見たこと |
| --- | --- | --- |
| `ctr_none` | `DFF` 4 個 | |
| `ctr_init` | `DFF` 2 個 (ビット 1・3)、`DFFS` 2 個 (ビット 0・2) | 初期値が 1 のビットだけ `DFFS` になり、その `SET` は `GND` につながった |
| `ctr_rst` | `DFFR` 2 個、`DFFS` 2 個 | `RESET` と `SET` に `rst` がつながった (5 = 0101 の 0 のビットが R、1 のビットが S) |
| `por` | `DFFE` 3 個、`DFF` 1 個 | |

`ctr_init` の `DFFS` は、セットの働きを使っていない (`SET` が `GND`)。初期値の 1 を、フリップフロップの種類で表したと読める。Gowin のプリミティブの資料では確かめていないので、ここは見たことだけを書く。
実物の Tang Nano 9K で、書き込んだ直後に 5 から始まるかは確かめていない (配置配線と書き込みの道具がこの環境に無い)。

## シミュレーションでの確かめ

道具は Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`、乱数は `--x-initial unique` と `+verilator+rand+reset+2`、lint は `--lint-only -Wall` をモジュールごとに)、Icarus Verilog 12.0、Yosys 0.70+16。回路は `sim/18-initial-reset.v`、テストベンチは `sim/18-initial-reset-tb.v` に置いた。図の波形 (logic フェンスの `edges`) は、実行で書き出した VCD の変化の時刻と 1 本ずつ突き合わせた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (4 つのモジュール) | 警告 0 件 | 4 つとも警告 0 件 (宣言に初期値を書いた版は `PROCASSINIT` が出た) | 合った |
| 最初の値 | 表のとおり | 3 通りの出力の `(start)` の行 | 合った |
| 外からのリセット | `ctr_init` は 2、`ctr_rst` は 5 | `t=126` の行 (Icarus と Verilator で同じ) | 合った |
| パワーオンリセット | 75 µs まで `rst_por` = 1 | `t=66` まで 1、`t=76` で 0 | 合った |
| 図 2 の波形 | I0〜I3・R0〜R3・RST_POR・RST_EXT の `edges` | VCD と一致 | 合った |
| 合成 | 表のとおり | `write_json` の DFF の種類とつながり | 合った |

## 出典

自作。乱数で始める設定は Verilator のマニュアルの
[`--x-initial`](https://verilator.org/guide/latest/exe_verilator.html) と
[`+verilator+rand+reset`](https://verilator.org/guide/latest/exe_sim.html) による。

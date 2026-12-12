---
book: fpga
chapter: 10
id: 10-14
title: 64 ビットで盤面を持つ — ビットボードの演算
tier: 200
source: 自作
board: —
device: SIM
---

# 10-14 64 ビットで盤面を持つ — ビットボードの演算

リバーシ (オセロと同じ遊び) の盤は 8 × 8 = 64 マスで、どのマスも「自分の石・相手の石・空き」のどれかである。
これを 64 ビットの数 2 つ (`own` と `opp`) で持つと、**64 マスを 1 回の論理演算でまとめて扱える**。この持ち方を**ビットボード**という。

この題では、ビットボードの基本の 3 つ、**盤全体を 1 マスずらす** (端で回り込ませない)・**石を数える** (popcount)・**合法手** (打てるマス) を
組み合わせ回路で書き、乱数の盤 10 000 面で、1 マスずつ辿る素朴な参照と突き合わせる。12-1 のリバーシのアクセラレータは、この上に裏返す石と最善手を足したものである。

この題は PC の Verilator だけで動かす。組まない題なので、実体配線図と Analog Discovery 3 は入れない。

## 説明

ビットの番号は 行 × 8 + 列 にする (a1 = 0、h1 = 7、a2 = 8、h8 = 63。12-1 と同じ)。

```text
  a b c d e f g h        番号
8 . . . . . . . .        56 57 58 59 60 61 62 63
...
4 . . . O X . . .        24 25 26 27 28 29 30 31
...
1 . . . . . . . .         0  1  2  3  4  5  6  7
```

- **ずらす**: 1 つ右の列 (東) は番号が 1 大きいので、`b << 1` で全部の石が東へ 1 マス動く。北 (1 つ上の行) は `b << 8`、北東は `b << 9`
- **端の始末**: h の列 (7・15・…) の石を東へずらすと、次の行の a の列 (8・16・…) に出てしまう。盤の外へ落ちるはずの石が、反対の端に回り込む。
  そこで、東・北東・南東へずらした後は、a の列を 0 にするマスク `NOT_A` = FEFE…FE と AND を取る。西向きは h の列を消す `NOT_H` = 7F7F…7F。
  北と南は、はみ出した石が 64 ビットの外へ落ちるので、マスクは要らない
- **数える**: 1 のビットの数 (popcount) は、64 ビットを 1 ビットずつ足す。回路では足し算の木になる
- **空き**: `empty = ~(own | opp)`。**隣り合うマス**: 相手の石を 8 方向にずらして OR を取り、空きと AND を取る (合法手になり得るマスの候補)
- **合法手**: 方向 d について、自分の石を d へずらして相手の石と AND を取る (自分の隣の相手の石)。それを d へずらしては相手の石と AND を取って OR で足すのを 5 回繰り返すと、
  自分の石から d へ続く相手の石の列になる。最後にもう 1 回 d へずらして空きと AND を取ると、そこへ打てば挟めるマスになる。8 方向の OR が合法手である。
  ループは合成で 8 方向 × 7 段のずらしと AND・OR に開かれ、**全部のマスの答えが 1 回の組み合わせ回路で出る**

## ブロック図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/plantuml/14-bitboard.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 own・opp の 64 ビットから、ずらし・AND・OR で空き・隣・合法手を出し、popcount で数える

rectangle "own (64 ビット)" as O #E8F0FE
rectangle "opp (64 ビット)" as P #E8F0FE
rectangle "empty\n~(own | opp)" as E #FFF8E1
rectangle "shift\n8 方向・端のマスク" as S #FFF8E1
rectangle "legal\n8 方向 × 7 段" as L #E6F4EA
rectangle "adj" as A #E6F4EA
rectangle "popcount\nn_own・n_opp・n_legal" as N #F3E5F5

O --> E
P --> E
O --> L
P --> S
S --> A
E --> A
E --> L
P --> L
O --> N
P --> N
L --> N
@enduml
```

</details>

## Verilog

```verilog
// bitboard.v  64 ビットで盤を持ち、ずらしと AND・OR で 64 マスをまとめて計算する。
//   ビットの番号は 行 × 8 + 列 (a1 = 0、h1 = 7、a8 = 56、h8 = 63)。own が打つ側の石、opp が相手の石
//   出力: 石の数 (n_own・n_opp)、空きのマス (empty)、相手の石に隣り合う空きのマス (adj)、合法手 (legal) とその数 (n_legal)
module bitboard (
    input  wire [63:0] own,
    input  wire [63:0] opp,
    output wire [63:0] empty,
    output wire [63:0] adj,
    output wire [63:0] legal,
    output reg  [6:0]  n_own,
    output reg  [6:0]  n_opp,
    output reg  [6:0]  n_legal
);
    localparam [63:0] NOT_A = 64'hFEFE_FEFE_FEFE_FEFE;   // a の列 (0, 8, 16, …) を 0 にする
    localparam [63:0] NOT_H = 64'h7F7F_7F7F_7F7F_7F7F;   // h の列 (7, 15, 23, …) を 0 にする

    // 盤全体を方向 d に 1 マスずらす。列が 1 つ右へ進む向きは、はみ出して次の行の a へ回り込んだ石を NOT_A で消す
    function [63:0] shift(input [63:0] b, input [2:0] d);
        case (d)
            3'd0: shift = (b << 1) & NOT_A;     // 東 (列 + 1)
            3'd1: shift = (b >> 1) & NOT_H;     // 西 (列 − 1)
            3'd2: shift =  b << 8;              // 北 (行 + 1)。上へはみ出した石は 64 ビットの外へ落ちる
            3'd3: shift =  b >> 8;              // 南 (行 − 1)
            3'd4: shift = (b << 9) & NOT_A;     // 北東
            3'd5: shift = (b << 7) & NOT_H;     // 北西
            3'd6: shift = (b >> 7) & NOT_A;     // 南東
            default: shift = (b >> 9) & NOT_H;  // 南西
        endcase
    endfunction

    // 方向 d の合法手: 自分の石から d へ、相手の石が 1 つ以上続き、その先が空き
    function [63:0] legal_dir(input [63:0] o, input [63:0] p, input [63:0] e, input [2:0] d);
        reg [63:0] t;
        integer k;
        begin
            t = shift(o, d) & p;                   // 自分の石の隣にある相手の石
            for (k = 0; k < 5; k = k + 1)
                t = t | (shift(t, d) & p);         // 相手の石が続く限り伸ばす (間に挟めるのは最大 6 個)
            legal_dir = shift(t, d) & e;
        end
    endfunction

    function [6:0] popcount(input [63:0] b);
        integer k;
        begin
            popcount = 7'd0;
            for (k = 0; k < 64; k = k + 1)
                popcount = popcount + {6'd0, b[k]};
        end
    endfunction

    assign empty = ~(own | opp);
    assign adj = (shift(opp, 3'd0) | shift(opp, 3'd1) | shift(opp, 3'd2) | shift(opp, 3'd3) |
                  shift(opp, 3'd4) | shift(opp, 3'd5) | shift(opp, 3'd6) | shift(opp, 3'd7)) & empty;
    assign legal = legal_dir(own, opp, empty, 3'd0) | legal_dir(own, opp, empty, 3'd1) |
                   legal_dir(own, opp, empty, 3'd2) | legal_dir(own, opp, empty, 3'd3) |
                   legal_dir(own, opp, empty, 3'd4) | legal_dir(own, opp, empty, 3'd5) |
                   legal_dir(own, opp, empty, 3'd6) | legal_dir(own, opp, empty, 3'd7);

    always @(*) begin
        n_own   = popcount(own);
        n_opp   = popcount(opp);
        n_legal = popcount(legal);
    end
endmodule
```

- `shift` の 1 本の `case` に 8 方向と端の始末をまとめた。マスクを付け忘れた方向が 1 つあるだけで、端に近いマスで誤った答えが出る (下の 2 面目)
- `legal_dir` の中の `for` は 5 回で止めた。間に挟める相手の石は最大 6 個 (b〜g の列) で、始めの 1 個 + 5 回の伸ばしで足りる
- 関数の中の `for` と `reg` は、回路では順に並べた組み合わせ回路になる (クロックは無い)

## テストベンチ

4 つの盤を 10 µs (マイクロ秒) ずつ置いて結果を出す。各盤では、東へだけ端の始末をせずにずらした場合の合法手も比べのために出す。
続けて、マスを 5/16 ずつ自分・相手の石にした乱数の盤 10 000 面で、空きのマスから 8 方向へ 1 マスずつ辿る参照 (`reference`) と、合法手・隣のマス・石の数の合計を突き合わせる。全体は `sim/14-bitboard-tb.v` にある。

```verilog
show(64'h0000_0008_1000_0000, 64'h0000_0010_0800_0000);   // 始めの局面 (黒の番)
show(64'h0000_0000_0000_0020, 64'h0000_0000_0000_00C0);   // f1 が自分、g1・h1 が相手 (a2 は空き)
show(64'h0000_0000_00FF_0000, 64'h0000_0000_FF00_0000);   // 3 段目が全部自分、4 段目が全部相手
show(64'h0000_081C_3E00_0000, 64'h0000_3422_0000_0000);   // 中盤らしい形
```

## 動かす

```bash
# WSL2 の bash
verilator --lint-only -Wall bitboard.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_bb bitboard.v tb_bb.v
./obj_dir/Vtb_bb
```

lint は警告 0 件で通った (Verilator 5.042)。実行した結果は次のとおり。

```text
own=0000000810000000 opp=0000001008000000  石 2 対 2  合法手 4 (0000102004080000)  隣の空き 10  東を端の始末無しで: 0000002000000000
own=0000000000000020 opp=00000000000000c0  石 1 対 2  合法手 0 (0000000000000000)  隣の空き 3  東を端の始末無しで: 0000000000000100
own=0000000000ff0000 opp=00000000ff000000  石 8 対 8  合法手 8 (000000ff00000000)  隣の空き 8  東を端の始末無しで: 0000000000000000
own=0000081c3e000000 opp=0000342200000000  石 9 対 5  合法手 10 (0076434100000000)  隣の空き 13  東を端の始末無しで: 0000404000000000
PASS: 4 面と乱数の 10000 面で参照と同じ
```

## シミュレーションの波形

VCD を読んで、ロジックアナライザの画面と同じ形に描いた。実機で測った波形ではなく、シミュレーションの値だ。
64 ビットの盤は画面に収まらないので、3 つの数 (7 ビット) だけを出した。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/logic/14-bitboard.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 盤を替えるたびに石の数と合法手の数が同じ時刻に変わる (クロックは無い)
device: generic
time: 4us/div
signals:
  O6: edges 0s=0
  O5: edges 0s=0
  O4: edges 0s=0
  O3: edges 0s=0 20us=1
  O2: edges 0s=0
  O1: edges 0s=1 10us=0
  O0: edges 0s=0 10us=1 20us=0 30us=1
  P6: edges 0s=0
  P5: edges 0s=0
  P4: edges 0s=0
  P3: edges 0s=0 20us=1 30us=0
  P2: edges 0s=0 30us=1
  P1: edges 0s=1 20us=0
  P0: edges 0s=0 30us=1
  L6: edges 0s=0
  L5: edges 0s=0
  L4: edges 0s=0
  L3: edges 0s=0 20us=1
  L2: edges 0s=1 10us=0
  L1: edges 0s=0 30us=1
  L0: edges 0s=0
buses:
  N_OWN: O6..O0 dec
  N_OPP: P6..P0 dec
  N_LEGAL: L6..L0 dec
cursors: [5us, 35us]
```

</details>

## 見るべき値 (シミュレーションを実行して得た値)

| 時刻 | 盤 | 石 (自分 対 相手) | 合法手 | 隣の空き | 東を端の始末無しで |
| --- | --- | --- | --- | --- | --- |
| 0〜10 µs | 始めの局面 | 2 対 2 | 4 (d3・c4・f5・e6) | 10 | f5 (正しい東の手) |
| 10〜20 µs | f1 が自分、g1・h1 が相手 | 1 対 2 | 0 | 3 | **a2 (誤り)** |
| 20〜30 µs | 3 段目が自分、4 段目が相手 | 8 対 8 | 8 (5 段目の全部) | 8 | 無し |
| 30〜40 µs | 中盤らしい形 | 9 対 5 | 10 | 13 | g5・g6 |

- 始めの局面の合法手 0000102004080000 は、ビット 19 (d3)・26 (c4)・37 (f5)・44 (e6) で、12-1 の図と同じ
- 2 面目: f1 (5) から東へ g1 (6)・h1 (7) と相手の石が続く。h1 を東へずらすと、マスク無しでは 8 番 = a2 に出て、空きなので「打てる」と言ってしまう。
  `NOT_A` を掛けると、a2 は消えて合法手は 0 になる
- 図2のカーソル X1 = 5 µs では N_LEGAL = 4、X2 = 35 µs では N_LEGAL = 10。盤を置いた時刻に、クロックを待たずに変わる
- 乱数の 10 000 面とも、1 マスずつ辿る参照と合法手・隣のマスが一致し、自分の石 + 相手の石 + 空き = 64 だった

## FPGA に載せるとき

```bash
# WSL2 の bash
yosys -p "read_verilog bitboard.v; synth_gowin -top bitboard -json b.json; stat"
```

| 部品 | yosys 0.33 (`/usr/bin/yosys`) | yosys 0.70+16 (OSS CAD Suite) |
| --- | --- | --- |
| ALU | 21 | 20 |
| LUT (LUT1〜LUT4) | 2 635 | 2 551 |
| MUX2_LUT | 1 768 | 1 675 |
| IBUF・OBUF | 128・213 | 128・213 |

- LUT が 2 千を超えた。大半は、合法手の 8 方向 × 7 段と、3 つの popcount (64 ビットの足し算の木) である。Tang Nano 9K の LUT 8 640 個の 3 割ほど
- 入出力は 341 本で、FPGA のピン (Tang Nano 9K で使えるのは数十本) には出せない。実際には、12-1 のように CPU やほかの回路の中に置き、盤はレジスタで受け渡す
- 数は合成の結果である。実機で動かしたものではない

## シミュレーションでの確かめ

Verilator 5.042・Yosys 0.33・Yosys 0.70+16 で、`sim/14-bitboard.v` (`bitboard`) と `sim/14-bitboard-tb.v` (`tb_bb`) を走らせた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`) | 警告 0 件 | 0 件 | 合った |
| 4 面の石・合法手・隣の空き | 上の表 | 同じ | 合った |
| 東を端の始末無しで (2 面目) | a2 (0000…0100) | 同じ | 合った |
| 乱数 10 000 面 | 参照と同じ | PASS | 合った |
| 図2のバスの値 | 2/2/4、1/2/0、8/8/8、9/5/10 | VCD と同じ | 合った |
| 合成 (0.33 / 0.70+16) | 上の表 | 同じ | 合った |

実機は無いので、実機で出る数は確かめていない。

## 出典

自作。盤を 64 ビットで持つ方法は、チェスやリバーシのプログラムで広く使われている。

参考: [ビットボード (Wikipedia)](https://ja.wikipedia.org/wiki/ビットボード)、[Bitboard (Wikipedia)](https://en.wikipedia.org/wiki/Bitboard)、[Hamming weight (Wikipedia)](https://en.wikipedia.org/wiki/Hamming_weight)

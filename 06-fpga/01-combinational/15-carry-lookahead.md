---
book: fpga
chapter: 1
id: 1-15
title: 桁上げ先見の加算器 — リップルと段数を比べる
tier: 200
source: 自作
board: —
device: SIM
hwtest: 2026-12-17
---

# 1-15 桁上げ先見の加算器 — リップルと段数を比べる

1-7 の 4 ビットの加算器は、全加算器を 4 つ並べ、桁上げを下の桁から順に渡した (リップル)。
上の桁は、下の桁の桁上げが届くまで答えが決まらないので、桁数が増えるほど待つ段が増える。
**桁上げ先見** (carry lookahead) は、各桁の桁上げを、下の桁の答えを待たずに入力から直に作る。
16 ビットで両方を書き、合成の道具でゲートの段数を数え、ゲート 1 つに 1 ns の遅れを付けたシミュレーションで、桁上げが届く時刻を比べる。

この題は組まない題で、実体配線図と Analog Discovery 3 は付けない。PC の中だけで動かす (`device: SIM`)。

## 説明

- 桁 i の 2 つの入力 `a[i]` と `b[i]` から、2 つの信号を作る
  - **生成** `g[i] = a[i] & b[i]`: 両方 1 なら、下から何が来ても桁上げが出る
  - **伝搬** `p[i] = a[i] ^ b[i]`: どちらか一方が 1 なら、下から来た桁上げをそのまま上へ通す
- 桁 i から上への桁上げは `c[i+1] = g[i] | (p[i] & c[i])`。これを下へ向けて展開すると、`c[i]` を使わずに書ける
  - `c1 = g0 | p0·cin`
  - `c2 = g1 | p1·g0 | p1·p0·cin`
  - `c3 = g2 | p2·g1 | p2·p1·g0 | p2·p1·p0·cin`
- 展開した式は、AND の段と OR の段の 2 段で書ける。桁が増えても段の数は増えず、代わりに AND の入力の数と項の数が増える
- 項が増えすぎるので、4 ビットごとにまとめる。4 ビットのまとまりが「桁上げを生む」`gg` と「cin を素通しする」`pg` を出し、
  上の段の先見の回路がまとまりの間の桁上げを同じ式で作る (2 段の桁上げ先見)
- 和は各桁で `sum[i] = p[i] ^ c[i]`

## 論理図

図 1 は、展開した式の `c1` と `c2` を 2 入力のゲートで描いたもの。A1 (`p0·cin`) は c1 と c2 の両方で使う。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/01-combinational/circuit/15-carry-lookahead.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 c1 と c2 を g と p から直に作る (桁上げ先見の 2 ビットぶん)
parts:
  cin: port 1,2
  p0: port 1,4
  g0: port 1,6
  p1: port 1,8
  g1: port 1,11
  A1: and 10,3
  O1: or 18,6
  c1: port 26,6
  A2: and 10,9.5
  A3: and 18,13
  O2: or 18,10
  O3: or 24,11
  c2: port 30,11
wires:
  - 1,2 -- 3,2
  - 3,2 |- A1.a
  - 1,4 -- 5,4
  - 5,4 |- A1.b
  - 1,6 -- 7,6
  - 7,6 |- O1.b
  - 7,6 |- A2.a
  - 1,8 -- 6,8
  - 6,8 |- A2.b
  - 6,8 |- A3.b
  - 1,11 -- 15,11
  - 15,11 |- O2.b
  - A1.out -- 14,3
  - 14,3 |- O1.a
  - 14,3 |- A3.a
  - A2.out -- 13,9.5
  - 13,9.5 |- O2.a
  - O1.out -- 26,6
  - O2.out -- 21,10
  - 21,10 |- O3.a
  - A3.out -- 21,13
  - 21,13 |- O3.b
  - O3.out -- 30,11
style:
  grid: off
  pitch: 0.8
```

</details>

- c2 は c1 を使っていない。cin から c2 までは A1 → A3 → O3 の 3 つで届く。
  リップルなら cin → c1 (AND・OR) → c2 (AND・OR) の 4 つで、桁ごとに 2 つずつ増える
- 先見の側は、桁が増えても cin からの段は増えにくい。そのぶん、ゲートの数は増える (下の表)

## Verilog

```verilog
// cla4.v  4 ビットの桁上げ先見。桁上げを下の桁の答えを待たずに g と p から直に作る
module cla4 (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       gg,    // この 4 ビットが桁上げを生む
    output wire       pg     // この 4 ビットが cin を素通しする
);
    wire [3:0] g = a & b;    // 生成 (generate): 両方 1 なら必ず桁上げ
    wire [3:0] p = a ^ b;    // 伝搬 (propagate): どちらか 1 なら cin を通す
    wire c1 = g[0] | (p[0] & cin);
    wire c2 = g[1] | (p[1] & g[0]) | (p[1] & p[0] & cin);
    wire c3 = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0]) | (p[2] & p[1] & p[0] & cin);
    assign gg  = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1]) | (p[3] & p[2] & p[1] & g[0]);
    assign pg  = &p;
    assign sum = p ^ {c3, c2, c1, cin};
endmodule
```

16 ビットは、`cla4` を 4 つ並べ、まとまりの間の桁上げ `c[1]`〜`c[4]` を同じ形の式で作る。

```verilog
// cla16.v  (抜粋) まとまり k への桁上げ c[k] を、gg と pg から直に作る
    assign c[1] = gg[0] | (pg[0] & c[0]);
    assign c[2] = gg[1] | (pg[1] & gg[0]) | (pg[1] & pg[0] & c[0]);
    // c[3]・c[4] も同じ形。c[4] が cout
    genvar k;
    generate
        for (k = 0; k < 4; k = k + 1) begin : g_blk
            cla4 u_cla (.a(a[4*k+3:4*k]), .b(b[4*k+3:4*k]), .cin(c[k]),
                        .sum(sum[4*k+3:4*k]), .gg(gg[k]), .pg(pg[k]));
        end
    endgenerate
```

- `&p` は p の 4 ビットを全部 AND する書き方 (縮約演算子)。`pg` は 4 桁とも伝搬のときだけ 1 になる
- `cla4` は `cout` を出さない。16 ビットの中では、まとまりの桁上げを上の段が作るからだ。4 ビット単独で使うなら `cout = gg | (pg & cin)`
- 比べるリップルは 1-12 の `g_ripple` と同じ形の `ripple_n` (`N = 16`)。2 つを並べ、答えが一致すると `same` を 1 にする箱が `adder16_cmp`。
  全文は `sim/15-carry-lookahead.v`

## 動かす

答えを比べるテストベンチ (Verilator) は、例 5 つと、乱数 (種 1 の `std::mt19937`) で作った 100 万通りを C++ の `a + b + cin` と比べる。
`cla4` だけは全部の入力 (512 通り) を Icarus Verilog で試す。

```bash
# WSL2 の bash
verilator --lint-only -Wall --top-module adder16_cmp adder16_cmp.v cla16.v cla4.v ripple_n.v full_adder.v half_adder.v
verilator -Wall --cc --exe --build --top-module adder16_cmp adder16_cmp.v cla16.v cla4.v ripple_n.v full_adder.v half_adder.v tb_adder16_cmp.cpp
./obj_dir/Vadder16_cmp
```

lint は警告なしで通った。実行結果は次のとおり (16 進)。

```text
# a b cin sum cout same
ffff 0001 0 0000 1 1
1234 4321 0 5555 0 1
8000 8000 0 0000 1 1
7fff 0000 1 8000 0 1
abcd 5432 1 0000 1 1
1000000 通りを試し、食い違いは 0 件
```

`cla4` の 512 通りも、食い違いは 0 件だった。

### 段数を数える

Yosys の `synth -noabc -flatten` で 2 入力のゲート (AND・OR・XOR) に直し、`ltp -noff` で入力から出力までのいちばん長い道のゲートの数を数えた。

```bash
# WSL2 の bash
yosys -p "read_verilog 15-carry-lookahead.v; synth -noabc -flatten -top cla16; ltp -noff; stat"
```

### 遅れを付けて走らせる

上の 2 入力のゲートの回路を Verilog に書き出し (`write_verilog`)、ゲートの `assign` に 1 つずつ `#1` (1 ns) の遅れを付けた (`sim/15-carry-lookahead-gates.v`)。
**ゲート 1 つが 1 ns、配線の遅れは 0 という仮定**の目安で、実物の FPGA の遅れではない。
`a = 0xFFFF`・`b = 0` で落ち着かせてから、0 ns で `b` を `0x0001` に変える。最下位で生まれた桁上げが 16 桁を渡り切る、いちばん遠い場合だ。

```text
# t_ns what
2 sum_r=fffe
2 sum_c=fffe
3 sum_r=fffc
3 sum_c=fffc
5 sum_r=fff8
5 sum_c=ffe0
6 cout_c=1
7 sum_r=fff0
7 sum_c=ee00
9 sum_r=ffe0
9 sum_c=0000
11 sum_r=ffc0
(13〜29 ns も 2 ns ごとに sum_r の 1 が 1 つずつ消える)
31 sum_r=0000
32 cout_r=1
```

## シミュレーションの波形

組まない題なので、計器は使わない。遅れを付けたシミュレーションの結果を、ロジックアナライザの画面と同じ形の図 2 に描く。
実機で測った波形ではなく、ゲート 1 つを 1 ns とした計算の図だ。`_r` がリップル、`_c` が桁上げ先見。`s15` は和の最上位のビット。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/01-combinational/logic/15-carry-lookahead.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 0xFFFF + 0x0001 の桁上げが届く時刻 (ゲート 1 つ = 1 ns の計算の図)
device: generic
window: 40ns
start: -4ns
axis: ns
signals:
  b0: edges -4ns=0 0s=1
  cout_c: edges -4ns=0 6ns=1
  s15_c: edges -4ns=1 9ns=0
  cout_r: edges -4ns=0 32ns=1
  s15_r: edges -4ns=1 31ns=0
cursors: [6ns, 32ns]
```

</details>

## 見るべき値 (実行結果)

| 回路 | ゲートの数 | いちばん長い道 (`ltp`) | 0xFFFF + 1 で cout が 1 になる時刻 | 和が決まる時刻 |
| --- | --- | --- | --- | --- |
| リップル 4 ビット | 20 | 9 | — | — |
| 桁上げ先見 4 ビット (`cla4`) | 36 | 6 | — | — |
| リップル 16 ビット | 80 | 33 | 32 ns (X2) | 31 ns |
| 桁上げ先見 16 ビット (`cla16`) | 170 | 12 | 6 ns (X1) | 9 ns |

- 16 ビットのリップルの道は 33 = XOR 1 つ + 桁ごとに AND と OR の 2 つ × 16 桁。桁数に比例して伸びる
- 桁上げ先見は 12 で、リップルの 3 分の 1 ほど。代わりにゲートは 2 倍余り (170 と 80) 要る。速さを面積で買っている
- 時刻で見ても、cout は 6 ns と 32 ns。差 ΔX は 26 ns だ。リップルの和は、2 ns ごとに下から 1 桁ずつ 0 に変わっていく (実行結果の `sum_r`)
- 先見の側の 7 ns の `ee00` は、まとまりの桁上げが届く前の途中の値だ。組み合わせ回路の出力は、落ち着くまでの間に途中の値を通る (9-5 のグリッチ)。
  クロックで受ける回路では、落ち着いた後の値だけを使う
- 段数を数えた `synth -noabc` は、書いた式をそのまま 2 入力のゲートに分けた数だ。既定の `synth` (ABC で組み直す) だと、リップルは 33 のままだが、`cla16` はゲートが 170 から 87 個に減り、道は 12 から 31 に伸びた。
  合成の道具がゲートの数を減らすと、書き方で買った速さが消えることがある
- 実物の FPGA は、加算に専用の桁上げの回路を持つ。Tang Nano 9K 向けの `synth_gowin` で `a + b + cin` (16 ビット) を合成すると、`ALU` という桁上げ専用のセルが 17 個並んだ。
  LUT で桁上げ先見を組むより、この専用の回路を使うほうが速い (8-15)

## シミュレーションでの確かめ

道具は Verilator 5.042、Icarus Verilog 12.0、Yosys 0.70+16。回路は `sim/15-carry-lookahead.v` (6 つの module)。
テストベンチは `sim/15-carry-lookahead-tb.cpp` (Verilator)、`sim/15-carry-lookahead-cla4-tb.v` (`cla4` の全数)、`sim/15-carry-lookahead-delay-tb.v` (遅れ付き) に置いた。
1 ファイルに module を並べたので、lint と組み立てには `-Wno-DECLFILENAME` を足した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`cla4`・`cla16`・`ripple_n`・`adder16_cmp`) | 警告なし | 警告なし | 合った |
| 例 5 つ | 本文の表示 | 同じ | 合った |
| 乱数 100 万通り | 食い違い 0 件 | 0 件 | 合った |
| `cla4` の全数 | 512 通り、0 件 | 512 通り、0 件 | 合った |
| ゲートの数と `ltp` | 20・9、36・6、80・33、170・12 | 同じ (4 ビットのリップルは `chparam -set N 4`。`$scopeinfo` は階層の名前の印なので、ゲートに数えない) | 合った |
| 既定の `synth` (ABC あり) の `ltp` | 33 と 31、`cla16` は 87 個 | 同じ | 合った |
| 遅れ付き (`vvp`) | cout_c 6 ns、cout_r 32 ns、和 9 ns と 31 ns | 同じ | 合った |
| `synth_gowin` の `a + b + cin` | `ALU` 17 個 | `ALU` 17 個 | 合った |
| 図 2 | 本文の時刻 | 遅れ付きの実行結果と一致 | 合った |

`sim/15-carry-lookahead-gates.v` は Yosys の出力を書き換えた物で、ゲートの `assign` 250 行 (リップル 80・先見 170) に `#1` を付けた。

## 出典

自作。

参考: [Carry-lookahead adder (Wikipedia)](https://en.wikipedia.org/wiki/Carry-lookahead_adder)

---
book: fpga
chapter: 2
id: 2-12
title: リングカウンタとジョンソンカウンタ
tier: 200
source: 自作
board: —
device: SIM
hwtest: 2026-12-17
---

# 2-12 リングカウンタとジョンソンカウンタ

2-6 のシフトレジスタの最後の段を、最初の段に戻すと輪になる。中に 1 を 1 つだけ置けば、その 1 が 1 クロックごとに隣へ移り、
4 段なら 4 クロックで元に戻る。これが**リングカウンタ**である。どの時刻も 1 が 1 つだけ立つ (ワンホット) ので、
状態を読むのにデコーダが要らない。2-15 のダイナミック点灯で桁を選ぶ 4 本 (`dig`) も、1 本だけが 1 で順に移る形である。
2-15 は 2 進の `pos` をデコードして作ったが、リングカウンタなら FF の出力がそのまま `dig` になる。

戻す線に NOT を 1 つ入れると**ジョンソンカウンタ** (ねじれたリング) になる。1 が左から埋まり、全部 1 になると今度は 0 が埋まる。
4 段で 8 状態を回り、2-4 の 2 進カウンタ (4 段で 16 状態) と比べると、状態の数は半分、リングカウンタの 2 倍である。

| 数え方 | 4 個の FF で回る状態 | 状態を 1 つ読むゲート | 1 クロックで変わるビット |
| --- | --- | --- | --- |
| 2 進カウンタ (2-4) | 16 | 4 入力の AND | 1〜4 本 |
| リングカウンタ | 4 | 要らない (ビットそのもの) | 2 本 |
| ジョンソンカウンタ | 8 | 2 入力の AND | 1 本 |

3 つ目の列が肝で、どの状態も 2 入力のゲートで読めるので、読む回路が浅い。4 つ目の列は 2-14 のグレイコードにつながる。

困るのは**使わない状態**である。4 ビットには 16 通りの値があり、リングカウンタが使うのは 4 通り、ジョンソンカウンタは 8 通りだけである。
電源を入れた直後やノイズで残りの値に入ると、そこから抜けない。この題では、わざと使わない状態に入れて確かめ、
自分で戻る形 (`ring4_fix`) も書く。

組まない題なので、実体配線図と Analog Discovery 3 は入れない。

## 論理図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/02-sequential/circuit/12-ring-johnson-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 リングカウンタ。Q3 を D0 に戻す。リセットで 0001 を置く
parts:
  CLK: port 2,8
  U1:
    type: ic3
    at: 6,5
    label: D-FF
    pins: [D, CLK, Q]
  U2:
    type: ic3
    at: 14,5
    label: D-FF
    pins: [D, CLK, Q]
  U3:
    type: ic3
    at: 22,5
    label: D-FF
    pins: [D, CLK, Q]
  U4:
    type: ic3
    at: 30,5
    label: D-FF
    pins: [D, CLK, Q]
  Q0: port 10,3
  Q1: port 18,3
  Q2: port 26,3
  Q3: port 37,5
wires:
  - 2,8 -- 6,8 -- U1.CLK
  - 6,8 -- 14,8 -- U2.CLK
  - 14,8 -- 22,8 -- U3.CLK
  - 22,8 -- 30,8 -- U4.CLK
  - U1.Q -- 10,5
  - 10,5 -- U2.D
  - U2.Q -- 18,5
  - 18,5 -- U3.D
  - U3.Q -- 26,5
  - 26,5 -- U4.D
  - 10,5 -- 10,3
  - 18,5 -- 18,3
  - 26,5 -- 26,3
  - U4.Q -- 34,5
  - 34,5 -- 37,5
  - 34,5 -- 34,1 -- 3,1 -- 3,5
  - 3,5 -- U1.D
style:
  pitch: 1.2
```

</details>

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/02-sequential/circuit/12-ring-johnson-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 ジョンソンカウンタ。Q3 を反転して D0 に戻す。リセットで 0000 から
parts:
  CLK: port 2,8
  U1:
    type: ic3
    at: 6,5
    label: D-FF
    pins: [D, CLK, Q]
  U2:
    type: ic3
    at: 14,5
    label: D-FF
    pins: [D, CLK, Q]
  U3:
    type: ic3
    at: 22,5
    label: D-FF
    pins: [D, CLK, Q]
  U4:
    type: ic3
    at: 30,5
    label: D-FF
    pins: [D, CLK, Q]
  G1: not 18,1 r180
  Q0: port 10,3
  Q1: port 18,3
  Q2: port 26,3
  Q3: port 37,5
wires:
  - 2,8 -- 6,8 -- U1.CLK
  - 6,8 -- 14,8 -- U2.CLK
  - 14,8 -- 22,8 -- U3.CLK
  - 22,8 -- 30,8 -- U4.CLK
  - U1.Q -- 10,5
  - 10,5 -- U2.D
  - U2.Q -- 18,5
  - 18,5 -- U3.D
  - U3.Q -- 26,5
  - 26,5 -- U4.D
  - 10,5 -- 10,3
  - 18,5 -- 18,3
  - 26,5 -- 26,3
  - U4.Q -- 34,5
  - 34,5 -- 37,5
  - 34,5 -- 34,1 -- G1.in
  - G1.out -- 3,1 -- 3,5
  - 3,5 -- U1.D
style:
  pitch: 1.2
```

</details>

図1 と図2 の違いは、上を戻る線の NOT (G1) だけである。どちらもリセットと、試験で値を入れる `load` を省いて描いた。

## Verilog

```verilog
// リングカウンタ: 1 が 1 つだけ回る (4 個の FF で 4 状態)
module ring4 (
    input        clk,
    input        rst,
    input        load,
    input  [3:0] d,
    output [3:0] q
);
    reg [3:0] r;

    assign q = r;

    always @(posedge clk)
        if (rst)       r <= 4'b0001;            // 1 を 1 つだけ置いて始める
        else if (load) r <= d;
        else           r <= {r[2:0], r[3]};     // 最上位を最下位へ戻す
endmodule

// ジョンソンカウンタ: 最上位を反転して戻す (4 個の FF で 8 状態)
module johnson4 (
    input        clk,
    input        rst,
    input        load,
    input  [3:0] d,
    output [3:0] q,
    output [7:0] s      // s[k] = 状態 k (2 入力の AND で読む)
);
    reg [3:0] r;

    assign q = r;

    always @(posedge clk)
        if (rst)       r <= 4'b0000;
        else if (load) r <= d;
        else           r <= {r[2:0], ~r[3]};

    assign s[0] = ~r[3] & ~r[0];   // 0000
    assign s[1] =  r[0] & ~r[1];   // 0001
    // … s[2] から s[6] も隣り合う 2 ビットの AND (sim/12-ring-johnson.v)
    assign s[7] =  r[3] & ~r[2];   // 1000
endmodule
```

- 2-6 の `{r[2:0], din}` の `din` を、`r[3]` (リング) か `~r[3]` (ジョンソン) にしただけである
- `load` と `d` は試験のための入口で、使わない状態に入ったところを真似る。実際の回路には要らない
- ジョンソンカウンタの 8 状態は、1 と 0 の境目が 1 か所だけある。境目の両側の 2 ビットを見れば状態が決まるので、`s[k]` は 2 入力の AND になる

自分で戻るリングカウンタは、最下位に入れる値だけを変える。

```verilog
        else           r <= {r[2:0], (r[2:0] == 3'b000)};   // ring4_fix
```

下の 3 ビットが全部 0 のときだけ 1 を入れ、それ以外は 0 を入れる。正しい 4 状態では `ring4` と同じに回り (1000 の次で 0001)、
1 が 2 つ以上あっても、0 が入るたびに 1 は上へ押し出されて消えていく。

## 動かす

```verilog
// tb_ring_johnson.v
module tb_ring_johnson;
    reg        clk;
    reg        rst;
    reg        load;
    reg  [3:0] d;
    wire [3:0] q_ring;
    wire [3:0] q_fix;
    wire [3:0] q_john;
    wire [7:0] s_john;

    ring4     u_ring (.clk(clk), .rst(rst), .load(load), .d(d), .q(q_ring));
    ring4_fix u_fix  (.clk(clk), .rst(rst), .load(load), .d(d), .q(q_fix));
    johnson4  u_john (.clk(clk), .rst(rst), .load(load), .d(d), .q(q_john), .s(s_john));

    initial clk = 0;
    always #5 clk = ~clk;    // 立ち上がりは 5, 15, 25, ... us

    // 立ち上がりの 1 us 後に、3 つの値を 1 行に出す
    task show(input integer n);
        begin
            repeat (n) begin
                @(posedge clk); #1;
                $display("t=%0t ring=%b fix=%b john=%b s=%b", $time, q_ring, q_fix, q_john, s_john);
            end
        end
    endtask

    // 使わない状態 v を 1 クロックで入れる
    task inject(input [3:0] v);
        begin
            load = 1; d = v;
            @(posedge clk); #1;
            load = 0;
            $display("-- load %b: ring=%b fix=%b john=%b", v, q_ring, q_fix, q_john);
        end
    endtask

    initial begin
        $dumpfile("ring_johnson.vcd");
        $dumpvars(0, tb_ring_johnson);
        rst = 1; load = 0; d = 4'b0000;
        #12 rst = 0;                      // 12 us: 立ち上がり (15) の前に放す
        $display("-- reset: ring=%b john=%b", q_ring, q_john);
        show(9);
        inject(4'b0110);  show(5);
        inject(4'b0000);  show(4);
        inject(4'b0101);  show(8);
        $finish;
    end
endmodule
```

```bash
# WSL2 の bash
verilator --lint-only -Wall --top-module ring4 ring_johnson.v      # ring4_fix・johnson4 も同じく
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_ring_johnson ring_johnson.v tb_ring_johnson.v
./obj_dir/Vtb_ring_johnson
```

3 つのモジュールを 1 つのファイルに置いたので、ファイルの頭に `/* verilator lint_off DECLFILENAME */` (ファイル名とモジュール名が違うという警告を外す) を書いた。
lint は 3 つとも警告 0 件だった。実行の出力の頭 (リセットを放した後の 9 クロック) は次のとおり。

```text
-- reset: ring=0001 john=0000
t=16000 ring=0010 fix=0010 john=0001 s=00000010
t=26000 ring=0100 fix=0100 john=0011 s=00000100
t=36000 ring=1000 fix=1000 john=0111 s=00001000
t=46000 ring=0001 fix=0001 john=1111 s=00010000
t=56000 ring=0010 fix=0010 john=1110 s=00100000
t=66000 ring=0100 fix=0100 john=1100 s=01000000
t=76000 ring=1000 fix=1000 john=1000 s=10000000
t=86000 ring=0001 fix=0001 john=0000 s=00000001
t=96000 ring=0010 fix=0010 john=0001 s=00000010
```

`t=` は ns で出る (16000 は 16 µs (マイクロ秒))。`s` は 1 つのビットだけが 1 で、その位置が 1 つずつ上がる。

## シミュレーションの波形

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/02-sequential/logic/12-ring-johnson.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図3 リング R は 4 クロック、ジョンソン J は 8 クロックで 1 周する
device: generic
time: 10us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0
  R0: edges 0s=0 5us=1 15us=0 45us=1 55us=0 85us=1 95us=0
  R1: edges 0s=0 15us=1 25us=0 55us=1 65us=0 95us=1
  R2: edges 0s=0 25us=1 35us=0 65us=1 75us=0
  R3: edges 0s=0 35us=1 45us=0 75us=1 85us=0
  J0: edges 0s=0 15us=1 55us=0 95us=1
  J1: edges 0s=0 25us=1 65us=0
  J2: edges 0s=0 35us=1 75us=0
  J3: edges 0s=0 45us=1 85us=0
  S4: edges 0s=0 45us=1 55us=0
buses:
  Ring: R3..R0 bin
  John: J3..J0 bin
cursors: [40us, 80us]
```

</details>

R0 が 5 µs で 1 になるのは、リセット中の最初の立ち上がりで 0001 が入るためである (Verilator はリセット前の値を 0 にする。2-18)。

## 見るべき値 (シミュレーションを実行して得た値)

| 項目 | リングカウンタ | ジョンソンカウンタ |
| --- | --- | --- |
| 1 周のクロック数 | 4 (40 µs) | 8 (80 µs) |
| 1 本のビットが 1 の長さ | 1 クロック (10 µs)、4 クロックに 1 回 | 4 クロック (40 µs)、8 クロックに 1 回。デューティ 50 % |
| 1 クロックで変わるビット | 2 本 (1 が隣へ移る) | 1 本 |

- カーソル X1 = 40 µs で Ring = 0b1000・John = 0b0111、X2 = 80 µs で Ring = 0b1000・John = 0b1000。リングは X1 から X2 の 4 クロックで 1 周した
- ジョンソンカウンタの各ビットは、クロックを 8 で割ったデューティ 50 % の方形波である。J0〜J3 は 1 クロックずつずれている
- S4 は 45〜55 µs の 1 クロックだけ 1。2 入力の AND 1 個 (`r[3] & r[0]`) で 1111 を読めた

使わない状態に入れたときの出力 (`load` の後の値)。

| 入れた値 | `ring4` | `ring4_fix` | `johnson4` |
| --- | --- | --- | --- |
| 0110 | 0110 → 1100 → 1001 → 0011 → 0110 (1 が 2 つのまま回る) | 0110 → 1100 → 1000 → 0001 (3 クロックで戻る) | (下の 0101 と同じ輪に入る) 0110 → 1101 → 1010 → 0100 → 1001 → 0010 |
| 0000 | 0000 のまま (止まる) | 0000 → 0001 (1 クロックで戻る) | 0000 → 0001 → 0011 (正しい輪) |
| 0101 | 0101 ↔ 1010 (2 クロックで回る) | 0101 → 0100 → 1000 → 0001 (3 クロックで戻る) | 0101 → 1011 → 0110 → 1101 → 1010 → 0100 → 1001 → 0010 → 0101 (8 クロックの別の輪) |

- `ring4` は、入った値の 1 の数を保ったまま回り続ける。1 が 0 個なら止まり、2 個なら 2 つの 1 が回る。リセットでしか戻らない
- `johnson4` の 16 通りの値は、正しい 8 状態の輪と、使わない 8 状態の輪に分かれる。使わない輪 (0101 から 8 クロックで 0101) に入ると抜けない
- 使わない輪の状態でも `s` の AND は立つ。0101 では `s` = 01001010 で、3 つのビットが同時に 1 になった。読む側の回路が誤って動く
- 対策は 2 つある。リセットで必ず正しい状態から始めること (2-3)、そして `ring4_fix` のように、使わない状態から戻る次の状態の式を書くこと (6-11)

## シミュレーションでの確かめ

道具は Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`、lint は `--lint-only -Wall` をモジュールごとに)。回路は `sim/12-ring-johnson.v`、テストベンチは `sim/12-ring-johnson-tb.v` に置いた。図の波形 (logic フェンスの `edges`) は、実行で書き出した VCD の変化の時刻と 1 本ずつ突き合わせた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (3 つのモジュール) | 警告 0 件 | 3 つとも警告 0 件 | 合った |
| リセットの後の 9 クロック | ring 4 周期・john 8 周期・`s` が 1 ビットずつ | 上の出力のとおり | 合った |
| 図 3 の波形 | R0〜R3・J0〜J3・S4 の `edges` | VCD と一致 | 合った |
| 0110 を入れた後 | ring は 1 が 2 つで回る、fix は 3 クロックで 0001 | `ring=1001` `fix=1000` (126 µs)、`fix=0001` (136 µs) | 合った |
| 0000 を入れた後 | ring は止まる、fix は 1 クロックで 0001 | 4 クロックとも `ring=0000`、176 µs で `fix=0001` | 合った |
| 0101 を入れた後 | john は 8 クロックで 0101 に戻る | 296 µs で `john=0101` | 合った |
| 図 1・図 2 のつながり | D-FF 4 個の輪。図 2 は Q3 から NOT を通して D0 | ネットリストと一致 | 合った |

## 出典

自作。

参考: [リングカウンタ (Wikipedia)](https://ja.wikipedia.org/wiki/リングカウンタ)、[Ring counter (Wikipedia)](https://en.wikipedia.org/wiki/Ring_counter)

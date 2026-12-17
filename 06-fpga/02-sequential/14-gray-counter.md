---
book: fpga
chapter: 2
id: 2-14
title: グレイコードのカウンタ
tier: 200
source: 自作
board: —
device: SIM
hwtest: 2026-12-17
---

# 2-14 グレイコードのカウンタ

2-4 の 2 進カウンタは、7 (0111) の次の 8 (1000) で 4 本のビットが同時に変わる。
「同時」は回路の中の話で、実物のフリップフロップと配線は 1 本ずつ遅れが違う。だから、変わる瞬間をほかの回路が読むと、
古いビットと新しいビットが混ざった値 (たとえば 1111 や 0000) が見えることがある。

**グレイコード**は、隣り合う数の間で 1 本のビットしか変わらない並べ方である。グレイコードで数えるカウンタなら、
変わる瞬間に読まれても、見えるのは古い値か新しい値のどちらかだけになる。使い道は 2 つある。

- 別のクロックで動く回路へ、数えた値を渡す。非同期 FIFO の読み書きの位置がこれで、9-8 で使う
- 状態機械の状態の符号に使い、変わるビットを 1 本にする (6-5)

2 進からグレイへの変換は、**1 つ上のビットとの XOR** である。最上位はそのまま、ほかは `G[i] = B[i] ^ B[i+1]`。
まとめて書くと `g = b ^ (b >> 1)` になる。逆にグレイから 2 進へは、上のビットから XOR を積み重ねる (`B[i] = B[i+1] ^ G[i]`)。

組まない題なので、実体配線図と Analog Discovery 3 は入れない。

## 論理図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/02-sequential/circuit/14-gray-counter.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 2 進からグレイへ。G3 は B3 のまま、ほかは隣り合う 2 ビットの XOR
parts:
  B3: port 2,2
  B2: port 2,6
  B1: port 2,10
  B0: port 2,14
  X1: xor 12,4
  X2: xor 12,8
  X3: xor 12,12
  G3: port 18,2
  G2: port 18,4
  G1: port 18,8
  G0: port 18,12
wires:
  - 2,2 -- 4,2 -- 18,2
  - 4,2 |- X1.a
  - 2,6 -- 6,6 -- 8,6
  - 6,6 |- X1.b
  - 8,6 |- X2.a
  - 2,10 -- 6,10 -- 8,10
  - 6,10 |- X2.b
  - 8,10 |- X3.a
  - 2,14 -- 6,14
  - 6,14 |- X3.b
  - X1.out -- 18,4
  - X2.out -- 18,8
  - X3.out -- 18,12
style:
  grid: off
  pitch: 1.2
```

</details>

図1 は組み合わせの部分だけを描いた。下の Verilog では、XOR の出力をもう 1 段のレジスタ (`g`) で受ける。

## Verilog

```verilog
// gray_counter.v
module gray_counter #(
    parameter W = 4
) (
    input          clk,
    input          rst,
    output [W-1:0] bin,
    output [W-1:0] gray
);
    reg  [W-1:0] b;
    reg  [W-1:0] g;
    wire [W-1:0] b_next = b + 1'b1;

    assign bin  = b;
    assign gray = g;

    always @(posedge clk)
        if (rst) begin
            b <= {W{1'b0}};
            g <= {W{1'b0}};
        end else begin
            b <= b_next;
            g <= b_next ^ (b_next >> 1);    // 2 進 → グレイ (図1)
        end
endmodule

// グレイ → 2 進 (読む側)。上のビットから XOR を積み重ねる
module gray2bin #(
    parameter W = 4
) (
    input  [W-1:0] g,
    output [W-1:0] b
);
    genvar i;
    assign b[W-1] = g[W-1];
    generate
        for (i = W - 2; i >= 0; i = i - 1) begin : g_xor
            assign b[i] = b[i + 1] ^ g[i];
        end
    endgenerate
endmodule
```

- **グレイの値をレジスタから出す**のが要所である。`assign gray = b ^ (b >> 1);` と組み合わせで出すと、`b` の 4 本が少しずつずれて変わる間に XOR の出力が何度も動き、細いパルス (グリッチ、9-5) が出る。それではグレイコードにした意味が無い
- `g` には `b` の次の値 (`b_next`) を変換して入れる。こうすると `g` と `b` が同じ立ち上がりで変わり、`g` が `b` の 1 クロック遅れにならない
- `gray2bin` の `b[i]` は 1 つ上の `b[i + 1]` を使うので、XOR が上から一列につながる (W − 1 段)。1-12 の `generate` で幅を変えられる

## 動かす

テストベンチ (`sim/14-gray-counter-tb.v`) は 16 クロック回し、1 クロックごとに次を数える。

- 2 進とグレイで、変わったビットの数 (16 クロックの合計と、1 クロックの最大)
- `gray2bin` で戻した値が 2 進の値と合うか
- 変わるビットのうち、どれが古い値でどれが新しい値かを全部の組み合わせで混ぜたとき、読める値が何通りあるか (変わるビットが k 本なら 2^k 通り)

```bash
# WSL2 の bash
verilator --lint-only -Wall --top-module gray_counter gray_counter.v   # gray2bin も同じく
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_gray_counter gray_counter.v tb_gray_counter.v
./obj_dir/Vtb_gray_counter
```

2 つのモジュールを 1 つのファイルに置いたので、ファイルの頭に `/* verilator lint_off DECLFILENAME */` を書いた。lint は 2 つとも警告 0 件だった。出力の頭と最後は次のとおり。

```text
bin=0001 gray=0001  changed bits: bin 1 gray 1
bin=0010 gray=0011  changed bits: bin 2 gray 1
bin=0011 gray=0010  changed bits: bin 1 gray 1
bin=0100 gray=0110  changed bits: bin 3 gray 1
...
bin=1000 gray=1100  changed bits: bin 4 gray 1
...
bin=0000 gray=0000  changed bits: bin 4 gray 1
16 steps: bin toggles=30 (max 4 per step), gray toggles=16 (max 1 per step)
gray2bin mismatches=0
mixed read: bin up to 16 values (from 0111), gray up to 2 values (from 0000)
```

同じテストベンチを Icarus Verilog 12.0 (`iverilog -g2012`、3-6) でも回し、最後の 3 行は同じになった。
はじめは 1 の数を `$countones` で数えていたが、Icarus Verilog だけ数が合わなかったので、テストベンチの中で数える関数に替えた。

## シミュレーションの波形

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/02-sequential/logic/14-gray-counter.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 B (2 進) は 85 us で 4 本が変わり、G (グレイ) はいつも 1 本だけ変わる
device: generic
time: 10us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0
  B0: edges 0s=0 15us=1 25us=0 35us=1 45us=0 55us=1 65us=0 75us=1 85us=0 95us=1
  B1: edges 0s=0 25us=1 45us=0 65us=1 85us=0
  B2: edges 0s=0 45us=1 85us=0
  B3: edges 0s=0 85us=1
  G0: edges 0s=0 15us=1 35us=0 55us=1 75us=0 95us=1
  G1: edges 0s=0 25us=1 65us=0
  G2: edges 0s=0 45us=1
  G3: edges 0s=0 85us=1
buses:
  Bin: B3..B0 bin
  Gray: G3..G0 bin
cursors: [80us, 90us]
```

</details>

## 見るべき値 (シミュレーションを実行して得た値)

| 数 | 2 進 | グレイ | 数 | 2 進 | グレイ |
| --- | --- | --- | --- | --- | --- |
| 0 | 0000 | 0000 | 8 | 1000 | 1100 |
| 1 | 0001 | 0001 | 9 | 1001 | 1101 |
| 2 | 0010 | 0011 | 10 | 1010 | 1111 |
| 3 | 0011 | 0010 | 11 | 1011 | 1110 |
| 4 | 0100 | 0110 | 12 | 1100 | 1010 |
| 5 | 0101 | 0111 | 13 | 1101 | 1011 |
| 6 | 0110 | 0101 | 14 | 1110 | 1001 |
| 7 | 0111 | 0100 | 15 | 1111 | 1000 |

| 項目 | 2 進 | グレイ |
| --- | --- | --- |
| 16 クロックで変わったビットの合計 | 30 | 16 |
| 1 クロックで変わるビットの最大 | 4 (7 → 8 と 15 → 0) | 1 |
| 変わる瞬間に混ざって読める値 (最大) | 16 通り (0111 → 1000) | 2 通り (古い値か新しい値) |

- カーソル X1 = 80 µs (マイクロ秒) で Bin = 0b0111・Gray = 0b0100、X2 = 90 µs で Bin = 0b1000・Gray = 0b1100。その間の 85 µs の立ち上がりで、2 進は 4 本、グレイは G3 の 1 本だけが変わった
- グレイの各ビットは、2 進の同じビットの 2 倍の長さで 1 が続く (G0 は 20 µs ごと、B0 は 10 µs ごとに変わる)。16 クロックで変わった回数は 2 進の 30 に対して 16 で、ほぼ半分である
- 15 の次の 0 (1000 → 0000) も 1 本だけ変わる。2 のべき乗の長さで一周すれば、終わりと初めの間も 1 本である。10 進の 0〜9 のように途中で戻すと、戻る所で 2 本以上が変わる
- 1 本しか変わらないことは、値が正しく届く保証ではない。古い値か新しい値かのどちらかになる、というだけで、どちらかは読む側にはわからない。9-8 の非同期 FIFO は、それでも困らない使い方をする

## シミュレーションでの確かめ

道具は Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`、lint は `--lint-only -Wall` をモジュールごとに) と Icarus Verilog 12.0。回路は `sim/14-gray-counter.v`、テストベンチは `sim/14-gray-counter-tb.v` に置いた。図の波形 (logic フェンスの `edges`) は、実行で書き出した VCD の変化の時刻と 1 本ずつ突き合わせた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (2 つのモジュール) | 警告 0 件 | 2 つとも警告 0 件 | 合った |
| 2 進とグレイの表 | 0〜15 の 16 行 | 出力の `bin=` `gray=` の行 | 合った |
| 変わったビット | 2 進 30・最大 4、グレイ 16・最大 1 | `bin toggles=30 (max 4 per step), gray toggles=16 (max 1 per step)` (2 つのシミュレータで同じ) | 合った |
| グレイ → 2 進 | 全部合う | `gray2bin mismatches=0` | 合った |
| 混ざって読める値 | 2 進 16 通り、グレイ 2 通り | `bin up to 16 values (from 0111), gray up to 2 values` | 合った |
| 図 2 の波形 | B0〜B3・G0〜G3 の `edges` | VCD と一致 | 合った |
| 図 1 のつながり | G3 = B3、XOR 3 個 | ネットリストと一致 | 合った |

「混ざって読める値」は、変わるビットの組み合わせを全部数えた数で、実物で何通りが本当に見えるかは配線の遅れで決まる。実物の FPGA では測っていない。

## 出典

自作。

参考: [グレイコード (Wikipedia)](https://ja.wikipedia.org/wiki/グレイコード)

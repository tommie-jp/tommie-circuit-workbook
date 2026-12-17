---
book: fpga
chapter: 1
id: 1-5
title: always @(*) と case — デコーダ
tier: 50
source: 自作
board: —
device: SIM
hwtest: 2026-12-17
---

# 1-5 always @(*) と case — デコーダ

デコーダは、入力の組み合わせに応じて、出力の 1 本だけを 1 にする回路だ。
2 ビットの入力 a を 4 本の出力 y に直す 2 → 4 デコーダを、`always @(*)` と `case` で書く。
式を 1 行ずつ書く `assign` と違い、入力ごとの出力を表のように並べて書ける。

この題は組まない題で、実体配線図と Analog Discovery 3 は付けない。PC の中だけで動かす (`device: SIM`)。

## 説明

- `always @(*)` は「右辺に出てくる信号のどれかが変わるたびに、中の文を実行し直す」という意味の組み合わせ回路の書き方だ。
  `(*)` は、必要な信号を自動で拾う印になる
- `always` の中で値を入れる信号は、`wire` ではなく `reg` と宣言する。`reg` と書いても、組み合わせ回路なら記憶はしない
- `case (a)` は、a の値ごとに行き先を分ける。各行は `値: 文;` と書く
- **`default:` は、どの行にも当てはまらないときの値を決める。** a は 2 ビットなので 0〜3 で全部の値を書き尽くしているが、
  それでも `default` を置く。あとで a を広げたり、書き漏れたりしたとき、出力が決まらない入力があると、
  回路は「前の値を覚えておく」記憶素子 (ラッチ) になってしまうからだ。1-13 でこの失敗を実際に起こして見る
- `always @(*)` の中の代入は `=` (ブロッキング代入) で書く。順序回路の `<=` は 2-2 で使い分ける

## 論理図

図 1 はゲートで描いたデコーダだ。a1・a0 とそれぞれを反転した線を 4 本用意し、
その中から 2 本ずつを AND に入れる。4 つの AND のどれが 1 になるかが、a の値で決まる。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/01-combinational/circuit/05-case-decoder.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 2 ビットから 4 本へのデコーダ
parts:
  a1: port 1,2
  a0: port 1,4
  N1: not 6,2
  N2: not 13,4
  Y0: and 21,8
  Y1: and 21,12
  Y2: and 21,16
  Y3: and 21,20
  y0: port 26,8
  y1: port 26,12
  y2: port 26,16
  y3: port 26,20
wires:
  - 1,2 -- 4,2
  - 4,2 -- 4,20
  - 4,2 -- N1.in
  - N1.out -- 9,2
  - 9,2 -- 9,12
  - 1,4 -- 12,4
  - 12,4 -- 12,20
  - 12,4 -- N2.in
  - N2.out -- 16,4
  - 16,4 -- 16,16
  - 9,8 |- Y0.a
  - 9,12 |- Y1.a
  - 4,16 |- Y2.a
  - 4,20 |- Y3.a
  - 16,8 |- Y0.b
  - 12,12 |- Y1.b
  - 16,16 |- Y2.b
  - 12,20 |- Y3.b
  - Y0.out -- 26,8
  - Y1.out -- 26,12
  - Y2.out -- 26,16
  - Y3.out -- 26,20
style:
  grid: off
  pitch: 1.2
```

</details>

- a1・a0 の縦線から横に伸びる線は、交わる所に黒丸が無い限りつながっていない。黒丸がある所だけで枝分かれしている
- Y0 は a1 も a0 も 0 のとき (入力の反転どうしの AND)、Y3 は両方 1 のときに 1 になる
- Y1 は a1 が 0 で a0 が 1 のとき、Y2 は a1 が 1 で a0 が 0 のときに 1 になる

## Verilog

```verilog
// decoder2to4.v
module decoder2to4 (
    input  wire [1:0] a,
    output reg  [3:0] y
);
    always @(*) begin
        case (a)
            2'd0:    y = 4'b0001;
            2'd1:    y = 4'b0010;
            2'd2:    y = 4'b0100;
            2'd3:    y = 4'b1000;
            default: y = 4'b0000;
        endcase
    end
endmodule
```

- 各行の右辺の `4'b0001` は「4 ビットの 2 進数の 0001」の書き方。`4'b0001` と `4'd1` は同じ値で、ここではどの 1 本が 1 かを見せるために 2 進数で書いた
- 出力 y の最下位ビット (`y[0]`) が図の Y0 に当たる

## 動かす

```cpp
// tb_decoder2to4.cpp
#include <cstdio>
#include "Vdecoder2to4.h"

int main() {
    Vdecoder2to4 top;
    std::printf("# a y\n");
    for (int a = 0; a < 4; a++) {
        top.a = a;
        top.eval();
        std::printf("%x %x\n", top.a, top.y);
    }
    return 0;
}
```

```bash
# WSL2 の bash
verilator --lint-only -Wall decoder2to4.v
verilator -Wall --cc --exe --build decoder2to4.v tb_decoder2to4.cpp
./obj_dir/Vdecoder2to4
```

a を 0 から 3 まで順に与えた結果 (16 進) は次のとおりだった。

```text
# a y
0 1
1 2
2 4
3 8
```

## 計器の設定

組まない題なので、計器は使わない。実行結果をロジックアナライザの画面と同じ形の図 2 に描く。
実機で測った波形ではなく、実行結果から作った計算の図で、入力を変えた 1 回を 1 ms と見なして並べた。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/01-combinational/logic/05-case-decoder.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 a を 0 から 3 まで変えたときの y (Verilator の実行結果から作った計算の図)
device: generic
window: 4ms
signals:
  a0: pattern 0101 bit 1ms
  a1: pattern 0011 bit 1ms
  y0: pattern 1000 bit 1ms
  y1: pattern 0100 bit 1ms
  y2: pattern 0010 bit 1ms
  y3: pattern 0001 bit 1ms
buses:
  a: a1 a0 hex
  y: y3 y2 y1 y0 hex
```

</details>

## 見るべき値

| a (2 進) | y (2 進、y3 y2 y1 y0) | 1 になる出力 |
| --- | --- | --- |
| 00 | 0001 | y0 |
| 01 | 0010 | y1 |
| 10 | 0100 | y2 |
| 11 | 1000 | y3 |

- どの行でも、1 になる出力は 1 本だけだ。このような出し方を **ワンホット** と呼ぶ
- 実行結果の y の列 (16 進で 1・2・4・8) が、2 進の 0001・0010・0100・1000 に当たる

## シミュレーションでの確かめ

道具は Verilator 5.042 (本文のテストベンチ `sim/05-case-decoder-tb.cpp` を `--cc --exe --build` で組んで実行) と Icarus Verilog 12.0。回路は `sim/05-case-decoder.v` に置いた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint | 警告なし | 警告なし | 合った |
| a = 0〜3 の y (16 進) | 1・2・4・8 | 同じ | 合った |
| 図 2 のパターン | y0 1000、y1 0100、y2 0010、y3 0001 | 実行結果と一致 | 合った |
| 図 1 のつながり | Y0〜Y3 が a1・a0 とその反転の AND | ネットリストと一致 | 合った |

実行結果の見出し行は `# a y` と出るので、本文の表示に `#` を足した。

## 出典

自作。

参考: [デコーダ (Wikipedia)](https://ja.wikipedia.org/wiki/デコーダ)、[Verilog (Wikipedia)](https://ja.wikipedia.org/wiki/Verilog)

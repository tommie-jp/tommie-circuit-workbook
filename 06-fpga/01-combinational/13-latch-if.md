---
book: fpga
chapter: 1
id: 1-13
title: ラッチを作ってしまう書き方 — else の無い if
tier: 200
source: 自作
board: —
device: SIM
hwtest: 2026-12-17
---

# 1-13 ラッチを作ってしまう書き方 — else の無い if

組み合わせ回路のつもりで `always @(*)` に `if` を書き、`else` を書き忘れると、回路は値を覚える部品 (ラッチ) になる。
0-7 の lint が `LATCH` と言い、1-5 で `default` を書いたのは、これを避けるためだった。
この題では、ラッチになる書き方とならない書き方に同じ入力を入れて、出力が食い違う所を波形で見る。
合成の道具がラッチをどう数えるか、Tang Nano 9K 向けの合成で何が起きるかも確かめる。

この題は組まない題で、実体配線図と Analog Discovery 3 は付けない。PC の中だけで動かす (`device: SIM`)。

## 説明

- `always @(*)` の中では、**どの経路を通っても、左辺の信号すべてに値を入れる**。これが組み合わせ回路の条件だ
- `if (en) q = d;` だけだと、`en` が 0 のとき `q` に何も入らない。Verilog の決まりでは、値を入れなかった `reg` は前の値を保つ。
  前の値を保つには覚える部品が要るので、合成の道具はラッチを置く
- ラッチは `en` が 1 の間は `d` をそのまま通し (透明)、`en` が 0 になった瞬間の値を保つ。2-1 の D フリップフロップは
  クロックの立ち上がりの瞬間だけ取り込むので、別の部品だ
- ラッチは、同期の回路で使うとタイミングの解析が難しくなり、FPGA でも作れない・作りにくいことが多い。**意図せずできたラッチは間違い**と考える
- 直し方は 2 つ。`else` を書くか、`if` の前に既定値を入れる (0-7 の `good.v`)。どちらも、どの経路でも値が決まる
- `else` があっても、**片方の枝で別の出力を書き忘れる**と、その出力だけがラッチになる (下の `latch_two`)

## 論理図

図 1 は 1 ビットぶん。上がラッチになる書き方 (`latch_bad`)、下が `else` で 0 を入れた書き方 (`latch_fix`) の合成の結果だ。
`latch_fix` は `q = en ? d : 0` と同じで、AND が 1 つになる。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/01-combinational/circuit/13-latch-if.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 else の無い if はラッチ (上)、else で 0 を入れると AND (下)
parts:
  d: port 2,3
  en: port 2,6
  U1:
    type: ic3
    at: 8,3
    label: D-latch
    pins: [D, EN, Q]
  q_bad: port 12,3
  A1: and 8,8
  q_fix: port 12,8
wires:
  - 2,3 -- 4,3
  - 4,3 -- U1.D
  - 2,6 -- 5,6
  - 5,6 -- 8,6 -- U1.EN
  - 4,3 |- A1.a
  - 5,6 |- A1.b
  - U1.Q -- 12,3
  - A1.out -- 12,8
style:
  pitch: 1.2
```

</details>

- U1 は `en` が 1 の間 `d` を通し、0 の間は覚えた値を出し続ける。`d` が変わっても、`en` が 0 なら `q_bad` は変わらない
- A1 は `en` が 0 なら `d` によらず 0 を出す。覚える物が無いので、出力は今の入力だけで決まる
- 4 ビットの回路では、この組が 4 つ並ぶ (合成の結果も 4 個ずつ。下の表)

## Verilog

```verilog
// latch_bad.v  else の無い if。en が 0 の間、q は前の値を覚える (ラッチになる)
module latch_bad (
    input  wire       en,
    input  wire [3:0] d,
    output reg  [3:0] q
);
    always @(*) begin
        if (en) q = d;
    end
endmodule
```

```verilog
// latch_fix.v  else で 0 を入れる。どの経路でも q が決まるので、組み合わせ回路 (AND) になる
module latch_fix (
    input  wire       en,
    input  wire [3:0] d,
    output reg  [3:0] q
);
    always @(*) begin
        if (en) q = d;
        else    q = 4'd0;
    end
endmodule
```

`else` はあるのに、片方の枝で `b` を書き忘れた例。

```verilog
// latch_two.v  else はあるが、else の側で b を書き忘れた (b だけがラッチになる)
module latch_two (
    input  wire       sel,
    input  wire [3:0] x,
    input  wire [3:0] y,
    output reg  [3:0] a,
    output reg  [3:0] b
);
    always @(*) begin
        if (sel) begin
            a = x;
            b = y;
        end else begin
            a = y;
        end
    end
endmodule
```

2 つを並べる箱 `latch_cmp` は、`latch_bad` と `latch_fix` に同じ `en` と `d` を入れ、出力を `q_bad` と `q_fix` に出す
(全文は `sim/13-latch-if.v`)。

## テストベンチ

ラッチは「前の値」を覚えるので、入力を変える順番が結果を決める。時刻の流れを書ける Verilog のテストベンチ (3-6) で、
`en` と `d` を 1 ms ごとに 8 回変える。各段の真ん中 (0.5 ms 後) で出力を読む。

```verilog
// tb_latch_cmp.v  en と d を 1 ms ごとに変え、q_bad と q_fix を並べて出す (抜粋)
    reg [7:0] steps [0:7];   // {en, 3'b0, d}
    initial begin
        steps[0] = 8'h13; steps[1] = 8'h15; steps[2] = 8'h05; steps[3] = 8'h09;
        steps[4] = 8'h19; steps[5] = 8'h1c; steps[6] = 8'h02; steps[7] = 8'h07;
        $display("# t_ms en d q_bad q_fix");
        for (i = 0; i < 8; i = i + 1) begin
            en = steps[i][4];
            d  = steps[i][3:0];
            #0.5;
            $display("%0d %b %h %h %h", i, en, d, q_bad, q_fix);
            #0.5;
        end
        $finish;
    end
```

## 動かす

```bash
# WSL2 の bash
verilator --lint-only -Wall --top-module latch_bad latch_bad.v
verilator --lint-only -Wall --top-module latch_two latch_two.v
verilator --lint-only -Wall --top-module latch_fix latch_fix.v
iverilog -g2005 -o latch.vvp latch_cmp.v latch_bad.v latch_fix.v tb_latch_cmp.v
vvp -n latch.vvp
```

lint は `latch_bad` と `latch_two` で `LATCH` を 1 件ずつ出し、終了コード 1 だった。`latch_fix` は警告なしで通った。

```text
%Warning-LATCH: latch_bad.v:7:5: Latch inferred for signal 'q' (not all control paths of combinational always assign a value)
%Warning-LATCH: latch_two.v:9:5: Latch inferred for signal 'b' (not all control paths of combinational always assign a value)
```

`latch_two` で言われたのは `b` だけで、両方の枝で書いた `a` はラッチにならない。実行結果は次のとおり。

```text
# t_ms en d q_bad q_fix
0 1 3 3 3
1 1 5 5 5
2 0 5 5 0
3 0 9 5 0
4 1 9 9 9
5 1 c c c
6 0 2 c 0
7 0 7 c 0
```

## シミュレーションの波形

組まない題なので、計器は使わない。実行結果をロジックアナライザの画面と同じ形の図 2 に描く。
実機で測った波形ではなく、実行結果から作った計算の図で、1 段を 1 ms とした。カーソル X1・X2 は 2.5 ms と 3.5 ms に置いた。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/01-combinational/logic/13-latch-if.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 en が 0 の間 q_bad は 5 のまま、q_fix は 0 (実行結果から作った図)
device: generic
window: 8ms
axis: ms
signals:
  en: pattern 11001100 bit 1ms
  d0: pattern 11111001 bit 1ms
  d1: pattern 10000011 bit 1ms
  d2: pattern 01100101 bit 1ms
  d3: pattern 00011100 bit 1ms
  qb0: pattern 11111000 bit 1ms
  qb1: pattern 10000000 bit 1ms
  qb2: pattern 01110111 bit 1ms
  qb3: pattern 00001111 bit 1ms
  qf0: pattern 11001000 bit 1ms
  qf1: pattern 10000000 bit 1ms
  qf2: pattern 01000100 bit 1ms
  qf3: pattern 00001100 bit 1ms
buses:
  d: d3..d0 hex
  q_bad: qb3..qb0 hex
  q_fix: qf3..qf0 hex
cursors: [2.5ms, 3.5ms]
```

</details>

## 見るべき値 (実行結果)

| 時刻 | en | d | q_bad | q_fix | 読み方 |
| --- | --- | --- | --- | --- | --- |
| 0〜1 ms | 1 | 0x3 | 0x3 | 0x3 | en が 1 の間は、どちらも d をそのまま出す |
| 1〜2 ms | 1 | 0x5 | 0x5 | 0x5 | 同上 |
| 2〜3 ms (X1) | 0 | 0x5 | 0x5 | 0x0 | en が 0 になった。q_bad は 5 を覚え、q_fix は 0 |
| 3〜4 ms (X2) | 0 | 0x9 | 0x5 | 0x0 | **d が 9 に変わっても q_bad は 5 のまま** |
| 4〜6 ms | 1 | 0x9・0xC | 0x9・0xC | 0x9・0xC | en が 1 に戻ると、また d を通す |
| 6〜8 ms | 0 | 0x2・0x7 | 0xC | 0x0 | q_bad は en が 0 になる直前の C を覚えている |

- X1 と X2 の間で、`d` は 0x5 から 0x9 に変わった。`q_fix` はどちらも 0x0 で、`q_bad` はどちらも 0x5 だ。
  `q_bad` は今の入力 (`en` = 0, `d` = 9) だけでは決まらない。これが「組み合わせ回路ではない」ことの意味だ
- 合成の道具に掛けると、数え方の違いがはっきり出る (`yosys` の `synth` の統計)

| 回路 | 合成の結果 | 読み方 |
| --- | --- | --- |
| `latch_bad` | `$_DLATCH_P_` 4 個 | en が 1 で透明になるラッチが 4 ビットぶん |
| `latch_two` | `$_DLATCH_P_` 4 個 + `$_MUX_` 4 個 | `b` の 4 ビットがラッチ、`a` は sel で選ぶマルチプレクサ |
| `latch_fix` | `$_AND_` 4 個 | 図 1 の下の AND が 4 つ |

- Tang Nano 9K 向けの `synth_gowin` (Yosys 0.70+16) は、`latch_bad` をラッチの部品 `DL` 4 個にして、エラーを出さずに終わった。
  `latch_fix` は LUT2 が 4 個。**合成が通っても、ラッチが無いとは限らない。**メーカーの道具 (Gowin EDA) でどうなるかは確かめていない
- ラッチの警告は 2 か所で出る。lint (`LATCH`) と、合成のログ (`Latch inferred for signal`)。
  いちばん早く知らせるのは lint なので、0-7 のとおり `-Wall` で警告 0 にしてから先へ進む

## FPGA に載せると

シミュレーションと実機が食い違う場面が 1 つある。**`en` が下がるのと同時に `d` が変わるとき**だ。
`latch_bad` を Tang Nano 20K に載せ、`en` と `d` を同じクロックで変えて、4 ビットを 1 クロックずつ記録した (2026-12-17)。

| | `en` が 1 → 0、`d` が 0x2 → 0xC になったとき、`q_bad` に残る値 |
| --- | --- |
| シミュレーション | 前の値 (0x2) |
| Tang Nano 20K | 新しい値 (0xC) |

`en` と `d` は別の配線を通るので、ラッチに着く時刻が同じにならない。`en` の 0 が遅れて着けば、その間に `d` の新しい値が通り抜ける。
どちらが先に着くかは配置配線で変わり、Verilog の字には書いていない。FF なら、道具がこの時間を調べて知らせる (9-1)。
閉じる瞬間だけ `d` を変えないようにすると、実機とシミュレーションは 1 クロックも違わずに一致した。

## シミュレーションでの確かめ

道具は Icarus Verilog 12.0、Verilator 5.042、Yosys 0.70+16。回路は `sim/13-latch-if.v` (4 つの module)、
テストベンチは `sim/13-latch-if-tb.v` に置いた。sim の 1 ファイルに module を並べたので、lint は `-Wno-DECLFILENAME` を足して module ごとに掛けた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`latch_bad`・`latch_two`) | `LATCH` 1 件ずつ (`q`・`b`) | 同じ。終了コード 1 | 合った |
| lint (`latch_fix`) | 警告なし | 警告なし | 合った |
| 実行結果 8 段 (`vvp`) | 本文の表 | 同じ | 合った |
| 同じテストベンチを Verilator で | 本文の表 | `--binary --timing` で組んで同じ 8 行 | 合った |
| `synth` の統計 | 4 / 4 + 4 / 4 | `$_DLATCH_P_` 4、`$_DLATCH_P_` 4 + `$_MUX_` 4、`$_AND_` 4 | 合った |
| `synth_gowin` | `latch_bad` は `DL` 4 個、`latch_fix` は LUT2 4 個 | DL 4 個 (IBUF 5・OBUF 4)、LUT2 4 個 (IBUF 5・OBUF 4) | 合った |
| 図 2 のパターン | en・d・q_bad・q_fix | 実行結果から作った並びと一致 | 合った |

Verilator で同じテストベンチを回すときは、`latch_bad` の `LATCH` で止まらないよう `-Wno-LATCH` を足した (わざと作ったラッチなので)。

## 出典

自作。警告の名前と意味は [Verilator のマニュアル](https://veripool.org/guide/latest/) の「Errors and Warnings」による。

参考: [ラッチ回路 (Wikipedia)](https://ja.wikipedia.org/wiki/%E3%83%A9%E3%83%83%E3%83%81%E5%9B%9E%E8%B7%AF)

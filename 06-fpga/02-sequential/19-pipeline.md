---
book: fpga
chapter: 2
id: 2-19
title: パイプライン — 長い組み合わせをレジスタで切る
tier: 200
source: 自作
board: —
device: SIM
hwtest: 2026-12-17
---

# 2-19 パイプライン — 長い組み合わせをレジスタで切る

同期回路のクロックの周期は、**レジスタからレジスタまでの組み合わせ回路のうち、いちばん遅い経路**で決まる。
1 つのクロックの間に、信号がその経路を通り抜けて次のレジスタに間に合わなければならないからである (9-1・9-3)。
加算器を何段もつなぐと経路が長くなり、クロックを速くできない。

**パイプライン**は、長い経路の途中にレジスタを入れて、経路を短く切る方法である。洗濯機と乾燥機を並べて、1 回目の乾燥の間に 2 回目を洗うのと同じで、
1 組の答えが出るまでの時間 (**レイテンシ**、クロックの数) は増えるが、毎クロック 1 組ずつ入れて毎クロック 1 組ずつ出せる (**スループット**は変わらない)。
切った後の経路は短いので、クロックを上げられる。

この題では、4 つの 8 ビットの数の和 `y = a + b + c + d` を、パイプラインなし (`sum4_comb`) とあり (`sum4_pipe`) で書き、

- 答えが同じで、1 クロック遅れて出ること (シミュレーション)
- いちばん長い経路の段数と、増えたフリップフロップの数 (Yosys の合成)

を確かめる。クロックの最高の周波数そのものは配置配線をしないと出ないので、9-10 で扱う。

組まない題なので、実体配線図と Analog Discovery 3 は入れない。

## 論理図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/02-sequential/plantuml/19-pipeline.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 sum4_comb は加算器 2 段の間にレジスタが無い。sum4_pipe は 1 段目の後ろに s0・s1 のレジスタを入れた

package "sum4_comb (レジスタ 2 段)" {
  rectangle "a b c d" as I1
  rectangle "ra rb rc rd\n(段 1)" as R1 #FFF8E1
  rectangle "ra + rb\nrc + rd" as A1 #E6F4EA
  rectangle "+" as B1 #E6F4EA
  rectangle "y\n(段 2)" as Y1 #FFF8E1
  I1 --> R1
  R1 --> A1
  A1 --> B1 : 長い経路
  B1 --> Y1
}

package "sum4_pipe (レジスタ 3 段)" {
  rectangle "a b c d" as I2
  rectangle "ra rb rc rd\n(段 1)" as R2 #FFF8E1
  rectangle "ra + rb\nrc + rd" as A2 #E6F4EA
  rectangle "s0 s1\n(段 2)" as S2 #FFF8E1
  rectangle "s0 + s1" as B2 #E6F4EA
  rectangle "y\n(段 3)" as Y2 #FFF8E1
  I2 --> R2
  R2 --> A2
  A2 --> S2 : 短い経路
  S2 --> B2
  B2 --> Y2 : 短い経路
}
@enduml
```

</details>

## Verilog

```verilog
// パイプラインなし: 入力のレジスタから出力のレジスタまで、加算器 2 段がつながる
module sum4_comb (
    input            clk,
    input            in_valid,
    input      [7:0] a, b, c, d,
    output reg       out_valid,
    output reg [9:0] y
);
    reg [7:0] ra, rb, rc, rd;
    reg       v1;

    always @(posedge clk) begin
        ra <= a; rb <= b; rc <= c; rd <= d;          // 段 1: 入力を受ける
        v1 <= in_valid;
        y  <= ({2'b00, ra} + {2'b00, rb})
            + ({2'b00, rc} + {2'b00, rd});           // 段 2: 加算器 2 段
        out_valid <= v1;
    end
endmodule

// パイプライン: 加算器の 1 段目の後ろにレジスタを置き、経路を 2 つに切る
module sum4_pipe (
    input            clk,
    input            in_valid,
    input      [7:0] a, b, c, d,
    output reg       out_valid,
    output reg [9:0] y
);
    reg [7:0] ra, rb, rc, rd;
    reg [8:0] s0, s1;
    reg       v1, v2;

    always @(posedge clk) begin
        ra <= a; rb <= b; rc <= c; rd <= d;          // 段 1: 入力を受ける
        v1 <= in_valid;
        s0 <= {1'b0, ra} + {1'b0, rb};               // 段 2: 加算器 1 段
        s1 <= {1'b0, rc} + {1'b0, rd};
        v2 <= v1;
        y  <= {1'b0, s0} + {1'b0, s1};               // 段 3: 加算器 1 段
        out_valid <= v2;
    end
endmodule
```

- 違いは `s0` `s1` の 2 つのレジスタと、`v2` の 1 ビットだけである。`<=` なので、`s0` は前のクロックの `ra + rb`、`y` は前のクロックの `s0 + s1` になる (2-2)。3 つの段が、毎クロック別々の組を計算している
- **`in_valid` も同じ段数だけレジスタで送る**。答えが何クロック目に出るかが段数で変わるので、「この `y` は有効か」の印もいっしょに遅らせる。パイプラインを足したのに印を遅らせ忘れると、1 クロックずれた答えを読む
- 和は最大 255 × 4 = 1020 なので、`y` は 10 ビット、`s0` `s1` は 9 ビット (最大 510) にした。`{2'b00, ra}` は 1-3 の連結で、足す前に幅をそろえて桁あふれを防ぐ

## 動かす

テストベンチ (`sim/19-pipeline-tb.v`) は、2 つの回路に同じ入力を与える。初めに 3 組 (1+2+3+4・10+20+30+40・255×4) を続けて入れ、間を空けてから、
毎クロック 1 組ずつ 1000 組を入れる。出てきた `y` を `out_valid` が 1 のときに順に期待値 (テストベンチで足した和) と比べ、合わない数を数える。

```verilog
// tb_pipeline.v の要所: 出てきた順に期待値と比べる。出力が落ち着いた立ち下がりで読む
    always @(negedge clk) begin
        if (vc) begin
            if (n_c == 0) t_c0 = $time;
            if (yc !== expect_y[n_c]) bad_c = bad_c + 1;
            if (n_c < 3) $display("t=%0d us comb  y=%0d", $time, yc);
            n_c = n_c + 1;
        end
        // vp と yp (sum4_pipe) も同じ
    end
```

```bash
# WSL2 の bash
verilator --lint-only -Wall --top-module sum4_comb pipeline.v      # sum4_pipe も同じく
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_pipeline pipeline.v tb_pipeline.v
./obj_dir/Vtb_pipeline
```

2 つのモジュールを 1 つのファイルに置いたので、頭に `/* verilator lint_off DECLFILENAME */` を書いた。lint は 2 つとも警告 0 件だった。出力は次のとおり。

```text
t=30 us comb  y=10
t=40 us comb  y=100
t=40 us pipe  y=10
t=50 us comb  y=1020
t=50 us pipe  y=100
t=60 us pipe  y=1020
first input taken at 15 us, first comb y at 30 us, first pipe y at 40 us
vectors in=1003 comb out=1003 mismatches=0, pipe out=1003 mismatches=0
```

同じテストベンチを Icarus Verilog 12.0 (`iverilog -g2012`、3-6) でも回し、8 行とも同じ出力になった。

合成は Yosys 0.70+16 で 2 通りに行った。段数は、LUT を 4 入力に決めた汎用の合成 (`synth -lut 4`) の後の `ltp -noff` (フリップフロップで切った、いちばん長い経路の LUT の数) で数えた。
フリップフロップと部品の数は `synth_gowin` (Tang Nano 9K の GW1NR-9 向け) の `stat` で数えた。

```bash
# WSL2 の bash
yosys -p "read_verilog pipeline.v; hierarchy -top sum4_comb; synth -top sum4_comb -lut 4; ltp -noff; stat"
yosys -p "read_verilog pipeline.v; hierarchy -top sum4_comb; synth_gowin -top sum4_comb; stat"
```

## シミュレーションの波形

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/02-sequential/logic/19-pipeline.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 OUT_C は 25 us から、OUT_P は 1 クロック遅れて 35 us から
device: generic
time: 8us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0
  IN_VALID: edges 0s=0 11us=1 36us=0 76us=1
  OUT_C: edges 0s=0 25us=1 55us=0
  OUT_P: edges 0s=0 35us=1 65us=0
cursors: [30us, 40us]
```

</details>

OUT_C と OUT_P は 2 つの回路の `out_valid` である。76 µs から IN_VALID が 1 なのは、1000 組の入力の始まりである。

## 見るべき値 (シミュレーションを実行して得た値)

最初の 3 組の答えが出た時刻 (VCD の `y` が変わった立ち上がり)。入力は 11 µs (マイクロ秒) に与え、15 µs の立ち上がりで段 1 に入った。

| 入力 | 和 | `sum4_comb` の `y` | `sum4_pipe` の `s0` `s1` | `sum4_pipe` の `y` |
| --- | --- | --- | --- | --- |
| 1, 2, 3, 4 | 10 | 25 µs | 25 µs (3 と 7) | 35 µs |
| 10, 20, 30, 40 | 100 | 35 µs | 35 µs (30 と 70) | 45 µs |
| 255, 255, 255, 255 | 1020 | 45 µs | 45 µs (510 と 510) | 55 µs |

| 項目 | `sum4_comb` | `sum4_pipe` |
| --- | --- | --- |
| レイテンシ (入力が段 1 に入ってから `y` まで) | 1 クロック (15 → 25 µs)。入力からは 2 段 | 2 クロック (15 → 35 µs)。入力からは 3 段 |
| スループット | 毎クロック 1 組 | 毎クロック 1 組 |
| 1003 組の答え | 1003 組、合わない数 0 | 1003 組、合わない数 0 |
| いちばん長い経路 (`synth -lut 4` の `ltp -noff`) | LUT 7 段 | LUT 5 段 |
| フリップフロップ (`synth_gowin`) | `DFF` 44 個 | `DFF` 63 個 (+19 = `s0` `s1` の 18 と `v2` の 1) |
| ほかの部品 (`synth_gowin`) | `ALU` 10、`LUT4` 84、`LUT3` 2、`LUT2` 4、`MUX2_LUT5`〜`MUX2_LUT7` 68 | `ALU` 28 |

- カーソル X1 = 30 µs では OUT_C = 1・OUT_P = 0、X2 = 40 µs では両方 1。同じ入力の答えが、パイプラインの側は 1 クロック (10 µs) 後に出た
- 毎クロック 1 組の 1000 組でも、2 つの回路は 1 組も取りこぼさずに同じ数の答えを出した。出す速さ (スループット) は変わらず、遅れ (レイテンシ) だけが 1 クロック増える
- いちばん長い経路は LUT 7 段から 5 段に縮んだ。半分にならないのは、Yosys が 2 段の加算をまとめて 1 つの多入力の加算として最適化したためで (合成のログの `ALUMACC` の所に、足し算 3 つを 1 つの `$macc` にまとめた行が出る)、切る前の経路が「加算器 2 個ぶん」ちょうどではないからである
- `synth_gowin` では、`sum4_comb` の和が `ALU` (桁上げ専用の回路) に載らず、多くの LUT と MUX になった。`sum4_pipe` は加算器 3 個がそのまま `ALU` 28 個 (9 + 9 + 10 ビット) になった。どちらがクロックを上げられるかは、配置配線をして遅れを出さないと決まらない。配置配線の道具 (nextpnr・Gowin EDA) はこの環境に無いので、最高の周波数は 9-10 で測って書く
- パイプラインの代価は、フリップフロップ 19 個と 1 クロックの遅れである。答えをすぐ次の計算に使う回路 (前の答えに足し込む累算など) は、遅れが増えると 1 クロックで回せなくなる

## シミュレーションでの確かめ

道具は Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`、lint は `--lint-only -Wall` をモジュールごとに)、Icarus Verilog 12.0、Yosys 0.70+16。回路は `sim/19-pipeline.v`、テストベンチは `sim/19-pipeline-tb.v` に置いた。図の波形 (logic フェンスの `edges`) は、実行で書き出した VCD の変化の時刻と 1 本ずつ突き合わせた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (2 つのモジュール) | 警告 0 件 | 2 つとも警告 0 件 | 合った |
| 答え | 1003 組とも期待値どおり | `mismatches=0` が 2 つ (Verilator と Icarus Verilog) | 合った |
| レイテンシ | comb は 25 µs、pipe は 35 µs に最初の `y` | VCD の `yc` `yp` の変化、テストベンチの 30 µs・40 µs (次の立ち下がりで読んだ時刻) | 合った |
| 図 2 の波形 | IN_VALID・OUT_C・OUT_P の `edges` | VCD と一致 | 合った |
| いちばん長い経路 | LUT 7 段と 5 段 | `Longest topological path … (length=7)` と `(length=5)` | 合った |
| フリップフロップと部品 | 表のとおり | `synth_gowin` の `stat` | 合った |

LUT の段数は汎用の 4 入力 LUT で数えた目安で、Tang Nano 9K での遅れ (ns) ではない。実物の FPGA では動かしていない。

## 出典

自作。経路の段数の数え方は Yosys のコマンド `ltp` と `stat`
([コマンドの一覧](https://yosyshq.readthedocs.io/projects/yosys/en/latest/cmd_ref.html)) による。

参考: [パイプライン処理 (Wikipedia)](https://ja.wikipedia.org/wiki/パイプライン処理)

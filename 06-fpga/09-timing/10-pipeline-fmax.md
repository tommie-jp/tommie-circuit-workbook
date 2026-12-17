---
book: fpga
chapter: 9
id: 9-10
title: パイプラインで最高の周波数を上げる
tier: 200
source: 自作
board: —
device: FPGA
hwtest: 2026-12-17
---

# 9-10 パイプラインで最高の周波数を上げる

> [!WARNING]
> **この題の最高の周波数は、すべて PC の配置配線 (nextpnr) の見積りである。実機では測っていない。**
> 値が正しいことは Icarus Verilog で確かめた。合成・配置配線・ビットストリーム作りまで手元の PC で通し、書き込みはしていない。

9-3 で、最高の動作周波数は**一番遅い 1 本の経路**で決まると見た。9-9 では、目標に届かないと FAIL になった。
届かせる手の 1 つが**パイプライン**である。長い組み合わせの途中に FF を入れて経路を短く切り、1 クロックでする仕事を減らす。

この題では、32 ビットの数 8 個の和を、1 クロックで足す回路と、3 段に分けた回路の 2 つで作り、

- 最高の周波数 (nextpnr の見積り)
- 答えが出るまでのクロック数 (レイテンシ)
- 使う FF と LUT の数

を比べる。組まない題 (シミュレーションと配置配線の報告を読む題) なので、実体配線図・Analog Discovery 3・`logic` の図は入れない。

## 説明

- 1 クロックで 8 個を足すと、FF から FF の間に足し算が 7 つ (並べ方によっては 3 段の木) 入る
- 2 個ずつ足して FF で切り、その和を 2 個ずつ足して切り、最後の 1 回を足す。1 段の間には足し算が 1 つだけになる
- **周期は短くなるが、答えは 2 クロック遅れる**。毎クロック新しい 8 個を入れれば、毎クロック 1 つの和が出る (1 秒あたりの仕事の量は、周波数の比で増える)
- 段の間の FF が要る。2 個ずつの和 4 つ (128 ビット) と 4 個ずつの和 2 つ (64 ビット) の 192 個が増える
- 遅れて出る値を、ほかの回路が同じ時刻の物と取り違えないこと。制御の信号も同じ段数だけ遅らせる (2-19)

## ブロック図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/plantuml/10-pipeline-fmax.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 上は 3 段 (1 段に足し算 1 つ)、下は 1 クロックで全部

rectangle "x (FF)\n32 ビット × 8" as X0 #E8F0FE
rectangle "足し算 7 つ\n(1 クロックの中)" as A0 #FFF8E1
rectangle "y (FF)" as Y0 #F3E5F5
X0 --> A0
A0 --> Y0

rectangle "x (FF)\n32 ビット × 8" as X1 #E8F0FE
rectangle "2 個ずつ足す\n4 つ" as P1 #FFF8E1
rectangle "s1 (FF)\n32 × 4" as S1 #F3E5F5
rectangle "2 個ずつ足す\n2 つ" as P2 #FFF8E1
rectangle "s2 (FF)\n32 × 2" as S2 #F3E5F5
rectangle "最後の 1 つ" as P3 #FFF8E1
rectangle "y (FF)" as Y1 #F3E5F5
X1 --> P1
P1 --> S1
S1 --> P2
P2 --> S2
S2 --> P3
P3 --> Y1
@enduml
```

</details>

## Verilog

全文は `sim/10-pipeline.v`。3 段に分けた側の主な所。

```verilog
// sum8_pipe.v (抜き出し)  2 個ずつ足して、段ごとに FF で切る
    always @(posedge clk) begin
        for (i = 0; i < 4; i = i + 1)
            s1[i] <= x[64*i +: 32] + x[64*i + 32 +: 32];   // 1 段目
        s2[0] <= s1[0] + s1[1];                              // 2 段目
        s2[1] <= s1[2] + s1[3];
        y     <= s2[0] + s2[1];                              // 3 段目
    end
```

1 クロックで足す側 (`sum8`) は `y <= x[31:0] + x[63:32] + … + x[255:224];` の 1 行である。

合成で桁を消させないため、最上位 `top_sum8` (`sim/10-pipeline-top.v`) は 256 ビットのシフトレジスタに 1 本のピン (`si`) から 1 ビットずつ入れ、
和の 32 ビットの XOR を 1 本のピン (`so`) に出す。`PIPE` が 0 なら `sum8`、1 なら `sum8_pipe` を使う。制約は `sim/10-pipeline.cst`。

## テストベンチ

`sim/10-pipeline-tb.v`。27 MHz で、同じ `x` を 2 つの回路に入れる。1 回目は 1 を 8 個 (和 8)、2 回目は 0xFFFFFFFF を 8 個
(あふれて 0xFFFFFFF8)、残り 10 回は `$random`。`sum8` は 1 クロック後、`sum8_pipe` は 3 クロック後の出力を、テストベンチで計算した和と比べる。

```bash
# WSL2 の bash
iverilog -g2012 -Wall -o sum8.out sum8.v tb_sum8.v
vvp -n sum8.out
```

```text
クロック 2: sum8 = 0x00000008
クロック 3: sum8 = 0xfffffff8
クロック 4: sum8_pipe = 0x00000008
クロック 5: sum8_pipe = 0xfffffff8
合っていた回数 24、違っていた回数 0
```

「クロック N」は始めから N 番目の立ち上がり。1 回目の `x` は 1 番目の立ち上がりの後に入れたので、`sum8` は 2 番目の立ち上がりで和を出した。
同じ値が、`sum8_pipe` ではちょうど 2 クロック遅れて出た。12 回 × 2 つの回路で 24 回とも合った。

## 合成と配置配線

OSS CAD Suite の Yosys 0.70+16 と nextpnr-himbaechel 0.11.1-179 (`--freq 27`)。`PIPE` は Yosys の `chparam` で変える (9-3)。

```bash
# WSL2 の bash
yosys -p "read_verilog top_sum8.v sum8.v; chparam -set PIPE 1 top_sum8; \
          synth_gowin -top top_sum8 -json s1.json"
nextpnr-himbaechel --json s1.json --write ps1.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=sum8.cst --freq 27
```

| 回路 | 最高の周波数 | 一番遅い経路 | LUT4 | ALU | DFF | レイテンシ |
| --- | --- | --- | --- | --- | --- | --- |
| `sum8` (1 クロック) | 77.15 MHz | 12.96 ns (論理 7.29 + 配線 5.67) | 589 | 34 | 288 | 1 クロック |
| `sum8_pipe` (3 段) | 147.97 MHz | 6.76 ns (論理 4.63 + 配線 2.13) | 251 | 238 | 480 | 3 クロック |

- 最高の周波数は 1.92 倍になった。段を 3 つにしても 3 倍にはならない。1 段に残った 32 ビットの足し算 1 つ (桁上げの鎖、9-3) と、FF の clk-to-q・setup が残るから
- DFF は 192 個増えた (288 → 480)。ちょうど `s1` の 128 と `s2` の 64
- **LUT4 は減った** (589 → 251)。1 行の式は Yosys が 8 個をまとめた 1 つの足し算 (`$macc`) にし、多くを LUT で組んだ。
  2 個ずつの `+` は、Gowin の桁上げの鎖 (ALU) に乗った (34 → 238)。書き方で、道具が使う部品が変わる
- 配線の遅れが 5.67 ns から 2.13 ns に減った。小さな足し算は狭い場所に収まり、線が短くなる
- 27 MHz (周期 37.04 ns) なら、どちらでも間に合う。パイプラインが要るのは、目標が 77 MHz を超えるとき (9-9 の FAIL を PASS にしたいとき) である

`gowin_pack` で 2 つともビットストリームができた (書き込みは未実行)。

## 見るべき値

| 項目 | 値 | どこで得たか |
| --- | --- | --- |
| 和が合った回数 | 24 / 24 | Icarus Verilog |
| `sum8_pipe` の遅れ | `sum8` より 2 クロック | 同上 |
| 最高の周波数 | 77.15 MHz → 147.97 MHz | nextpnr 0.11.1-179 の見積り (`--seed` 既定) |
| DFF の数 | 288 → 480 | 同上 |
| 実機の最高の周波数 | 測って書く | 9-3 の「実機で確かめるなら」の手順 (PLL で上げる) |

## シミュレーションでの確かめ

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (Verilator 5.042、`-Wall`、`top_sum8` を `PIPE` 0 と 1 で) | 警告 0 件 | 0 件 (`-Wno-DECLFILENAME` を足した) | 合った |
| テストベンチ (Icarus Verilog 12.0、`-Wall`) | 本文の `text` の 5 行 | 同じ | 合った |
| 配置配線 (`PIPE` = 0・1) | 表の最高の周波数・経路・LUT4・ALU・DFF | 同じ (配線の後の最後の `Max frequency` の行。配置の直後の見積りは 100.39・130.55 MHz) | 合った |
| `$macc` | 1 行の式が 1 つの足し算にまとめられる | Yosys の `ALUMACC` の段で `creating $macc model` が `sum8` の `+` に出た | 合った |
| `gowin_pack` | ビットストリームができる | 2 つとも `.fs` ができた | 合った |

確かめていない数: 実機の最高の周波数。`--seed` を変えたときのばらつき (9-3 では 2〜3 割動いた)。

## 出典

自作。パイプラインで組み合わせの経路を切る手は、ディジタル回路の設計の定番である。

参考: [Pipeline (computing) (Wikipedia)](https://en.wikipedia.org/wiki/Pipeline_(computing))、[nextpnr](https://github.com/YosysHQ/nextpnr)、[Icarus Verilog](https://steveicarus.github.io/iverilog/)

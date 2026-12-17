---
book: fpga
chapter: 6
id: 6-10
title: valid と ready の受け渡し
tier: 200
source: 自作
board: —
device: SIM
hwtest: 2026-12-17
---

# 6-10 valid と ready の受け渡し

この題は実体配線図と Analog Discovery 3 の図を付けない。PC のシミュレーションだけで動かす題で、組む物が無いから。

回路の 2 つの部分がデータを 1 語ずつ渡すとき、送る側も受ける側も、いつでも動けるとは限らない。
送る側はまだデータが無いことがあり、受ける側は前の語を片付けている最中のことがある。
そこで、2 本の信号で「渡せる」と「受けられる」を言い合う。

| 信号 | 向き | 意味 |
| --- | --- | --- |
| `valid` | 送る側 → 受ける側 | 今 `data` に載っている語は本物 |
| `ready` | 受ける側 → 送る側 | 今のクロックで受けられる |
| `data` | 送る側 → 受ける側 | 渡す語 |

**`valid` と `ready` が両方 1 のクロックの立ち上がりで 1 語が渡る。** どちらかが 0 なら何も渡らず、次のクロックにやり直す。
この形は Arm の AMBA AXI など多くのバスの基本の約束で、UART の送信器 (7-1) に字を渡すときや、FIFO (10-3・7-10) をつなぐときにも同じ形を使う。

約束は 3 つある。

1. 送る側は、`valid` を 1 にしたら、渡し終えるまで `valid` を下げず、`data` も変えない
2. 送る側は、`ready` を待ってから `valid` を出してはいけない (`valid` を `ready` から作らない)。両方が相手を待つと止まり、組み合わせ回路の輪もできる
3. 受ける側は、`ready` を `valid` から作ってよい。ただし `ready` を 1 にしたら、そのクロックの語を必ず受ける

この題では、送る側と受ける側の間に **1 段のレジスタ** (パイプラインの段) を挟む。段は、受ける側から見れば受け手、先から見れば送り手で、2 つの約束を同時に守る小さな状態機械である。3 通りに書き、どれだけ速く流れるかを比べる。

## 3 つの段

| 段 | `in_ready` の作り方 | 速さ (両側が止まらないとき) | 弱み |
| --- | --- | --- | --- |
| `pipe_half` | 空なら 1 (`!full`) | 2 クロックに 1 語 | 遅い |
| `pipe_full` | 空か、今渡す所なら 1 (`!full \|\| out_ready`) | 1 クロックに 1 語 | `out_ready` から `in_ready` へ組み合わせ回路で抜ける |
| `pipe_skid` | 予備のレジスタが空なら 1 (`!sv`) | 1 クロックに 1 語 | レジスタが 2 倍 |

`pipe_full` は、段を何十段もつなぐと、一番後ろの `ready` が全部の段を組み合わせ回路で抜けて一番前まで届く。1 クロックの中で通る道が長くなり、クロックを上げられない (9-3・9-10)。
`pipe_skid` (スキッドバッファ) は、`in_ready` をレジスタの出力だけで作るので、この道が段ごとに切れる。代わりに、先が止まったことを知るのが 1 クロック遅れ、その 1 クロックに来た語を予備のレジスタに逃がす。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/06-state-machines/plantuml/10-valid-ready.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title 図1 pipe_skid の 3 つの状態。予備が埋まっている間だけ in_ready = 0

[*] --> 空 : リセット
空 : out_valid = 0
空 : in_ready = 1
本 : out_valid = 1
本 : in_ready = 1
本と予備 : out_valid = 1
本と予備 : in_ready = 0
空 --> 本 : 受けた
本 --> 本 : 受けて渡した
本 --> 空 : 渡して受けない
本 --> 本と予備 : 受けて渡せない
本と予備 --> 本 : 渡した (予備を本へ)
@enduml
```

</details>

状態のレジスタは「本が埋まっている」`mv` と「予備が埋まっている」`sv` の 2 ビットで、`mv` = 0 かつ `sv` = 1 は来ない。何も起きないクロックの、自分へ戻る矢印は省いた。

## Verilog

3 つの段は `sim/10-valid-ready.v` にある。ポートは 3 つとも同じで、`in_` が受ける側、`out_` が渡す側。ここには `pipe_skid` だけを載せる。

```verilog
// (3) スキッドバッファ: 予備のレジスタを 1 つ持ち、in_ready をフリップフロップから出す。毎クロック 1 語
module pipe_skid #(parameter W = 8) (
    input              clk, rst,
    input              in_valid,
    output             in_ready,
    input      [W-1:0] in_data,
    output             out_valid,
    input              out_ready,
    output     [W-1:0] out_data
);
    reg         mv, sv;                              // 本のレジスタと予備のレジスタが埋まっているか
    reg [W-1:0] md, sd;
    assign in_ready  = !sv;                          // 予備が空なら受ける (レジスタの出力だけで決まる)
    assign out_valid = mv;
    assign out_data  = md;
    always @(posedge clk)
        if (rst) begin
            mv <= 1'b0;
            sv <= 1'b0;
        end else if (!mv || out_ready) begin         // 本のレジスタが空くか、渡す
            if (sv) begin
                md <= sd;  mv <= 1'b1;  sv <= 1'b0;  // 予備を先に出す
            end else begin
                md <= in_data;  mv <= in_valid;
            end
        end else if (in_valid && in_ready) begin     // 先が止まった: 来た 1 語を予備に逃がす
            sd <= in_data;  sv <= 1'b1;
        end
endmodule
```

- 本のレジスタが空くクロックに予備が埋まっていれば、予備を先に本へ移す。このとき `in_ready` は 0 なので、入口からは何も来ない。語の順が入れ替わらない
- 先が止まったクロック (`mv` = 1、`out_ready` = 0) に入口から来た語は、予備に入れる。予備が埋まると次のクロックから `in_ready` が 0 になる
- `pipe_half` は 1 ビットの `full` だけの段で、満杯の間は `in_ready` = 0、渡したクロックに空になる。満杯と空を 1 クロックずつ行き来するので 2 クロックに 1 語になる

## 試験 — 約束を見張り、速さを数える

試験 `sim/10-valid-ready-tb.v` は、3 つの段に同じ送り手と受け手をつなぎ、同じでたらめな止まり方で 10 万クロックずつ回す。

- 送り手は 0, 1, 2, … を送る。でたらめに決めた割合で `valid` を出し、出したら渡すまで下げない (約束 1)
- 受け手は、決めた割合でクロックごとに `ready` を出す
- 見張りは、段の出口で、(a) 前のクロックに `out_valid` = 1・`out_ready` = 0 だったのに `out_valid` が下がったか `out_data` が変わった、(b) 受けた語が 0, 1, 2, … の順でない (抜けた・重なった)、を数える
- 見張りが働くことを確かめるため、満杯でも上書きする壊れた段 (`pipe_bad`) も同じ試験に掛ける

```bash
# WSL2 の bash
iverilog -g2012 -o tb sim/10-valid-ready.v sim/10-valid-ready-tb.v && vvp -n tb
```

```text
valid 100% ready 100%: words/clock half 0.499 full 0.999 skid 0.999, errors 0 0 0
valid 100% ready 50%: words/clock half 0.334 full 0.502 skid 0.502, errors 0 0 0
valid 50% ready 100%: words/clock half 0.400 full 0.500 skid 0.500, errors 0 0 0
valid 70% ready 70%: words/clock half 0.395 full 0.567 skid 0.588, errors 0 0 0
broken stage (valid 70% ready 70%): errors 58583
PASS
```

- 両側が止まらないとき、`pipe_half` は 0.499 語/クロック (2 クロックに 1 語)、ほかの 2 つは 0.999 語/クロック。1 に届かないのは、リセットの後の最初の 1 クロックで段が空だから
- 片側が 50 % しか動かないとき、`pipe_full` と `pipe_skid` は遅い側の 50 % に追いつく。`pipe_half` はそれより遅い
- 両側が 70 % でばらばらに止まると、語を 2 つ持てる `pipe_skid` が 0.588 で一番速い。止まり方の凸凹を予備が吸う
- 約束の破れと順番の違いは、3 つの段とも 0。壊れた段では 58 583 回見つかり、見張りが働いている

## シミュレーションの波形

送り手はいつも `valid` = 1、受け手は 5〜6 クロック目と 11 クロック目に `ready` を下げる。`pipe_skid` の両側を `sim/10-valid-ready-wave-tb.v` で書き出した。1 クロックを 1 ms と置いた仮の目盛。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/06-state-machines/logic/10-valid-ready.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 先が止まると、来た 1 語を予備に逃がし、1 クロック遅れて in_ready を下げる
device: generic
window: 20ms
signals:
  CLK: clock 1kHz
  IN_VALID: high
  IN_READY: edges 0s=1 6ms=0 8ms=1 12ms=0 13ms=1
  ID: counter bits 5 on CLK rising sequence 0 1 2 3 4 5 6 6 6 7 8 9 10 10 11 12 13 14 15 16
  SKID: edges 0s=0 6ms=1 8ms=0 12ms=1 13ms=0
  OUT_VALID: edges 0s=0 1ms=1
  OUT_READY: edges 0s=1 5ms=0 7ms=1 11ms=0 12ms=1
  OD: counter bits 4 on CLK rising sequence 0 0 1 2 3 4 4 4 5 6 7 8 8 9 10 11 12 13 14 15
buses:
  IN_DATA: ID4..ID0 dec
  OUT_DATA: OD3..OD0 dec
cursors: [5.5ms, 6.5ms]
trigger: CLK rising at 0s
```

</details>

- X1 (5.5 ms) は受け手が止まった最初のクロック。`OUT_DATA` の 4 は渡らないが、`IN_READY` はまだ 1 で、入口の 5 を受けて予備に入れる (`SKID` が 1 になるのは次のクロック)
- X2 (6.5 ms) で `IN_READY` が 0 になる。送り手は 6 を載せたまま、8 ms に受け取られるまで待つ (約束 1)。ΔX = 1 ms が、先が止まったことを入口が知るまでの遅れ
- 7 ms に受け手が戻ると 4 が渡り、8 ms に予備の 5 が本へ移って渡る。語は 0 から順に抜けずに出る
- 0 ms の `OUT_DATA` はまだ何も載っていない (`out_valid` = 0) ので、0 と描いた

## 見るべき値

PC の Icarus Verilog (12.0)・Verilator (5.042)・yosys (0.70+16) で実際に動かして得た値。

| 見る所 | `pipe_half` | `pipe_full` | `pipe_skid` |
| --- | --- | --- | --- |
| 両側が止まらないときの語/クロック | 0.499 | 0.999 | 0.999 |
| 両側が 70 % のときの語/クロック | 0.395 | 0.567 | 0.588 |
| 約束の破れ・抜け・重なり (40 万クロック) | 0 | 0 | 0 |
| `in_ready` が `out_ready` から組み合わせで決まるか | いいえ | はい | いいえ |
| `synth_gowin` の FF / LUT (W = 8) | 9 / 3 | 9 / 4 | 18 / 16 |

FF は DFFE・DFFR・DFFRE の合計、LUT は LUT1〜LUT4 の合計 (`pipe_skid` にはこのほかに MUX2_LUT5 が 1 個)。

## シミュレーションでの確かめ

本文の `pipe_skid` は `sim/10-valid-ready.v` の写しで、試験と図2 は `sim/10-valid-ready-tb.v`・`sim/10-valid-ready-wave-tb.v` を走らせた出力である。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`verilator --lint-only -Wall`) | 警告なし | 3 つの段とも 0 件 | 合った |
| 試験 (Icarus Verilog 12.0) | 本文の 6 行 | 同じ 6 行 | 合った |
| 同じ試験 (Verilator 5.042、`--binary --timing`) | `PASS`、両側 100 % で 0.499・0.999・0.999 | `PASS`、同じ 3 つ。`$random` の並びが違うので 70 % の行は 0.395・0.569・0.590 | 合った |
| 図2 の 20 クロック | レーンと 2 本のバスの値 | 全クロックで同じ | 合った |
| FF / LUT (`yosys -p "read_verilog 10-valid-ready.v; synth_gowin -top pipe_skid; stat"` ほか 2 つ) | 表のとおり | 同じ | 合った |

Fmax (どこまでクロックを上げられるか) は、配置配線の道具 (nextpnr や Gowin EDA) が手元に無いので出していない。
`pipe_full` の長い道は、段をつないで Tang Nano 9K に配置配線すると測れる (測って書く)。

## 出典

自作。`valid` と `ready` で 1 語ずつ渡す約束は、Arm の [AMBA AXI](https://developer.arm.com/documentation/ihi0022/latest/) の各チャネルの VALID / READY と同じ形 (約束 1 と 2 はその仕様にある)。
スキッドバッファは、パイプラインの `ready` の道を切る定番の作り方である。

---
book: fpga
chapter: 6
id: 6-11
title: 定義していない状態から戻る
tier: 200
source: 自作
board: —
device: SIM
---

# 6-11 定義していない状態から戻る

この題は実体配線図と Analog Discovery 3 の図を付けない。PC のシミュレーションと合成だけで確かめる題で、組む物が無いから。

5 つの状態を 3 ビットのレジスタに入れると、5・6・7 の 3 つの符号が余る。リセットの後は通らないはずの符号だが、
電源の乱れ、雑音、宇宙線でフリップフロップが 1 つ化けると、状態のレジスタはそこへ落ちうる。
落ちた先から戻れなければ、回路はリセットを掛けるまで止まったままになる。

6-5 では、RTL (Verilog の本文) の `default` の行が次のクロックで S0 へ戻すことを確かめた。
この題では一歩進めて、**合成した後の回路でもそれが残るか**を調べる。答えは「道具しだいで消える」で、
yosys は状態の符号をワンホットに付け替え、`default` の行を捨てた。

## 調べる状態機械

赤で待ち、`go` で青 → 青 → 黄 → 赤と一回りして待ちに戻る。信号機の一回りを短くした物である。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/06-state-machines/plantuml/11-undefined-state.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title 図1 5 つの状態 (S0〜S4) と、定義していない 3 つの符号 (5・6・7)

[*] --> S0 : リセット
S0 : 赤 (待つ)
S1 : 青
S2 : 青
S3 : 黄
S4 : 赤
S0 --> S1 : go
S1 --> S2
S2 --> S3
S3 --> S4
S4 --> S0
state "5・6・7" as U
U : 灯は全部消える
U --> S0 : default (cycle5)
U --> U : default が空 (cycle5_stay)
@enduml
```

</details>

## Verilog

`sim/11-undefined-state.v` に 3 つを置いた。`cycle5` は 6-1 の形のまま、`default` で S0 に戻す。

```verilog
// (1) default で S0 に戻す
module cycle5 (
    input  clk, rst, go,
    output red, yellow, green
);
    localparam [2:0] S0 = 3'd0, S1 = 3'd1, S2 = 3'd2, S3 = 3'd3, S4 = 3'd4;
    reg [2:0] st, next;
    always @(posedge clk)
        if (rst) st <= S0;
        else     st <= next;
    always @(*) begin
        next = st;
        case (st)
            S0: if (go) next = S1;
            S1: next = S2;
            S2: next = S3;
            S3: next = S4;
            S4: next = S0;
            default: next = S0;          // 5・6・7 から戻る
        endcase
    end
    assign red    = (st == S0) || (st == S4);
    assign green  = (st == S1) || (st == S2);
    assign yellow = (st == S3);
endmodule
```

ほかの 2 つは、`cycle5` と次の 1 行だけが違う。

| モジュール | 違う行 | ねらい |
| --- | --- | --- |
| `cycle5_stay` | `default: ;` | 書き方の誤り。`next = st;` のままなので、5・6・7 に落ちるとそこに留まる |
| `cycle5_keep` | `(* fsm_encoding = "none" *) reg [2:0] st;` | 合成の道具に「これを状態機械として作り直すな」と伝える印 (yosys の属性) |

Verilator の lint (`-Wall`) は 3 つとも警告を出さない。`cycle5_stay` の誤りは lint では見つからない。

## 合成すると何が起きるか

`sim/11-undefined-state-syn.ys` で、`cycle5` と `cycle5_keep` を yosys の汎用の合成 (`synth`) に通し、ゲートの Verilog に書き出した。
`cycle5` の記録 (抜粋) は次のとおり。

```text
Found FSM state register cycle5.st.
  transition:      3'000 2'10 ->      3'001 8'00010010
  ...
Recoding FSM `$fsm$\st$49' from module `\cycle5' using `auto' encoding:
  mapping auto encoding to `one-hot` for this FSM.
  000 -> ----1
  100 -> ---1-
  010 -> --1--
  001 -> -1---
  011 -> 1----
```

- yosys は `st` を状態機械と見て、**リセットから通れる 5 つの符号の矢印だけ**を表にした。5・6・7 から出る矢印 (`default` の行) は表に入らない
- そのうえで、状態を 5 ビットのワンホットに付け替えた (00001 = S0、00010 = S4、00100 = S2、01000 = S1、10000 = S3)。レジスタは 3 ビットから 5 ビットに増え、定義していない符号は 3 個から 27 個に増えた
- `cycle5_keep` は状態機械として拾われず (`FSM_DETECT` に何も出ない)、3 ビットのまま、`default` の行も残った

合成した `cycle5` のゲートの Verilog (`cycle5_syn`) で、S0 のビットの次の値はこうなった (yosys の出力のまま。`rst` は同期リセット)。

```verilog
  assign _05_ = rst | go;
  assign _06_ = st[0] & ~(_05_);
  assign _07_ = _06_ | rst;
  assign _04_ = _07_ | st[1];
  always @(posedge clk)
    st[0] <= _04_;
```

どのビットも「前の状態のビットが 1 なら次に 1」としか書かれていない。5 ビットが全部 0 の符号に落ちると、どのビットも 1 にならず、灯が全部消えたまま止まる。

## 試験 — 符号を 1 つずつ押し込む

試験 `sim/11-undefined-state-tb.v` は、4 つの回路 (RTL の `cycle5`・`cycle5_stay` と、合成した `cycle5_syn`・`cycle5_keep_syn`) について、
リセットの後に状態のレジスタへ符号を 1 つずつ書き込み (`d0.st = code;`)、定義した符号に戻るまでのクロックを数える。50 クロック待って戻らなければ「戻らない」とする。
`go` を押し続ける場合 (1) と押さない場合 (0) の 2 通りを回す。

```bash
# WSL2 の bash
# sim/ の 11-undefined-state.v と 11-undefined-state-syn.ys を作業用のフォルダに写して打つ
yosys -q -s 11-undefined-state-syn.ys     # cycle5_syn.v と cycle5_keep_syn.v ができる
iverilog -g2012 -o tb 11-undefined-state.v cycle5_syn.v cycle5_keep_syn.v 11-undefined-state-tb.v && vvp -n tb
```

```text
go = 1
cycle5           codes  8, undefined  3 (all lamps off  3): back in 1 clock  3, later  0 (max 0), never  0
cycle5_stay      codes  8, undefined  3 (all lamps off  3): back in 1 clock  0, later  0 (max 0), never  3
cycle5_syn       codes 32, undefined 27 (all lamps off  1): back in 1 clock  0, later  0 (max 0), never 27
cycle5_keep_syn  codes  8, undefined  3 (all lamps off  3): back in 1 clock  3, later  0 (max 0), never  0
go = 0
cycle5           codes  8, undefined  3 (all lamps off  3): back in 1 clock  3, later  0 (max 0), never  0
cycle5_stay      codes  8, undefined  3 (all lamps off  3): back in 1 clock  0, later  0 (max 0), never  3
cycle5_syn       codes 32, undefined 27 (all lamps off  1): back in 1 clock  1, later 25 (max 4), never  1
cycle5_keep_syn  codes  8, undefined  3 (all lamps off  3): back in 1 clock  3, later  0 (max 0), never  0
```

- RTL の `cycle5` と、印を付けて合成した `cycle5_keep_syn` は、3 つの符号とも次のクロックで戻る
- `cycle5_stay` は 3 つとも戻らない。灯が全部消えたまま止まる
- 合成した `cycle5_syn` は、`go` を押し続けると 27 個のどれからも戻らない。2 つ以上のビットが立った符号は、立ったまま回り続ける
- `go` を押さなければ 25 個は 4 クロック以内に戻る。2 つの 1 が S0 で待つうちに 1 つに合流するからで、たまたまである。全部 0 の符号からは、`go` に関係なく戻らない

## シミュレーションの波形

`go` を押し続け、4 クロック目の頭で、RTL の `cycle5` に 6 を、合成した `cycle5_syn` に 00101 (S0 と S2 の 2 ビット) を書き込んだ。
`sim/11-undefined-state-wave-tb.v` の出力を写した。1 クロックを 1 ms と置いた仮の目盛。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/06-state-machines/logic/11-undefined-state.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 RTL は 1 クロックで赤に戻る。合成した回路は 2 つの灯が点いたまま回り続ける
device: generic
window: 20ms
signals:
  CLK: clock 1kHz
  POKE: edges 0s=0 4ms=1 5ms=0
  RTL_R: edges 0s=1 1ms=0 5ms=1 6ms=0 9ms=1 11ms=0 14ms=1 16ms=0 19ms=1
  RTL_Y: edges 0s=0 3ms=1 4ms=0 8ms=1 9ms=0 13ms=1 14ms=0 18ms=1 19ms=0
  RTL_G: edges 0s=0 1ms=1 3ms=0 6ms=1 8ms=0 11ms=1 13ms=0 16ms=1 18ms=0
  ST: counter bits 3 on CLK rising sequence 0 1 2 3 6 0 1 2 3 4 0 1 2 3 4 0 1 2 3 4
  SYN_R: edges 0s=1 1ms=0 4ms=1 5ms=0 6ms=1 10ms=0 11ms=1 15ms=0 16ms=1
  SYN_Y: edges 0s=0 3ms=1 4ms=0 5ms=1 6ms=0 7ms=1 8ms=0 10ms=1 11ms=0 12ms=1 13ms=0 15ms=1 16ms=0 17ms=1 18ms=0
  SYN_G: edges 0s=0 1ms=1 3ms=0 4ms=1 7ms=0 8ms=1 12ms=0 13ms=1 17ms=0 18ms=1
buses:
  RTL_state: ST2 ST1 ST0 dec
cursors: [4.5ms, 5.5ms]
trigger: CLK rising at 0s
```

</details>

- X1 (4.5 ms) は書き込んだ直後。RTL は状態 6 で灯が全部消え、合成した回路は赤と青が同時に点く
- X2 (5.5 ms) で RTL は S0 (赤) に戻り、そのあとは 5 クロックの一回りを正しく続ける。ΔX = 1 ms が戻るまでの時間
- 合成した回路は 5 クロックごとに同じ並び (赤+青 → 黄+青 → 赤+青 → 赤+黄 → 赤+青) を繰り返し、リセットまで戻らない

## 戻す方法

| 方法 | 確かめたこと |
| --- | --- |
| `default` で既知の状態へ戻す | RTL では効く。合成で消えることがある (この題の `cycle5_syn`) |
| 状態のレジスタに符号を変えさせない印を付ける (yosys は `fsm_encoding = "none"`) | 合成した後も 1 クロックで戻る (`cycle5_keep_syn`) |
| 合成の後のゲートで、押し込みの試験をする | この題の試験。RTL だけの試験では見つからない |

- 印の書き方は道具ごとに違う。Gowin EDA など各社の道具には、定義していない状態から戻す回路を残す設定がある。この題では yosys の属性だけを確かめた
- ワンホットのまま安全にしたいなら、「立っているビットがちょうど 1 つ」を調べ、違えば S0 に戻す回路を足す (6-5 の終わり)
- 印を付けた `cycle5_keep` は、ワンホットにしない分だけ FF が少ない。Tang Nano 9K 向けの `synth_gowin` では、`cycle5` が FF 5・LUT 7、`cycle5_keep` が FF 3・LUT 7 だった

## 見るべき値

PC の Icarus Verilog (12.0)・Verilator (5.042)・yosys (0.33) で実際に動かして得た値。

| 見る所 | 値 |
| --- | --- |
| lint (`-Wall`) | 3 つとも警告 0 件 (`cycle5_stay` の誤りも言わない) |
| yosys が付け替えた符号 | `cycle5` は one-hot (5 ビット)。`cycle5_keep` は付け替えない (3 ビット) |
| 定義していない符号の数 | RTL 3 個、合成した `cycle5_syn` 27 個 |
| 戻るまでのクロック (`go` = 1) | `cycle5`・`cycle5_keep_syn` は 3 個とも 1。`cycle5_stay` は 3 個とも戻らない。`cycle5_syn` は 27 個とも戻らない |
| 戻るまでのクロック (`go` = 0、`cycle5_syn`) | 1 個が 1、25 個が 2〜4、1 個 (全部 0) が戻らない |
| `synth_gowin` の FF / LUT | `cycle5` 5 / 7、`cycle5_keep` 3 / 7 |

## シミュレーションでの確かめ

本文の `cycle5` は `sim/11-undefined-state.v` の写しで、本文に出した数は、`sim/` の 4 つのファイルを走らせた出力である。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`verilator --lint-only -Wall -Wno-MULTITOP`) | 警告なし | 0 件 | 合った |
| yosys の符号の付け替え (`yosys -s sim/11-undefined-state-syn.ys -l`) | one-hot、表の 5 行 | 同じ。`cycle5_keep` は `FSM_DETECT` に出ない | 合った |
| 押し込みの試験 (Icarus Verilog 12.0) | 本文の 10 行 | 同じ 10 行 | 合った |
| 図2 の 20 クロック | レーンとバスの値 | 全クロックで同じ | 合った |
| `synth_gowin` の FF / LUT | `cycle5` 5 / 7、`cycle5_keep` 3 / 7 | DFF 5・LUT2 5・LUT3 1・LUT4 1 と、DFFRE 3・LUT2 2・LUT3 4・LUT4 1 | 合った |

確かめていないもの。

- Gowin EDA の合成 (手元に無い)。符号の付け替えと、戻す回路を残す設定がどう効くかは、Gowin EDA で合成して同じ試験を掛けると分かる
- 実物のフリップフロップが化ける頻度。押し込みは、化けた後の振る舞いだけを見ている

## 出典

自作。yosys の FSM の扱い (`fsm` の各段と `fsm_encoding` 属性) は [Yosys の文書 — FSM handling](https://yosyshq.readthedocs.io/projects/yosys/en/latest/using_yosys/synthesis/fsm.html)。

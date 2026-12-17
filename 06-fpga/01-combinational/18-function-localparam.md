---
book: fpga
chapter: 1
id: 1-18
title: function と localparam で書き直す
tier: 200
source: 自作
board: —
device: SIM
hwtest: 2026-12-17
---

# 1-18 function と localparam で書き直す

1-8 の 7 セグメントのデコーダは、点灯のパターンを `7'b1011011` のような 2 進数で並べた。正しくても、どのセグメントが点くのかは読めない。
1-10 のプライオリティエンコーダは 4 入力専用で、8 入力にするには `casez` の行を書き足すことになる。
この題では、名前の付いた定数 `localparam` と、式の中で呼べる小さな関数 `function` を使って、2 つを読みやすく、幅を変えられる形に書き直す。
書き直した物が元の物と同じ回路であることを、全部の入力と形式検証で確かめる。

この題は組まない題で、実体配線図と Analog Discovery 3 は付けない。PC の中だけで動かす (`device: SIM`)。

## 説明

- **`localparam`** は、module の中だけで使う名前付きの定数。1-12 の `parameter` と違い、呼ぶ側の `#(...)` で変えられない。
  外から変えてほしくない値 (セグメントのビットの位置、状態の番号など) に使う
- **`function`** は、入力を受けて値を 1 つ返す、組み合わせ回路の部品。module と違って、インスタンスの名前やポートの線が要らず、式の中で `seg7(v[3:0])` と呼べる
  - 中身は `always @(*)` と同じく `=` で書き、関数の名前 (`seg7`) に戻り値を入れる。どの経路でも名前に値を入れないと、1-13 のように値が決まらない
  - 時間 (`#` や `@`) は書けない。クロックで動く物は module にする
  - 呼んだ数だけ回路ができる。`seg7` を 2 回呼べば、デコーダが 2 つ並ぶ
- 定数だけで呼んだ `function` は、エラボレーションのとき (1-12) に計算される (定数の関数)。`localparam W = clog2(N);` のように、幅を求めるのに使える
- `function` の中の `for` も、回路を `N` 個ぶん並べた形に展開される。動作中に繰り返すわけではない

## 論理図

図 1 は、2 つの書き直しの形。`seg7x2` は同じ関数を 2 回呼び、`pri_n` は `N` から幅 `W` を求めてからポートの幅を決める。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/01-combinational/plantuml/18-function-localparam.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "seg7x2" {
  rectangle "v[7:4]" as VH #FFF8E1
  rectangle "v[3:0]" as VL #FFF8E1
  rectangle "seg7()\n(1 回目)" as F1 #E8F0FE
  rectangle "seg7()\n(2 回目)" as F2 #E8F0FE
  rectangle "seg_hi[6:0]" as SH #E6F4EA
  rectangle "seg_lo[6:0]" as SL #E6F4EA
}
rectangle "pri_n #(N)" {
  rectangle "W = clog2(N)\n(エラボレーションで計算)" as W #FDECEA
  rectangle "req[N-1:0]" as R #FFF8E1
  rectangle "prio()\nfor で N 本を見る" as P #E8F0FE
  rectangle "{valid, code[W-1:0]}" as C #E6F4EA
}

VH --> F1
F1 --> SH
VL --> F2
F2 --> SL
R --> P
P --> C
W ..> C : 幅を決める
@enduml
```

</details>

- `seg7()` の 1 回目と 2 回目は、別々の回路になる。Tang Nano 9K 向けに合成すると、1-8 のデコーダ 1 つが LUT4 7 個、`seg7x2` が 14 個だった (下の表)
- `clog2` は回路にならない。エラボレーションで 3 (N = 8) や 2 (N = 4) という数になり、ポートの幅に使われるだけだ

## Verilog

7 セグメントのデコーダ。セグメント 1 本ずつに名前を付け、数字ごとに点けるセグメントを OR で並べる。

```verilog
// seg7x2.v  1-8 のデコーダを function と localparam で書き直し、2 桁ぶん呼ぶ (抜粋)
    // セグメント 1 本ずつのビット。{g, f, e, d, c, b, a} の並び、1 で点灯 (1-8 と同じ)
    localparam [6:0] SA = 7'b0000001;
    localparam [6:0] SB = 7'b0000010;
    // SC〜SG も同じ形で、1 のビットが 1 つずつ上へずれる

    // 4 ビットの数を、点けるセグメントの OR に直す
    function [6:0] seg7;
        input [3:0] d;
        begin
            case (d)
                4'h0:    seg7 = SA | SB | SC | SD | SE | SF;
                4'h1:    seg7 = SB | SC;
                4'h2:    seg7 = SA | SB | SD | SE | SG;
                // 4'h3〜4'hE も同じ形
                default: seg7 = SA | SE | SF | SG;   // 4'hF
            endcase
        end
    endfunction

    assign seg_hi = seg7(v[7:4]);
    assign seg_lo = seg7(v[3:0]);
```

- `4'h1: seg7 = SB | SC;` は「1 は b と c を点ける」と読める。1-8 の `7'b0000110` と同じ値だ
- `default` は 4'hF の行を兼ねる。16 通りを全部書いたうえで `default` を置くと、lint が取りこぼしを言わない (1-5)

幅を変えられるプライオリティエンコーダ。

```verilog
// pri_n.v  1-10 のプライオリティエンコーダを、幅 N の function に書き直す
module pri_n #(
    parameter N = 8
) (
    input  wire [N-1:0]          req,
    output wire [clog2(N)-1:0]   code,
    output wire                  valid
);
    // n 個を区別するのに要るビット数 (定数の function。エラボレーションのときに計算する)
    function integer clog2;
        input integer n;
        integer k;
        begin
            clog2 = 0;
            for (k = n - 1; k > 0; k = k >> 1) clog2 = clog2 + 1;
        end
    endfunction

    localparam W = clog2(N);   // N = 8 なら 3

    // 下から順に見て、1 のビットの番号で上書きする。最後に残るのが、番号のいちばん大きい 1
    function [W:0] prio;       // {valid, code}
        input [N-1:0] r;
        integer i;
        begin
            prio = {(W + 1){1'b0}};
            for (i = 0; i < N; i = i + 1)
                if (r[i]) prio = {1'b1, i[W-1:0]};
        end
    endfunction

    assign {valid, code} = prio(req);
endmodule
```

- `for` は下の番号から順に上書きするので、最後に残るのは番号のいちばん大きい 1 だ。1-10 の「上から順に調べる」`if / else if` と同じ答えになる
- 戻り値は `{valid, code}` を 1 本にまとめた `W + 1` ビット。関数の戻り値は 1 つなので、まとめて返して外で分ける
- `prio = {(W + 1){1'b0}};` を先に入れている。これが無いと、どれも 0 のときに値が決まらない
- 比べる相手 (1-8 の `seg7_decoder`、1-10 の `pri_casez`) と並べる箱 `fn_cmp` は `sim/18-function-localparam.v` にある

## 動かす

`fn_cmp` は、`seg7x2` と 1-8 のデコーダ 2 つ、`pri_n #(.N(4))` と 1-10 の `pri_casez` を並べ、一致すると `same_seg` と `same_pri4` を 1 にする。
`pri_n #(.N(8))` の答えは、C++ で求めた「1 のビットのいちばん大きい番号」と比べる。`v` の全部 (256 通り) を試す。

```bash
# WSL2 の bash
verilator --lint-only -Wall --top-module fn_cmp fn_cmp.v seg7x2.v pri_n.v seg7_decoder.v pri_casez.v
verilator -Wall --cc --exe --build --top-module fn_cmp fn_cmp.v seg7x2.v pri_n.v seg7_decoder.v pri_casez.v tb_fn_cmp.cpp
./obj_dir/Vfn_cmp
```

lint は警告なしで通った。例 8 つと、全数の結果は次のとおり (16 進)。

```text
# v seg_hi seg_lo code8 valid8 same_seg same_pri4
00 3f 3f 0 0 1 1
01 3f 06 0 1 1 1
06 3f 7d 2 1 1 1
28 5b 7f 5 1 1 1
80 7f 3f 7 1 1 1
ff 71 71 7 1 1 1
13 06 4f 4 1 1 1
4a 66 77 6 1 1 1
256 通りを試し、食い違いは 0 件
```

`localparam` を外から変えようとすると、エラボレーションで止まる。`seg7x2 #(.SA(7'b1000000)) u (...)` と書いた `bad_override.v` を通すと、次のエラーになった。

```text
bad_override.v:7: error: Cannot override localparam `SA` in `bad_override.u`.
%Error: bad_override.v:7:15: Instance attempts to override 'SA' as a parameter, but it is a local parameter
```

1 行目が Icarus Verilog、2 行目が Verilator の lint だ。

## シミュレーションの波形

組まない題なので、計器は使わない。`pri_n #(.N(8))` の例 8 つを、ロジックアナライザの画面と同じ形の図 2 に描く。
実機で測った波形ではなく、実行結果から作った計算の図で、1 例を 1 ms とした。カーソル X1 は `v = 0x13` (6.5 ms)。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/01-combinational/logic/18-function-localparam.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 N = 8 の pri_n は 1 のビットのいちばん大きい番号を出す (実行結果から作った図)
device: generic
window: 8ms
axis: ms
signals:
  r0: pattern 01000110 bit 1ms
  r1: pattern 00100111 bit 1ms
  r2: pattern 00100100 bit 1ms
  r3: pattern 00010101 bit 1ms
  r4: pattern 00000110 bit 1ms
  r5: pattern 00010100 bit 1ms
  r6: pattern 00000101 bit 1ms
  r7: pattern 00001100 bit 1ms
  c0: pattern 00011100 bit 1ms
  c1: pattern 00101101 bit 1ms
  c2: pattern 00011111 bit 1ms
  valid: pattern 01111111 bit 1ms
buses:
  req: r7..r0 hex
  code: c2..c0 dec
cursors: [6.5ms]
```

</details>

## 見るべき値 (実行結果)

| v (req) | 1 のビット | code8 | valid8 | seg_hi・seg_lo |
| --- | --- | --- | --- | --- |
| 0x00 | なし | 0 | 0 | 0x3F・0x3F (「0」「0」) |
| 0x01 | 0 | 0 | 1 | 0x3F・0x06 (「0」「1」) |
| 0x06 | 1・2 | 2 | 1 | 0x3F・0x7D |
| 0x28 | 3・5 | 5 | 1 | 0x5B・0x7F |
| 0x80 | 7 | 7 | 1 | 0x7F・0x3F |
| 0xFF | 全部 | 7 | 1 | 0x71・0x71 (「F」「F」) |
| 0x13 (X1) | 0・1・4 | 4 | 1 | 0x06・0x4F |
| 0x4A | 1・3・6 | 6 | 1 | 0x66・0x77 |

- 0x00 と 0x01 は、どちらも code8 が 0 で、valid8 だけが違う (1-10 の `valid` が要る理由と同じ)
- seg の値は 1-8 の表と同じ。`same_seg` は 256 通りの全部で 1 だった
- 書き直しても回路は変わらない。Yosys 0.70+16 の `sat` で `same_seg` と `same_pri4` が常に 1 であることを証明できた (`SAT proof finished - no model found: SUCCESS!`)。
  試した入力だけでなく、どんな入力でも一致するという意味だ

| 回路 | `synth_gowin` の LUT |
| --- | --- |
| 1-8 の `seg7_decoder` (1 桁) | LUT4 7 個 |
| `seg7x2` (`seg7()` を 2 回) | LUT4 14 個 |

- 関数で書いても、1 回呼ぶごとに 1-8 と同じ大きさのデコーダが 1 つできる。書き方は人が読むためのもので、回路の大きさは変わらない

## シミュレーションでの確かめ

道具は Verilator 5.042 (本文のテストベンチ `sim/18-function-localparam-tb.cpp` を `--cc --exe --build` で組んで実行)、Icarus Verilog 12.0、Yosys 0.70+16。
回路は `sim/18-function-localparam.v` (6 つの module)、`localparam` を変えようとする例は `sim/18-function-localparam-bad.v` に置いた。
1 ファイルに module を並べたので、lint と組み立てには `-Wno-DECLFILENAME` を足した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`seg7x2`・`pri_n`・`fn_cmp`) | 警告なし | 警告なし | 合った |
| 例 8 つ | 本文の表示 | 同じ | 合った |
| 全数 | 256 通り、食い違い 0 件 | 256 通り、0 件 | 合った |
| `localparam` を変える | 2 つの道具ともエラー | Icarus Verilog はエラー (終了コード 3)、Verilator も `%Error` | 合った |
| 形式検証 (`prep -flatten`・`memory_map`・`sat -prove`) | 常に一致 | `SUCCESS` | 合った |
| `synth_gowin` | LUT4 7 個と 14 個 | 同じ | 合った |
| 図 2 のパターン | req・code・valid | 実行結果と一致 | 合った |

`sat` の前の `memory_map` は、`case` の表を Yosys が ROM (`$mem_v2`) にまとめたものを、`sat` が読めるゲートに戻すために足した。
本文のエラーの表示は、ファイルの場所 (パス) を省いた。

## 出典

自作。

参考: [Verilog (Wikipedia)](https://ja.wikipedia.org/wiki/Verilog)

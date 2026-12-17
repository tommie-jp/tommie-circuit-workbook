---
book: fpga
chapter: 1
id: 1-14
title: バレルシフタ
tier: 200
source: 自作
board: —
device: SIM
hwtest: 2026-12-17
---

# 1-14 バレルシフタ

8 ビットの値を、0〜7 ビットのどれだけでも 1 回でずらす回路 (バレルシフタ) を書く。
2-6 のシフトレジスタは 1 クロックに 1 ビットずつ動かすので、7 ビットずらすには 7 クロックかかる。
バレルシフタは組み合わせ回路で、ずらす量 `sh` を変えると、その場で答えが出る。CPU の命令 (シフト・回転) の中身がこれだ。

ずらす量を 2 進数で 1・2・4 に分け、それぞれずらすか、ずらさないかを選ぶ段を 3 つ重ねる。
同じ左シフトを演算子 `<<` と `case` でも書き、答えと合成の大きさを比べる。

この題は組まない題で、実体配線図と Analog Discovery 3 は付けない。PC の中だけで動かす (`device: SIM`)。

## 説明

- **左シフト**は、ビットを上の桁へ動かし、空いた下の桁に 0 を入れる。上からはみ出したビットは捨てる。符号なしの数なら 2 倍・4 倍…になる
- **左回転** (rotate) は、はみ出したビットを捨てずに下の桁へ戻す。8 回まわすと元に戻る
- ずらす量 `sh` は 3 ビット。`sh = 5` は 2 進数で 101 なので、「4 ずらす」と「1 ずらす」を続ければよい。
  段 1 が `sh[0]` で 1 ビット、段 2 が `sh[1]` で 2 ビット、段 3 が `sh[2]` で 4 ビットを受け持つ
- 各段は 1-4 の 2 入力のマルチプレクサを 8 本並べたもの。ずらした値と、ずらさない値のどちらかを選ぶ。3 段で 24 本になる
- ずらす量ごとに 8 通りを全部作って選ぶ書き方 (`case`) は、ビットごとに 8 入力のマルチプレクサが要る。
  幅を `N` ビットにすると、段の書き方は `N × log2(N)` 本、全部を作る書き方は `N × N` 個ぶんの入力が要る

## 論理図

図 1 は段の並び。各段の中身は、1-4 の図の 2 入力のマルチプレクサが 8 本並んだものだ。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/01-combinational/plantuml/14-barrel-shifter.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "din[7:0]" as D #FFF8E1
rectangle "段 1\nsh[0] が 1 なら\n1 ビットずらす\n(マルチプレクサ 8 本)" as S1 #E8F0FE
rectangle "段 2\nsh[1] が 1 なら\n2 ビットずらす\n(マルチプレクサ 8 本)" as S2 #E8F0FE
rectangle "段 3\nsh[2] が 1 なら\n4 ビットずらす\n(マルチプレクサ 8 本)" as S3 #E8F0FE
rectangle "dout[7:0]" as Q #E6F4EA

D --> S1
S1 --> S2 : s1
S2 --> S3 : s2
S3 --> Q
@enduml
```

</details>

- 左シフトでは、各段で空いた下の桁に 0 が入る (段 1 で 1 本、段 2 で 2 本、段 3 で 4 本)。その 7 本は「`sh` が 0 なら元のビット、1 なら 0」なので、
  マルチプレクサではなく AND と NOT 1 つにまで縮む (下の合成の表)
- 左回転では、0 を入れる代わりに、はみ出したビットを下の桁へ回す。どの本もマルチプレクサのまま残る

## Verilog

```verilog
// barrel_shl.v  8 ビットの左シフト。1・2・4 ビットずらす段を 3 つ重ねる
module barrel_shl (
    input  wire [7:0] din,
    input  wire [2:0] sh,
    output wire [7:0] dout
);
    wire [7:0] s1 = sh[0] ? {din[6:0], 1'b0}  : din;   // 段 1: 1 ビット
    wire [7:0] s2 = sh[1] ? {s1[5:0],  2'b00} : s1;    // 段 2: 2 ビット
    assign dout   = sh[2] ? {s2[3:0],  4'h0}  : s2;    // 段 3: 4 ビット
endmodule
```

```verilog
// barrel_rol.v  8 ビットの左回転。押し出したビットを右から戻す
module barrel_rol (
    input  wire [7:0] din,
    input  wire [2:0] sh,
    output wire [7:0] dout
);
    wire [7:0] s1 = sh[0] ? {din[6:0], din[7]}   : din;
    wire [7:0] s2 = sh[1] ? {s1[5:0],  s1[7:6]}  : s1;
    assign dout   = sh[2] ? {s2[3:0],  s2[7:4]}  : s2;
endmodule
```

- 連結 `{din[6:0], 1'b0}` は、下の 7 ビットを 1 つ上へ詰め、最下位に 0 を足す (1-3)。回転では 0 の代わりに `din[7]` を回す
- `wire [7:0] s1 = …;` は、宣言と `assign` を 1 行にまとめた書き方
- 比べる 2 つは、演算子で書いた `shl_op` (`assign dout = din << sh;`) と、8 通りを並べた `shl_case`
  (`case (sh)` の各行が `{din[4:0], 3'b0}` のように、ずらし終えた形を書く)。全文と、4 つを並べる箱 `barrel_cmp` は `sim/14-barrel-shifter.v`

## 動かす

`barrel_cmp` は 3 通りの左シフトが一致すると `same` を 1 にする。テストベンチは、`din = 0xB5` を 0〜7 ずらした結果を出し、
続けて `din` と `sh` の全部 (256 × 8 = 2048 通り) を C++ で計算した左シフトと左回転に突き合わせる。

```cpp
// tb_barrel_cmp.cpp  (抜粋)
    for (int s = 0; s < 8; s++) {
        top.din = 0xB5;
        top.sh = s;
        top.eval();
        std::printf("%d %02x %02x %d\n", s, top.shl, top.rol, top.same);
    }
    // 全数: 期待値は C++ の (d << s) & 0xFF と、回転 (d << s) | (d >> (8 - s))
```

```bash
# WSL2 の bash
verilator --lint-only -Wall --top-module barrel_cmp barrel_cmp.v barrel_shl.v barrel_rol.v shl_op.v shl_case.v
verilator -Wall --cc --exe --build --top-module barrel_cmp barrel_cmp.v barrel_shl.v barrel_rol.v shl_op.v shl_case.v tb_barrel_cmp.cpp
./obj_dir/Vbarrel_cmp
```

lint は警告なしで通った。実行結果は次のとおり (16 進)。

```text
# sh shl rol same
0 b5 b5 1
1 6a 6b 1
2 d4 d6 1
3 a8 ad 1
4 50 5b 1
5 a0 b6 1
6 40 6d 1
7 80 da 1
2048 通りを試し、食い違いは 0 件
```

## シミュレーションの波形

組まない題なので、計器は使わない。左回転の実行結果を、ロジックアナライザの画面と同じ形の図 2 に描く。
実機で測った波形ではなく、実行結果から作った計算の図で、`sh` を 1 つ進める 1 回を 1 ms とした。カーソル X1 は `sh` = 3 の真ん中 (3.5 ms)。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/01-combinational/logic/14-barrel-shifter.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 din = 0xB5 を sh だけ左に回す (実行結果から作った図)
device: generic
window: 8ms
axis: ms
signals:
  sh0: pattern 01010101 bit 1ms
  sh1: pattern 00110011 bit 1ms
  sh2: pattern 00001111 bit 1ms
  r0: pattern 11011010 bit 1ms
  r1: pattern 01101101 bit 1ms
  r2: pattern 10110110 bit 1ms
  r3: pattern 01011011 bit 1ms
  r4: pattern 10101101 bit 1ms
  r5: pattern 11010110 bit 1ms
  r6: pattern 01101011 bit 1ms
  r7: pattern 10110101 bit 1ms
buses:
  sh: sh2..sh0 dec
  rol: r7..r0 hex
cursors: [3.5ms]
```

</details>

- 各レーンは、1 ms ごとに 1 つ下のレーンの模様を受け継ぐ (r1 の 1〜8 ms は r0 の 0〜7 ms と同じ)。ビットが 1 つずつ上の桁へ回っている
- r7 から押し出されたビットは、次の 1 ms で r0 に現れる。これが回転だ

## 見るべき値 (実行結果)

`din = 0xB5` (2 進数で 1011 0101) のとき。

| sh | 左シフト `shl` | 左回転 `rol` | same |
| --- | --- | --- | --- |
| 0 | 0xB5 | 0xB5 | 1 |
| 1 | 0x6A | 0x6B | 1 |
| 2 | 0xD4 | 0xD6 | 1 |
| 3 (X1) | 0xA8 | 0xAD | 1 |
| 4 | 0x50 | 0x5B | 1 |
| 5 | 0xA0 | 0xB6 | 1 |
| 6 | 0x40 | 0x6D | 1 |
| 7 | 0x80 | 0xDA | 1 |

- `sh = 1` で、左シフトは 0x6A、左回転は 0x6B。違いは最下位の 1 ビットだけで、回転は押し出した最上位の 1 を下に戻した
- `sh = 4` の回転 0x5B は、0xB5 の上下 4 ビットを入れ替えた値だ
- 2048 通りのすべてで、段の版・`<<`・`case` の 3 つが一致し、C++ の計算とも一致した

合成の大きさ (Yosys 0.70+16。`synth` は汎用のゲート、`synth_gowin` は Tang Nano 9K の LUT。入出力のバッファ 19 個は除いた)。

| 回路 | `synth` のセル | 内訳 | `synth_gowin` |
| --- | --- | --- | --- |
| `barrel_shl` (段) | 26 | `$_MUX_` 17・`$_AND_` 6・`$_ANDNOT_` 1・`$_NOT_` 2 | LUT 31・MUX2 12 |
| `shl_op` (`<<`) | 26 | `$_MUX_` 17・`$_AND_` 6・`$_ANDNOT_` 1・`$_NOT_` 2 | LUT 31・MUX2 12 |
| `shl_case` (8 通り) | 71 | `$_NAND_` 41・`$_AND_` 25 ほか | LUT 56・MUX2 39 |
| `barrel_rol` (段) | 24 | `$_MUX_` 24 | LUT 88・MUX2 64 |

- 左回転の段の版は、`$_MUX_` がちょうど 24 = 8 本 × 3 段。図 1 の数のとおりだ
- 左シフトの 7 本は、片方が 0 なので `$_AND_` 6 個と `$_ANDNOT_` 1 個 (`sh` が 0 のときだけ元のビットを通す) に縮んだ。7 = 1 + 2 + 4 で、各段で空く桁の数の合計。残る `$_NOT_` 2 個は `sh` の反転
- `<<` で書いても、合成の道具は段の版と同じ 26 セルの回路にした。8 通りを並べた `case` は 2.7 倍の 71 セルになった。
  合成の道具が自分で段に組み直すとは限らないので、書き方が大きさを決める

## シミュレーションでの確かめ

道具は Verilator 5.042 (本文のテストベンチ `sim/14-barrel-shifter-tb.cpp` を `--cc --exe --build` で組んで実行) と Yosys 0.70+16。
回路は `sim/14-barrel-shifter.v` に 5 つの module を並べた。1 ファイルに並べたので、lint と組み立てには `-Wno-DECLFILENAME` を足した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (5 つの module それぞれ) | 警告なし | 警告なし | 合った |
| 0xB5 を 0〜7 ずらす | 本文の表 | 同じ 8 行 | 合った |
| 全数 | 2048 通り、食い違い 0 件 | 2048 通り、食い違い 0 件 | 合った |
| `synth` のセル | 26・26・71・24 | 同じ (内訳も表のとおり) | 合った |
| `synth_gowin` | 表の LUT と MUX2 | 同じ (`barrel_shl` は LUT1 9・LUT2 4・LUT3 9・LUT4 9、MUX2_LUT5 9・MUX2_LUT6 2・MUX2_LUT7 1) | 合った |
| 図 2 のパターン | r0〜r7 と sh | 実行結果から作った並びと一致 | 合った |

`synth_gowin` の数は配置配線の前のもので、Tang Nano 9K で動かした数ではない。

## 出典

自作。

参考: [Barrel shifter (Wikipedia)](https://en.wikipedia.org/wiki/Barrel_shifter)

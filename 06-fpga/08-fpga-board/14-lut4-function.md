---
book: fpga
chapter: 8
id: 8-14
title: LUT 1 個に何が入るか — 4 入力の関数
tier: 200
source: 自作
board: —
device: FPGA
---

# 8-14 LUT 1 個に何が入るか — 4 入力の関数

> [!WARNING]
> **この題は実機が要らない。** 合成 (yosys)・配置配線 (nextpnr)・合成した結果のシミュレーション (Icarus Verilog) は手元の PC で実際に回して数を取った。
> ボードへの書き込みと AD3 での測定は、この題では行わない。数はすべて「合成の結果」で、測った値ではない。

8-1 では、ゲート 5 個の多数決が LUT 1 個に入った。では、LUT 1 個に入らない関数はどんな物か。
答えは「**入力が 5 本以上の関数**」で、関数の中身 (ゲートで描くと何個になるか) には依らない。
この題では、入力の数だけを変えた関数を合成して、LUT の数がどう増えるかを数える。

実体配線図・Analog Discovery 3・`logic` の図は入れない (**組まない題**。合成の結果を読むだけで、配線も信号も無い)。

## LUT4 に入る関数は 65,536 通り

LUT4 は 16 ビットの表 (`INIT`) を持ち、4 本の入力の値 (0〜15) で表の 1 ビットを選んで出す (8-1)。
16 ビットの表の中身は 2<sup>16</sup> = 65,536 通りあり、4 入力の論理関数も 65,536 通りある。
**4 入力の関数なら、どれも表の中身を決めるだけで LUT4 1 個に入る。** AND 4 個ぶんの関数も、ゲートで描くと何十個にもなる関数も、同じ 1 個である。

## 論理図

例にする 1 つめは、4 本の入力のうち 1 の数が奇数なら 1 を出す **パリティ** (4 入力の XOR) である。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/14-lut4-function.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 4 入力の XOR をゲートで描くと XOR 3 個
parts:
  d0: port 1,2.5
  d1: port 1,3.5
  d2: port 1,6.5
  d3: port 1,7.5
  X1: xor 6,3
  X2: xor 6,7
  X3: xor 11,5
  y: port 14,5
wires:
  - 1,2.5 -| X1.a
  - 1,3.5 -| X1.b
  - 1,6.5 -| X2.a
  - 1,7.5 -| X2.b
  - X1.out -| X3.a
  - X2.out -| X3.b
  - X3.out -- 14,5
style:
  grid: off
  pitch: 1.2
```

</details>

ゲートでは XOR 3 個・2 段になる。FPGA では LUT4 1 個・1 段である。

2 つめは、4 ビットの数 n が**素数**なら 1 を出す関数である。n = 2・3・5・7・11・13 で 1 になる。
ゲートで描くと、積和の形に簡単にしても 3 入力の AND 4 個と 4 入力の OR 1 個と NOT が要る
(y = n̄3·n̄2·n1 + n̄3·n2·n0 + n̄2·n1·n0 + n2·n̄1·n0。上の線は NOT)。それでも入力は 4 本なので、LUT4 1 個に入るはずである。

## Verilog

素数の関数は、素数の表を 256 ビットの定数にして引くだけで書く。
入力のビット数 `N` を 4〜8 に変えて、入力の数だけが違う 5 つの回路を作る。

```verilog
module parity4 (
    input  wire [3:0] d,
    output wire       y
);
    assign y = d[0] ^ d[1] ^ d[2] ^ d[3];
endmodule

module prime #(
    parameter N = 4                    // 入力のビット数 (1〜8)
) (
    input  wire [N-1:0] n,
    output wire         y
);
    // ビット i が 1 なら i は素数 (0〜255)。表を引くだけの回路
    localparam [255:0] PRIMES =
        256'h8028228800800a28028208820a00a08800228a20208828828208a20a08a28ac;
    wire [7:0] i = {{(8 - N){1'b0}}, n};
    assign y = PRIMES[i];
endmodule
```

`prime4`〜`prime8` は `prime` の `N` を 4〜8 にして包んだだけのモジュールで、全体は `sim/14-lut4-function.v` に置いた。
`PRIMES` の下の 16 ビットは 0x28AC で、ビット 2・3・5・7・11・13 が 1 である。

```bash
# WSL2 の bash
verilator --lint-only -Wall -Wno-DECLFILENAME --top-module prime4 14-lut4-function.v
yosys -p "read_verilog 14-lut4-function.v; synth_gowin -top prime4; stat; write_verilog -noattr prime4_net.v"
```

lint は `eq4` (下の比べ) を含む 7 つのモジュールのどれも警告 0 件 (sim の 1 ファイルに 7 つ並べたので、ファイル名の警告 `DECLFILENAME` だけ外した)。

## 合成して数える

`stat` の LUT と切り替え (`MUX2_LUT5`〜`MUX2_LUT8`。8-8) を数えた。道具は yosys 0.33 と 0.70+16 の 2 つの版。

| 回路 | 入力 | LUT4 | MUX2_LUT5 / 6 / 7 / 8 | 0.33 との違い |
| --- | --- | --- | --- | --- |
| `parity4` | 4 | 1 | 0 / 0 / 0 / 0 | 同じ |
| `prime4` | 4 | 1 | 0 / 0 / 0 / 0 | 同じ |
| `prime5` | 5 | 2 | 1 / 0 / 0 / 0 | 同じ |
| `prime6` | 6 | 4 | 2 / 1 / 0 / 0 | 0.33 は LUT4 3・LUT1 1 |
| `prime7` | 7 | 8 | 4 / 2 / 1 / 0 | 0.33 は LUT4 5・LUT1 3 |
| `prime8` | 8 | 16 | 8 / 4 / 2 / 1 | 0.33 は LUT4 9・LUT1 7 |

表は yosys 0.70+16 の数。

- **4 入力までは LUT4 1 個。** パリティも素数も同じ 1 個で、ゲートの数 (XOR 3 個、AND 4 個と OR 1 個と NOT) は効かない
- **入力が 1 本増えるごとに、LUT4 の数は 2 倍になる。** 5 入力の表は 32 ビットで、16 ビットの表 2 つに分けて入れる。
  n の最上位のビットで 2 つのどちらを出すかを `MUX2_LUT5` で選ぶ。6 入力なら 4 つの表を `MUX2_LUT5` 2 個と `MUX2_LUT6` 1 個で選ぶ
- **8 入力の関数は LUT4 16 個と切り替え 15 個。** Gowin の FPGA は `MUX2_LUT8` までの切り替えを持ち、8 入力までの関数を LUT と切り替えだけで組める
- 0.33 の `LUT1` は、表の中身が 0 だけの LUT (定数の 0 を作る物) で、素数の表が偏っている所を版ごとに違う形で詰めた結果である。
  数は版で変わるが、どの版も「4 入力で 1 個、そこから先は入力 1 本で約 2 倍」の形は同じ

素数は表が不規則なので、どの入力も省けない。では規則のある関数ならどうか。4 ビットの a と b が等しいかを出す `eq4` (入力 8 本) も、
yosys 0.70+16 では素数と同じ LUT4 16 個・切り替え 15 個になった (0.33 は LUT4 4・LUT1 12・切り替え 15)。
**yosys の `synth_gowin` は、8 入力までの関数を LUT と切り替えの木で組みがちで、規則があっても数が減るとは限らない。**
加算のように桁が続く関数は、LUT ではなく桁上げの専用の回路に入る (8-15)。

## INIT の値は入力の並べ方で変わる

ネットリストの LUT4 を読むと、`parity4` は `INIT` = 0x6996、`prime4` は 0x4CD0 だった。

| 回路 | INIT | I0 | I1 | I2 | I3 |
| --- | --- | --- | --- | --- | --- |
| `parity4` | 0x6996 | d[0] | d[1] | d[2] | d[3] |
| `prime4` | 0x4CD0 | n[3] | n[0] | n[1] | n[2] |

`prime4` の `INIT` は素数の表 0x28AC ではない。yosys が n の 4 本を LUT の入力 I0〜I3 に**並べ替えてつないだ**からである。
I0 = n[3]・I1 = n[0]・I2 = n[1]・I3 = n[2] の並びで素数の表を作り直すと、0x4CD0 になる (Python で 16 通りを並べ替えて確かめた)。
**`INIT` を読むときは、表だけでなく I0〜I3 に何がつながっているかも読む。** パリティは入力をどう並べても同じ関数なので、並べ替えても 0x6996 のままである。

## 動かす — 合成した結果を全部の入力で確かめる

合成したネットリスト (`write_verilog` の出力) は、yosys の Gowin の部品のモデル (`share/yosys/gowin/cells_sim.v`) と一緒にすれば Icarus Verilog で動く。
テストベンチ `sim/14-lut4-function-tb.v` は、0〜255 の全部の値を入れ、`prime4`〜`prime8` の出力を、割り算で素数を判定した答えと比べる。`parity4` と `eq4` も同じ 256 通りで比べる。
`all_net033.v` は 7 つのモジュールのネットリストを 1 つにつないだファイルである。

```verilog
// 入力の組み合わせを全部入れ、テストベンチで計算した答えと比べる (抜粋)
for (i = 0; i < 256; i = i + 1) begin
    n = i[7:0];
    #1;
    if (i < 16 && yp !== ^n[3:0])        err = err + 1;
    if (i < 16 && y4 !== is_prime(i))    err = err + 1;
    if (y8 !== is_prime(i))              err = err + 1;
    // y5・y6・y7 も同じ (それぞれ 32・64・128 通り)。eq4 の ye は n[3:0] == n[7:4] と比べる
end
```

```bash
# WSL2 の bash
iverilog -o net.out 14-lut4-function-tb.v all_net033.v /usr/share/yosys/gowin/cells_sim.v
vvp -n net.out
```

```text
parity4: 16 通りのうち 1 が 8 通り
prime8 : 256 通りのうち素数 54 個
食い違い 0 件
```

RTL (`14-lut4-function.v`) でも、0.33 と 0.70+16 のネットリストでも、同じ 3 行が出た。
並べ替えた `INIT` の LUT4 も、`MUX2_LUT8` まで重ねた 8 入力の回路も、元の Verilog と同じ関数である。

## 見るべき値

合成の結果 (測った値ではない)。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| 4 入力の関数 (パリティ・素数) | LUT4 1 個 | yosys の `stat` (0.33・0.70+16 とも) |
| 5 入力の素数 | LUT4 2 個 + `MUX2_LUT5` 1 個 | 同上 |
| 8 入力の素数 | LUT4 16 個 + 切り替え 15 個 (0.70+16) | 同上 |
| `parity4` の `INIT` | 0x6996 | ネットリスト |
| `prime4` の `INIT` | 0x4CD0 (I0 = n[3]・I1 = n[0]・I2 = n[1]・I3 = n[2]) | 同上 |
| 合成した結果の食い違い | 0 件 (256 通り。7 つのモジュールとも) | Icarus Verilog で全部の入力を入れた |

## シミュレーションでの確かめ

Verilator 5.042・Icarus Verilog・Yosys 0.33・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63・gowin_pack (OSS CAD Suite) で、`sim/14-lut4-function.v` `sim/14-lut4-function-tb.v` `sim/14-lut4-function-prime8.cst` を走らせ直した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`、7 つのモジュール) | 警告 0 件 | 0 件 | 合った |
| 合成 (0.33) | parity4・prime4 は LUT4 1、prime5 は LUT4 2 + MUX2_LUT5 1、prime6 は LUT4 3・LUT1 1・MUX 2/1、prime7 は LUT4 5・LUT1 3・MUX 4/2/1、prime8 は LUT4 9・LUT1 7・MUX 8/4/2/1 | 同じ | 合った |
| 合成 (0.70+16) | 表のとおり | 同じ | 合った |
| `eq4` の合成 | 0.70+16 は LUT4 16・MUX 8/4/2/1、0.33 は LUT4 4・LUT1 12・MUX 8/4/2/1 | 同じ | 合った |
| 0.33 の LUT1 の中身 | 0 だけ | prime6〜8 の 11 個とも `INIT` 0 | 合った |
| `INIT` (0.33) | 0x6996・0x4CD0 と I0〜I3 の並び | 同じ | 合った |
| 0x4CD0 が素数の表の並べ替えか | I0 = n[3] … の並びで 0x4CD0 | Python で 16 通りを並べて 0x4CD0 | 合った |
| RTL のシミュレーション | 1 が 8 通り・素数 54 個・食い違い 0 | 同じ | 合った |
| ネットリストのシミュレーション (0.33・0.70+16) | 同上 | 同じ (どちらの版も) | 合った |
| `prime8` の配置配線 (0.70+16 の `json`) | LUT4 16・MUX2_LUT5〜8 が 8・4・2・1・IOB 9 | 同じ | 合った |

配置配線は `prime8` だけ、OSS CAD Suite の nextpnr-himbaechel 0.11.1-63 で通した (制約ファイル `sim/14-lut4-function-prime8.cst`。n[7:0] を 12-6 と同じ 8 本のピンに、y を 38 番に置いた)。
`Device utilisation` は LUT4 16・MUX2_LUT5 8・MUX2_LUT6 4・MUX2_LUT7 2・MUX2_LUT8 1・ALU 0・IOB 9 で、合成の数と同じだった (ALU が無いので 8-8 の足し算は起きない)。
`gowin_pack` も通った。クロックの無い回路なので、最高の周波数は出ない。

## 出典

自作。

- LUT4 と `MUX2_LUT5`〜`MUX2_LUT8` の働き: OSS CAD Suite に入っている yosys の `share/yosys/gowin/cells_sim.v` のモデル (8-8 と同じ)
- 合成: [Yosys](https://github.com/YosysHQ/yosys) の `synth_gowin`。シミュレーション: [Icarus Verilog](https://steveicarus.github.io/iverilog/)

参考: [ルックアップテーブル (Wikipedia)](https://ja.wikipedia.org/wiki/ルックアップテーブル)

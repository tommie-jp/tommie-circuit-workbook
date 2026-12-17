---
book: fpga
chapter: 3
id: 3-9
title: 乱数で試す
tier: 200
source: 自作
board: —
device: SIM
hwtest: 2026-12-17
---

# 3-9 乱数で試す

3-4 では、4 ビットの加算器の 512 通りを全部試した。32 ビットの加算器になると、入力は 65 ビットで、
組み合わせは約 3.7 × 10<sup>19</sup> 通りある。全部を試すことはできない。
そこで、入力を乱数で選んで、10 万通りほどを流す。乱数は手で選ぶより偏りが少なく、思い付かなかった入力も試せる。

ただし、乱数にも弱い所がある。この題では、乱数がすぐ見つける間違いと、何度流しても見つけない間違いを 1 つずつ入れて、
その差と、乱数に **端の値** を混ぜる直し方を見る。

この題は組まない題で、実体配線図と Analog Discovery 3 は付けない。PC の中だけで動かす (`device: SIM`)。

## 説明

- 乱数は C++ の `std::mt19937` (メルセンヌ・ツイスタ) で作る。**種** (seed) を決めると、毎回同じ並びが出る。
  失敗したら、同じ種で走らせ直せば同じ入力で失敗する。種は必ず結果と一緒に表示する
- 正しい答えは C++ の足し算で作る (3-3 の参照モデル)。32 ビットの足し算は 64 ビットの整数で計算すれば、桁あふれも含めて正しい
- **一様な乱数** は、どの値も同じ確からしさで出す。32 ビットの値なら、`0x00000000` が出る確率は 1 回あたり 2<sup>32</sup> 分の 1 (約 43 億分の 1) だ
- 間違いは、0・1・最大値・符号の境目のような **端の値** に集まりやすい。一様な乱数は端をほとんど踏まない
- そこで、4 回に 1 回は端の値の表 (`0`・`1`・`0x7FFFFFFF`・`0x80000000`・`0xFFFFFFFF`) から選ぶ。これを **端を混ぜた乱数** と呼ぶことにする。
  決まった性質に寄せて乱数を選ぶやり方は、一般に制約付きランダム (constrained random) と呼ばれる

## 流れの図

図 1 は、このテストベンチの流れだ。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/03-simulation/plantuml/09-random.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title 図1 種から乱数を作り、10 万通りを参照モデルと比べる

start
:種を引数から読む (無ければ 1);
repeat :1 通り;
  if (端を混ぜる? かつ 4 回に 1 回) then (はい)
    :a・b を端の値の表から選ぶ;
  else (いいえ)
    :a・b を一様な乱数で選ぶ;
  endif
  :cin を乱数で選び、eval;
  if (C++ の a + b + cin と違う?) then (はい)
    :不一致を数える (最初の 3 件は表示);
  endif
repeat while (10 万通りに達していない?) is (まだ)
:種・選び方・不一致の件数を表示;
:不一致が 0 件なら終了コード 0、あれば 1;
stop
@enduml
```

</details>

## Verilog

テスト対象は 32 ビットの加算器 `adder32`。正しい回路と、間違いを 1 つずつ入れた 2 つを用意した。

```verilog
// adder32.v
module adder32 (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire        cin,
    output wire [31:0] sum,
    output wire        cout
);
    assign {cout, sum} = {1'b0, a} + {1'b0, b} + {32'd0, cin};
endmodule
```

間違い 1 は、下の 16 ビットと上の 16 ビットに分けて足し、間の桁上げ `c16` を上へつなぎ忘れた回路だ。

```text
-    assign {cout, sum} = {1'b0, a} + {1'b0, b} + {32'd0, cin};
+    assign {c16, sum[15:0]}  = {1'b0, a[15:0]}  + {1'b0, b[15:0]} + {16'd0, cin};
+    assign {cout, sum[31:16]} = {1'b0, a[31:16]} + {1'b0, b[31:16]};   // c16 を足し忘れた
```

間違い 2 は、「b が 0 なら答えは a」という近道を足して、`cin` を落とした回路だ。

```text
-    assign {cout, sum} = {1'b0, a} + {1'b0, b} + {32'd0, cin};
+    assign {cout, sum} = (b == 32'd0) ? {1'b0, a}
+                                      : {1'b0, a} + {1'b0, b} + {32'd0, cin};
```

## テストベンチ

全体は `sim/09-random-tb.cpp`。乱数を選ぶ所と比べる所を抜き出す。

```cpp
// tb_random.cpp (抜き出し)
const unsigned seed = argc > 1 ? std::strtoul(argv[1], nullptr, 0) : 1;
const bool corner = argc > 2 && argv[2][0] == 'c';
std::mt19937 rng(seed);                       // 種が同じなら同じ並びが出る
const uint32_t corners[] = {0x00000000, 0x00000001, 0x7FFFFFFF, 0x80000000, 0xFFFFFFFF};
auto pick = [&]() -> uint32_t {
    if (corner && rng() % 4 == 0) return corners[rng() % 5];   // 4 回に 1 回は端の値
    return rng();
};

for (int i = 0; i < n; i++) {                 // n = 100000
    const uint32_t a = pick();
    const uint32_t b = pick();
    const unsigned cin = rng() & 1;
    top.a = a;
    top.b = b;
    top.cin = cin;
    top.eval();
    const uint64_t expected = (uint64_t)a + b + cin;            // C++ の足し算が正解
    const uint64_t got = ((uint64_t)top.cout << 32) | top.sum;
    // got と expected が違えば数え、最初の 3 件は番め・a・b・cin を表示する
}
std::printf("種 %u・%s・%d 通りで不一致 %d 件\n", seed, corner ? "端を混ぜる" : "一様", n, errors);
```

- 引数の 1 つ目が種、2 つ目に `c` を書くと端を混ぜる。何も書かなければ種 1 の一様な乱数
- 表示に「何番めの入力か」と種を出す。失敗した入力は、種と番めがあれば作り直せる
- 最初の 12 通りを `vec.txt` に書く。図 2 に使った

## 動かす

```bash
# WSL2 の bash
verilator --lint-only -Wall adder32.v
verilator -Wall --cc --exe --build adder32.v tb_random.cpp
./obj_dir/Vadder32 1 ; echo "終了コード $?"      # 種 1、一様
./obj_dir/Vadder32 1 c ; echo "終了コード $?"    # 種 1、端を混ぜる
```

正しい `adder32` は、lint が警告なしで通り (ファイル名が module 名と違うと出る `DECLFILENAME` は除く。3-8)、
種 1・2・3 のどれでも、一様でも端を混ぜても、不一致 0 件・終了コード 0 だった。

```text
種 1・一様・100000 通りで不一致 0 件
```

10 万通りは、この PC (WSL2) で 0.01 秒かからなかった。

### 間違い 1 — 一様な乱数がすぐ見つける

間違い 1 は、lint が `c16` を「使われていない」(`UNUSEDSIGNAL`) と言った (3-4 と同じ形の間違い)。警告を無視して (`-Wno-fatal`) 作り、種 1 の一様な乱数を流した。

```text
NG: 0 番め a=0x6ac1f425 b=0xff4780eb cin=0 で 0x16a087510、期待は 0x16a097510
NG: 5 番め a=0xab7479fc b=0x65928d86 cin=1 で 0x111060783、期待は 0x111070783
NG: 6 番め a=0x89efe4b2 b=0xd8a7d514 cin=0 で 0x16296b9c6、期待は 0x16297b9c6
種 1・一様・100000 通りで不一致 50075 件
```

最初の 1 通りめで見つかった。下の 16 ビットの和は 2 回に 1 回ほど桁上げを出すので、乱数の入力の半分ほどで答えが狂う。
答えの上の 16 ビットが 1 だけ小さい (`0x16a08…` と `0x16a09…`) のが、桁上げを落とした印だ。

### 間違い 2 — 一様な乱数は見つけない

```text
種 1・一様・100000 通りで不一致 0 件
```

種 2 と 3 でも 0 件で、終了コードは 0 だった。**間違った回路が合格した**。この回路は lint も警告なしで通る。
この間違いが答えを狂わせるのは、b が 0 で cin が 1 のときだけだ。一様な乱数で b が 0 になる確率は 2<sup>32</sup> 分の 1 で、
10 万通りで踏む見込みは 10 万 ÷ 2<sup>32</sup> ÷ 2 ≒ 0.001 % (計算値) しかない。

同じ回路に端を混ぜた乱数を流すと、11 通りめ (10 番め) で見つかった。

```text
NG: 10 番め a=0x00000000 b=0x00000000 cin=1 で 0x000000000、期待は 0x000000001
NG: 16 番め a=0xa91f6c40 b=0x00000000 cin=1 で 0x0a91f6c40、期待は 0x0a91f6c41
NG: 57 番め a=0x1f105d4a b=0x00000000 cin=1 で 0x01f105d4a、期待は 0x01f105d4b
種 1・端を混ぜる・100000 通りで不一致 2515 件
```

- b が端の値の表から選ばれるのは 4 回に 1 回、表の中で 0 が選ばれるのは 5 回に 1 回、cin が 1 なのは 2 回に 1 回。
  合わせて 1 通りあたり 40 分の 1 で、10 万通りなら 2,500 件の見込みだ (計算値)。種 1・2・3 で 2,515 件・2,433 件・2,504 件だった
- 種を替えると、最初に見つかる番め (10・25・19 番め) と件数は変わるが、どの種でも見つかった
- 端を混ぜても、間違い 1 は種 1 の 1 番めで見つかった (不一致 46,147 件)。端を混ぜても一様な部分は残るので、ふつうの間違いを見落とさない

## 計器の設定

組まない題なので、計器は使わない。間違い 2 の回路に、種 1 の端を混ぜた乱数を流したときの最初の 12 通りを、
ロジックアナライザの画面と同じ形の図 2 に描く。`vec.txt` から作った計算の図で、実機で測った波形ではない。
入力を変えた 1 回を 1 ms と見なして並べ、32 ビットのうち下の 8 ビットだけを出した (`ng` はテストベンチの判定)。
カーソル X1 は、最初の不一致の 10 番め (10.5 ms) に置いた。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/03-simulation/logic/09-random.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 間違い 2 に端を混ぜた乱数を流した最初の 12 通り (下の 8 ビット)。10 番めで ng
device: generic
window: 12ms
signals:
  a0: pattern 111111011001 bit 1ms
  a1: pattern 111101010101 bit 1ms
  a2: pattern 001111110101 bit 1ms
  a3: pattern 111101001001 bit 1ms
  a4: pattern 001101010100 bit 1ms
  a5: pattern 101111011001 bit 1ms
  a6: pattern 111111111000 bit 1ms
  a7: pattern 111101011001 bit 1ms
  b0: pattern 010001101101 bit 1ms
  b1: pattern 010101101000 bit 1ms
  b2: pattern 010011101000 bit 1ms
  b3: pattern 010001000001 bit 1ms
  b4: pattern 000111100001 bit 1ms
  b5: pattern 000101010001 bit 1ms
  b6: pattern 010011110001 bit 1ms
  b7: pattern 000111100000 bit 1ms
  cin: pattern 101010101010 bit 1ms
  sum0: pattern 000100011100 bit 1ms
  sum1: pattern 010011010100 bit 1ms
  sum2: pattern 100001110100 bit 1ms
  sum3: pattern 110011100001 bit 1ms
  sum4: pattern 010111111100 bit 1ms
  sum5: pattern 100111001001 bit 1ms
  sum6: pattern 100001011000 bit 1ms
  sum7: pattern 100101001000 bit 1ms
  ng: pattern 000000000010 bit 1ms
buses:
  a: a7..a0 hex
  b: b7..b0 hex
  sum: sum7..sum0 hex
cursors: [10.5ms]
```

</details>

## 見るべき値

| 番め | a | b | cin | sum (回路) | 正しい sum | ng |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | 0xFF4780EB | 0x80000000 (端) | 1 | 0x7F4780EC | 0x7F4780EC | 0 |
| 2 | 0xFFFFFFFF (端) | 0x80000000 (端) | 1 | 0x80000000 | 0x80000000 | 0 |
| 5 | 0xFFFFFFFF (端) | 0xFFFFFFFF (端) | 0 | 0xFFFFFFFE | 0xFFFFFFFE | 0 |
| 10 (X1) | 0x00000000 (端) | 0x00000000 (端) | 1 | 0x00000000 | 0x00000001 | **1** |

| 回路 | 一様な乱数 (種 1・2・3) | 端を混ぜた乱数 (種 1・2・3) |
| --- | --- | --- |
| 正しい | 0 件・0 件・0 件 | 0 件・0 件・0 件 |
| 間違い 1 (桁上げを落とす) | 50,075 件・50,126 件・49,987 件 | 46,147 件・46,091 件・46,053 件 |
| 間違い 2 (b = 0 の近道) | **0 件・0 件・0 件** (見落とす) | 2,515 件・2,433 件・2,504 件 |

- 乱数の試験が通っても、「試した入力では違わなかった」としか言えない。どの値を踏んだかを数える方法は 3-10 (カバレッジ)
- CI では種を固定して毎回同じ入力を流し、別に種を変えて流す回を足すと、同じ時間でより多くの入力を試せる。
  失敗した種は、固定の回の種の表に足しておく

## シミュレーションでの確かめ

Verilator 5.042 で、`sim/09-random.v` (正しい回路)・`sim/09-random-bad1.v`・`sim/09-random-bad2.v` を、
それぞれ `sim/09-random-tb.cpp` と組んで、種 1・2・3 を一様と端を混ぜた両方で走らせ直した (合わせて 18 回)。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| 正しい回路 | どの種・選び方でも 0 件、終了コード 0 | 同じ (6 回とも) | 合った |
| 間違い 1 の最初の NG (種 1・一様) | 0 番め、`0x16a087510`、期待 `0x16a097510` | 同じ | 合った |
| 間違い 2・一様 | 0 件、終了コード 0 (見落とす) | 同じ (種 1・2・3) | 合った |
| 間違い 2・端を混ぜる | 10・25・19 番めで最初の NG、2,515・2,433・2,504 件、終了コード 1 | 同じ | 合った |
| 間違い 2 の件数の見込み | 10 万 ÷ 40 = 2,500 | 2,433〜2,515 | 合った |
| 図 2 の各ビット | `vec.txt` の 12 行 | 下の 8 ビットを並べ直して一致 | 合った |
| lint | 警告なし | `DECLFILENAME` だけ (sim/ のファイル名のため) | 合った |
| lint (間違いの 2 つ) | 間違い 1 は `c16` の `UNUSEDSIGNAL`、間違い 2 は警告なし | 同じ | 合った |

## 出典

自作。

参考: [メルセンヌ・ツイスタ (Wikipedia)](https://ja.wikipedia.org/wiki/%E3%83%A1%E3%83%AB%E3%82%BB%E3%83%B3%E3%83%8C%E3%83%BB%E3%83%84%E3%82%A4%E3%82%B9%E3%82%BF)、[Verilator のマニュアル](https://www.verilator.org/guide/latest/)

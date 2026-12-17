---
book: fpga
chapter: 3
id: 3-13
title: 参照モデルと突き合わせる — C++ のモデルと RTL
tier: 200
source: 自作
board: —
device: SIM
hwtest: 2026-12-17
---

# 3-13 参照モデルと突き合わせる — C++ のモデルと RTL

3-3 の参照モデルは「1 足す」だけで、回路と 1 クロックずつ同じ歩みで比べられた。
何クロックもかけて答えを出す回路では、そうはいかない。回路は引き算を何度も繰り返して答えを出すが、
C++ の参照モデル `std::gcd` は 1 行で答えを返す。途中の歩みはまるで違う。

そこで、**途中ではなく、答えが出た時点で比べる**。この題では、2 つの 8 ビットの数の最大公約数 (GCD) を引き算で求める回路を、
C++ の `std::gcd` と 65,536 組の全部で突き合わせる。止まってしまう間違いを見つけるための「待ち時間の上限」も入れる。

この題は組まない題で、実体配線図と Analog Discovery 3 は付けない。PC の中だけで動かす (`device: SIM`)。

## 説明

- RTL (Register Transfer Level) は、フリップフロップと、その間の計算で回路を書いた Verilog のこと。合成して FPGA に載せるのは RTL だ
- **参照モデル** は、同じ仕事を、速さや作りやすさを気にせずに書いた別の実装。C++ の標準の関数のように、正しさを信じられるものを選ぶ
- 比べる単位を **取引** (transaction) と呼ぶ。ここでは「a と b を渡す → 答え y が返る」が 1 取引だ。
  回路が何クロックかけたかは問わず、`done` が 1 になったときの `y` を比べる
- 回路が止まって `done` を出さないと、テストベンチは永遠に待つ。**待ち時間に上限を決め**、超えたら失敗と見なして次へ進む
- 8 ビットの 2 つの入力は 65,536 組で、全部を試せる (3-4 の表の 16 ビット入力にあたる)

## 流れの図

図 1 は、1 取引ぶんの流れだ。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/03-simulation/plantuml/13-ref-model.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title 図1 1 取引: start で渡し、done まで待ち、std::gcd と比べる

start
:a_in・b_in を置き、start = 1 で 1 クロック;
:start = 0;
while (done が 0 で、600 クロックに達していない?) is (待つ)
  :1 クロック;
endwhile
if (done が来ない?) then (はい)
  :「終わらない」と数え、リセットして次へ;
elseif (y が std::gcd(a, b) と違う?) then (はい)
  :不一致を数える (最初の 3 件は表示);
else (一致)
endif
:かかったクロックの最大を覚える;
stop
@enduml
```

</details>

## Verilog

全体は `sim/13-ref-model.v`。計算の中心は次の所で、ユークリッドの互除法を割り算ではなく引き算で行う。

```verilog
// gcd8.v (計算の所)
end else if (busy) begin
    if (b == 8'd0) begin          // 終わり。答えは a
        y    <= a;
        done <= 1'b1;
        busy <= 1'b0;
    end else if (a >= b) begin    // 大きいほうから小さいほうを引く
        a <= a - b;
    end else begin                // a < b なら入れ替える
        a <= b;
        b <= a;
    end
end
```

- `start && !busy` のクロックで `a_in`・`b_in` を `a`・`b` に取り込み、`busy` を 1 にする
- 1 クロックに 1 回、引くか入れ替える。`b` が 0 になったら `a` が答えで、`done` を 1 クロックだけ 1 にする
- 0 を含む組も成り立つ。gcd(a, 0) は a、gcd(0, b) は入れ替えのあと b、gcd(0, 0) は 0 で、`std::gcd` と同じ約束だ

間違えた回路も用意した。`>=` を `>` と書いた。

```text
-                end else if (a >= b) begin
+                end else if (a > b) begin
```

## テストベンチ

全体は `sim/13-ref-model-tb.cpp`。取引の所を抜き出す。

```cpp
// tb_gcd.cpp (抜き出し)
for (int a = 0; a < 256; a++) {
    for (int b = 0; b < 256; b++) {
        top.a_in = a;
        top.b_in = b;
        top.start = 1;
        tick();                               // 1 クロック (立ち上がりと立ち下がり)
        top.start = 0;
        int n = 0;                            // start の次のクロックから done までの数
        while (!top.done && n < limit) {      // limit = 600
            tick();
            n++;
        }
        const int expected = std::gcd(a, b);  // 参照モデル
        if (!top.done || top.y != expected) {
            errors++;                         // 最初の 3 件を表示し、リセットして次へ
        }
        // done が来たら、n の最大と、その組を覚える
        tick();                               // done を下ろす
    }
}
```

- 上限の 600 は、正しい回路のいちばん長い取引 (259 クロック、下の結果) の 2 倍より長く取った
- 回路が止まったときは、`rst_n` を 1 クロック 0 にして、次の組を始められるようにする
- 12 と 18 の取引を `trace.txt` に書く。図 2 に使った

## 動かす

```bash
# WSL2 の bash
verilator --lint-only -Wall gcd8.v
verilator -Wall --cc --exe --build gcd8.v tb_gcd.cpp
./obj_dir/Vgcd8 ; echo "終了コード $?"
```

lint は警告なし (ファイル名の `DECLFILENAME` は除く) で通った。正しい回路の結果は次のとおりだった。終了コードは 0。

```text
65536 組で不一致 0 件。いちばん長いのは gcd(254, 255) の 259 クロック。合わせて 1840308 クロック
```

- 65,536 組の全部で、回路の答えが `std::gcd` と一致した
- いちばん長いのは gcd(254, 255)。差が 1 の 2 つの数では、1 ずつしか減らない引き算が長く続く
- 184 万クロックの全体が、この PC (WSL2) で 0.07 秒だった

### 止まる回路を見つける

`>` と書いた回路では、`a` と `b` が等しくなると、引かずに入れ替え続けて終わらない。

```text
NG: gcd(1, 1) が 600 クロック待っても終わらない
NG: gcd(1, 2) が 600 クロック待っても終わらない
NG: gcd(1, 3) が 600 クロック待っても終わらない
65536 組で不一致 65025 件。いちばん長いのは gcd(0, 1) の 2 クロック。合わせて 39211865 クロック
```

終了コードは 1。65,536 組のうち、終わったのは a か b が 0 の 511 組 (256 + 256 − 1) だけだった。
0 を含まない組は、引き算の途中で必ず a と b が等しくなる所を通る (最後は gcd と gcd になる) ので、全部止まる。
上限が無ければ、テストベンチは gcd(1, 1) で止まったまま何も言わない。上限を入れたので、1.3 秒ほどで全部を回り終えた。

## 計器の設定

組まない題なので、計器は使わない。正しい回路で gcd(12, 18) を計算した取引を、`trace.txt` からロジックアナライザの画面と同じ形の図 2 に描く。
実機で測った波形ではない。1 クロックを 1 µs (マイクロ秒) と見なし、`start` を受けた立ち上がりを 1 µs に置いた。
`y` の始めの 1 は、前の取引 gcd(12, 17) の答えが残っているもの。カーソル X1 は `done` が 1 の間の真ん中 (8.5 µs) に置いた。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/03-simulation/logic/13-ref-model.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 gcd(12, 18) の 1 取引。start から 7 クロックで done、y = 6
device: generic
window: 10us
axis: us
signals:
  clk: clock 1MHz
  start: edges 0us=0 0.5us=1 1.5us=0
  busy: edges 0us=0 1us=1 8us=0
  done: edges 0us=0 8us=1 9us=0
  y0: edges 0us=1 8us=0
  y1: edges 0us=0 8us=1
  y2: edges 0us=0 8us=1
  y3: low
  y4: low
  y5: low
  y6: low
  y7: low
buses:
  y: y7..y0 dec
cursors: [8.5us]
```

</details>

## 見るべき値

gcd(12, 18) の中の歩み。a と b は回路の中の値で、図 2 には出していない (Verilog の手順をたどった値)。

| start のあとの立ち上がり | 動き | a, b (立ち上がりのあと) |
| --- | --- | --- |
| 0 (1 µs、start を受ける) | 取り込む | 12, 18 |
| 1 (2 µs) | a < b なので入れ替える | 18, 12 |
| 2 (3 µs) | 引く | 6, 12 |
| 3 (4 µs) | 入れ替える | 12, 6 |
| 4 (5 µs) | 引く | 6, 6 |
| 5 (6 µs) | 引く (a = b なので `>=` で引く) | 0, 6 |
| 6 (7 µs) | 入れ替える | 6, 0 |
| 7 (8 µs、X1 の手前) | b = 0 なので終わり。y = 6、done = 1 | 6, 0 |

| 回路 | 不一致 | いちばん長い取引 | 全体のクロック |
| --- | --- | --- | --- |
| 正しい (`>=`) | 0 件 / 65,536 組 | gcd(254, 255) の 259 クロック | 1,840,308 |
| 間違い (`>`) | 65,025 件 (全部「終わらない」) | gcd(0, 1) の 2 クロック | 39,211,865 |

- 5 番めの行が、間違いの分かれ目だ。`>` の回路は a = b = 6 で入れ替えに進み、6, 6 のまま回り続ける
- テストベンチの `n` は、start を受けた立ち上がりの次から数えるので、gcd(12, 18) は 7 クロック (図 2 の busy の幅 7 µs)

## シミュレーションでの確かめ

Verilator 5.042 で、`sim/13-ref-model.v` と `sim/13-ref-model-bad.v` を、それぞれ `sim/13-ref-model-tb.cpp` と組んで走らせ直した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| 正しい回路 | 不一致 0 件、最長 gcd(254, 255) の 259 クロック、合計 1,840,308 クロック、終了コード 0 | 同じ | 合った |
| 間違えた回路 | 最初の NG は gcd(1, 1)、65,025 件、終了コード 1 | 同じ | 合った |
| 間違えた回路の件数 | 65,536 − 511 = 65,025 | 同じ | 合った |
| gcd(12, 18) | 7 クロックで done、y = 6 | `trace.txt` の n = 7 で done = 1、y = 6 | 合った |
| 図 2 | busy 1〜8 µs、done 8〜9 µs、y = 6 | `check` のカーソルの読みと一致 | 合った |
| 速さ | 正しい回路 0.07 秒、間違えた回路 1.3 秒 | 0.069 秒、1.265 秒 (`time` の real) | 合った |

## 出典

自作。引き算による互除法は、ユークリッドの互除法の元の形による。`std::gcd` は C++17 の `<numeric>` の関数。

参考: [ユークリッドの互除法 (Wikipedia)](https://ja.wikipedia.org/wiki/%E3%83%A6%E3%83%BC%E3%82%AF%E3%83%AA%E3%83%83%E3%83%89%E3%81%AE%E4%BA%92%E9%99%A4%E6%B3%95)、[Verilator のマニュアル](https://www.verilator.org/guide/latest/)

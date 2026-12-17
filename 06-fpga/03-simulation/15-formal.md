---
book: fpga
chapter: 3
id: 3-15
title: 形式検証の入口 — カウンタの性質を証明する
tier: 200
source: 自作
board: —
device: SIM
hwtest: 2026-12-17
---

# 3-15 形式検証の入口 — カウンタの性質を証明する

3-8 では、10 進カウンタに「9 を超えない」という見張り (`assert`) を付け、テストベンチの入力を流して確かめた。
しかし、流した入力で鳴らなかっただけで、**どんな入力の並びでも** 9 を超えないとは言えない (3-9・3-10)。

**形式検証** (formal verification) は、入力を流す代わりに、回路と性質を論理式にして、
「性質が破れる入力の並びがあるか」を SAT ソルバ (論理式を満たす値を探す道具) に探させる。
無いと分かれば、それは試したのではなく **証明した** ことになる。

この題では、Yosys の `sat` コマンドで、3-8 のカウンタの「9 を超えない」を証明し、3-8 の間違い 1 の回路では破れる並びを出させる。

この題は組まない題で、実体配線図と Analog Discovery 3 は付けない。PC の中だけで動かす (`device: SIM`)。

## 説明

- 性質は、回路の Verilog の中に `` `ifdef FORMAL `` で囲んで `assert` で書く。`read_verilog -formal` で読んだときだけ有効になり、シミュレーションと合成には混ざらない
- 証明には **帰納法** (temporal induction) を使う。2 つを確かめる:
  1. **基底**: 始めの状態 (ここではリセット後と同じ `q = 0`) で性質が成り立つ
  2. **帰納の段**: 性質が成り立つ **どんな** 状態から 1 クロック進めても、どんな入力でも、性質が成り立つ
- 2 つとも成り立てば、何クロック先でも成り立つ。帰納の段は、始めの状態から届かない状態も含めて調べるので、強い
- 帰納の段が破れても、性質が間違いとは限らない。届かない状態から破れる並びを見つけただけのことがある。そのときは、性質を強めて (別の性質を足して) やり直す
- 基底を何クロックぶんも延ばして破れる並びを探すのを **有界モデル検査** (BMC、bounded model checking) と呼ぶ。見つかった並びを **反例** と呼ぶ

## 流れの図

図 1 は、Yosys の `sat -tempinduct` の流れだ。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/03-simulation/plantuml/15-formal.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title 図1 sat -tempinduct: 基底と帰納の段を長さ 1 から順に調べる

start
:read_verilog -formal で回路と assert を読む;
:prep で回路を整える;
:長さ k = 1;
repeat
  if (基底: q = 0 から k クロックで性質が破れる?) then (はい)
    :反例を表示して FAIL;
    stop
  endif
  if (帰納の段: 性質が k クロック成り立つ並びの次で破れる?) then (いいえ)
    :SUCCESS (証明できた);
    stop
  endif
  :帰納の段の反例を表示し、k を 1 増やす;
repeat while (k が上限 (-maxsteps) を超えていない?) is (はい)
:proof failed (決まらない);
stop
@enduml
```

</details>

## Verilog

全体は `sim/15-formal.v`。回路は 3-8 の `dec_counter` のままで、後ろに性質を足した。

```verilog
`ifdef FORMAL
    always @* begin
`ifndef ONLY_NOT12
        assert (q <= 4'd9);          // 性質 A: 9 を超えない
`endif
`ifdef WITH_NOT12
        assert (q != 4'd12);         // 性質 B: 12 にならない
`endif
    end
`endif
```

- 性質 A は、3-8 の見張りの 1 つ目と同じ式だ
- 性質 B は「12 にならない」。A が成り立てば B も成り立つが、B だけを証明しようとすると、帰納の段で困る (下の「性質 B だけでは」)
- `WITH_NOT12` と `ONLY_NOT12` は、性質を選ぶための印。何も付けなければ A だけ
- `FORMAL` を付けない Verilator の lint は、ファイル名の `DECLFILENAME` のほかに警告を出さなかった。`-DFORMAL` を付けても同じだった

間違えた回路 `sim/15-formal-bad.v` は、3-8 の間違い 1 と同じく、9 で戻すところを 10 で戻す。

## 動かす

```bash
# WSL2 の bash
yosys -p 'read_verilog -formal dec_counter.v; prep -top dec_counter; chformal -lower;
          sat -tempinduct -prove-asserts -set-init-zero -verify'
```

- `chformal -lower` は、Yosys が `assert` を読んで作る `$check` というセルを、`sat` が読める `$assert` に直す。付けないと `No SAT model available for cell … ($check)` と言って止まる
- `-prove-asserts` は、回路の中の `assert` を全部証明する
- `-set-init-zero` は、始めの状態のレジスタを全部 0 にする。リセット後の `q = 0` と同じだ
- `-verify` を付けると、証明できなかったときに Yosys の終了コードが 1 になる (CI で使える)

Yosys 0.70+16 で性質 A を調べた結果 (抜き出し) は次のとおりだった。終了コードは 0。

```text
** Trying induction with length 1 **
[base case 1] Solving problem with 164 variables and 437 clauses..
Base case for induction length 1 proven.
[induction step 1] Solving problem with 334 variables and 893 clauses..
Induction step proven: SUCCESS!
```

長さ 1 で証明できた。`q` が 0〜9 のどれでも、`rst_n` と `en` がどうであっても、次の `q` は 0〜9 に入る。
3-8 では入力の並びを 1 通りしか試していないが、ここでは **全部の入力の並び** について言えた。

### 性質 B だけでは

性質 B (`-DONLY_NOT12 -DWITH_NOT12`) だけを、長さ 1 に限って (`-maxsteps 1`)、入力と出力を表示させて調べた (`-verify` を外し、`-show-inputs -show-outputs` を付けた)。

```text
Base case for induction length 1 proven.
Induction step failed. Incrementing induction length.
  init \q                       11         b          1011
     1 \en                       1         1             1
     1 \q                       11         b          1011
     1 \rst_n                    1         1             1
     2 \q                       12         c          1100
Reached maximum number of time steps -> proof failed.
```

(見出しと区切りの行、`clk` の行、時刻 2 の `en`・`rst_n` の行を省いた。) 帰納の段の反例は、`q = 11` から `en = 1` で 1 クロック進めると 12 になる、というものだった。
11 は 12 ではないので性質 B は成り立っているが、次で破れる。しかし `q = 11` は、0 から始めると決して届かない状態だ。
B は正しいのに、B だけでは帰納法で証明できない。

そこで、A と B を両方書いて (`-DWITH_NOT12`) 調べると、長さ 1 で `SUCCESS` になった (終了コード 0)。
A が「11 には居ない」ことを帰納の段に教えるので、11 から始める反例が消える。性質を足して強めると証明できる、というのが帰納法の使い方の要だ。

### 間違えた回路の反例

`sim/15-formal-bad.v` で性質 A を調べると、帰納の段は長さ 1〜10 で破れ続け、長さ 11 の基底で反例が見つかった。

```text
[base case 11] Solving problem with 2632 variables and 7473 clauses..
SAT temporal induction proof finished - model found for base case: FAIL!
```

`-verify` を付けた回では終了コード 1。表示された反例は、`q = 0` から `en = 1` を 10 クロック続けて、11 番めの時刻に `q = 10` になる並びだった
(最後の時刻の `rst_n` は 0 だったが、`q` はその時刻の前のクロックで決まるので関係ない)。
3-8 では、テストベンチを書いて走らせて 120 ns で見つけた間違いを、ここでは入力を 1 つも書かずに見つけた。

## 計器の設定

組まない題なので、計器は使わない。間違えた回路の反例 (Yosys が表示した時刻 1〜11 の `en`・`rst_n`・`q`) を、
ロジックアナライザの画面と同じ形の図 2 に描く。1 時刻を 1 クロック = 1 µs と見なした計算の図で、実機で測った波形ではない。
`rst_n` は時刻 1〜10 が 1 で、11 は 0 だった。カーソル X1 は時刻 11 (10〜11 µs) の真ん中に置いた。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/03-simulation/logic/15-formal.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 間違えた dec_counter の反例。q = 0 から 10 クロックで q = 10 (性質 A が破れる)
device: generic
window: 11us
axis: us
signals:
  clk: clock 1MHz
  en: pattern 11111111111 bit 1us
  rst_n: pattern 11111111110 bit 1us
  q0: pattern 01010101010 bit 1us
  q1: pattern 00110011001 bit 1us
  q2: pattern 00001111000 bit 1us
  q3: pattern 00000000111 bit 1us
buses:
  q: q3..q0 dec
cursors: [10.5us]
```

</details>

## 見るべき値

| 調べたもの | 回路 | Yosys の結果 | 終了コード (`-verify`) |
| --- | --- | --- | --- |
| 性質 A (`q <= 9`) | 正しい | 長さ 1 で `SUCCESS` (証明できた) | 0 |
| 性質 B (`q != 12`) だけ、`-maxsteps 1` | 正しい | 帰納の段が `q = 11` の反例で破れ、`proof failed` | 1 |
| 性質 A と B | 正しい | 長さ 1 で `SUCCESS` | 0 |
| 性質 A | 間違い (10 で戻す) | 長さ 11 の基底で反例 (`q = 10`)、`FAIL` | 1 |

- 図 2 の X1 で `q = 10`、`en` と `rst_n` は 10 クロック 1 のまま。3-8 の図 2 の 120 ns の谷と同じことが起きている
- 4 ビットのカウンタは状態が 16 しかないので、どれも 1 秒かからずに終わった。状態が増えると、ソルバの時間は急に増える。
  形式検証は、小さな部品 (カウンタ・状態機械・FIFO の満杯と空) の性質に使うのが入口だ

## シミュレーションでの確かめ

Yosys 0.70+16 の `sat` で、`sim/15-formal.v` (印なし・`-DONLY_NOT12 -DWITH_NOT12`・`-DWITH_NOT12`) と `sim/15-formal-bad.v` を調べ直した。
同じファイルに Verilator 5.042 の lint (`FORMAL` あり・なし) と Icarus Verilog 12.0 の読み込み (`-DFORMAL`) を掛けた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| 性質 A | 長さ 1 で SUCCESS、終了コード 0 | 同じ | 合った |
| 性質 B だけ | 帰納の段の反例 `q = 11 → 12`、proof failed、終了コード 1 | 同じ | 合った |
| 性質 A と B | 長さ 1 で SUCCESS、終了コード 0 | 同じ | 合った |
| 間違えた回路 | 長さ 11 の基底で反例、q が 0〜10、終了コード 1 | 同じ | 合った |
| 図 2 | 反例の時刻 1〜11 の値 | Yosys の表と一致 (`check` の読み q = 10) | 合った |
| lint・読み込み | `DECLFILENAME` だけ、Icarus はエラーなし | 同じ | 合った |

この版の Yosys で、性質 B だけを `-maxsteps` を付けずに調べると、帰納の長さを延ばした末に長さ 4 で `SUCCESS` と表示した。
`q = 10` で `en = 0` のまま待ってから 11・12 と進む並びは長さに関わらず作れる (`sat -seq 5` で 10・10・10・11・12 の並びが作れることを確かめた) ので、
この表示の理由はここでは確かめきれていない。本文では長さ 1 の帰納だけを使った。

## 出典

自作。`sat` の `-tempinduct`・`-prove-asserts`・`-set-init-zero` は Yosys のマニュアルの `sat` の項、`chformal` の `-lower` は `yosys -p "help chformal"` の説明による。
SymbiYosys (`sby`) を使うと、この手順を設定ファイルにまとめられる (この題では使わない)。

参考: [Yosys のマニュアル (sat)](https://yosyshq.readthedocs.io/projects/yosys/en/latest/cmd/index_passes_sat.html)、[形式的検証 (Wikipedia)](https://ja.wikipedia.org/wiki/%E5%BD%A2%E5%BC%8F%E7%9A%84%E6%A4%9C%E8%A8%BC)、[モデル検査 (Wikipedia)](https://ja.wikipedia.org/wiki/%E3%83%A2%E3%83%87%E3%83%AB%E6%A4%9C%E6%9F%BB)

---
book: fpga
chapter: 9
id: 9-3
title: 最高の動作周波数 — タイミングの報告を読む
tier: 100
source: 自作
board: —
device: FPGA
---

# 9-3 最高の動作周波数 — タイミングの報告を読む

> [!WARNING]
> **この題の数は、すべて PC の配置配線 (nextpnr) の見積りである。実機では測っていない。**
> 合成・配置配線を手元の PC で通して、nextpnr の報告を読んだ。遅れの値が実物の FPGA と合うかは確かめていない。
> 実機で確かめるときは、最後の節の手順で測り、結果を表に書き加える。

9-1 では、クロックの前後に D を動かしてはいけない窓 (セットアップとホールド) を見た。
FPGA の道具は、回路の中のすべてのフリップフロップ (FF) の間で、この窓が守られるかを調べる。
守れる一番速いクロックが、その回路の**最高の動作周波数**だ。

この題では、2-4 のカウンタを桁数を変えて 3 つ作り、配置配線の報告から次の 3 つを読む。

- 最高の動作周波数は何 MHz か
- 一番遅い経路 (**クリティカルパス**) は、どこを通って何 ns かかるか
- 桁数を増やすと、なぜ遅くなるか

この題は組まない題なので、実体配線図・Analog Discovery 3・`logic` の図は入れない。

## 説明

- FF から FF までの 1 本の経路の遅れは、次の 4 つの和になる

| 区間 | 何か |
| --- | --- |
| clk-to-q | クロックの立ち上がりから、FF の出力 Q が変わるまで |
| 配線 (routing) | FF の出力から、次の部品の入力までの線 |
| 論理 (logic) | LUT や加算器 (ALU) の中。1 つ通るごとに足される |
| setup | 次の FF の D が、立ち上がりの前に落ち着いていなければならない時間 (9-1 のセットアップ) |

- 1 クロックの長さ (周期) は、**一番遅い経路の遅れより長くなければならない**。短いと、D が落ち着く前に次の立ち上がりが来る
- 最高の動作周波数 = 1 ÷ 一番遅い経路の遅れ。nextpnr はこれを `Max frequency for clock` の行に出す
- 一番遅い 1 本だけが効く。ほかの経路がどれだけ速くても、周波数は上がらない
- 道具に目標の周波数を教えるのが `--freq` である。書かなければ 12 MHz で確かめる (8-4)。
  目標は**合否の判定の基準**で、回路の速さそのものは変えない (下の「目標を上げると」)

## ブロック図

図1は、16 桁のカウンタで nextpnr が報告した一番遅い経路。数は下の報告から写した。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/plantuml/03-fmax-report.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 16 桁のカウンタの一番遅い経路。合計 3.70 ns (nextpnr の見積り)

rectangle "FF の Q\nclk-to-q 0.46" as Q #E8F0FE
rectangle "配線\n0.43" as W #FFF8E1
rectangle "桁上げの鎖 (ALU)\n最初の 1.04\n以降 1 桁 0.06 × 14" as C #E6F4EA
rectangle "最上位の SUM\n0.56" as S #E6F4EA
rectangle "FF の D\nsetup 0.40" as D #F3E5F5

Q --> W
W --> C
C --> S
S --> D
@enduml
```

</details>

## Verilog

カウンタは 2-4 の `counter.v` をそのまま使う。桁数 `W` を変えられる最上位だけを書く。
出力は最上位のビット `msb` の 1 本にした。途中の桁を捨てると、合成の道具が使わない桁を消してしまうので、
全部の桁が必要な「最上位ビット」だけを出す。

```verilog
// top_fmax.v  最高の動作周波数を調べる最上位。W を変えて、カウンタの桁数ごとの値を並べる
module top_fmax #(
    parameter W = 16
) (
    input  clk,        // 52 番ピン。ボードの 27 MHz
    input  rst_n,      // 4 番ピン。ボードの押しボタン (押すと 0)
    output msb         // 38 番ピン。カウンタの最上位ビット
);
    wire [W-1:0] count;

    counter #(.W(W)) u (.clk(clk), .rst(~rst_n), .count(count));

    assign msb = count[W-1];
endmodule
```

制約ファイル `fmax.cst`。書き方は 8-5。

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "msb" 38;
IO_PORT "msb" IO_TYPE=LVCMOS33 DRIVE=8;
```

```bash
# WSL2 の bash
verilator --lint-only -Wall top_fmax.v counter.v
```

lint は警告 0 件で通った。

## 合成と配置配線

道具は OSS CAD Suite の yosys 0.70+16 と nextpnr-himbaechel 0.11.1-179 (8-3)。
桁数は yosys の `chparam` で変える。

```bash
# WSL2 の bash
yosys -p "read_verilog top_fmax.v counter.v; chparam -set W 32 top_fmax; \
          synth_gowin -top top_fmax -json t32.json"
nextpnr-himbaechel --json t32.json --write p32.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=fmax.cst --freq 27
```

`W` を 8・16・32 にして 3 回回した結果を並べる。「最高の周波数」は、配置配線の最後に出る `Max frequency` の値である。

| 桁数 W | LUT4 | ALU | DFF | 最高の周波数 (配置配線の見積り) | 一番遅い経路 |
| --- | --- | --- | --- | --- | --- |
| 8 | 12 | 10 | 8 | 266.45 MHz | 3.75 ns |
| 16 | 20 | 18 | 16 | 270.42 MHz | 3.70 ns |
| 32 | 36 | 34 | 32 | 216.92 MHz | 4.61 ns |

- 3 つとも 27 MHz (周期 37.04 ns) で PASS した。一番遅い 32 桁でも、27 MHz の 8 倍ほどの余裕がある
- 16 → 32 桁で 0.91 ns 遅くなった。1 桁あたり 0.06 ns ほどである
- 8 桁は 16 桁より遅く出た。鎖は短いが、足し算の答えの 1 本が隣の LUT を素通りしてから FF に入る配線になり、その LUT の 0.62 ns が足された。
  配置と配線の都合で、種を変えると速くなることもある (下の「毎回同じではない」)
- 1 ÷ 3.70 ns = 270.3 MHz と計算すると、報告の値と丸めの範囲で合う

## 報告を読む

32 桁のときの一番遅い経路の報告を抜き出す (同じ種類の行は途中を省いた)。

```text
Info: Critical path report for clock 'u.clk' (posedge -> posedge):
Info:       type curr  total name
Info:   clk-to-q  0.46  0.46 Source count_DFFR_Q_31.Q
Info:    routing  0.43  0.89 Net count[0] (23,16) -> (23,15)
Info:      logic  1.04  1.93 Source count_DFFR_Q_30_D_ALU_SUM_CIN_ALU_COUT.COUT
Info:      logic  0.06  1.99 Source count_DFFR_Q_30_D_ALU_SUM.COUT
Info:      logic  0.06  2.05 Source count_DFFR_Q_29_D_ALU_SUM.COUT
   ... (0.06 ns の行が 27 回続く)
Info:      logic  0.06  3.64 Source count_DFFR_Q_1_D_ALU_SUM.COUT
Info:      logic  0.56  4.21 Source count_DFFR_Q_D_ALU_SUM.SUM
Info:      setup  0.40  4.61 Source count_DFFR_Q.D
Info: 4.17 ns logic, 0.44 ns routing
Info: Max frequency for clock 'u.clk': 216.92 MHz (PASS at 27.00 MHz)
```

- `curr` はその区間の遅れ、`total` は始まりからの合計。最後の `total` の 4.61 ns が、この経路の遅れ
- 通っているのは **加算器の桁上げの鎖**である。`r + 1` の最下位から最上位まで、桁上げが 1 桁ずつ伝わる。
  Gowin の FPGA には、この鎖を速く通す専用の回路 (ALU) があり、1 桁 0.06 ns で進む
- 経路の初めの 1.04 ns は、最初の ALU の入力から桁上げの出力まで。鎖の途中の線 (routing) は、nextpnr の見積りでは 0.00 ns と出ている
- 配線 (routing) の 0.43 ns は、FF の出力から鎖の入口までの 1 本だけ。3 つの回路で同じだった
- 桁数が増えると、鎖が長くなる。これが遅くなる理由である

## 毎回同じではない

配置配線は、部品を置く場所を探索で決める。乱数の種 (`--seed`) を変えると、置き場所が変わり、数も変わることがある。
`--seed` を 1〜5 にして、最高の周波数を比べた (指定しないときの値は 266.45・270.42・216.92 MHz)。

| 桁数 W | seed 1 | seed 2 | seed 3 | seed 4 | seed 5 |
| --- | --- | --- | --- | --- | --- |
| 8 | 258.26 | 266.45 | 240.96 | 240.96 | 308.45 |
| 16 | 270.42 | 270.42 | 270.42 | 270.42 | 270.42 |
| 32 | 181.23 | 190.84 | 216.92 | 181.23 | 216.92 |

単位は MHz。同じ回路でも、種だけで 8 桁は 3 割近く、32 桁は 2 割変わった。16 桁は 5 回とも同じだった。**数を書くときは、道具の版と `--seed` を添える。**

### なぜ乱数を使うのか

**一番良い置き方を、計算で求めきれないからである。** 部品 100 個を 100 か所に置くだけでも、並べ方は約 10 の 158 乗通りある。
そこで nextpnr は最善をあきらめ、十分に良い置き方を探す。乱数は、その探し方の中で使う。

- **出発点**: 最初は、部品を乱数でばらまく。そこから、配線が短くなる位置を計算で求めていく
- **途中の選び方**: 求めた位置の近くで、空いている場所を乱数で選んで収める

出発点や選び方が違うと、たどり着く置き方も違う。だから種を変えると速さが変わる。

**乱数でも、結果は再現できる。** 種から計算で作る疑似乱数なので、道具の版・入力・設定・種が同じなら、同じ結果になる。
`--seed` を書かないときも決まった種から始まるので、毎回同じである。`-r` を付けると、毎回違う種になる。

種を変えて何度も回すのは、良い結果を引くまでくじを引き直すのに似ている。
**種を選ばないと目標に届かない回路は、余裕が無い** (例: 16-6 の 9K)。Verilog を少し直すと、また届かなくなることがある。
先に、遅い経路をレジスタで区切る (9-10) など、回路の側を速くする。

## 目標を上げると

32 桁のカウンタに `--freq 300` を渡すと、見積りの 216.92 MHz は目標に届かない。

```text
ERROR: Max frequency for clock 'u.clk': 216.92 MHz (FAIL at 300.00 MHz)
```

nextpnr は終了コード 1 で止まった (`--write` のファイル `p300.json` は書かれていた)。
**FAIL は「回路が壊れる」ではなく、「この目標では窓を守れない見込みだ」という意味である。**
`--freq` を書かないと 12 MHz で判定されるので、実際に使うクロック (このボードは 27) を必ず渡す (8-4)。

## この数が言わないこと

- ここで出るのは、**クロック `clk` で動く FF から FF までの経路**の見積りだけである。
  ピンから入る信号や、ピンへ出す信号の遅れ (9-13) は含まない
- **見積りは道具の版でも変わる。** 2026-10-14 の版の nextpnr (0.11.1-63) は、4 入力より小さい LUT (LUT1〜LUT3) の遅れのデータを持たず、そこを通る経路を数えなかった。
  2026-10-16 の[直し](https://github.com/YosysHQ/nextpnr/commit/e677d5c37378daf4e3f1a28145e5cdd086cf091f)で数えるようになり、この本の回路の多くで見積りが下がった
  (例: 8-13 の 20K は 443.07 → 180.86 MHz、9-5 の M = 16 は 648.93 → 81.73 MHz)。回路も FPGA も変わっていない。**古い版の数のほうが、楽観的すぎた**
- nextpnr の遅れの値が、実物の FPGA の遅れとどれだけ合うかは、この題では確かめていない。
  Gowin の純正の道具 (Gowin EDA) の報告とも比べていない
- 温度や電圧、チップごとのばらつきは、この見積りに含まれない。余裕を持って使う
- Verilator は遅れを持たないので、この数を出せない (9-1)

## 実機で確かめるなら (測って書く)

1. ボードの発振器 (27 MHz) では、最高の周波数の 1/8 までしか回さないので、限界は見えない。
   FPGA の中の PLL で、27 MHz より速いクロックを作る。PLL の使い方は、この題では扱わない
2. 回路の出力は、AD3 の Logic で読める速さまで**分周してから**ブレッドボードへ出す。
   ブレッドボードに出す信号は 3 MHz 以下にする (README)
3. クロックを段階的に上げて、カウンタの出力の周期が計算どおりか (数えこぼしが出ないか) を見る。
   計算と合わなくなった周波数が、実機の限界の目安になる
4. 結果を、この題の表の隣に「実測」の列として書き加える

## 見るべき値

計算値と道具の見積り。実機で測っていない。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| 8 桁の最高の周波数 | 266.45 MHz | nextpnr 0.11.1-179 の出力 (`--seed` 既定) |
| 16 桁の最高の周波数 | 270.42 MHz | 同上 |
| 32 桁の最高の周波数 | 216.92 MHz | 同上 |
| 32 桁の一番遅い経路 | 4.61 ns (論理 4.17 ns + 配線 0.44 ns) | 同上 |
| ALU 1 段の遅れ | 0.06 ns | 同上 |
| 27 MHz の周期 | 37.04 ns (計算値) | 1 ÷ 27 MHz |
| 実機の最高の周波数 | 測って書く | 上の手順 |

## シミュレーションでの確かめ

Verilator 5.042 と Yosys 0.70+16 で lint と合成を確かめたあと、OSS CAD Suite の Yosys 0.70+16 と nextpnr-himbaechel 0.11.1-179 で、
本文のコマンドのまま合成と配置配線を走らせ直した (本文の `top_fmax.v`・`fmax.cst` と 2-4 の `counter.v`)。
置き場は `sim/03-fmax-report.v`・`sim/03-fmax-report-counter.v`・`sim/03-fmax-report.cst`。
`--seed` は 1〜5 と、指定しない場合を走らせた。`gowin_pack` は通していない (この題は報告を読む題で、書き込まない)。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`) | 警告 0 件 | 0 件 | 合った |
| 最高の周波数 (W = 8・16・32、`--seed` 指定なし) | 266.45・270.42・216.92 MHz | 266.45・270.42・216.92 MHz | 合った |
| 一番遅い経路 (W = 32) | 4.61 ns (論理 4.17 ns + 配線 0.44 ns、setup 0.40 ns を含む) | 同じ。0.46 (clk-to-q)・0.43 (配線)・1.04・0.06 の連なり・0.56・0.40 (setup) で合計 4.61 ns、`4.17 ns logic, 0.44 ns routing` | 合った |
| W = 8 の経路 | 3.75 ns | 同じ (266.45 MHz の逆数) | 合った |
| `--seed` の表 (1〜5) | W = 8: 258.26・266.45・240.96・240.96・308.45、W = 16: 270.42 のまま、W = 32: 181.23・190.84・216.92・181.23・216.92 | 15 個とも同じ | 合った |
| 再現 (W = 32) | 種が同じなら同じ結果 | 指定なしを 2 回、`--seed 1` を 2 回回し、どちらも `--write` のファイルが 2 回とも同じ。`-r` の 3 回はすべて違うファイルで、181.23・190.84・216.92 MHz | 合った |
| 配置配線後の LUT4・ALU・DFF (nextpnr の `Device utilisation`) | 12・10・8 / 20・18・16 / 36・34・32 | 同じ | 合った |
| 合成直後 (yosys の `stat`) | (本文の表の数は nextpnr の値) | ALU 8・16・32、DFFR 8・16・32、LUT1 2 | 数え方の差 (合っている) |
| `--freq 300` (W = 32) | FAIL、終了コード 1、`p300.json` は書かれる | `ERROR: Max frequency ... 216.92 MHz (FAIL at 300.00 MHz)`、終了コード 1 | 合った |

- `--freq 300` で配線の前に出る見積り (`Estimated post-place max frequency` の 193.27 MHz) は、最後の 216.92 MHz とは別の行である。FAIL の判定は最後の値で出る
- nextpnr の ALU 10 は、yosys の ALU 8 に 2 個足された数である (W = 16・32 も 2 個ずつ)。LUT4 12 は、LUT1 の 2 個に ALU の 10 個を足した数 (20 = 2 + 18、36 = 2 + 34)。
  本文の表の LUT4・ALU は、nextpnr の `Device utilisation` の値と読む
- 実機の最高の周波数 (PLL で上げて測る) は実機が要るので確かめていない

## 出典

自作。

- `Max frequency`・クリティカルパスの報告の形: nextpnr-himbaechel 0.11.1-179 の出力
- 打ち方 (`--device`・`--vopt family`): [Apicula](https://github.com/YosysHQ/apicula) の README の Tang Nano 9K の節 (8-4)
- 乱数の使い所: [nextpnr](https://github.com/YosysHQ/nextpnr) のソースの `common/place/placer_heap.cc` (既定の配置の方法) と `common/kernel/deterministic_rng.h`
- セットアップとホールド: 9-1

---
book: fpga
chapter: 2
id: 2-17
title: 分周した信号をクロックに使わない理由
tier: 200
source: 自作
board: —
device: SIM
hwtest: 2026-12-17
---

# 2-17 分周した信号をクロックに使わない理由

回路の一部を遅く動かしたいとき、2-4 のカウンタのビットや 2-7 の分周の出力 (`clk_div`) を、別の `always @(posedge clk_div)` のクロックにしたくなる。
74HC のような IC を並べた回路ではふつうのやり方で、シミュレーションでも動く。だが FPGA では使わない。この冊では 2-5 のクロックイネーブルを使う。理由は 3 つある。

1. **データとクロックの競争になる**。`clk_div` はフリップフロップの出力なので、`clk` の立ち上がりから少し遅れて変わる。同じ `clk` で動くほかのフリップフロップ (下の `cnt`) の出力も、同じくらい遅れて変わる。`clk_div` で `cnt` を取り込む回路は、`clk_div` と `cnt` のどちらが先に届くかで、古い値か新しい値かが決まる。差は ns の桁で、配線の引き回しで変わる
2. **クロック用の配線を使えない**。FPGA には、全部のフリップフロップに同時にクロックを配る専用の配線 (クロックのネットワーク) がある。外のクロックのピンから来た `clk` はそこに載るが、ロジックが作った `clk_div` はふつうの配線で配られ、届く時刻がフリップフロップごとにばらつく (スキュー)
3. **タイミングの検査が難しくなる**。合成と配置配線の道具は、1 本のクロックの中の経路を検査するのが得意である。クロックが 2 本になると、2 本の間の関係を書いて教えなければならない (9-9)

この題では 1 を、遅れを入れたシミュレーションで確かめる。2 は Yosys の合成の結果で、クロックの線が 2 本になるのを見る。

組まない題なので、実体配線図と Analog Discovery 3 は入れない。

## 論理図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/02-sequential/plantuml/17-divided-clock.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 div_bad は clk_div を cap のクロックにする。div_good はクロックを clk だけにし、tick をイネーブルにする

package "div_bad (クロックが 2 本)" {
  rectangle "clk" as c1
  rectangle "cnt\n(4 ビット)" as n1 #FFF8E1
  rectangle "clk_div\n(FF 1 個で 2 分周)" as d1 #FFF8E1
  rectangle "cap\n(clk_div の立ち上がりで cnt を取る)" as p1 #FCE8E6
  c1 --> n1 : CLK
  c1 --> d1 : CLK
  n1 --> p1 : D
  d1 --> p1 : CLK (2 本目のクロック)
}

package "div_good (クロックは 1 本)" {
  rectangle "clk" as c2
  rectangle "cnt\n(4 ビット)" as n2 #FFF8E1
  rectangle "tick\n(FF 1 個。2 クロックに 1 回 1)" as t2 #FFF8E1
  rectangle "cap\n(tick が 1 の立ち上がりで cnt を取る)" as p2 #E6F4EA
  c2 --> n2 : CLK
  c2 --> t2 : CLK
  c2 --> p2 : CLK
  n2 --> p2 : D
  t2 --> p2 : CE (イネーブル)
}
@enduml
```

</details>

## Verilog

悪い書き方。`clk_div` を 2 本目のクロックにする。

```verilog
module div_bad (
    input            clk,
    input            rst,
    output reg [3:0] cnt,
    output reg       clk_div,
    output reg [3:0] cap
);
    always @(posedge clk)
        if (rst) begin
            cnt     <= 4'd0;
            clk_div <= 1'b0;
        end else begin
            cnt     <= cnt + 4'd1;
            clk_div <= ~clk_div;
        end

    always @(posedge clk_div)        // 2 本目のクロック
        cap <= cnt;
endmodule
```

よい書き方。クロックは `clk` だけにし、2-5 と同じく `tick` をイネーブルにする。

```verilog
module div_good (
    input            clk,
    input            rst,
    output reg [3:0] cnt,
    output reg       tick,
    output reg [3:0] cap
);
    always @(posedge clk)
        if (rst) begin
            cnt  <= 4'd0;
            tick <= 1'b0;
            cap  <= 4'd0;
        end else begin
            cnt  <= cnt + 4'd1;
            tick <= ~tick;
            if (tick) cap <= cnt;      // 同じクロック。tick が 1 のときだけ取る
        end
endmodule
```

遅れを確かめるため、`div_bad` に実物の遅れを入れたモデル `div_bad_delay` も書いた (`sim/17-divided-clock.v`。シミュレーションだけに使い、合成しない)。
`cnt` の出力は立ち上がりから `D_Q` だけ遅れて変わり、`clk_div` は `D_DIV` だけ遅れて `cap` に届く。

```verilog
            cnt     <= #(D_Q)   cnt + 4'd1;     // D_Q   = 2 ns
            clk_div <= #(D_DIV) ~clk_div;       // D_DIV = 1 ns か 3 ns
```

2 ns と 1 ns・3 ns は、競争の向きを見るために選んだ仮の値で、Tang Nano 9K の遅れの値ではない。

## 動かす

テストベンチ (`sim/17-divided-clock-tb.v`) は、`div_bad`・`div_good`・`div_bad_delay` の 2 通り (`D_DIV` = 1 ns と 3 ns) の 4 つを同じ `clk` で回し、立ち上がりの 1 µs (マイクロ秒) 後に `cap` を並べて出す。

```bash
# WSL2 の bash
verilator --lint-only -Wall --timing --top-module div_bad divided_clock.v     # div_good・div_bad_delay も同じく
verilator --binary --timing --trace --top-module tb_divided_clock divided_clock.v tb_divided_clock.v
./obj_dir/Vtb_divided_clock
```

遅れを `#` で書くので、ファイルの頭に `` `timescale 1us/1ns `` を書いた (ほかの題のようにコマンドで `--timescale` を渡すと、`#(0.002)` の単位が決まらないため)。lint は 3 つとも警告 0 件だった。出力は次のとおり。

```text
t=16000 cnt=1  bad: clk_div=1 cap=1  good: tick=1 cap=0  delay(div 1ns)=0 delay(div 3ns)=1
t=26000 cnt=2  bad: clk_div=0 cap=1  good: tick=0 cap=1  delay(div 1ns)=0 delay(div 3ns)=1
t=36000 cnt=3  bad: clk_div=1 cap=3  good: tick=1 cap=1  delay(div 1ns)=2 delay(div 3ns)=3
t=46000 cnt=4  bad: clk_div=0 cap=3  good: tick=0 cap=3  delay(div 1ns)=2 delay(div 3ns)=3
t=56000 cnt=5  bad: clk_div=1 cap=5  good: tick=1 cap=3  delay(div 1ns)=4 delay(div 3ns)=5
t=66000 cnt=6  bad: clk_div=0 cap=5  good: tick=0 cap=5  delay(div 1ns)=4 delay(div 3ns)=5
t=76000 cnt=7  bad: clk_div=1 cap=7  good: tick=1 cap=5  delay(div 1ns)=6 delay(div 3ns)=7
t=86000 cnt=8  bad: clk_div=0 cap=7  good: tick=0 cap=7  delay(div 1ns)=6 delay(div 3ns)=7
```

同じテストベンチを Icarus Verilog 12.0 (`iverilog -g2012`、3-6) でも回し、8 行とも同じ出力になった。

## シミュレーションの波形

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/02-sequential/logic/17-divided-clock.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 15 us の立ち上がりの直後を 1 ns 刻みで見る。DIV_E は CNT0 より先、DIV_L は後に届く
device: generic
time: 1ns/div
start: 14.997us
axis: ns
signals:
  CLK: edges 0s=0 15us=1
  CNT0: edges 0s=0 15.002us=1
  DIV_E: edges 0s=0 15.001us=1
  CAP_E0: edges 0s=0
  DIV_L: edges 0s=0 15.003us=1
  CAP_L0: edges 0s=0 15.003us=1
cursors: [15.001us, 15.003us]
```

</details>

CNT0 は `cnt` の最下位、DIV_E と DIV_L は遅れを 1 ns と 3 ns にした `clk_div`、CAP_E0 と CAP_L0 はそれぞれが取り込んだ `cap` の最下位である。

## 見るべき値 (シミュレーションを実行して得た値)

2 クロックに 1 回取り込んだ `cap` の値の並び。

| 書き方 | 取った値 | 取った時刻 |
| --- | --- | --- |
| `div_bad` (遅れの無いシミュレーション) | 1, 3, 5, 7 | `clk_div` の立ち上がり (15・35・55・75 µs) |
| `div_bad_delay`、`clk_div` が 1 ns で届く (`cnt` より先) | 0, 2, 4, 6 | 15.001・35.001 µs … |
| `div_bad_delay`、`clk_div` が 3 ns で届く (`cnt` より後) | 1, 3, 5, 7 | 15.003・35.003 µs … |
| `div_good` | 1, 3, 5, 7 | `tick` が 1 の次の `clk` の立ち上がり (25・45・65・85 µs) |

- **同じ回路で、届く順が 2 ns 入れ替わっただけで、取る値が 1 つずれた**。図2 のカーソル X1 = 15.001 µs では DIV_E が立ち、そのとき CNT0 はまだ 0 なので CAP_E0 は 0 のまま。X2 = 15.003 µs では DIV_L が立ち、CNT0 はもう 1 なので CAP_L0 は 1 になる
- 実物では、差がもっと小さいと、`cap` のフリップフロップのホールド時間 (9-1) を割り、0 でも 1 でもない時間が続くことがある (メタステーブル、9-6)
- 遅れの無いシミュレーションの `div_bad` は、1, 3, 5, 7 を取った。`clk_div` と `cnt` が同じ時刻に変わり、シミュレータが `cnt` を先に書き換えたからである。シミュレーションで「動いた」ことは、実物でどちらになるかを何も保証しない
- `div_good` は、どのフリップフロップも同じ `clk` の立ち上がりで、その直前の値を取る。届く順の競争が無いので、配線の遅れに関わらず 1, 3, 5, 7 を取る (取る時刻は `div_bad` の 1 クロック後)

### 合成の結果 (Yosys 0.70+16 の `synth_gowin`)

| 書き方 | フリップフロップ | クロックの線 |
| --- | --- | --- |
| `div_bad` | `DFFR` 5 個 (`cnt` と `clk_div`)、`DFF` 4 個 (`cap`) | 2 本。`clk` (入力のバッファ `IBUF` から) に 5 個、`clk_div` (`DFFR` の Q から) に 4 個 |
| `div_good` | `DFFR` 5 個 (`cnt` と `tick`)、`DFFRE` 4 個 (`cap`、イネーブル付き) | 1 本。`clk` に 9 個 |

`div_good` の `cap` は、イネーブル (CE) の入力を持つ `DFFRE` になった。2-5 で書いた「フリップフロップのイネーブルに素直に載る」の実例である。
`div_bad` の `clk_div` はフリップフロップの Q から出ているので、クロックのネットワークに載るかどうかは配置配線の道具が決める。配置配線の道具 (nextpnr・Gowin EDA) はこの環境に無いので、実際の配線とスキューは確かめていない。

### それでも遅いクロックがほしいとき

- 遅く動かしたいだけなら、クロックイネーブル (2-5) にする
- ほかの IC へ遅い信号を出すだけなら、分周した信号をピンに出すのはよい。ほかのフリップフロップのクロックにしなければ競争は起きない (8-13)
- 本当に周波数の違うクロックが要るなら、FPGA の PLL で作り、2 つのクロックの間は 9-7・9-8 の方法で受け渡す

## シミュレーションでの確かめ

道具は Verilator 5.042 (`--binary --timing --trace`、lint は `--lint-only -Wall --timing` をモジュールごとに)、Icarus Verilog 12.0、Yosys 0.70+16。回路は `sim/17-divided-clock.v`、テストベンチは `sim/17-divided-clock-tb.v` に置いた。図の波形 (logic フェンスの `edges`) は、実行で書き出した VCD の変化の時刻と 1 本ずつ突き合わせた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (3 つのモジュール) | 警告 0 件 | 3 つとも警告 0 件 | 合った |
| 取った値 | bad 1, 3, 5, 7・遅れ 1 ns 0, 2, 4, 6・遅れ 3 ns 1, 3, 5, 7・good 1, 3, 5, 7 | 上の出力のとおり (Verilator と Icarus Verilog で同じ) | 合った |
| 図 2 の波形 | CNT0 15.002 µs、DIV_E 15.001 µs、DIV_L と CAP_L0 15.003 µs | VCD と一致 | 合った |
| 合成のクロックの線 | bad 2 本 (5 個と 4 個)、good 1 本 (9 個) | `write_json` の DFF の CLK のつながりを数えた結果 | 合った |

遅れの値は仮の値で、実物の Tang Nano 9K のフリップフロップと配線の遅れではない。実物での確かめ (どちらの値を取るか) はしていない。

## 出典

自作。合成の結果は Yosys の `synth_gowin`
([Gowin のコマンドの一覧](https://yosyshq.readthedocs.io/projects/yosys/en/latest/cmd/index_techlibs_gowin.html)) による。

参考: [クロックスキュー (Wikipedia)](https://ja.wikipedia.org/wiki/クロックスキュー)

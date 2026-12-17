---
book: fpga
chapter: 9
id: 9-11
title: リセットの解除をクロックに合わせる
tier: 200
source: 自作
board: —
device: FPGA
hwtest: 2026-12-17
---

# 9-11 リセットの解除をクロックに合わせる

> [!WARNING]
> **この題は実機で組んでいない。** リセットの線の遅れ 1 ns は**仮の値のモデル**で、Icarus Verilog で動かした。
> 合成・配置配線・ビットストリーム作りまで手元の PC で通し、書き込みはしていない。

2-3 で、非同期のリセットはクロックを待たずにかかる、と見た。押しボタンのリセットはクロックと無関係なので、
**解く**瞬間もクロックと無関係である。解いた直後の立ち上がりで、ある FF はもうリセットが解けていて動き、
別の FF はまだリセットの中で止まっている、ということが起きる。

- リセットの線は回路中の FF の全部へ配られる長い線で、FF ごとに届く時刻がずれる
- FF は、立ち上がりの少し前にリセットが解けていないと、その立ち上がりで動けない (9-1 の窓と同じ考えの、リセット用の窓。
  リカバリ時間・リムーバル時間と呼ぶ)

この題では、1 が 1 つだけ回るリング (ワンホット、6-5) の 4 つの FF に、1 ns ずれてリセットが届くモデルを作り、
解く時刻を立ち上がりの前後で動かして、リングが壊れるのを見る。そして**かけるのは即座に、解くのはクロックに合わせて**行う回路
(リセットの同期化) で直す。組まない題 (シミュレーションと合成の報告を読む題) なので、実体配線図・Analog Discovery 3・AD3 の `logic` の図は入れない。

## 説明

- リセットの同期化は、FF 2 段 (`r1`・`r2`) を外のリセットで直に消し、解けたら 1 を 2 段に流す。
  かけるとき: `arst_n` が 0 になった瞬間に `r2` も 0 になる (クロックを待たない)。解くとき: `r2` は 2 つ目の立ち上がりの直後に 1 になる
- `r2` が変わるのは**立ち上がりの直後** (clk-to-q の後) だけなので、次の立ち上がりまでほぼ 1 周期 (37 ns) ある。
  線の遅れが 1 周期より十分短ければ、全部の FF が同じ立ち上がりから動き出す
- 2 段なのは、9-2 と同じく 1 段目がメタステーブルになるかもしれないから (外のリセットは窓の中で解けることがある)
- この回路の出力 `rst_n` を配る線は、普通の FF から FF の経路と同じく、窓を守るかを道具が調べるべき経路である (下の「合成と配置配線」)

## ブロック図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/plantuml/11-reset-sync.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 外のリセットは r1・r2 を直に消す。解くのは 1 を 2 段に流してから

rectangle "押しボタン\narst_n\n(クロックと無関係)" as B #E8F0FE
rectangle "r1\n(D = 1)" as R1 #FFF8E1
rectangle "r2" as R2 #FFF8E1
rectangle "リング 4 個の FF\n(rst_n で 0001)" as RG #E6F4EA

B --> R1 : 0 で消す
B --> R2 : 0 で消す
R1 --> R2 : clk
R2 --> RG : rst_n
@enduml
```

</details>

## Verilog

全文は `sim/11-reset-sync.v`。

```verilog
// rst_sync.v (抜き出し)  非同期のリセットを、かけるときはすぐ、解くときはクロックに合わせて解く
    always @(posedge clk or negedge arst_n)
        if (!arst_n) begin
            r1 <= 1'b0;       // かけるのは即座 (クロックを待たない)
            r2 <= 1'b0;
        end else begin
            r1 <= 1'b1;       // 解くのは 2 段を通して、立ち上がりの直後
            r2 <= r1;
        end

    assign rst_n = r2;
```

`ring4` は FF 4 つのリングで、リセットで 0001 になり、`en` が 1 のクロックごとに 1 つ上の桁へ 1 を送る。
テストベンチでずれを入れるため、4 つの FF のリセットを別々の線 (`rst_n[3:0]`) にした。最上位 `top_rst` (`sim/11-reset-sync-top.v`)
は 4 本を同じ `rst_n` につなぎ、ボードの押しボタン (4 番ピン) を `arst_n` にして、リングを 0.62 秒ごとに進めて LED (10・11・13・14 番ピン) に出す。

## テストベンチ

`sim/11-reset-sync-tb.v`。同じリングを 2 つ置き、片方は外のリセットを直に、もう片方は `rst_sync` を通して配る。
どちらも `q[0]` にはすぐ、`q[1]`〜`q[3]` には 1 ns 遅れて届く (`assign #(SKEW)`、仮の値)。解く時刻を立ち上がりの 1.7 ns 前から
1.5 ns 後まで 0.4 ns ずつ動かし、6 クロック回した後の 4 ビットを見る。

```bash
# WSL2 の bash
iverilog -g2012 -Wall -o rst.out rst_sync.v tb_rst.v
vvp -n rst.out
```

```text
立ち上がりから  -1.7 ns で解いた: 合わせない 0100、合わせる 0001
立ち上がりから  -1.3 ns で解いた: 合わせない 0100、合わせる 0001
立ち上がりから  -0.9 ns で解いた: 合わせない 0000、合わせる 0001
立ち上がりから  -0.5 ns で解いた: 合わせない 0000、合わせる 0001
立ち上がりから  -0.1 ns で解いた: 合わせない 0000、合わせる 0001
立ち上がりから   0.3 ns で解いた: 合わせない 0100、合わせる 0001
立ち上がりから   0.7 ns で解いた: 合わせない 0100、合わせる 0001
立ち上がりから   1.1 ns で解いた: 合わせない 0100、合わせる 0001
立ち上がりから   1.5 ns で解いた: 合わせない 0100、合わせる 0001
1 が 1 つでなくなった回数: 合わせない 3 / 9、合わせる 0 / 9
```

## シミュレーションの波形

VCD を読んで描いた (シミュレーションの値)。立ち上がり (1055.6 ns) の 0.5 ns 前に解いた回。RST1 は `q[1]` に届くリセット、
QR は合わせないリング、RSTS は `rst_sync` の出力、QS は合わせたリング。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/logic/11-reset-sync.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 解くのが立ち上がりの 0.5 ns 前。合わせないと 1 が消え (QR = 0x0)、合わせれば回る (QS)
device: generic
time: 24ns/div
start: 1020ns
signals:
  CLK:    pattern 01 bit 18.5185ns repeat
  ARST_N: edges 0s=0 1055.054ns=1
  RST1:   edges 0s=0 1056.054ns=1
  QR3:    low
  QR2:    low
  QR1:    low
  QR0:    edges 0s=1 1055.583ns=0
  RSTS:   edges 0s=0 1092.621ns=1
  QS3:    edges 0s=0 1203.735ns=1 1240.773ns=0
  QS2:    edges 0s=0 1166.697ns=1 1203.735ns=0
  QS1:    edges 0s=0 1129.659ns=1 1166.697ns=0
  QS0:    edges 0s=1 1129.659ns=0 1240.773ns=1
buses:
  QR: QR3..QR0 hex
  QS: QS3..QS0 hex
cursors: [1080ns, 1150ns]
```

</details>

## 見るべき値 (シミュレーションを実行して得た値)

| 解いた時刻 (立ち上がりから) | 合わせない | 合わせる | わけ |
| --- | --- | --- | --- |
| −1.7・−1.3 ns | 0100 (正しく回った) | 0001 | 4 つとも立ち上がりの前に解けた |
| −0.9・−0.5・−0.1 ns | **0000 (1 が消えた)** | 0001 | `q[0]` だけが立ち上がりの前に解け、`q[3]` の 0 を取り込んだ。`q[1]` はまだリセットの中で 0 のまま |
| 0.3〜1.5 ns | 0100 (正しく回った) | 0001 | 4 つとも立ち上がりの後に解け、次の立ち上がりから一緒に動いた |

- 壊れたのは、立ち上がりがリセットの届く 2 つの時刻の間 (幅 1 ns) に入った 3 回。幅はずれの大きさで決まる。窓 (リカバリ時間) があれば、もっと広がる
- 壊れなかった回の合わせない側 (0100) は、合わせる側 (0001) より 2 歩先にいる。合わせる側は、解くのが 2 段の分 (2 クロック) 遅れるため。
  この 2 クロックの遅れが、同期化の代わりに払う物である
- 図2のカーソル X1 = 1080 ns では QR = 0x0 (消えた)・QS = 0x1・RSTS = 0。X2 = 1150 ns では QR = 0x0 のまま・QS = 0x2。
  RSTS が 1 になるのは、外のリセットを解いてから 2 つ目の立ち上がり (1092.6 ns)。QS は 1129.7 ns から回り始めた

## 合成と配置配線

OSS CAD Suite の Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack (Apicula 0.37.dev29) で通した (`--freq 27`、制約は `sim/11-reset-sync.cst`)。

- 合成すると、リセット付きの FF は Gowin の `DFFC` (0 に消す)・`DFFCE`・`DFFPE` (1 にする。リングの `q[0]`) になった
- 配置配線の後は LUT4 42・ALU 26・DFF 30。`Max frequency` は 95.11 MHz (PASS at 27.00 MHz)。`gowin_pack` でビットストリームができた (書き込みは未実行)
- **`rst_n` から FF の消す入力 (CLEAR) への線は、報告に出なかった。** `--report` と `--detailed-timing-report` で書き出した表の 15 本の線に、
  リセットの線は 1 本も無かった。この道具はリセット用の窓を調べていない (と、この報告からは読める)。
  `rst_sync` で解く時刻を立ち上がりの直後にそろえておけば、1 周期の余裕がある

## シミュレーションでの確かめ

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (Verilator 5.042、`-Wall`、`top_rst`) | 警告 0 件 | 0 件 (`-Wno-DECLFILENAME` を足した) | 合った |
| テストベンチ (Icarus Verilog 12.0、`-Wall`) | 本文の `text` の 10 行 | 同じ | 合った |
| 図2 の時刻 | ARST_N・RST1・QR・RSTS・QS の変わり目 | VCD の値 (1 ps 刻み) | 合った |
| 合成と配置配線 | DFFC・DFFCE・DFFPE、LUT4 42・ALU 26・DFF 30、95.11 MHz | 同じ | 合った |
| リセットの線の報告 | 表に出ない | `detailed_net_timings` の 15 本に `rst` を含む名前が無い | 合った |
| `gowin_pack` | ビットストリームができる | `.fs` ができた | 合った |

確かめていないこと: GW1NR-9 の FF のリセット用の窓の値 (データシートの数を読んでいない)。実機で押しボタンを放す瞬間に壊れる割合 (測って書く)。

## 出典

自作。「かけるのは非同期、解くのは同期」のリセットの同期化は、FPGA の設計の定番の作り方である。

参考: [Reset (computing) (Wikipedia)](https://en.wikipedia.org/wiki/Reset_(computing))、[Icarus Verilog](https://steveicarus.github.io/iverilog/)、[nextpnr](https://github.com/YosysHQ/nextpnr)

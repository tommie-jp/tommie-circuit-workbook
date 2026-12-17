---
book: fpga
chapter: 9
id: 9-6
title: メタステーブルを見る
tier: 200
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-17
---

# 9-6 メタステーブルを見る

> [!WARNING]
> **ブレッドボードに組んで AD3 で測ってはいない。** 見張りの回路は、Tang Nano 20K の中で食い違いを数えた
> (2026-12-17、「実機で数えた値」)。入力は AD3 でなく、ボードの上の別の水晶のクロック (MS5351) から入れた。9K では数えていない。
> メタステーブルの**仮の値のモデル**は Icarus Verilog で動かした。
> モデルの窓 100 ps・τ (タウ) 50 ps は決めた値で、GW2AR-18 (Tang Nano 20K の FPGA) の値ではない。

9-1 で、窓の中で D が変わると Q が 0 とも 1 とも決まらない時間ができる (メタステーブル) と書き、
9-2 で、それに備えて FF を 2 段にした。この題では、その「決まらない時間」がどのくらいの長さで、
どのくらいの頻度で 2 段目まで残るかを、モデルと見張りの回路の 2 つで調べる。
Tang Nano 9K で組むときは、題の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

- **モデル** (シミュレーション): D を窓の真ん中へ近づけるほど、Q が決まるまでの時間が延びるのを数で見る
- **見張りの回路** (実機): 1 段目の出力を 2 つの FF で同時に受け、2 つが食い違った回数を数える。
  食い違いは、1 段目が 1 クロックたっても決まっていなかった印である

先に答えを書く。27 MHz で 1 クロック待てば、食い違いは**まず見えない**。見えないことを確かめ、
なぜ見えないかを数で言えるようにするのがこの題の目的である。

## 説明

- メタステーブルの FF は、0 と 1 の間の釣り合いの点から転がり落ちるように決まる。
  落ちる速さは指数で、**決まらずに残る確率は、待った時間 t に対して e<sup>−t/τ</sup> で減る**。τ は FF の作りで決まる時定数
- D が窓の真ん中に近いほど、釣り合いの点の近くから転がり始めるので、決まるまで長くかかる。
  真ん中から x 離れて変わったときの余計な時間は、τ × ln((窓の幅 / 2) ÷ x) とモデルにした。x が 10 分の 1 になっても、延びるのは τ × ln 10 = 115 ps だけ
- 2 段目まで迷いが残る平均の間隔 (MTBF、平均故障間隔) の目安は次の式で、ここでも待った時間 t が指数に入る

```text
MTBF = e^(t/τ) ÷ (W × f_clk × f_data)
  W      窓の幅 (s)
  f_clk  クロックの周波数 (27 MHz)
  f_data 入力が 1 秒に変わる回数 (1 MHz の方形波なら 2 × 10^6 回)
```

- 待てる時間 t は、1 クロックから、1 段目から 2 段目までの経路の遅れを引いたもの。下の配置配線の見積りで、短く見ても 33.91 ns になった
- ブレッドボードの線もオシロも ps の出来事は見えない。**見えるのは回数だけ**なので、食い違いを FF で数えて、AD3 が読める長さ (2.43 ms) に伸ばして出す

## 論理図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/circuit/06-metastable.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 1 段目 (FF1) の出力を FFa と FFb が同時に受け、XOR で食い違いを見る
parts:
  IN: port 1,5 in
  U1:
    type: ic3
    at: 4,5
    label: FF1
    pins: [D, CLK, Q]
  UA:
    type: ic3
    at: 8,3
    label: FFa
    pins: [D, CLK, Q]
    turn: r180 mirror
  UB:
    type: ic3
    at: 8,7
    label: FFb
    pins: [D, CLK, Q]
  X1: xor 13,5
  UE:
    type: ic3
    at: 16,5
    label: FFe
    pins: [D, CLK, Q]
  CLK: port 1,9 in
  Q: port 19,3 out
  ERR: port 19,5 out
wires:
  - 1,5 -- U1.D
  - U1.Q -- 5.8,5
  - 5.8,5 -- 5.8,3 -- UA.D
  - 5.8,5 -- 5.8,7 -- UB.D
  - UA.Q -- 10.5,3
  - 10.5,3 -- 19,3
  - 10.5,3 |- X1.a
  - UB.Q -- 10.5,7
  - 10.5,7 |- X1.b
  - X1.out -- UE.D
  - UE.Q -- 19,5
  - 1,9 -- 16,9
  - 4,9 -- U1.CLK
  - 8,9 -- UB.CLK
  - 16,9 -- UE.CLK
  - 2,9 -- 2,1 -- 8,1 -- UA.CLK
style:
  pitch: 1.2
```

</details>

FFa の出力 `q` は 9-2 の 2 段目と同じ役で、中の回路はこれを使う。FFb と XOR と FFe は見張りだけの部品である。
FFa は上下を返して描いた (CLK のピンが上)。CLK の線は左で IN の線と交わるが、つながっていない (点が無い)。

## Verilog

```verilog
// meta_detect.v (抜き出し)  1 段目の出力を 2 つの FF で受け、食い違いを見る
    reg  r1;               // 1 段目。窓を破るかもしれない
    wire ra, rb;           // 2 段目を 2 つ

    dff1 fa (.clk(clk), .d(r1), .q(ra));
    dff1 fb (.clk(clk), .d(r1), .q(rb));

    always @(posedge clk) begin
        r1  <= d_async;
        err <= ra ^ rb;    // 食い違いの印
    end

    assign q = ra;
```

- **同じ入力の FF を 2 つ書くと、合成の道具は 1 つにまとめる。** すると `ra ^ rb` は常に 0 と見なされ、見張りが丸ごと消える。
  `ra` と `rb` を `(* keep *)` 付きの普通の `reg` で書いても、Yosys の結果は FF が 3 個減り (`rb`・`err`・`seen`)、見張りが消えた
- そこで `dff1` の中で、合成のときだけ Gowin の `DFF` を直に置き、`(* keep *)` を付けた (`ifdef SYNTHESIS`。
  シミュレーションでは普通の `always`)。全文は `sim/06-metastable.v`
- 最上位 `top_meta` (`sim/06-metastable-top.v`) は、`err` が 1 になると 16 ビットの数を 0xFFFF にして、
  0 まで数える間 (65535 クロック = 2.43 ms) `err_out` を 1 にする。ボードの LED (15 番ピン) は一度でも食い違えば点いたまま

ピンは 9-2 と同じ。IO77 (並び 05) が入力 (AD3 の DIO2 から)、IO74 が `sync_out` (DIO1 へ)、IO73 が `err_out` (DIO0 へ)。
制約は `sim/06-metastable-20k.cst` (9-2 の `sim/02-sync-two-ff-20k.cst` に `led_n` の 15 番ピンを足した形)。

## 合成と配置配線

8-25 の 20K の 3 手を、OSS CAD Suite の Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack (Apicula 0.37.dev29) で通した (書き込みは未実行)。

```bash
# WSL2 の bash
yosys -p "read_verilog top_meta.v meta_detect.v; synth_gowin -family gw2a -top top_meta -json m.json; stat"
nextpnr-himbaechel --json m.json --write pm.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=meta-20k.cst --freq 27
gowin_pack -d GW2A-18C -o m.fs pm.json
```

- 合成した結果は DFF 20・DFFE 1 (`r1`・`ra`・`rb`・`err`・`hold` の 16・`seen`)。**`ra` と `rb` は 2 つとも残った**。`dff1` の Gowin の `DFF` は 20K の品種 (GW2A) でも置ける
- `Max frequency` は 319.80 MHz (一番遅い経路 3.13 ns。`hold` の引き算)。どの FF から FF への経路も 3.13 ns 以下なので、
  `r1` から `ra`・`rb` への経路も 3.13 ns 以下である
- 1 段目が決まるのを待てる時間は、少なくとも 37.04 − 3.13 = 33.91 ns ある

## モデルで見る

`sim/06-metastable-model.v` の `meta_ff` は、窓 (立ち上がりの前 100 ps) の中で D が変わると Q を X にし、
上の説明の式の時間だけ余計にかけてから決める D-FF のモデルである。Icarus Verilog の 4 値 (0・1・X・Z) の X を、
「決まっていない」の印に使う (Verilator は 2 値なので X を持たない。3-11)。真ん中より前に変わったら新しい値、後なら古い値に決まる。

テストベンチ `sim/06-metastable-tb.v` は 27 MHz の立ち上がりの直前に D を反転し、反転の時刻を真ん中へ近づける。
1 段目のモデルの後ろに、9-2 と同じく 1 クロック待って受ける 2 段目を 2 つ置いた。

```bash
# WSL2 の bash
iverilog -g2012 -Wall -o meta.out meta_ff.v tb_meta.v
vvp -n meta.out
```

```text
D を 2 番目の立ち上がりの 200.00000 ps 前に反転 (窓の真ん中から 150.00000 ps)
D を 4 番目の立ち上がりの  90.00000 ps 前に反転 (窓の真ん中から  40.00000 ps)
  Q1 は X に入り、   11.2 ps 余計にかかって 0 に決まった
D を 6 番目の立ち上がりの  70.00000 ps 前に反転 (窓の真ん中から  20.00000 ps)
  Q1 は X に入り、   45.8 ps 余計にかかって 1 に決まった
D を 8 番目の立ち上がりの  51.00000 ps 前に反転 (窓の真ん中から   1.00000 ps)
  Q1 は X に入り、  195.6 ps 余計にかかって 0 に決まった
D を 10 番目の立ち上がりの  50.01000 ps 前に反転 (窓の真ん中から   0.01000 ps)
  Q1 は X に入り、  425.9 ps 余計にかかって 1 に決まった
D を 12 番目の立ち上がりの  49.99900 ps 前に反転 (窓の真ん中から  -0.00100 ps)
  Q1 は X に入り、  541.0 ps 余計にかかって 1 に決まった
2 段目の食い違い 0 回
MTBF の目安 (W = 100 ps・τ = 50 ps・f_clk = 27 MHz・f_data = 2e6 回/s)
  決まるのを待てる時間   0.50 ns: log10(MTBF/s) =    0.61
  決まるのを待てる時間   1.00 ns: log10(MTBF/s) =    4.95
  決まるのを待てる時間   2.00 ns: log10(MTBF/s) =   13.64
  決まるのを待てる時間  33.91 ns: log10(MTBF/s) =  290.81
```

## シミュレーションの波形

VCD を読んで描いた (シミュレーションの値)。Q1 が X でいる時間は最長 0.54 ns で、この目盛 (56 ns/div) では線にならない。
図の Q1 の変わり目は、X を出て決まった時刻である。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/logic/06-metastable-1.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 463 ns の立ち上がりで Q1 は迷って古い値 1 に決まり、次で 0 を取った
device: generic
time: 56ns/div
signals:
  CLK: pattern 01 bit 18.5185ns repeat
  D:   edges 0s=0 92.392ns=1 166.576ns=0 240.670ns=1 314.763ns=0 388.838ns=1 462.913ns=0
  Q1:  edges 0s=0 93.093ns=1 167.178ns=0 241.286ns=1 315.510ns=0 389.814ns=1 500.499ns=0
  Q:   edges 0s=0 129.630ns=1 203.703ns=0 277.777ns=1 351.851ns=0 425.925ns=1 537.036ns=0
  ERR: low
cursors: [490ns, 527ns]
```

</details>

## 見るべき値 (シミュレーションを実行して得た値)

| D を反転した所 (窓の真ん中から) | 余計にかかった時間 | 決まった値 |
| --- | --- | --- |
| 150 ps 前 (窓の外) | 0 (X にならない) | 新しい値 |
| 40 ps | 11.2 ps | 新しい値 (0) |
| 20 ps | 45.8 ps | 新しい値 (1) |
| 1 ps | 195.6 ps | 新しい値 (0) |
| 0.01 ps (10 fs) | 425.9 ps | 新しい値 (1) |
| 真ん中の 0.001 ps 後 | 541.0 ps | **古い値 (1)**。次の立ち上がり (500.5 ns) で 0 を取り込んだ |

- 真ん中からの距離を 100 分の 1 にするたびに、余計な時間は 230 ps (τ × ln 100) ずつしか延びない。1 fs まで近づけても 0.54 ns で決まった
- 2 段目 (Q) は 1 クロック (37 ns) 待って受けるので、6 回とも食い違わなかった (0 回)
- 図2のカーソル X1 = 490 ns では D = 0・Q1 = 1・Q = 1。X2 = 527 ns では Q1 = 0・Q = 1。12 番目の立ち上がりで取りこぼした変化を、
  13 番目が取った。**迷っても、値は 1 クロック遅れるだけで壊れない** (9-2 の 2 段の同期回路が働いている)

MTBF の目安 (モデルの仮の値 W = 100 ps・τ = 50 ps による)。

| 待てる時間 t | log10(MTBF / 秒) | MTBF |
| --- | --- | --- |
| 0.5 ns | 0.61 | 約 4 秒 |
| 1 ns | 4.95 | 約 25 時間 |
| 2 ns | 13.64 | 約 140 万年 |
| 33.91 ns (この題の 2 段目) | 290.81 | 10<sup>290</sup> 秒 (宇宙の年齢は 10<sup>17</sup> 秒台) |

待てる時間を 0.5 ns 延ばすごとに MTBF は e<sup>10</sup> ≈ 2 万倍になる。2 段目まで 1 クロック待つ同期回路が効くのはこのためである。
逆に、クロックを速くして待てる時間が 1 ns を切ると、見張りの回路で数えられるほど食い違いが出始める (目安)。

## 回路図・実体配線図

回路図は 9-2 の図3 のまま (IO77 ← DIO2、IO74 → DIO1、IO73 → DIO0)。実体配線図も 9-2 の図4 と同じで、書き込むビットストリームを替えるだけである。
電池の配線を描き込んだ形を図3 に再掲する。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/breadboard/06-metastable-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図3 9-2 のまま。IO73 → DIO0 (err_out)、IO74 → DIO1、IO77 ← DIO2
board: half
parts:
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky b1 b5 1N5819 cap=above
  AD:
    type: device
    at: bottom
    label: AD3 Logic・Patterns
    pins: [DIO0, DIO1, DIO2, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - -t30 -- -b30 black
  - AD.GND -- -b27 black
  - AD.DIO0 -- i10 green
  - AD.DIO1 -- i11 yellow
  - AD.DIO2 -- i14 blue
```

</details>

- 置き方は 8-3 の図2 と同じ (`@ b10`)。DIO0・DIO1 は下の列の IO73・IO74 (並び 01・02、`i10`・`i11`)、DIO2 は IO77 (並び 05、`i14`) へ。IO75 (並び 03) はボードの上で BL616 の起動の切り替え (BOOT) につながるので使わない (8-2)
- 電池の配線は 8-3 と同じ (D<sub>1</sub> は USB と電池を同時につないだときの逆流止め)。
  **`5V` のピンから入れてボードが動くかは確かめていない** (8-3)。書き込みには USB-C のケーブルが要る
- ボードの LED (15 番ピン) はボードの上の物で、配線は要らない

### Tang Nano 9K で組むとき

<details><summary>9K の実体配線図・ピンの表・制約・合成の結果 (図5)</summary>

9K (8-2) の回路図は 9-2 の図6 (IO36 ← DIO2、IO37 → DIO1、IO38 → DIO0)、実体配線図は 9-2 の図7 と同じ。電池の配線を描き込んだ形を図5 に置く。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/breadboard/06-metastable-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図5 9K で組むとき。IO38 → DIO0 (err_out)、IO37 → DIO1、IO36 ← DIO2
board: full
parts:
  U1: tang-nano-9k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky c1 c5 1N5819 cap=above
  AD:
    type: device
    at: bottom
    label: AD3 Logic・Patterns
    pins: [DIO0, DIO1, DIO2, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - -t39 -- -b39 black
  - AD.GND -- -b15 black
  - AD.DIO0 -- j10 green
  - AD.DIO1 -- j11 yellow
  - AD.DIO2 -- j12 blue
```

</details>

- 部品は 20K と同じで、U1 を Sipeed Tang Nano 9K (GW1NR-9)、ブレッドボードを full (63 列) に替える

| 信号 | 20K のピン | 9K のピン |
| --- | --- | --- |
| `clk` (ボードの 27 MHz) | 4 (8-25) | 52 |
| `err_out` (DIO0) | IO73 (並び 01) | IO38 (並び 01) |
| `sync_out` (DIO1) | IO74 (並び 02) | IO37 (並び 02) |
| `async_in` (DIO2) | IO77 (並び 05) | IO36 (並び 03) |
| `led_n` (ボードの LED、0 で点く) | 15 (8-25) | 10 |

制約ファイルで替わるのは `IO_LOC` の 5 行だけ。置き場は `sim/06-metastable.cst` (9-2 の `sync2.cst` に `led_n` の 10 番ピンを足した形)。

```text
IO_LOC "clk" 52;
IO_LOC "async_in" 36;
IO_LOC "sync_out" 37;
IO_LOC "err_out" 38;
IO_LOC "led_n" 10;
```

9K の合成・配置配線は、機種の名前を替えて打つ。

```bash
# WSL2 の bash
yosys -p "read_verilog top_meta.v meta_detect.v; synth_gowin -top top_meta -json m.json; stat"
nextpnr-himbaechel --json m.json --write pm.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=meta.cst --freq 27
gowin_pack -d GW1N-9C -o m.fs pm.json
```

- 合成した結果は 20K と同じく DFF 20・DFFE 1。`ra` と `rb` は 2 つとも残った
- `Max frequency` は 142.65 MHz (一番遅い経路 7.01 ns)。1 段目が決まるのを待てる時間は少なくとも 37.04 − 7.01 = 30.03 ns
- 待てる時間 30.03 ns での MTBF の目安は log10(MTBF / 秒) = 257.10 (モデルの仮の値 W = 100 ps・τ = 50 ps による)。20K の 33.91 ns より 3.88 ns 短いだけで、MTBF の目安は 10<sup>33</sup> 分の 1 以下になる。それでも宇宙の年齢 (10<sup>17</sup> 秒台) よりはるかに長い
- 9K と 20K は FPGA が別の品種なので、τ と窓の幅 (この題の仮の値) も同じとは限らない

</details>

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から給電と書き込み |
| — | ブレッドボード (half、30 列) | 1 | 9-2 のまま |
| — | ジャンパ線 | 9 本 | 9-2 のまま (GND の 3 本、DIO の 3 本、電池の + の 3 本) |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源 (8-3) |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める |
| AD | Analog Discovery 3 | 1 | DIO2 は Patterns (出力)、DIO0・DIO1 は Logic (入力) |

電源は教科書の既定の 5 V ではなく **3.3 V** (FPGA のピン)。FPGA のピンに 5 V を入れると壊れるため (0-3)。AD3 の DIO は 3.3 V にそろえる (0-4)。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Patterns | DIO2 を Clock 1 MHz、デューティ 50 %。AD3 の内部のクロックで動き、FPGA の 27 MHz とは無関係 (9-2 と同じ) |
| Logic | DIO0 (`err_out`) だけを Enable。DIO は 3.3 V |
| 時間軸 | 300 ms/div (窓 3 s) |
| 標本化 | 10 kS/s (1 標本 100 µs (マイクロ秒))。伸ばした `err_out` (2.43 ms) は 24 標本に入る。3 s は 30 000 標本で、1 本 32 768 標本に収まる |
| トリガ | なし (Repeated で窓を撮り続ける)。食い違いがあれば DIO0 の立ち上がりで止める (Single) |

## Logic に見えるはずの画面

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/logic/06-metastable-2.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図4 3 秒の窓で err_out は一度も 1 にならない (MTBF の目安は 10^290 秒)
device: ad3
time: 300ms/div
sample: 10kHz
signals:
  err_out: dio0 low
cursors: [500ms, 2.5s]
```

</details>

## 見るべき値

計算値と道具の値。AD3 では測っていない。実機の食い違いの数は、次の「実機で数えた値」。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| 1 段目が待てる時間 | 33.91 ns 以上 | 37.04 ns − 3.13 ns (nextpnr の見積り) |
| 食い違いの回数 | 0 回 (MTBF の目安 10<sup>290</sup> 秒) | 計算値 (τ と W は仮の値) |
| 食い違いの回数 (実機) | 0 回 (27 MHz、変わり目 4 億回) | 20K の中で数えた (「実機で数えた値」)。AD3 で見るときは、ボードの LED が点かないか、`err_out` に 1 が出ないかを見る |
| `sync_out` の遅れ | 37.04〜74.07 ns (9-2 と同じ) | 計算値 |

0 回なら、モデルの目安と矛盾しない。1 回でも出たら、待てる時間が足りないのではなく、配線の誤り
(`async_in` が浮いている、GND が共通でない) を先に疑う。待てる時間を縮めるには、8-10 の PLL でクロックを上げる。
594 MHz まで上げても、食い違いは見えなかった (次の節)。

### 実機で数えた値

Tang Nano 20K に `meta_detect` を 2 つ入れ、1 つは本文どおり 27 MHz、もう 1 つは PLL の 594 MHz (27 MHz × 22) で動かした。
入力は、ボードの上のクロックの石 MS5351 (15-9。ボードの 27 MHz とは別の水晶) の方形波を、11 番ピンから 2 つに同時に入れた。
食い違いと 2 段目の変わり目を数え、ボードの USB シリアルで PC に送った (`npm run fpga:hw -- 9-6 9-6-long`、2026-12-17)。
`meta_detect` は本文のまま変えていない。

| クロック | 1 段目が待てる時間 (見積り) | 入力 | 数えた長さ | 2 段目の変わり目 | 食い違い |
| --- | --- | --- | --- | --- | --- |
| 27 MHz | 33.91 ns 以上 | 1 MHz | 5 秒 | 9,999,949 回 | 0 回 |
| 27 MHz | 同上 | 10 MHz | 20 秒 + 600 秒 | 124 億回 | 0 回 |
| 594 MHz | 0.89 ns | 1 MHz | 5 秒 | 9,999,950 回 | 0 回 |
| 594 MHz | 同上 | 10 MHz | 20 秒 + 600 秒 | 124 億回 | 0 回 |

- **27 MHz では、本文の答えのとおり一度も食い違わなかった。** 変わり目の数は入力の 2 倍 × 秒数に 0.001 % 以内で合い、どの変わり目も 2 段目まで届いていた
- 594 MHz の 1 周期は 1.684 ns。1 段目から 2 段目までの経路の遅れは、nextpnr の SDF の遅いほうの値で 0.795 ns (FF の出 0.231 ns・配線 0.155 ns・LUT 0.370 ns・入りの準備 0.035 ns ほか) なので、待てる時間は 0.89 ns になる。
  中央の値で足すと 0.97 ns
- 本文のモデルの仮の値 (窓 100 ps・τ 50 ps) で見込むと、594 MHz で 10 MHz を 10 分受けた間の食い違いは、待てる時間 0.89 ns なら約 14 回、0.97 ns なら約 2.5 回だった。
  実際は 0 回なので、仮の値はこの FPGA には悲観的らしい。ただ、見込みは待てる時間の 0.1 ns の違いで 5 倍も変わる。実物の待てる時間は分からないので、τ と窓の幅の値は決められなかった
- PLL の出力は 625 MHz まで (8-10)。594 MHz から上げても、待てる時間は 0.1 ns も縮まない
- 594 MHz の側の食い違いは、1 回ごとに反転する FF を 27 MHz で受けて数えた。27 MHz の 1 クロックの間に 2 回食い違うと 1 回と数える。今回は 0 回なので、数え落としは無い
- 見張りが本当に数えられるかは、FFb が 1 段目でなく入力をじかに受けるように壊した回路で確かめた。入力が変わるたびに食い違いが出て、10 MHz の 20 秒で 27 MHz の側は 3 億 9,866 万回、594 MHz の側は 3 億 9,404 万回だった

## シミュレーションでの確かめ

置き場は `sim/06-metastable.v`・`sim/06-metastable-top.v`・`sim/06-metastable-20k.cst`・`sim/06-metastable.cst`・`sim/06-metastable-model.v`・`sim/06-metastable-tb.v`。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (Verilator 5.042、`-Wall`、`top_meta` と `meta_detect`) | 警告 0 件 | 0 件 (`sim/` ではファイル名が違うので `-Wno-DECLFILENAME` を足した) | 合った |
| モデル (Icarus Verilog 12.0、`-Wall`) | 本文の `text` | 同じ行が出た | 合った |
| 図2 の時刻 | D・Q1・Q の変わり目 | VCD の値 (1 fs 刻み) を 1 ps に丸めた | 合った |
| 合成 (Yosys 0.70+16、20K) | DFF 20・DFFE 1 | 同じ | 合った |
| 配置配線 (20K、nextpnr-himbaechel 0.11.1-179、`--freq 27`) | 319.80 MHz、一番遅い経路 3.13 ns | 同じ (PASS at 27.00 MHz)。LUT4 43・ALU 18・DFF 21・IOB 5 | 合った |
| モデルの MTBF (待てる時間 33.91 ns) | log10 = 290.81 | 同じ (Icarus Verilog 14.0 devel) | 合った |
| `gowin_pack` (20K) | ビットストリームができる | `.fs` ができた (書き込みは未実行) | 合った |
| 9K の合成 (Yosys 0.70+16) | DFF 20・DFFE 1 | 同じ。`ra`・`rb` を `(* keep *)` 付きの普通の `reg` にすると FF 18 個 (DFF 2・DFFE 16) で `rb`・`err`・`seen` が消えた | 合った |
| 9K の配置配線 | 142.65 MHz、一番遅い経路 7.01 ns | 同じ (PASS at 27.00 MHz)。LUT4 43・ALU 18・DFF 21 | 合った |
| 9K のモデルの MTBF (待てる時間 30.03 ns) | log10 = 257.10 | 同じ (試験台の値を 30.03 に替えて走らせた) | 合った |

確かめていない数: GW2AR-18 と GW1NR-9 の実物の τ と窓の幅 (データシートに無い。20K で 594 MHz まで上げても食い違いが出ず、決められなかった)、9K の実機の食い違いの回数、AD3 で見た `err_out`。

## 出典

自作。MTBF の式の形 (待てる時間が指数に入り、窓の幅・クロック・入力の変化の数で割る) は、メタステーブルの解説にある定番の式である。

参考: [Metastability (electronics) (Wikipedia)](https://en.wikipedia.org/wiki/Metastability_(electronics))、[Icarus Verilog](https://steveicarus.github.io/iverilog/)、[Apicula](https://github.com/YosysHQ/apicula)

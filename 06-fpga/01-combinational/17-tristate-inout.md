---
book: fpga
chapter: 1
id: 1-17
title: 3 ステートと双方向のピン (inout)
tier: 200
source: 自作
board: —
device: SIM
hwtest: 2026-12-17
---

# 1-17 3 ステートと双方向のピン (inout)

これまでの出力は、いつも 0 か 1 を出していた。1 本の線を 2 つの回路が分け合うときや、I2C の SDA のように 1 本のピンで送りも受けもするときは、
**線を放す** (0 でも 1 でもなく、何も出さない) 3 つ目の状態が要る。これが 3 ステート (Z、ハイインピーダンス) だ。
Verilog では `1'bz` と書き、双方向のピンは `inout` で宣言する。

2 つのバッファで 1 本の線を分け合う回路と、双方向のピンを書き、4 値のシミュレータ (Icarus Verilog) と 2 値のシミュレータ (Verilator) で結果がどう違うかを見る。
Tang Nano 9K 向けに合成すると、Z がどこに残るかも確かめる。

この題は組まない題で、実体配線図と Analog Discovery 3 は付けない。PC の中だけで動かす (`device: SIM`)。

## 説明

- `assign y = oe ? a : 1'bz;` は、`oe` が 1 なら `a` を出し、0 なら線を放す。この部品を 3 ステートのバッファと呼ぶ
- 1 本の線に駆動を 2 つ書いてよい。Verilog は線の上の値を次のように決める
  - 1 つだけが出している: その値
  - だれも出していない: `z` (放されたまま)。プルアップ (`pullup`) があれば 1
  - 2 つが違う値を出している: `x` (決まらない)。実物ではショートで、大きな電流が流れる。**起きてはいけない**
- `inout` のピンは、出すときは `oe` を 1 にし、読むときは `oe` を 0 にして線を放してから、ピンの値を読む。
  自分が出している間に読むと、自分の値が返る
- `oe` は同時に 2 つ以上を 1 にしない。どちらが出す番かを決めるのは、回路の側の仕事だ
- I2C の SDA は、0 だけを出し、1 のときは放す書き方 (`assign sda = low ? 1'b0 : 1'bz;`、オープンドレイン) で、1 は外のプルアップの抵抗が作る (7-5)

## 論理図

図 1 は、2 つの 3 ステートのバッファの出力を 1 本の線 `bus` にまとめた回路。R1 は、どちらも放したときに線を 1 にするプルアップの抵抗だ。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/01-combinational/circuit/17-tristate-inout.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 3 ステートのバッファ 2 つで 1 本の線を分け合う (R1 はプルアップ)
parts:
  a0: port 2,5
  oe0: port 2,7
  U1:
    type: ic3
    at: 7,5
    label: 3-state
    pins: [A, OE, Y]
  a1: port 2,9.5
  oe1: port 2,11.5
  U2:
    type: ic3
    at: 7,9.5
    label: 3-state
    pins: [A, OE, Y]
  VCC: vcc 14,2.5 3.3V
  R1: resistor 14,2.5 14,5 10k
  bus: port 18,5
wires:
  - 2,5 -- U1.A
  - 2,7 -- 7,7 -- U1.OE
  - 2,9.5 -- U2.A
  - 2,11.5 -- 7,11.5 -- U2.OE
  - U1.Y -- 12,5
  - 12,5 -- 14,5
  - 14,5 -- 18,5
  - U2.Y -- 12,9.5
  - 12,9.5 -- 12,5
style:
  pitch: 1.2
```

</details>

- U1 と U2 は図で箱にした。Verilog の `oe ? a : 1'bz` 1 行が箱 1 つに当たる
- 出力どうしを直につなげるのは、3 ステートのバッファだからだ。ふつうの出力 (いつも 0 か 1 を出す) をつなぐと、違う値のときにショートになる
- R1 の 10 kΩ (キロオーム) は目安の値で、テストベンチでは `pullup` (線を弱く 1 にする部品) で真似た

## Verilog

```verilog
// tri_bus.v  3 ステートのバッファ 2 つで、1 本の線 bus を分け合う
module tri_bus (
    input  wire oe0,
    input  wire a0,
    input  wire oe1,
    input  wire a1,
    output wire bus
);
    assign bus = oe0 ? a0 : 1'bz;   // oe0 が 0 なら線を放す (Z)
    assign bus = oe1 ? a1 : 1'bz;   // 同じ線に 2 つ目の駆動
endmodule
```

```verilog
// bidir.v  双方向のピン。oe が 1 なら dout を出し、0 なら放して外の値を din に読む
module bidir (
    inout  wire pad,
    input  wire oe,
    input  wire dout,
    output wire din
);
    assign pad = oe ? dout : 1'bz;
    assign din = pad;
endmodule
```

- 1 つの `wire` に `assign` を 2 つ書けるのは、駆動を合わせる決まりがある `wire` だからだ。`reg` に 2 か所から書くことはできない
- `inout` は、ポートの向きが両方であることを示すだけだ。出すか読むかは `oe` が決める

## テストベンチ

`tri_bus` を 2 つ作り、1 つは線に何もつながず (`bus_f`)、もう 1 つは `pullup (bus_p);` でプルアップした。
`{oe0, a0, oe1, a1}` を 1 ms ごとに 8 回変える。後半は `bidir` の `pad` に、外の回路 (`ext_oe` が 1 なら `ext_val` を出す) とプルアップをつないで 6 回変える。

```verilog
// tb_tristate.v  (抜粋) bidir と、同じ線につながる外の回路
    bidir u_b (.pad(pad), .oe(oe), .dout(dout), .din(din));
    assign pad = ext_oe ? ext_val : 1'bz;
    pullup (pad);
```

## 動かす

```bash
# WSL2 の bash
verilator --lint-only -Wall tri_bus.v
verilator --lint-only -Wall bidir.v
iverilog -g2005 -o tri.vvp tri_bus.v bidir.v tb_tristate.v
vvp -n tri.vvp
```

lint は 2 つとも警告なしで通った。Icarus Verilog の実行結果は次のとおり。

```text
# t_ms oe0 a0 oe1 a1 bus_f bus_p
0 0 0 0 0 z 1
1 1 0 0 0 0 0
2 1 1 0 0 1 1
3 0 0 1 0 0 0
4 0 0 1 1 1 1
5 0 0 1 0 0 0
6 0 0 0 0 z 1
7 1 0 1 1 x x
# step oe dout ext_oe ext_val pad din
0 1 0 0 0 0 0
1 1 1 0 0 1 1
2 0 0 0 0 1 1
3 0 0 1 0 0 0
4 0 0 1 1 1 1
5 1 0 1 1 x x
```

同じテストベンチを Verilator (`--binary --timing`) で回すと、`z` と `x` の行だけが違った。

| 行 | Icarus Verilog (4 値) | Verilator (2 値) |
| --- | --- | --- |
| 0・6 (だれも出さない) の `bus_f` | `z` | `0` |
| 7 (0 と 1 がぶつかる) の `bus_f`・`bus_p` | `x` | `1` |
| 後半の 5 (自分の 0 と外の 1 がぶつかる) の `pad`・`din` | `x` | `1` |

Verilator は値を 0 と 1 だけで持つので、Z と X を表せない。ぶつかりも放したままの線も、それらしい 0 か 1 になって**黙って通る**。
3 ステートの線を確かめるときは、4 値のシミュレータで `z` と `x` が出ないことを見る (3-11)。

## シミュレーションの波形

組まない題なので、計器は使わない。プルアップした `bus_p` の 0〜6 行を、ロジックアナライザの画面と同じ形の図 2 に描く。
実機で測った波形ではなく、実行結果から作った計算の図で、1 行を 1 ms とした。ぶつかる 7 行目は、ロジックアナライザでは 0 か 1 にしか見えないので描かない。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/01-combinational/logic/17-tristate-inout.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 oe0 と oe1 のどちらかが 1 なら、その a が bus_p に出る (実行結果から作った図)
device: generic
window: 7ms
axis: ms
signals:
  oe0: pattern 0110000 bit 1ms
  a0: pattern 0010000 bit 1ms
  oe1: pattern 0001110 bit 1ms
  a1: pattern 0000100 bit 1ms
  bus_p: pattern 1010101 bit 1ms
cursors: [0.5ms, 6.5ms]
```

</details>

- X1 (0.5 ms) と X2 (6.5 ms) は、だれも出していない所。`bus_p` はプルアップで 1 になっている。
  プルアップの無い `bus_f` は、ここで `z` だった (画面には描けない)

## 見るべき値 (実行結果)

| 時刻 | 出している側 | `bus_f` (つながず) | `bus_p` (プルアップ) |
| --- | --- | --- | --- |
| 0〜1 ms (X1) | なし | z | 1 |
| 1〜3 ms | U1 (a0 = 0 → 1) | 0 → 1 | 0 → 1 |
| 3〜6 ms | U2 (a1 = 0 → 1 → 0) | 0 → 1 → 0 | 0 → 1 → 0 |
| 6〜7 ms (X2) | なし | z | 1 |
| 7〜8 ms | U1 が 0、U2 が 1 | x | x |

| 段 | 双方向のピンの状態 | `pad` | `din` |
| --- | --- | --- | --- |
| 0・1 | 自分が出す (`oe` = 1) | 0・1 | 0・1 (自分の値が返る) |
| 2 | だれも出さない | 1 (プルアップ) | 1 |
| 3・4 | 外が出す (`ext_val` = 0・1) | 0・1 | 0・1 |
| 5 | 両方が出す (0 と 1) | x | x |

Tang Nano 9K 向けに合成すると (Yosys 0.70+16 の `synth_gowin`)、Z が残るのはピンだけだった。

| 回路 | 合成の結果 | 読み方 |
| --- | --- | --- |
| `bidir` | `IOBUF` 1 個、LUT1 1 個 | 双方向のピンのバッファ。LUT1 は `oe` を反転して `IOBUF` の `OEN` (0 で出す) に入れる |
| `tri_bus` | `TBUF` 1 個、LUT3 1 個、LUT2 1 個 | 中の 2 つの駆動は LUT3 (どちらの a を出すか) と LUT2 (どちらも放すと `OEN` を 1) にまとめられ、Z を出すのは出口のピンの `TBUF` だけ |

- 合成のとき、Yosys は `Yosys has only limited support for tri-state logic at the moment.` と言った。
  FPGA の中で 3 ステートの線を使わず、中は `oe` で選ぶマルチプレクサ (1-4) に書き、Z はピンにだけ書くのが安全だ
- 上の数は配置配線の前のもので、実物のピンの動きは確かめていない

## シミュレーションでの確かめ

道具は Icarus Verilog 12.0、Verilator 5.042、Yosys 0.70+16。回路は `sim/17-tristate-inout.v`、テストベンチは `sim/17-tristate-inout-tb.v` に置いた。
1 ファイルに module を並べたので、lint は `-Wno-DECLFILENAME` を足して module ごとに掛けた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`tri_bus`・`bidir`) | 警告なし | 警告なし | 合った |
| Icarus Verilog の 14 行 | 本文の表示 | 同じ | 合った |
| Verilator の 14 行 | `z` が 0、`x` が 1 になる | 同じ (ほかの行は Icarus Verilog と一致) | 合った |
| `synth_gowin` (`bidir`) | IOBUF 1・LUT1 1 | IOBUF 1・LUT1 1 (ほかに IBUF 2・OBUF 1) | 合った |
| `synth_gowin` (`tri_bus`) | TBUF 1・LUT3 1・LUT2 1 | 同じ (ほかに IBUF 4) | 合った |
| 図 2 のパターン | 0〜6 行 | 実行結果と一致 | 合った |

Verilator で組むときは、テストベンチの module にだけ `` `timescale `` があるという警告 (`TIMESCALEMOD`) を `-Wno-fatal` で通した。

## 出典

自作。

参考: [Three-state logic (Wikipedia)](https://en.wikipedia.org/wiki/Three-state_logic)

---
book: fpga
chapter: 8
id: 8-15
title: 桁上げの専用の回路
tier: 200
source: 自作
board: —
device: FPGA
---

# 8-15 桁上げの専用の回路

> [!WARNING]
> **この題は実機が要らない。** 合成 (yosys)・配置配線 (nextpnr) と、合成した結果のシミュレーション (Icarus Verilog) は手元の PC で実際に回して数を取った。
> ボードへの書き込みと AD3 での測定は、この題では行わない。最高の周波数は nextpnr の**見積り**で、測った値ではない。

8-14 では、入力が 1 本増えるごとに LUT が 2 倍になった。8 ビットの足し算は入力が 16 本なので、LUT だけで組むと大きくなる。
ところが 8-8 の点滅の回路では、24 ビットの `cnt + 1` が `ALU` 24 個で済んでいた。
`ALU` は、足し算の**桁上げ**だけを速く隣へ渡すために FPGA に作り込まれた回路である。この題では、`ALU` の中身をモデルで読み、
使ったときと使わないとき (`synth_gowin -noalu`) で、LUT の数と最高の周波数を比べる。

実体配線図・Analog Discovery 3・`logic` の図は入れない (**組まない題**。合成と配置配線の結果を読むだけで、配線も信号も無い)。

## ALU 1 個の中身

yosys の Gowin の部品のモデル (`share/yosys/gowin/cells_sim.v`) では、`ALU` は入力 `I0` `I1` `I3` と桁上げの入力 `CIN`、出力 `SUM` と桁上げの出力 `COUT` を持つ。
足し算の形 (`ALU_MODE` が `ADD`) のとき、中身は次の 3 行である。

```verilog
S    = I0 ^ I1;          // この桁で桁上げが「伝わる」か
SUM  = S ^ CIN;          // 和
COUT = S ? CIN : I0;     // 伝わるなら下の桁の桁上げを、伝わらないなら I0 を出す
```

`I0` と `I1` が違えば (S = 1)、下の桁の桁上げがそのまま上へ抜ける。同じなら (S = 0)、桁上げは `I0` (= `I1`) で決まり、下の桁を待たない。
1-6 の全加算器と同じ和と桁上げを、AND と OR ではなく**切り替え 1 つ**で出す形である。

## 論理図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/15-carry-chain.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 ALU 1 個 (足し算の形) をゲートで描く。桁上げは CIN から COUT へ切り替え 1 段で抜ける
points:
  s: 8,2.5
  c: 11,7
parts:
  I0: port 1,2
  I1: port 1,3
  CIN: port 1,7
  X1: xor 5,2.5
  X2: xor 14,3
  A1: and 14,6.5
  N1: not 10,9.5
  A2: and 14,10
  O1: or 18,8.25
  SUM: port 21,3
  COUT: port 21,8.25
wires:
  - 1,2 -- 3,2 -| X1.a
  - 1,3 -| X1.b
  - X1.out -- s
  - s -| X2.a
  - s -- 8,6 -| A1.a
  - 8,6 -- 8,9.5 -- N1.in
  - N1.out -| A2.a
  - 3,2 -- 3,10.5 -| A2.b
  - 1,7 -- c
  - c -| A1.b
  - c -- 11,3.5 -| X2.b
  - X2.out -- 21,3
  - A1.out -| O1.a
  - A2.out -| O1.b
  - O1.out -- 21,8.25
style:
  grid: off
  pitch: 1.2
```

</details>

X1 の出力が S。A1・N1・A2・O1 の 4 つで `S ? CIN : I0` の切り替えを描いた。
**CIN から COUT までは AND 1 つと OR 1 つ**で、I0・I1 から来る道 (XOR を通る) より短い。

モデルに書かれた遅れ (`specify` の値。単位は ps、ピコ秒) もこの差を示す。

| 道 | 遅れ (モデルの値) |
| --- | --- |
| `I0` → `COUT` | 1,010〜1,380 ps |
| `I1` → `COUT` | 1,021〜1,505 ps |
| `CIN` → `COUT` | **49〜82 ps** |

8 ビットの足し算では、桁上げは最下位から最上位まで `CIN` → `COUT` を 8 回通る。1 回が数十 ps なので、鎖が長くても遅れは少ししか増えない。
`ALU` どうしの `COUT` → `CIN` は、LUT の間の配線ではなく、隣の `ALU` へ直に通した専用の線である (9-3 の報告で、鎖の途中の線の遅れが 0.00 ns と出る)。

## Verilog

8 ビットの足し算を 1 つだけ書く。全体は `sim/15-carry-chain-add8.v`。

```verilog
module add8 (
    input  wire [7:0] a,
    input  wire [7:0] b,
    output wire [8:0] s          // s[8] が最上位の桁上げ
);
    assign s = a + b;
endmodule
```

```bash
# WSL2 の bash
verilator --lint-only -Wall -Wno-DECLFILENAME 15-carry-chain-add8.v
yosys -p "read_verilog 15-carry-chain-add8.v; synth_gowin -top add8; stat; write_verilog -noattr add8_net.v"
yosys -p "read_verilog 15-carry-chain-add8.v; synth_gowin -top add8 -noalu; stat"
```

lint は警告 0 件 (ファイル名とモジュール名が違う警告 `DECLFILENAME` だけ外した)。

## 合成して比べる

| 合成 | yosys 0.33 | yosys 0.70+16 |
| --- | --- | --- |
| そのまま | ALU 9 | ALU 9 |
| `-noalu` | LUT 35 (LUT1 8・LUT2 5・LUT3 5・LUT4 17)・MUX2_LUT 20 | LUT 38 (LUT1 2・LUT2 3・LUT3 9・LUT4 24)・MUX2_LUT 25 |

- **そのままなら LUT は 0 個で、ALU 9 個だけ。** 8 個が桁ごとの ALU で、`COUT` が隣の `CIN` へ鎖のようにつながる。
  最下位の `CIN` は定数 0 (`GND`)。9 個目は、最上位の桁上げ (`s[8]`) を `SUM` として取り出すための ALU である (ネットリストで読んだ)
- ネットリストの `ALU_MODE` は 2 (`ADDSUB`) で、`I3` が `VCC` につながっていた。`ADDSUB` は `I3` = 1 で足し算になる形で、上の `ADD` と同じ働きである
- **`-noalu` では、LUT と切り替えの木で桁上げを作る。** 0.70+16 で LUT 38 個と切り替え 25 個。足し算 1 つが、8-14 の 8 入力の素数 2 つぶんより大きい

## 長い鎖では何が変わるか

9-3 のカウンタ (`top_fmax`、`count + 1` の最上位ビットをピンに出す) を、桁数 W と `-noalu` を変えて合成・配置配線した。
道具は yosys 0.70+16 と nextpnr-himbaechel 0.11.1-63、`--freq 27`、`--seed` は既定。打ち方は 9-3 と同じで、合成に `-noalu` を足すだけ。

```bash
# WSL2 の bash
yosys -p "read_verilog top_fmax.v counter.v; chparam -set W 32 top_fmax; \
          synth_gowin -top top_fmax -noalu -json t32n.json"
nextpnr-himbaechel --json t32n.json --write p32n.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=fmax.cst --freq 27
```

| W | ALU を使う: LUT4 / ALU | 最高の周波数 | `-noalu`: LUT4 | 最高の周波数 |
| --- | --- | --- | --- | --- |
| 8 | 12 / 10 | 310.75 MHz | 32 | 322.06 MHz |
| 16 | 20 / 18 | 272.18 MHz | 76 | 196.54 MHz |
| 32 | 36 / 34 | 218.05 MHz | 270 | 110.51 MHz |

LUT4 と ALU は nextpnr の `Device utilisation` の数 (8-8 のとおり、LUT4 の行には ALU の数も入る)。FF はどれも W 個。

- **ALU を使うと、桁が 4 倍になっても LUT4 は 3 倍ほど、最高の周波数は 3 割ほど下がるだけ。** ALU を使わないと、32 桁で LUT4 が 270 個 (ALU を使ったときの 7.5 倍) になり、周波数は 110.51 MHz と半分になる
- **8 桁では `-noalu` のほうがわずかに速かった** (322.06 MHz と 310.75 MHz)。短い足し算は LUT 数段で済み、鎖の入口の ALU の遅れ (9-3 の報告で最初の 1.04 ns) のほうが目立つ。専用の回路が効くのは**桁が長いとき**である
- `ALU` の数が桁数より 2 つ多いのは、8-8 で見た `HEAD` と `DUMMY` の付く ALU (nextpnr が鎖ごとに足す物) である

27 MHz で使うかぎり、どれも間に合う (PASS)。差が効いてくるのは 8-10 の PLL で速いクロックを作ったときや、桁の長い加算・比べが多い回路である。

## 動かす — 合成した結果を全部の入力で確かめる

テストベンチ `sim/15-carry-chain-tb.v` は、a と b の 65,536 通りを全部入れ、`s` を `a + b` と比べる。
RTL と、合成したネットリスト (ALU を使ったもの・`-noalu` のもの) に同じテストベンチを使った。

```verilog
for (i = 0; i < 256; i = i + 1)
    for (j = 0; j < 256; j = j + 1) begin
        a = i[7:0]; b = j[7:0];
        #1;
        if (s !== i + j) err = err + 1;
        if (s[8]) carries = carries + 1;
    end
```

```bash
# WSL2 の bash
iverilog -o net.out 15-carry-chain-tb.v add8_net.v /usr/share/yosys/gowin/cells_sim.v
vvp -n net.out
```

```text
65536 通りのうち s[8] = 1 が 32640 通り、食い違い 0 件
```

32,640 は a + b ≥ 256 になる組の数 (255 × 256 ÷ 2 = 32,640、計算値) と合う。
5 つ (RTL、0.33 と 0.70+16 のそれぞれ ALU あり・なし) とも同じ 1 行が出た。

## 見るべき値

合成と配置配線の結果 (測った値ではない)。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| 8 ビットの足し算 | ALU 9 個・LUT 0 個 | yosys の `stat` (0.33・0.70+16) |
| 同じ足し算を `-noalu` で | LUT 38 個・切り替え 25 個 (0.70+16) | 同上 |
| `CIN` → `COUT` の遅れ | 49〜82 ps (`I0` → `COUT` は 1,010〜1,380 ps) | `cells_sim.v` の `specify` |
| 32 桁のカウンタの最高の周波数 | ALU あり 218.05 MHz・`-noalu` 110.51 MHz | nextpnr 0.11.1-63 の見積り |
| 32 桁のカウンタの LUT4 | 36 と 270 | nextpnr の `Device utilisation` |
| 合成した足し算の食い違い | 0 件 (65,536 通り) | Icarus Verilog |

実機で確かめるなら、8-10 の PLL で 27 MHz より速いクロックを作って 32 桁のカウンタを回し、上の 2 つの見積りの間の周波数で `-noalu` の版だけが数え違えるかを見る。結果は「測って書く」。

## シミュレーションでの確かめ

Verilator 5.042・Icarus Verilog・Yosys 0.33・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63 で、`sim/15-carry-chain-add8.v` `sim/15-carry-chain-tb.v` と
9-3 の `sim/03-fmax-report.v` `sim/03-fmax-report-counter.v` `sim/03-fmax-report.cst` を走らせ直した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`) | 警告 0 件 | 0 件 | 合った |
| `add8` の合成 (そのまま) | ALU 9 (0.33・0.70+16) | 同じ | 合った |
| `add8` の合成 (`-noalu`) | 表の LUT と MUX2_LUT の数 | 同じ | 合った |
| ALU のつながり | 8 個が鎖・最下位の CIN は GND・`ALU_MODE` 2・I3 は VCC・9 個目が `s[8]` | ネットリストで同じ | 合った |
| 65,536 通りの比べ (5 つ) | s[8] = 1 が 32,640 通り・食い違い 0 | 同じ | 合った |
| W = 8・16・32 (ALU あり) | LUT4 12・20・36、ALU 10・18・34、310.75・272.18・218.05 MHz | 同じ (9-3 の表とも同じ) | 合った |
| W = 8・16・32 (`-noalu`) | LUT4 32・76・270、ALU 0、322.06・196.54・110.51 MHz | 同じ | 合った |

`specify` の遅れは yosys 0.33 の `cells_sim.v` から読んだ値で、nextpnr の遅れのモデルとは別の物である。nextpnr の鎖 1 桁の遅れ (0.06 ns) は 9-3 の報告の値。

## 出典

自作。

- `ALU` の働きと遅れ: OSS CAD Suite・yosys 0.33 に入っている `share/yosys/gowin/cells_sim.v` の `ALU` のモデル
- 合成: [Yosys](https://github.com/YosysHQ/yosys) の `synth_gowin` (`-noalu` の指定)。配置配線: [nextpnr](https://github.com/YosysHQ/nextpnr)。
  シミュレーション: [Icarus Verilog](https://steveicarus.github.io/iverilog/)

参考: [加算器 (Wikipedia)](https://ja.wikipedia.org/wiki/加算器)

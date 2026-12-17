---
book: fpga
chapter: 7
id: 7-16
title: CRC を回路で計算する
tier: 200
source: 自作
board: —
device: SIM
hwtest: 2026-12-17
---

# 7-16 CRC を回路で計算する

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は Verilator の lint を通し、PC のシミュレーションで確かめの値と、
> 1〜3 ビットの誤りを全部の場所で試した。「見るべき値」はシミュレーションの値。

通信の線に雑音が乗ると、受けた字のビットが反転する。7-2 の受信はストップビットが 0 なら誤りに気づくが、データの 8 ビットの中の反転には気づかない。
**CRC** (巡回冗長検査) は、送る字の列から短い検査の値を計算して後ろに付け、受け手がもう一度計算して比べる方法である。
SMBus (I2C の仲間)、SD カード、Ethernet、USB など、多くの通信が使う。

計算は「字の列を 2 進の多項式とみなし、決めた多項式 (生成多項式) で割った余り」で、割り算といっても**引き算が XOR** になる。
そのため回路はシフトレジスタ (2-6) と XOR だけでできる。この題は 8 ビットの CRC-8 を、1 ビットずつ計算する回路と 1 バイトずつ計算する回路の 2 通りで書く。

この題は Verilog を PC で確かめる所までで、組まない (`device: SIM`)。実体配線図と Analog Discovery 3 は入れない。

## この題の CRC-8

| 決め | 値 |
| --- | --- |
| 生成多項式 | x<sup>8</sup> + x<sup>2</sup> + x + 1 (x<sup>8</sup> を除いた下の 8 ビットを 16 進で 0x07) |
| 初期値 | 0x00 |
| 入れる順 | 各バイトの上位ビットから |
| 最後の反転 | しない |
| 確かめの値 | "123456789" (9 バイト) の CRC が 0xF4 |

この組は CRC-8/SMBUS と呼ばれ、SMBus の PEC (パケットの誤り検査) と同じ。

## 論理図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/07-serial/circuit/16-crc.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 CRC-8 の 1 ビットずつの回路。FF 8 個と XOR 3 個
parts:
  DIN: port 1,5
  CLK: port 1,8
  X0: xor 4,4.8
  U0:
    type: ic3
    at: 8,5
    label: Q0
    pins: [D, CLK, Q]
  U1:
    type: ic3
    at: 14,5
    label: Q1
    pins: [D, CLK, Q]
  U2:
    type: ic3
    at: 20,5
    label: Q2
    pins: [D, CLK, Q]
  U3:
    type: ic3
    at: 25,5
    label: Q3
    pins: [D, CLK, Q]
  U4:
    type: ic3
    at: 30,5
    label: Q4
    pins: [D, CLK, Q]
  U5:
    type: ic3
    at: 35,5
    label: Q5
    pins: [D, CLK, Q]
  U6:
    type: ic3
    at: 40,5
    label: Q6
    pins: [D, CLK, Q]
  U7:
    type: ic3
    at: 45,5
    label: Q7
    pins: [D, CLK, Q]
  X1: xor 11.4,4.8
  X2: xor 17.4,4.8
  CRC7: port 49,5
wires:
  - 1,5 -| X0.b
  - X0.out -| 6,5
  - 6,5 -- U0.D
  - U0.Q -| X1.b
  - X1.out -| U1.D
  - U1.Q -| X2.b
  - X2.out -| U2.D
  - U2.Q -- U3.D
  - U3.Q -- U4.D
  - U4.Q -- U5.D
  - U5.Q -- U6.D
  - U6.Q -- U7.D
  - U7.Q -- 48,5
  - 48,5 -- 49,5
  - 48,5 -- 48,1.5 -- 2.5,1.5 -- 2.5,4.6
  - 2.5,4.6 -| X0.a
  - 6,5 -- 6,3 -- 10.3,3
  - 10.3,3 |- X1.a
  - 10.3,3 -- 16.3,3
  - 16.3,3 |- X2.a
  - 1,8 -- 45,8
  - 8,8 -- U0.CLK
  - 14,8 -- U1.CLK
  - 20,8 -- U2.CLK
  - 25,8 -- U3.CLK
  - 30,8 -- U4.CLK
  - 35,8 -- U5.CLK
  - 40,8 -- U6.CLK
  - 45,8 -- U7.CLK
style:
  pitch: 1.2
```

</details>

- 8 個の D-FF (Q0〜Q7) が並んだシフトレジスタ。クロックごとに 1 つ右 (上の位) へ送る
- 入ってきたビット DIN と、いちばん上からはみ出す Q7 の XOR が **fb** (帰り。X0 の出力)。fb を Q0 に入れ、Q1・Q2 の入口でも XOR する。
  XOR を置く場所が、生成多項式の x<sup>0</sup>・x<sup>1</sup>・x<sup>2</sup> の項に当たる
- 図はリセット (`clr` で 8 個とも 0) と取り込みの許可 (`en`) を省いた。CRC は Q7〜Q0 の 8 ビット全部で、図の端子は Q7 (CRC7) だけを描いた

## Verilog

### 1 ビットずつ

```verilog
module crc8_serial (
    input            clk,
    input            clr,        // 1 のとき crc を 0 にする
    input            en,         // 1 のとき din を 1 ビット取り込む
    input            din,
    output reg [7:0] crc
);
    wire fb = din ^ crc[7];                          // 入ってきたビットと、はみ出すビット
    always @(posedge clk)
        if (clr)     crc <= 8'h00;
        else if (en) crc <= {crc[6:1], crc[0] ^ fb, fb} ^ {5'b0, fb, 2'b0};
endmodule
```

`{crc[6:1], crc[0] ^ fb, fb}` で Q0 に fb、Q1 に Q0 ^ fb、Q2〜Q7 に 1 つ下の段を入れ、後ろの `^ {5'b0, fb, 2'b0}` で Q2 にも fb を XOR する。図1 と同じ。

### 1 バイトずつ

1 ビットの式を関数 `step` にし、8 回続けて呼ぶ。`for` は回路を 8 段並べる書き方で、1 クロックで 1 バイト進む (組み合わせ回路が 8 段ぶん深くなる)。

```verilog
    function [7:0] step(input [7:0] c, input b);
        reg f;
        begin
            f    = b ^ c[7];
            step = {c[6:0], 1'b0} ^ (f ? 8'h07 : 8'h00);
        end
    endfunction
    function [7:0] next(input [7:0] c, input [7:0] x);
        integer k;
        begin
            next = c;
            for (k = 7; k >= 0; k = k - 1) next = step(next, x[k]);   // 上位ビットから
        end
    endfunction
```

`step` は「左へ送って、はみ出したら 0x07 を XOR」で、1 ビットずつの式と同じ物の書き方違い。
全体は `sim/16-crc8.v`。Verilator の lint は `-Wall -Wno-DECLFILENAME -Wno-MULTITOP` で警告 0 件 (2 つのモジュールを 1 つのファイルに置いたため)。

## テストベンチ

`sim/16-crc8-tb.v` は 3 つを確かめる。

1. "123456789" を 1 ビットずつ (72 クロック) と 1 バイトずつ (9 クロック) で通し、どちらも 0xF4 になるか
2. CRC を後ろに付けた 10 バイトをもう一度通すと、CRC が 0 になるか (受け手はこれで誤りなしと判断できる)
3. 10 バイト = 80 ビットのうち、1 ビット (80 通り)・2 ビット (3,160 通り)・3 ビット (82,160 通り) を全部の組で反転し、CRC が 0 のまま (= 誤りを見逃す) になる組を数える

## 動かす

```bash
# WSL2 の bash
verilator --binary --timing --top-module tb_crc8 16-crc8-tb.v 16-crc8.v
./obj_dir/Vtb_crc8 | grep -v edge
```

```text
"123456789": 1 ビットずつ 0xf4 (72 クロック)、1 バイトずつ 0xf4 (9 クロック)
CRC を付けた 10 バイトの CRC: 0x00
80 ビットの反転: 1 ビット 80 通り中 見逃し 0、2 ビット 3160 通り中 0、3 ビット 82160 通り中 0
```

(Verilator 5.042 で実行。`edge` の行は最初のバイトの各クロックの値で、図2 の元。)

- 2 つの回路とも確かめの値 0xF4 になった。Python で同じ式を書いて計算しても 0xF4 だった
- CRC を付けると余りが 0 になる。受け手は「全部を通して 0 か」だけを見ればよい
- 80 ビットの中の 1〜3 ビットの反転は 1 つも見逃さない。x<sup>8</sup> + x<sup>2</sup> + x + 1 は x = 1 で 0 になる (x + 1 で割り切れる) ので、
  奇数個の反転は必ず見つかる。2 ビットは、この長さ (80 ビット) では全部見つかった。4 ビット以上は見逃す組がありうる (この題では数えていない)

## シミュレーションの波形

最初のバイト '1' (0x31 = 0011 0001) を 1 ビットずつ入れたときの `crc` の値。クロックは 10 µs (マイクロ秒) 周期にした。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/07-serial/logic/16-crc.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 0x31 を上位ビットから入れると、8 クロックで CRC が 0x97 になる
device: generic
time: 10us/div
start: 15us
signals:
  CLK: edges 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0 105us=1 110us=0
  DIN: edges 15us=0 43us=1 63us=0 93us=1 103us=0
  CRC: counter bits 8 on CLK rising sequence 0x00 0x00 0x07 0x09 0x12 0x24 0x48 0x97 0x29
buses:
  C: CRC7..CRC0 hex
cursors: [90us, 100us]
trigger: CLK rising at 25us
```

</details>

- DIN は立ち上がりの 2 µs 前に変わり、立ち上がりで取り込まれる。25〜95 µs の 8 回の立ち上がりで 0・0・1・1・0・0・0・1 (0x31)
- 3 回目 (45 µs) で初めて 1 が入り、fb = 1 なので CRC は 0x07 (Q0・Q1・Q2 に 1)。4〜7 回目は 0x09・0x12・0x24・0x48
- 8 回目 (95 µs) は DIN = 1・Q7 = 0 で fb = 1。0x48 を左へ送った 0x90 に 0x07 を XOR して 0x97
- X1 (90 µs) と X2 (100 µs) は 8 回目の立ち上がりの前と後で、C が 0x48 から 0x97 に替わる。'1' 1 バイトの CRC は 0x97
- 105 µs は次のバイト '2' の最初のビット (0)。0x97 の Q7 の 1 がはみ出して fb = 1、0x2E ^ 0x07 = 0x29

## 見るべき値 (シミュレーションを実行して得た値)

| 見る所 | 値 |
| --- | --- |
| "123456789" の CRC-8 (1 ビットずつ・1 バイトずつ) | 0xF4・0xF4 |
| かかったクロック | 72・9 |
| CRC を付けた 10 バイトの CRC | 0x00 |
| '1' (0x31) 1 バイトの CRC | 0x97 |
| 見逃した反転 (80 ビット中の 1・2・3 ビット) | 0・0・0 |

## シミュレーションでの確かめ

Verilator 5.042 で、`sim/16-crc8.v` と `sim/16-crc8-tb.v` を走らせた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME -Wno-MULTITOP`) | 警告 0 件 | 0 件 | 合った |
| 確かめの値 | 0xF4 (2 通り) | 同じ | 合った |
| CRC を付けたときの余り | 0x00 | 同じ | 合った |
| 誤りの見逃し (1・2・3 ビット) | 0・0・0 | 同じ | 合った |
| 図2 の CRC の並び | 00 00 07 09 12 24 48 97 29 | `edge` の行と同じ | 合った |
| 0xF4 を別の計算で | Python で同じ式 | 0xf4 | 合った |

## 出典

自作。CRC の考え方と、x + 1 で割り切れる生成多項式が奇数個の誤りを見つけることは
[Cyclic redundancy check — Wikipedia](https://en.wikipedia.org/wiki/Cyclic_redundancy_check) による。
CRC-8/SMBUS の決め (多項式 0x07・初期値 0・確かめの値 0xF4) は
[Catalogue of parametrised CRC algorithms](https://reveng.sourceforge.io/crc-catalogue/1-15.htm) による。

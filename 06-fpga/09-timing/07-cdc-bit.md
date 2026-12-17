---
book: fpga
chapter: 9
id: 9-7
title: クロックをまたぐ 1 ビット
tier: 200
source: 自作
board: —
device: FPGA
hwtest: 2026-12-17
---

# 9-7 クロックをまたぐ 1 ビット

> [!WARNING]
> **この題の数は、シミュレーションと PC の配置配線 (nextpnr) の値である。実機では動かしていない。**
> 合成・配置配線・ビットストリーム作りまで手元の PC で通した。書き込みはしていない。

9-2 では、クロックと無関係な**外の**信号を FF 2 段で受けた。FPGA の**中**にもクロックが 2 つ以上あることがある
(PLL で作った別の周波数、外から来るクロック。8-10)。片方のクロック (A) で動く FF の出力を、もう片方 (B) の FF が受けるとき、
その信号は B から見て「クロックと無関係に変わる信号」になる。これを**クロックをまたぐ** (クロックドメインの乗り換え、CDC) と呼ぶ。

1 ビットのまたぎ方は、信号の形で 2 通りに分かれる。

- **レベル** (しばらく同じ値が続く信号。スイッチ、動作中の印): 9-2 と同じく B の側で 2 段で受ければよい
- **パルス** (A の 1 クロックだけ 1 になる信号。「1 個来た」の知らせ): そのまま 2 段で受けると、**B の立ち上がりがパルスの間に入らなければ消える**

この題では、パルスを確実に渡す**トグル式**を作り、そのまま受けた場合と、届いた数を比べる。
組まない題 (シミュレーションと合成の報告を読む題) なので、実体配線図・Analog Discovery 3・AD3 の `logic` の図は入れない。

## 説明

- A は 27 MHz (周期 37.04 ns)、B は 8-10 の PLL で作った 10.125 MHz (周期 98.77 ns)。B のほうが遅い
- A の 1 クロックのパルス (幅 37 ns) は、B の周期 (98.8 ns) より短い。B の立ち上がりがパルスの間に入る割合は 37.04 ÷ 98.77 ≈ 38 % (目安)
- **トグル式**: A の側で、パルスが来るたびに 1 ビット (`tog_a`) を反転する。反転した値は次のパルスまで続く**レベル**なので、
  B の側で 2 段で受けても消えない。B の側は、2 段目と 3 段目を比べ、違えば「1 個来た」とする
- トグル式にも限りがある。**次のパルスまでに、B が反転を見届ける時間が要る**。間隔が B の 1 周期より短いと、2 回の反転が B の 1 回の
  取り込みに収まり、打ち消し合って消える。目安は B の 2 周期以上 (下のシミュレーションで確かめる)
- もっと詰めて送りたい、または値も一緒に送りたいときは、受け取りの返事を待つ手順 (ハンドシェイク) か、非同期 FIFO (9-8) にする

## 論理図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/circuit/07-cdc-bit.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 トグル式。A の側でパルスごとに反転し、B の側はレベルを 2 段で受けて変わり目を見る
parts:
  PA: port 1,4.25 in
  X1: xor 4,4
  U1:
    type: ic3
    at: 7,4
    label: tog_a
    pins: [D, CLK, Q]
  U2:
    type: ic3
    at: 12,4
    label: s_b0
    pins: [D, CLK, Q]
  U3:
    type: ic3
    at: 16,4
    label: s_b1
    pins: [D, CLK, Q]
  U4:
    type: ic3
    at: 20,4
    label: s_b2
    pins: [D, CLK, Q]
  X2: xor 24,5
  PB: port 26,5 out
  CLKA: port 1,7 in
  CLKB: port 1,8 in
wires:
  - X1.b -| 1,4.25
  - X1.out -- U1.D
  - U1.Q -- 9,4
  - 9,4 -- 9,2 -- 2.5,2
  - 2.5,2 |- X1.a
  - 9,4 -- U2.D
  - U2.Q -- U3.D
  - U3.Q -- 18,4
  - 18,4 -- U4.D
  - 18,4 -- 18,2.5 -- 22.5,2.5
  - 22.5,2.5 |- X2.a
  - U4.Q -- 21.6,4
  - 21.6,4 |- X2.b
  - X2.out -- 26,5
  - 1,7 -- 7,7 -- U1.CLK
  - 1,8 -- 20,8 -- U4.CLK
  - 12,8 -- U2.CLK
  - 16,8 -- U3.CLK
notes:
  - text 5,9 center: クロック A (27 MHz) の側
  - text 16,9 center: クロック B (10.125 MHz) の側
style:
  pitch: 1.2
```

</details>

`tog_a` の FF と XOR (X1) は A のクロックで、`s_b0`〜`s_b2` は B のクロックで動く。またぐ線は `tog_a` から `s_b0` への 1 本だけ。
`s_b0` は 9-2 の 1 段目で、迷うかもしれない。中の回路が使うのは `s_b1` から先である。

## Verilog

```verilog
// pulse_sync.v  クロック A の 1 クロックのパルスを、クロック B の 1 クロックのパルスにして渡す (トグル式)
module pulse_sync (
    input  wire clk_a,
    input  wire pulse_a,      // A の 1 クロックのパルス
    input  wire clk_b,
    output wire pulse_b       // B の 1 クロックのパルス
);
    reg       tog_a;          // A の側: パルスのたびに反転
    reg [2:0] s_b;            // B の側: 2 段で受け、3 段目で前の値を覚える

    initial begin
        tog_a = 1'b0;
        s_b   = 3'b000;
    end

    always @(posedge clk_a)
        if (pulse_a) tog_a <= ~tog_a;

    always @(posedge clk_b)
        s_b <= {s_b[1:0], tog_a};

    assign pulse_b = s_b[2] ^ s_b[1];
endmodule
```

比べる悪い例 `naive_sync` は、`pulse_a` をそのまま 3 段の FF で受け、2 段目が 1・3 段目が 0 のときにパルスを出す
(2-10 の立ち上がりの検出)。全文は `sim/07-cdc-bit.v`。

## テストベンチ

`sim/07-cdc-bit-tb.v`。A の立ち上がりの 1 ns 後に `pulse_a` を 1 クロックだけ 1 にする。間隔を 10・6・2 クロックの 3 通りにして 20 個ずつ送り、
B の立ち上がりで `pulse_b` が 1 だった回数を数える。B の位相は A から 5 ns ずらした (仮の値)。

```bash
# WSL2 の bash
iverilog -g2012 -Wall -o cdc1.out pulse_sync.v tb_cdc1.v
vvp -n cdc1.out
```

```text
10 クロックごとに 20 個: トグル式 20 個、そのまま 10 個
 6 クロックごとに 20 個: トグル式 20 個、そのまま 10 個
 2 クロックごとに 20 個: トグル式 10 個、そのまま 6 個
```

## シミュレーションの波形

VCD を読んで描いた (シミュレーションの値)。10 クロックごとに送った最初の 4 個。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/logic/07-cdc-bit.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 トグル式 (P_TOG) は 4 個とも届き、そのまま (P_NAIVE) は 1 個目と 4 個目だけ
device: generic
time: 140ns/div
signals:
  CLK_A:   pattern 01 bit 18.5185ns repeat
  CLK_B:   pattern 01 bit 49.3827ns from 5ns repeat
  PULSE_A: edges 0s=0 19.519ns=1 56.557ns=0 389.899ns=1 426.937ns=0 760.279ns=1 797.317ns=0 1130.659ns=1 1167.697ns=0
  TOG_A:   edges 0s=0 55.557ns=1 425.937ns=0 796.317ns=1 1166.697ns=0
  P_TOG:   edges 0s=0 251.915ns=1 350.681ns=0 548.213ns=1 646.979ns=0 943.277ns=1 1042.043ns=0 1338.341ns=1
  P_NAIVE: edges 0s=0 153.149ns=1 251.915ns=0 1239.575ns=1 1338.341ns=0
cursors: [620ns, 1020ns]
```

</details>

## 見るべき値 (シミュレーションを実行して得た値)

| パルスの間隔 | トグル式で届いた数 | そのまま受けて届いた数 | 起きたこと |
| --- | --- | --- | --- |
| 10 クロック (370 ns、B の 3.75 周期) | 20 / 20 | 10 / 20 | そのままでは、B の立ち上がりがパルスに入らなかった半分が消えた |
| 6 クロック (222 ns、B の 2.25 周期) | 20 / 20 | 10 / 20 | 同上 |
| 2 クロック (74 ns、B の 0.75 周期) | **10 / 20** | 6 / 20 | トグル式でも、B の 1 周期に反転が 2 回入って打ち消し合った |

- 図2の 1 個目 (19.5〜56.6 ns) は B の立ち上がり 54.4 ns を、4 個目 (1130.7〜1167.7 ns) は 1140.8 ns を含むので、そのまま受けても届いた。
  2 個目 (389.9〜426.9 ns) と 3 個目 (760.3〜797.3 ns) は、B の立ち上がりの間に収まって消えた
- カーソル X1 = 620 ns では P_TOG = 1 (2 個目)・P_NAIVE = 0、X2 = 1020 ns では P_TOG = 1 (3 個目)・P_NAIVE = 0
- トグル式の遅れは、1 個目で `pulse_a` の 19.5 ns から `P_TOG` の 251.9 ns まで 232.4 ns (B の 2.35 周期)。B の 2〜3 周期かかる
- そのまま受けた数の割合 (10 / 20 = 50 %) は目安の 38 % と違う。20 個では少なく、送る間隔と B の周期の比 (370 ÷ 98.77) で当たり方が偏るため。
  確率の値として読まない

## 合成と配置配線

最上位 `top_cdc1` (`sim/07-cdc-bit-top.v`) は、27 MHz で 10 クロックごとのパルスを作り、PLL (`sim/07-cdc-bit-pll10.v`、
`gowin_pll -d "GW1NR-9 C6/I5" -i 27 -o 10` の出力のまま) の 10.125 MHz で 2 通りに受けて数える。
OSS CAD Suite の Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack (Apicula 0.37.dev29) で通した (`--freq 27`、制約は `sim/07-cdc-bit.cst`)。

```text
(配置の直後の見積り)
Info: Estimated post-place max frequency for clock        'clk_b': 311.92 MHz (PASS at 27.00 MHz)
Info: Estimated post-place max frequency for clock 'pll.clock_in': 375.38 MHz (PASS at 27.00 MHz)
Info: Estimated post-place max delay posedge pll.clock_in -> posedge clk_b: 0.86 ns
(配線の後の、最後の見積り)
Info: Max frequency for clock        'clk_b': 266.45 MHz (PASS at 27.00 MHz)
Info: Max frequency for clock 'pll.clock_in': 248.69 MHz (PASS at 27.00 MHz)
Info: Max delay posedge pll.clock_in -> posedge clk_b: 1.92 ns
```

- クロックは 2 つとも見積もられた。ただし **`clk_b` も 27 MHz で判定された** (PASS at 27.00 MHz)。nextpnr は PLL の出力の周波数を
  `--freq` の値と見た。クロックごとに目標を書く方法は 9-9
- A から B へまたぐ経路は、`Max delay ... -> posedge clk_b: 1.92 ns` と**遅れだけが出て、合否が付かない**。
  またぐ経路は窓を守れるとは限らない (守れなくても 2 段で受ける) ので、道具は判定しない
- 配置配線の後は LUT4 33・ALU 26・DFF 28・rPLL 1。`gowin_pack` でビットストリームができた (書き込みは未実行)

## シミュレーションでの確かめ

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (Verilator 5.042、`-Wall`、`sim/07-cdc-bit.v`) | 警告 0 件 | 0 件 (`sim/` ではファイル名が違うので `-Wno-DECLFILENAME -Wno-MULTITOP` を足した) | 合った |
| テストベンチ (Icarus Verilog 12.0) | 本文の `text` の 3 行 | 同じ | 合った |
| 図2 の時刻 | PULSE_A・TOG_A・P_TOG・P_NAIVE の変わり目 | VCD の値 (1 ps 刻み) | 合った |
| 合成と配置配線 | 本文の 6 行、LUT4 33・ALU 26・DFF 28・rPLL 1 | 同じ | 合った |
| `gowin_pack` | ビットストリームができる | `.fs` ができた | 合った |

確かめていないこと: 実機の動作。B の位相を変えた場合 (テストベンチは 5 ns の 1 通り)。

## 出典

自作。トグル式のパルスの受け渡しは、クロックドメインの乗り換えの解説にある定番の作り方である。

参考: [Clock domain crossing (Wikipedia)](https://en.wikipedia.org/wiki/Clock_domain_crossing)、[Icarus Verilog](https://steveicarus.github.io/iverilog/)、[Apicula](https://github.com/YosysHQ/apicula) (`gowin_pll`)

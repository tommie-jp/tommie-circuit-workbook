---
book: fpga
chapter: 16
id: 16-7
title: FLP バーストで全二重を名乗る — オートネゴシエーションの Ack まで
tier: 300
source: 自作。手順は UNH-IOL の Clause 28 の解説から
board: PF
device: FPGA
hwtest: 2026-12-17
---

# 16-7 FLP バーストで全二重を名乗る — オートネゴシエーションの Ack まで

> [!WARNING]
> **この題は実機で組んでいない。確かめていない事が、この章でいちばん多い。**
>
> - 回路は Verilator で、同じ回路を 2 台向かい合わせにして確かめた。**自分で書いた回路どうしが通じただけ**で、実物のルータや PC と通じるかは分からない
> - 手順と時間は UNH-IOL の解説と試験仕様から取った。IEEE 802.3 の本文 (Clause 28) は読んでいない。規格が決めているタイマーのうち、この回路が持つのは一部だけ
> - 受信回路 (74HC14) が、16 ms ごとではなく 62.5 µs (マイクロ秒) おきに来る幅 100 ns のパルスを 1 発ずつ通すかは、組んで見ないと分からない

基板は [16-3](03-rx-manchester.md) のまま使う。回路図と実体配線図は 16-3 の図1・図2 で、この題では載せない (足すのは Verilog だけ)。
オシロと Logic の図も載せない。バーストの形は番外 5-1 の図3 にあり、この題で見る物は LED と PC の `ethtool` の表示。
Tang Nano 9K で組むときは、合成・配置配線の節の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

## ねらい

16-1 から、リンクパルス (NLP) だけを出してきた。ルータはそれを見て「10BASE-T の、**半二重**の相手」と判断している (並列検出)。
半二重の相手に対して、ルータは「相手が送っている間は送らない・重なったら衝突」という決まりで動く。
ところがこの章の回路は、相手が送っている最中でも構わず送る。重なったフレームは落ちる (16-5・16-6)。

送信と受信は別の対なので、本当は同時に送り合える。**「全二重ができる」と名乗れば**、ルータは重なりを衝突とみなさなくなる。
名乗る手順がオートネゴシエーションで、使うのは 5-1 でルータが出していた **FLP バースト**。

## FLP バーストは、リンクパルスの束

1 発 1 発は 16-1 のリンクパルスと同じ形 (幅 100 ns)。それを 62.5 µs おきの 33 か所に並べて、16 ビットの語を送る。

| 物 | 値 | この回路 (60 MHz) |
| --- | --- | --- |
| 1 か所の間隔 | 62.5 µs (± 7 µs) | 1,250 シンボル = 3,750 クロック |
| クロックのパルス | 偶数番の 17 か所 (0, 2, … 32)。いつも出す。間隔は 125 µs | — |
| データのパルス | 奇数番の 16 か所。語のビットが 1 のときだけ出す。D0 が先 | — |
| バーストの長さ | 32 か所分 = 2 ms | — |
| バーストの間隔 | 16 ms (± 8 ms) | 320,000 シンボル |

語 (ベースページ) の 16 ビット:

| ビット | 意味 | この回路 |
| --- | --- | --- |
| D0〜D4 | 規格の種類。IEEE 802.3 は D0 だけ 1 | `1 0 0 0 0` |
| D5 | 10BASE-T (半二重) ができる | 1 |
| D6 | 10BASE-T の全二重ができる | **1** |
| D7〜D9 | 100BASE-TX・その全二重・100BASE-T4 | 0 (できない) |
| D13 | 故障を知らせる (Remote Fault) | 0 |
| D14 | **Ack**。相手の語を受け取った | はじめ 0、途中から 1 |
| D15 | 続きの語がある (Next Page) | 0 |

D0・D5・D6 が 1 なので、語は `0x0061`。Ack を立てると `0x4061`。

## 手順

| 状態 | 送る物 | 次へ進む条件 |
| --- | --- | --- |
| 黙る (`S_BREAK`) | 何も出さない | 200 ms たった |
| 名乗る (`S_ABILITY`) | `0x0061` (Ack なし) | **同じ語を 3 回続けて受けた** (Ack のビットは見ない) |
| 受け取ったと言う (`S_ACK`) | `0x4061` (Ack あり) | **Ack の立った語を 3 回続けて受けた** |
| 念を押す (`S_COMPLETE`) | `0x4061` をあと 7 回 (決まりは 6〜8 回) | 送り終えた |
| 終わり (`S_DONE`) | ふつうのリンクパルスとフレーム (16-6 の回路) | — |

- 3 回続けて同じ、を待つのは、1 発の取りこぼしで間違った語を信じないため
- 終わったとき、相手の語の D6 が 1 なら全二重。両方ができる物のうち一番上を選ぶ決まりで、こちらは 10BASE-T しか名乗っていないので、相手が 100BASE-TX もできても 10BASE-T に決まる
- **相手がリンクパルスしか出さないとき** (FLP を知らない古い機器) は、バーストにならない 1 発を 3 回続けて見たところで、半二重の相手とみなして終わる。16-1 でルータがこちらにしていた事を、今度はこちらがする
- はじめに 200 ms 黙るのは、相手に「リンクが切れた」と気づかせて、やり直させるため。相手はリンクパルスが 50〜150 ms 来なければリンク無しとみなす (出典の試験仕様)。
  規格にもこの待ちのタイマーがあるが、その値は確かめていない

## 受ける側は、パルスの間隔を測るだけ

相手のパルスは `RXD` の立ち上がりで数える。前のパルスからのクロック数 `dt` で、何のパルスかが決まる。

| `dt` | 意味 |
| --- | --- |
| 5 ms 以上 | バーストの頭 (最初のクロックのパルス) |
| 62.5 µs 前後 (31〜94 µs) | 前がクロックなら**データのパルス** (このビットは 1)。前がデータなら次のクロック |
| 125 µs 前後 (94〜156 µs) | 前がクロックのときだけ。間のデータが無かった (このビットは 0)。これが次のクロック |
| どれでもない | バーストではない (フレームの変わり目など)。読むのをやめる |

クロックのパルスを 17 発数えたところで、16 ビットがそろう。

## Verilog

```verilog
// オートネゴシエーション。FLP バーストで「10BASE-T の半二重と全二重ができる」と名乗り、相手の FLP を読んで Ack まで進める。
//   FLP バースト: 62.5 µs おきの 33 か所。偶数番 (0, 2, … 32) の 17 か所はいつも出すクロックのパルス、
//   奇数番の 16 か所は語のビットが 1 のときだけ出すデータのパルス (D0 が先)。バーストは 16 ms ごと。
//   手順: 同じ語を 3 回続けて受けたら Ack を立てて送る → Ack の立った語を 3 回続けて受けたら、あと 7 回送って終わり。
//   相手がリンクパルス (NLP) しか出さないときは、10BASE-T の半二重の相手とみなす (並列検出)。
module flp_an #(
    parameter [15:0] MY_WORD   = 16'h0061,     // D0 = 1 (802.3)、D5 = 10BASE-T、D6 = 10BASE-T 全二重
    parameter [21:0] BREAK_SYM = 22'd4_000_000, // はじめに黙る長さ。4,000,000 シンボル = 200 ms
    parameter [18:0] BURST_SYM = 19'd320_000,  // バーストの間隔。16 ms
    parameter [10:0] SLOT_SYM  = 11'd1250      // 1 か所の長さ。62.5 µs
) (
    input             clk,          // PLL の 60 MHz
    input             rst,
    input             rxd,          // 受信回路の出力。相手のパルスは立ち上がりで数える
    output reg        tx_p,         // ネゴシエーション中の TX+ (TX- はいつも L)
    output reg        done,         // 終わった。以後はふつうのリンクパルスとフレーム (eth_tx) に替える
    output reg        full_duplex,  // 相手も 10BASE-T の全二重ができる
    output reg [15:0] partner       // 相手の語 (並列検出のときは 0)
);
    localparam S_BREAK = 3'd0, S_ABILITY = 3'd1, S_ACK = 3'd2, S_COMPLETE = 3'd3, S_DONE = 3'd4;
    localparam [15:0] ACK = 16'h4000;                 // D14
    // 受ける側の時間の物差し (60 MHz のクロック数)。62.5 µs = 3,750、125 µs = 7,500
    localparam [19:0] T_MIN = 20'd1875, T_MID = 20'd5625, T_MAX = 20'd9375, T_BURST = 20'd300_000;

    // ---- 送る側: バーストを作る ----
    reg [1:0]  phase;
    reg [21:0] quiet;        // S_BREAK で黙った長さ
    reg [18:0] sym;          // バーストの中の何シンボルめか
    reg [10:0] off;          // 1 か所の中の何シンボルめか
    reg [5:0]  slot;         // 何か所めか (0〜32 がバースト。それより先は黙る)
    reg [15:0] word;         // 今のバーストで送っている語
    reg [2:0]  state;
    reg [2:0]  left;         // S_COMPLETE で残っているバーストの数

    wire sym_en    = (phase == 2'd2);
    wire burst_end = (sym == BURST_SYM - 19'd1);
    wire in_burst  = (slot <= 6'd32);
    wire is_clock  = !slot[0];
    wire pulse     = in_burst && (off < 11'd2) && (is_clock || word[slot[4:1]]);

    // ---- 受ける側: 相手のパルスの間隔から語を組み立てる ----
    reg [2:0]  sync;
    reg [19:0] dt;           // 前のパルスからのクロック数 (上で止まる)
    reg        was_clock;    // 前のパルスはクロックのパルスだった
    reg [4:0]  nbit;         // 受けたビットの数
    reg [15:0] shift;
    reg        word_valid;   // 語を 1 つ受け終えた (1 クロック)
    reg [15:0] rx_word;
    reg        lone;         // バーストにならなかった 1 発 (リンクパルス) を見た (1 クロック)
    reg        open;         // バーストの途中

    reg [15:0] last_word;    // 直前に受けた語 (Ack を除く)
    reg [1:0]  same;         // 同じ語が続いた回数
    reg [1:0]  acks;         // Ack の立った語が続いた回数
    reg [1:0]  lones;        // リンクパルスが続いた回数

    wire rise    = sync[1] && !sync[2];
    wire [15:0] rx_ability = rx_word & ~ACK;

    always @(posedge clk)
        if (rst) begin
            phase <= 2'd0; quiet <= 22'd0; sym <= 19'd0; off <= 11'd0; slot <= 6'd0;
            word <= MY_WORD; state <= S_BREAK; left <= 3'd0; tx_p <= 1'b0;
            done <= 1'b0; full_duplex <= 1'b0; partner <= 16'd0;
            sync <= 3'd0; dt <= T_BURST; was_clock <= 1'b0; nbit <= 5'd0; shift <= 16'd0;
            word_valid <= 1'b0; rx_word <= 16'd0; lone <= 1'b0; open <= 1'b0;
            last_word <= 16'd0; same <= 2'd0; acks <= 2'd0; lones <= 2'd0;
        end else begin
            // -------- 受ける側 --------
            sync       <= {sync[1:0], rxd};
            word_valid <= 1'b0;
            lone       <= 1'b0;
            if (rise) begin
                dt <= 20'd0;
                if (dt >= T_BURST) begin                       // 長く黙った後の 1 発め = バーストの頭のクロックのパルス
                    open <= 1'b1; was_clock <= 1'b1; nbit <= 5'd0; shift <= 16'd0;
                end else if (open && dt >= T_MIN && dt < T_MID) begin      // 62.5 µs 後
                    if (was_clock) begin                       // データのパルス: このビットは 1
                        shift[nbit[3:0]] <= 1'b1;
                        was_clock <= 1'b0;
                    end else begin                             // データの後のクロックのパルス
                        was_clock <= 1'b1;
                        nbit <= nbit + 5'd1;
                    end
                end else if (open && was_clock && dt >= T_MID && dt < T_MAX) begin   // 125 µs 後: 間のビットは 0
                    nbit <= nbit + 5'd1;
                end else begin
                    open <= 1'b0;                              // 間隔が合わない (フレームなど)
                end
            end else begin
                if (dt != T_BURST) dt <= dt + 20'd1;
                if (open && nbit == 5'd16) begin               // 17 発めのクロックのパルスまで来た
                    open <= 1'b0; word_valid <= 1'b1; rx_word <= shift;
                end else if (open && dt == T_MAX) begin        // 続きが来なかった
                    open <= 1'b0;
                    if (nbit == 5'd0 && was_clock) lone <= 1'b1;
                end
            end

            // 受けた語を数える
            if (word_valid) begin
                lones     <= 2'd0;
                last_word <= rx_ability;
                same      <= (rx_ability == last_word) ? ((same == 2'd3) ? 2'd3 : same + 2'd1) : 2'd1;
                acks      <= (rx_ability == last_word && (rx_word & ACK) != 16'd0) ? ((acks == 2'd3) ? 2'd3 : acks + 2'd1) : 2'd0;
            end
            if (lone) lones <= (lones == 2'd3) ? 2'd3 : lones + 2'd1;

            // -------- 送る側と手順 --------
            phase <= sym_en ? 2'd0 : phase + 2'd1;
            if (sym_en) begin
                tx_p <= (state != S_BREAK) && (state != S_DONE) && pulse;
                if (state == S_BREAK) begin
                    quiet <= quiet + 22'd1;
                    if (quiet == BREAK_SYM) begin
                        state <= S_ABILITY; sym <= 19'd0; off <= 11'd0; slot <= 6'd0; word <= MY_WORD;
                        same <= 2'd0; acks <= 2'd0; lones <= 2'd0;
                    end
                end else begin
                    sym <= burst_end ? 19'd0 : sym + 19'd1;
                    if (burst_end) begin
                        off <= 11'd0; slot <= 6'd0;
                    end else if (off == SLOT_SYM - 11'd1) begin
                        off <= 11'd0;
                        if (slot != 6'd63) slot <= slot + 6'd1;
                    end else begin
                        off <= off + 11'd1;
                    end
                    // 語と状態は、バーストの切れ目でだけ変える
                    if (burst_end)
                        case (state)
                            S_ABILITY:
                                if (same == 2'd3) begin
                                    state <= S_ACK; word <= MY_WORD | ACK; partner <= last_word;
                                end else if (lones == 2'd3) begin           // 並列検出
                                    state <= S_DONE; done <= 1'b1; full_duplex <= 1'b0; partner <= 16'd0;
                                end
                            S_ACK:
                                if (acks == 2'd3) begin
                                    state <= S_COMPLETE; left <= 3'd7;
                                end
                            S_COMPLETE: begin
                                left <= left - 3'd1;
                                if (left == 3'd1) begin
                                    state <= S_DONE; done <= 1'b1;
                                    full_duplex <= partner[6] && MY_WORD[6];
                                end
                            end
                            default: ;
                        endcase
                end
            end
        end
endmodule
```

- 送る側は、16-1 のリンクパルスのカウンタを 2 段にした物。`off` が 1 か所の中、`slot` が何か所めかを数え、
  「クロックの所か、語のビットが 1 のデータの所」の頭の 2 シンボルだけ H にする
- 送る語と状態は、**バーストの切れ目でだけ**変える。バーストの途中で Ack が立つと、相手は壊れた語を受ける
- 受ける側は 16-3 と同じく、FF を通した `rxd` の変わり目を見る。違うのは、見るのが 100 ns の単位ではなく 62.5 µs の単位という所
- `same`・`acks`・`lones` は「3 回続けて」を数える 2 ビットのカウンタ。違う語が来たら数え直す

最上位 `top_an_20k` は、16-6 の回路の前に `flp_an` を置く。終わるまではフレームの回路をリセットで止め、送信のピンを切り替える。
全文は `sim/07-flp-autoneg-20k.v`、制約は `sim/07-flp-autoneg-20k.cst`。

```verilog
    wire rst_eth = rst | ~an_done;      // ネゴシエーションが終わるまで、フレームの回路は止めておく

    // 終わるまでは FLP、終わったらリンクパルスとフレーム
    assign tx_p = an_done ? eth_p : an_p;
    assign tx_m = an_done ? eth_m : 1'b0;
```

ボードの LED を 2 個足した。17 番が「終わった」、18 番が「全二重で合意した」。

## シミュレーション

試験台 (`sim/07-flp-autoneg-tb.v`) は、相手を 2 通りに替える。A の TX+ の立ち上がりの時刻を書き出し、
`sim/07-flp-autoneg-check.py` がバーストの形と語を読み下す (回路と別の道具で確かめる)。

| 相手 | 見る事 |
| --- | --- |
| 同じ `flp_an` (5 ms 遅れて動き出す) | 両方が終わり、全二重になる |
| 16-2 の `eth_tx` (リンクパルスだけ) | 並列検出で終わり、半二重になる |

```bash
# WSL2 の bash
verilator --lint-only -Wall flp_an.v
verilator --binary --timing --top-module tb_an -GMODE=0 tb.v flp_an.v eth_tx.v
./obj_dir/Vtb_an
python3 -I 07-flp-autoneg-check.py pulses.txt
```

相手も `flp_an` のとき (`MODE` = 0):

```text
B が終わった: 11880021 クロックめ (198 ms)、相手の語 0061、全二重 1
A が終わった: 12540009 クロックめ (209 ms)、相手の語 0061、全二重 1
バースト (とリンクパルス) の数: 13
バーストの間隔: 16.000 〜 16.000 ms
1 か所の間隔 62.5 µs からのずれ: 最大 0.000 µs
  語 0x0061 × 3  (802.3・10BASE-T・10BASE-T 全二重)
  語 0x4061 × 10  (802.3・10BASE-T・10BASE-T 全二重・Ack)
```

相手がリンクパルスだけのとき (`MODE` = 1):

```text
A が終わった: 2940009 クロックめ (49 ms)、相手の語 0000、全二重 0
バースト (とリンクパルス) の数: 3
バーストの間隔: 16.000 〜 16.000 ms
1 か所の間隔 62.5 µs からのずれ: 最大 0.000 µs
  語 0x0061 × 3  (802.3・10BASE-T・10BASE-T 全二重)
```

- A は Ack なしを 3 回、Ack ありを 10 回 (3 回 + 念押しの 7 回) 送って終わった
- 試験では、はじめに黙る長さを 1 ms に縮めてある (`BREAK_SYM`)。実物の 200 ms なら、終わるまで 0.4 秒ほど
- **この試験が言えるのは「自分の書いた送る側と受ける側が、同じ決まりで動いている」まで。** 決まりの読み違いがあれば、2 台とも同じに間違えて通ってしまう。
  バーストの形 (間隔と語) だけは、別の道具で読み下して表の値と合わせた

## 合成・配置配線

手順は 16-4 と同じ (最上位は `top_an_20k`、ファイルに 16-6 の `eth_reply.v` と `flp_an.v` を足す)。書き込みは未実行。
yosys に渡した順は `top_an_20k.v pll60.v nlp_tx.v eth_tx.v eth_rx.v eth_hdr.v eth_reply.v flp_an.v uart_tx.v`。順を変えると LUT4 の数が少し変わる。

| 見る所 | 結果 |
| --- | --- |
| nextpnr の使った量 | IOB 10 / 66・LUT4 1,744 / 20,736・ALU 562 / 15,552・DFF 730 / 15,552・BSRAM 1 / 46・rPLL 1 / 2 |
| 60 MHz の最高の周波数の見積り | 119.56 MHz (PASS at 60.00 MHz) |
| `top.fs` の大きさ | 7,261,512 バイト |

オートネゴシエーションの分は LUT4 393・DFF 156。章の全部 (16-1 から 16-7) を入れて、20K の LUT の 8 %。

### Tang Nano 9K で組むとき

<details><summary>9K のピンの表・最上位と制約・合成の結果</summary>

9K (8-2) でも基板は 16-3 の 9K の基板 (16-3 の図4・図5) のまま使い、`flp_an.v` は 1 行も変えない。違うのはピンの番号だけ。

| 信号 | 20K のピン (ヘッダの番号) | 9K のピン (ヘッダの番号) |
| --- | --- | --- |
| `rxd`・`tx_busy` | IO41・IO42 (並び 35・36) | IO49・IO48 (並び 29・30) |
| `tx_p`・`tx_m` | IO71・IO72 (並び 23・24) | IO32・IO31 (並び 27・28) |
| `uart_txd` (ボードの USB シリアル) | 69 | 17 |
| `clk` (ボードの 27 MHz) | 4 | 52 |
| `led_lock_n`・`led_reply_n` (ボードの LED) | 15・16 | 10・11 |
| `led_done_n`・`led_fd_n` (ボードの LED) | 17・18 | 13・14 |

9K の最上位は `top_an` (置き場は `sim/07-flp-autoneg.v`)、制約は `sim/07-flp-autoneg.cst`。合成・配置配線は、機種の名前を替えて打つ (16-3 の 9K の小節と同じ)。

| 見る所 | 結果 |
| --- | --- |
| nextpnr の使った量 | IOB 10 / 71・LUT4 1,744 / 8,640・ALU 562 / 6,480・DFF 730 / 6,480・BSRAM 1 / 26・rPLL 1 / 2 |
| 60 MHz の最高の周波数の見積り | 67.52 MHz (PASS at 60.00 MHz) |

章の全部を入れて、9K の LUT の 20 %。60 MHz への余裕は小さい。`--seed` を 1〜24 まで振ると 55.40〜68.27 MHz で、21 回が PASS、3 回が FAIL だった (上の値は `--seed` 指定なし)。見るべき値と終わらないときの手順は、LED の番号を上の表で読み替える。

</details>

## 動かす

書き込んで、17 番と 18 番の LED を見る。PC を**直につないだ**ときは、PC の側でも結果が読める (最近の LAN の口には、送受の対を自動で入れ替える物が多い)。

```bash
# Linux の PC の bash (WSL2 は既定の NAT で LAN に直に出ないため)
ethtool <LAN の口の名前>
```

## 見るべき値

計算値と道具の値。実機で測っていない。

| 何を | 値 | 根拠 |
| --- | --- | --- |
| ボードの LED (17 番) | 電源を入れて 0.4 秒ほどで点く | 黙る 200 ms + バースト 13 回 (208 ms) |
| ボードの LED (18 番) | 相手が全二重のできる機器なら点く | 相手の語の D6 |
| `ethtool` の表示 | `Speed: 10Mb/s`・`Duplex: Full`。相手の名乗りの行に 10baseT の Half と Full | 語 `0x0061` |
| 1 か所の間隔 | 62.5 µs (3,750 クロック) | 読み下しの「ずれ 0.000 µs」 |
| バーストの間隔 | 16.000 ms | 読み下し |
| 送る語 | `0x0061` を 3 回以上、`0x4061` を 10 回以上 | 読み下し (相手が遅ければ回数は増える) |
| `ping`・UDP エコー | 16-5・16-6 と同じに通る | 終わったあとは 16-6 の回路 |
| nextpnr の使った量 | LUT4 1,744 (20K の 8 %) | 配置配線の出力 |

## 終わらないとき

1. **17 番が点かない** — 相手のパルスを数えられていない。`RXD` (16-3 の図2 の紫の丸) を AD3 の Logic で見て、62.5 µs か 125 µs おきの立ち上がりが出ているかを見る。
   出ていなければ受信回路 (74HC14 が 100 ns のパルスに追いつくか)。速い品種 (74AHC14・74LVC14) に替える手もある (5-3)
2. **17 番は点くが 18 番が点かない** — 相手が全二重を名乗っていないか、並列検出で終わった。16-4 の端末と同じ形で `partner` を出して、相手の語を見るとよい
3. **点いたが、ルータの LED が点かない・`ping` が通らない** — 相手がこちらの語を受け取っていない (こちらだけ先に終わった)。送る側の形を、AD3 の Scope で 5-1 の図3 と見比べる
4. **どうしても通じない** — `flp_an` を外して 16-6 に戻す。半二重とみなされるが、通信はできる

## この題でしていない事

- **リンクが切れたときのやり直し** — 終わったあとは、ケーブルを抜いても終わったまま。やり直すには書き込み直すか、リセットを足す
- **続きの語 (Next Page) と故障の知らせ (Remote Fault)** — 語は 1 つだけ
- **規格のタイマーの全部** — 持っているのは、はじめの 200 ms と「3 回続けて」だけ。合意のあと、相手のリンクが本当に上がったかは見ていない
- **100BASE-TX** — 名乗らない。125 MHz の信号は、この基板と 60 MHz の回路では作れない

## この章のまとめ

16-1 から 16-7 で、リンクパルス・フレームの送信・受信・宛先と CRC・ARP と ping・UDP エコー・オートネゴシエーションを、
抵抗 6 本と 74HC14 と Tang Nano 20K の LUT の 8 % で作った。**どの題も実機ではまだ動かしていない。** 組むときは 16-1 から順に、1 題ずつ LED と端末で確かめながら進める。
送り直しのある通信 (TCP) は、状態が多くて回路だけでは大きくなる。CPU を載せて (11 章・15-11) プログラムで書くのが次の一歩になる。

## シミュレーションでの確かめ (対象外を含む)

Verilator 5.053・Python 3・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack (Apicula 0.37.dev29) で、本文と 9K の小節のファイルを走らせた。
置き場は `sim/07-flp-autoneg-flp-an.v` `sim/07-flp-autoneg-tb.v` `sim/07-flp-autoneg-check.py`、
20K は `sim/07-flp-autoneg-20k.v` `sim/07-flp-autoneg-20k.cst` (PLL は `sim/01-link-pulse-pll60-20k.v`)、9K は `sim/07-flp-autoneg.v` `sim/07-flp-autoneg.cst`。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`flp_an.v`、`-Wall`) | 警告 0 件 | 0 件 (`-Wno-DECLFILENAME`) | 合った |
| 相手も `flp_an` | 両方が終わり、全二重 | A は 209 ms、B は 198 ms で終わり、どちらも全二重・相手の語 `0061` | 合った |
| 相手がリンクパルスだけ | 並列検出で終わり、半二重 | 49 ms で終わり、全二重 0・相手の語 `0000` | 合った |
| 1 か所の間隔 | 62.5 µs | ずれ最大 0.000 µs | 合った |
| バーストの間隔 | 16 ms | 16.000 〜 16.000 ms | 合った |
| クロックのパルス | 1 バーストに 17 発 | 全バーストで 17 発 (読み下しの検査) | 合った |
| 送った語 | `0x0061`、Ack を立てて `0x4061` | `0x0061` × 3、`0x4061` × 10 | 合った |
| 20K の nextpnr の使用量 (`GW2AR-LV18QN88C8/I7`) | IOB 10・LUT4 1,744・ALU 562・DFF 730・BSRAM 1・rPLL 1 / 2 | 同じ | 合った |
| 20K の 60 MHz の最高の周波数 | 119.56 MHz | 119.56 MHz (PASS at 60.00 MHz。2 回走らせて同じ) | 合った |
| 20K の `top.fs` | 7,261,512 バイト | 同じ | 合った |
| 9K の nextpnr の使用量 | IOB 10・LUT4 1,744・ALU 562・DFF 730・BSRAM 1 | 同じ | 合った |
| 9K の 60 MHz の最高の周波数 | 67.52 MHz | 67.52 MHz (PASS at 60.00 MHz。2 回走らせて同じ) | 合った |

確かめていない数: 実物のルータ・PC とネゴシエーションが終わること、`ethtool` の表示、74HC14 を通った FLP のパルスの形、終わるまでの時間 (実機が要る)。
規格の本文との突き合わせもしていない。

## 出典

自作。手順 (3 回続けて受ける・Ack・あと 6〜8 回・並列検出) と、バーストの形・語のビットの並びは次の解説から。

- [UNH-IOL の Clause 28 Auto-Negotiation の解説](https://www.iol.unh.edu/services/testing/ethernet/knowledgebase/Clause_28_Auto-Negotiation.pdf) — FLP バーストの 33 か所・62.5 µs と 125 µs・16 ms、ベースページのビット、手順
- [UNH-IOL の 10BASE-T MAU の試験仕様 (v5.1)](https://www.iol.unh.edu/sites/default/files/testsuites/ethernet/CL14_MAU/MAU_Test_Suite_v5.1.pdf) — リンクパルスが 50〜150 ms 来なければリンク無しとみなす
- [DP83848C のデータシート (Texas Instruments)](https://www.ti.com/lit/ds/symlink/dp83848c.pdf) — FLP のパルスの幅 (100 ns) と、名乗らない相手とは半二重になること
- [Autonegotiation — Wikipedia (英語)](https://en.wikipedia.org/wiki/Autonegotiation) — 全体の説明
- 番外 [5-1](../../05-etc/05-ethernet-10base-t/01-link-pulse.md) — ルータの出す FLP バーストをオシロで見る

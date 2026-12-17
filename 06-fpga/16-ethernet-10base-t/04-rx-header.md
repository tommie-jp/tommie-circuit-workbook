---
book: fpga
chapter: 16
id: 16-4
title: フレームを読み下す — 宛先の MAC と CRC を回路で調べ、ヘッダを USB シリアルに出す
tier: 300
source: 自作
board: PF
device: FPGA
hwtest: 2026-12-17
---

# 16-4 フレームを読み下す — 宛先の MAC と CRC を回路で調べ、ヘッダを USB シリアルに出す

> [!WARNING]
> **この題は実機で組んでいない。** ヘッダを調べる回路は Verilator で、送信の出力を戻して確かめた (UART に出る行を試験台が読み戻す)。
> 合成・配置配線・ビットストリーム作りまで手元の PC で通した。書き込みと、PC の端末に行が出るかの確かめは実行していない。

基板は [16-3](03-rx-manchester.md) のまま使う。回路図と実体配線図は 16-3 の図1・図2 で、この題では載せない (足すのは Verilog だけ)。
オシロと Logic の図も載せない。見る物は PC の端末に出る字で、ボードの USB シリアル (8-26) はヘッダのピンに出ていない。
Tang Nano 9K で組むときは、合成・配置配線の節の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

## ねらい

16-3 でバイトの列が取れた。この題はその列を**フレームとして読む**。

1. **宛先を見る** — 先頭の 6 バイト (宛先 MAC) が自分のアドレスかブロードキャストのときだけ受ける。よその機器宛てのフレームは捨てる
2. **壊れていないかを見る** — 受けたバイトの全部で CRC-32 を計算し、FCS と合うかを調べる
3. **人が読める形にする** — 宛先・送り元・EtherType・長さ・CRC の合否を 1 行の字にして、ボードの USB シリアルから PC へ送る

PC の端末には、フレームを 1 個受けるたびに次のような行が出る。

```text
D=ffffffffffff S=3c7c3f123456 T=0806 L=040 OK
```

5-4 では Pico 2 の CPU が `printf` でした仕事。回路には `printf` が無いので、16 進の字を 1 つずつ作って UART に渡す。

## 受けながら調べる

フレームをメモリにためてから調べるのではなく、**バイトが 1 つ来るたびに少しずつ進める**。

| 調べる物 | バイトが来るたびにする事 | フレームの終わりで見る物 |
| --- | --- | --- |
| 宛先・送り元・EtherType | 先頭の 14 バイトだけ、112 ビットのレジスタに左から詰める | 上の 48 ビットが自分の MAC か、全部 1 か |
| 長さ | 数える | 64 以上か (FCS を含む長さの下限) |
| CRC | 1 バイト分 (8 ビット) 進める | 決まった値 `0xDEBB20E3` になっているか |

### CRC は FCS まで通して計算する

送る側 (16-2) は、データの CRC を反転して FCS として後ろに付けた。受ける側が**データと FCS を続けて**同じ計算に通すと、
フレームの中身が何であっても、正しければ必ず同じ値で終わる。右へずらす形の CRC-32 では `0xDEBB20E3`。

- 受ける側は「FCS がどこから始まるか」を知らなくてよい。終わりまで計算して、値を 1 つ比べるだけ
- 16-2 は 1 ビットずつ計算した。ここは 1 バイトが 1 度に来るので、同じ式を 8 回重ねて 1 クロックで進める (`crc_byte`)

## 16 進の字にして送る

行は 47 字 (改行の 2 字を含む)。16 進の桁は 31 個 (宛先 12・送り元 12・EtherType 4・長さ 3) で、124 ビットのレジスタ `digits` に上から順に入れておく。

- 何字めかを `pos` で数える。`D=` などの名札・空白・`OK`・改行は `pos` で決まる字 (`fixed`)
- 桁の所では `digits` の**一番上の 4 ビット**を字にして送り、`digits` を左へ 4 ビットずらす。次の桁がいつも一番上に来る
- 4 ビットを字にするのは足し算 1 つ。0〜9 は `0x30` を、10〜15 は `0x57` を足す (`a` は `0x61` = 10 + `0x57`)
- UART は 7-1 の `uart_tx` をそのまま使う。60 MHz・115,200 bps では 1 ビットが 521 クロック (115,163 bps、−0.03 %)
- 1 行を送るのに 47 字 × 10 ビット ÷ 115,200 bps = **4.1 ms** かかる。その間に次のフレームが来たら、その 1 個は行にしない (LED は数える)

## Verilog

```verilog
// 受けたフレームの宛先 MAC と CRC を調べ、自分宛てかブロードキャストなら、ヘッダを 1 行の字にして UART で送る。
// 例: D=ffffffffffff S=020000000002 T=0800 L=040 OK  (宛先・送り元・EtherType・FCS を含む長さ (16 進)・CRC の合否)
module eth_hdr #(
    parameter [47:0] MY_MAC = 48'h02_00_00_00_00_02,
    parameter CLK_HZ = 60_000_000,
    parameter BAUD   = 115_200
) (
    input        clk,
    input        rst,
    input        rx_sof,
    input  [7:0] rx_data,
    input        rx_valid,
    input        rx_eof,
    output       txd,       // PC へ (ボードの USB シリアル)
    output reg   good       // 自分宛て (かブロードキャスト) で CRC の合ったフレームを受けたら、1 クロックだけ 1
);
    localparam [31:0] CRC_RESIDUE = 32'hDEBB20E3;   // FCS まで通して計算すると、正しいフレームは必ずこの値で終わる
    localparam [5:0]  LAST_POS    = 6'd46;

    // 1 バイト分 (8 ビット) の CRC-32 を 1 クロックで進める。16-2 の 1 ビットの式を 8 回重ねた物
    function [31:0] crc_byte(input [31:0] c, input [7:0] d);
        integer i;
        reg [31:0] r;
        begin
            r = c;
            for (i = 0; i < 8; i = i + 1)
                r = {1'b0, r[31:1]} ^ ((r[0] ^ d[i]) ? 32'hEDB88320 : 32'h0);
            crc_byte = r;
        end
    endfunction

    function [7:0] hex(input [3:0] n);
        hex = (n < 4'd10) ? (8'h30 + {4'd0, n}) : (8'h57 + {4'd0, n});   // 0-9 と a-f
    endfunction

    reg [10:0]  count;       // 受けたバイトの数 (2047 で止まる)
    reg [111:0] head;        // 先頭の 14 バイト。宛先 6・送り元 6・EtherType 2
    reg [31:0]  crc;
    reg [123:0] digits;      // 送る 31 桁 (宛先 12・送り元 12・EtherType 4・長さ 3)
    reg         crc_ok;
    reg         printing;
    reg [5:0]   pos;         // 行の中の何字めか
    reg [7:0]   ch;
    reg         start;
    wire        busy;

    wire [47:0] dst    = head[111:64];
    wire        for_me = (dst == MY_MAC) || (dst == 48'hFFFF_FFFF_FFFF);
    wire        fcs_ok = (crc == CRC_RESIDUE) && (count >= 11'd64);

    // 行の pos 字めが 16 進の桁なら 1。桁でない所 (名札・空白・合否・改行) を並べて、残りを桁とする
    function is_digit(input [5:0] p);
        case (p)
            6'd0, 6'd1, 6'd14, 6'd15, 6'd16, 6'd29, 6'd30, 6'd31, 6'd36, 6'd37, 6'd38,
            6'd42, 6'd43, 6'd44, 6'd45, 6'd46: is_digit = 1'b0;
            default:                           is_digit = 1'b1;
        endcase
    endfunction

    // 桁でない所の字
    function [7:0] fixed(input [5:0] p, input ok);
        case (p)
            6'd0:    fixed = "D";
            6'd15:   fixed = "S";
            6'd30:   fixed = "T";
            6'd37:   fixed = "L";
            6'd1, 6'd16, 6'd31, 6'd38: fixed = "=";
            6'd43:   fixed = ok ? "O" : "N";
            6'd44:   fixed = ok ? "K" : "G";
            6'd45:   fixed = 8'h0D;
            6'd46:   fixed = 8'h0A;
            default: fixed = " ";
        endcase
    endfunction

    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) uart (.clk(clk), .rst(rst), .data(ch), .start(start), .txd(txd), .busy(busy));

    always @(posedge clk)
        if (rst) begin
            count    <= 11'd0;
            head     <= 112'd0;
            crc      <= 32'hFFFFFFFF;
            digits   <= 124'd0;
            crc_ok   <= 1'b0;
            printing <= 1'b0;
            pos      <= 6'd0;
            ch       <= 8'h00;
            start    <= 1'b0;
            good     <= 1'b0;
        end else begin
            good <= 1'b0;

            // 受ける側: バイトが来るたびに数え、CRC を進め、先頭の 14 バイトを覚える
            if (rx_sof) begin
                count <= 11'd0;
                crc   <= 32'hFFFFFFFF;
            end else if (rx_valid) begin
                crc <= crc_byte(crc, rx_data);
                if (count != 11'd2047) count <= count + 11'd1;
                if (count < 11'd14)    head  <= {head[103:0], rx_data};
            end

            // フレームの終わり: 宛先が合えば、1 行にして送り始める (前の行を送っている最中なら、この 1 個は出さない)
            if (rx_eof && for_me) begin
                good <= fcs_ok;
                if (!printing) begin
                    digits   <= {head, 1'b0, count};
                    crc_ok   <= fcs_ok;
                    printing <= 1'b1;
                    pos      <= 6'd0;
                end
            end

            // 送る側: UART が空いたら次の 1 字を渡す
            if (printing && !busy && !start) begin
                ch    <= is_digit(pos) ? hex(digits[123:120]) : fixed(pos, crc_ok);
                if (is_digit(pos)) digits <= {digits[119:0], 4'd0};   // 桁を 1 つ送るたびに、次の桁を一番上へ
                start <= 1'b1;
                pos   <= pos + 6'd1;
                if (pos == LAST_POS) printing <= 1'b0;
            end else begin
                start <= 1'b0;
            end
        end
endmodule
```

- `head` は左へ 8 ビットずつ詰める。14 バイト入ったところで止まり、上の 48 ビットが宛先になる
- `for_me` は宛先が自分の MAC か、全部 1 (ブロードキャスト) のとき 1。**よその機器宛てのフレームは、ここで捨てる** (行も出さず、`good` も出さない)
- `fcs_ok` は CRC が決まった値で、長さが 64 バイト以上のとき 1
- `good` は「自分宛てで、壊れていない」フレームの印。16-5 で、これを合図に返事を送る
- 桁かどうか (`is_digit`) は、桁でない 16 か所を並べた表にした。はじめは `pos >= 2 && pos <= 13` のような範囲の比較を 4 組並べたが、
  配置配線の LUT4 が 900 から 2,283 (2.5 倍) に増えた。同じ意味でも書き方で回路の大きさが変わる例 (8-8)

最上位 `top_hdr_20k` は 16-3 に `eth_hdr` を足し、`txd` をボードの USB シリアル (69 番ピン。8-26) につなぐ。
ボードの LED (16 番) は `good` のたびに反転する。全文は `sim/04-rx-header-20k.v`、制約は `sim/04-rx-header-20k.cst`。

## シミュレーション

試験台 (`sim/04-rx-header-tb.v`) は、16-2 の送信で 4 個のフレームを作って受信に入れ、**UART に出た字を読み戻して**表示する。

| 何個め | 宛先 | 線の上 | 出るはずの行 |
| --- | --- | --- | --- |
| 1 | `ff:ff:ff:ff:ff:ff` (ブロードキャスト) | そのまま | 出る。`OK` |
| 2 | `02:00:00:00:00:99` (よその機器) | そのまま | **出ない** |
| 3 | `02:00:00:00:00:02` (自分) | そのまま | 出る。`OK` |
| 4 | ブロードキャスト | データの途中の 1 ビットを反転 | 出る。`NG` |

```bash
# WSL2 の bash
verilator --lint-only -Wall --top-module eth_hdr eth_hdr.v uart_tx.v
verilator --binary --timing --top-module tb_hdr tb.v eth_tx.v eth_rx.v eth_hdr.v uart_tx.v
./obj_dir/Vtb_hdr
```

```text
UART: D=ffffffffffff S=020000000002 T=0800 L=040 OK
UART: D=020000000002 S=020000000002 T=0800 L=040 OK
UART: D=ffffffffffff S=020000000002 T=0800 L=040 NG
good が 1 になった回数: 2
```

- 2 個め (よその機器宛て) は行が出ず、`good` も数えない
- 4 個めは 1 ビットを反転しただけで `NG` になる。マンチェスター符号としては正しい (反転したビットも真ん中で変わる) ので、16-3 までは気づけない誤り
- `L=040` は 16 進で 64 バイト (データ 60 + FCS 4)
- `0xDEBB20E3` は、16-2 のフレームと FCS を Python で同じ計算に通して確かめた (回路と別の計算)

## 合成・配置配線

手順は 16-1 と同じ (最上位は `top_hdr_20k`、ファイルに `eth_hdr.v` と 7-1 の `uart_tx.v` を足す)。書き込みは未実行。

```bash
# WSL2 の bash
yosys -p "read_verilog top_hdr_20k.v pll60.v eth_tx.v eth_rx.v eth_hdr.v uart_tx.v; synth_gowin -family gw2a -top top_hdr_20k -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 60
gowin_pack -d GW2A-18C -o top.fs pnr.json
```

| 見る所 | 結果 |
| --- | --- |
| nextpnr の使った量 | IOB 8 / 66・LUT4 900 / 20,736・ALU 196 / 15,552・DFF 477 / 15,552・rPLL 1 / 2 |
| 60 MHz の最高の周波数の見積り | 129.70 MHz (PASS at 60.00 MHz) |
| `top.fs` の大きさ | 4,618,824 バイト |

16-3 から増えたのは LUT4 473・DFF 333。DFF の多くは、先頭の 14 バイト (112 ビット) と桁 (124 ビット) を覚えるレジスタ。

### Tang Nano 9K で組むとき

<details><summary>9K のピンの表・最上位と制約・合成の結果</summary>

9K (8-2) でも基板は 16-3 の 9K の基板 (16-3 の図4・図5) のまま使い、`eth_hdr.v` は 1 行も変えない。違うのはピンの番号だけ。

| 信号 | 20K のピン (ヘッダの番号) | 9K のピン (ヘッダの番号) |
| --- | --- | --- |
| `rxd`・`rx_active` | IO41・IO42 (並び 35・36) | IO49・IO48 (並び 29・30) |
| `tx_p`・`tx_m` | IO71・IO72 (並び 23・24) | IO32・IO31 (並び 27・28) |
| `uart_txd` (ボードの USB シリアル) | 69 | 17 |
| `clk` (ボードの 27 MHz) | 4 | 52 |
| `led_lock_n`・`led_good_n` (ボードの LED) | 15・16 | 10・11 |

9K の最上位は `top_hdr` (置き場は `sim/04-rx-header.v`)、制約は `sim/04-rx-header.cst`。
書き込みは `openFPGALoader -b tangnano9k top.fs`。合成・配置配線は、機種の名前を替えて打つ (16-3 の 9K の小節と同じ)。

| 見る所 | 結果 |
| --- | --- |
| nextpnr の使った量 | IOB 8 / 71・LUT4 900 / 8,640・ALU 196 / 6,480・DFF 477 / 6,480・rPLL 1 / 2 |
| 60 MHz の最高の周波数の見積り | 69.03 MHz (PASS at 60.00 MHz) |

見るべき値は、LED の番号を上の表で読み替える。

</details>

## 動かす

PC とボードを USB-C でつなぎ、8-26 と同じ打ち方で端末を開く (115,200 bps・8N1)。

```bash
# WSL2 の bash
openFPGALoader -b tangnano20k top.fs
python3 -m serial.tools.miniterm /dev/ttyUSB1 115200
```

同じルータにつないだ別の PC から、ブロードキャストが出る事をする。たとえば、いない相手への `ping`。PC は相手の MAC を知らないので、
ARP の問い合わせ (EtherType `0806`、宛先はブロードキャスト) を出す。

```bash
# WSL2 の bash
ping -c 3 192.168.1.250
```

## 見るべき値

計算値と道具の値。実機で測っていない。

| 何を | 値 | 根拠 |
| --- | --- | --- |
| 端末に出る行 (ARP の問い合わせ) | `D=ffffffffffff S=<PC の MAC> T=0806 L=040 OK` | 試験台の行の形。ARP は 42 バイトで、60 バイトに埋めて送られる |
| よその機器宛てのフレーム | 行が出ない | 試験台の 2 個め |
| 壊れたフレーム | `NG` (LED は変わらない) | 試験台の 4 個め |
| 1 行を送る時間 | 4.1 ms | 47 字 × 521 クロック × 10 ビット |
| ボードの LED (16 番) | 自分宛てで壊れていないフレームのたびに反転 | `good` |
| nextpnr の使った量 | LUT4 900・DFF 477 | 配置配線の出力 |

- 自分の送ったフレーム (1 秒ごとの UDP) は、自分には返ってこない。送信と受信は別の対で、ルータは送り元のポートへは送り返さない
- `NG` が続くときは、受信回路 (16-3) の `RXD` の形を見る。`L=` が 64 より小さい行が出るなら、フレームの途中で変わり目を見失っている

## シミュレーションでの確かめ (対象外を含む)

Verilator 5.053・Python 3・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack (Apicula 0.37.dev29) で、本文と 9K の小節のファイルを走らせた。
置き場は `sim/04-rx-header-eth-hdr.v` `sim/04-rx-header-tb.v` (送受信は 16-2・16-3、UART は `07-serial/sim/01-uart-tx.v`)、
20K は `sim/04-rx-header-20k.v` `sim/04-rx-header-20k.cst` (PLL は `sim/01-link-pulse-pll60-20k.v`)、9K は `sim/04-rx-header.v` `sim/04-rx-header.cst`。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`eth_hdr.v` と `uart_tx.v`、`-Wall`) | 警告 0 件 | 0 件 (`-Wno-DECLFILENAME`) | 合った |
| ブロードキャスト・自分宛て | 行が出て `OK` | 2 行とも `OK` | 合った |
| よその機器宛て | 行が出ない | 出ない | 合った |
| 1 ビットを反転 | `NG` | `NG` | 合った |
| `good` の回数 | 2 | 2 | 合った |
| 行の形 | `D=… S=… T=0800 L=040` | 同じ | 合った |
| CRC の決まった値 | `0xDEBB20E3` | Python で 16-2 のフレームと FCS を通して `DEBB20E3` | 合った |
| 20K の nextpnr の使用量 (`GW2AR-LV18QN88C8/I7`) | IOB 8・LUT4 900・ALU 196・DFF 477・rPLL 1 / 2 | 同じ | 合った |
| 20K の 60 MHz の最高の周波数 | 129.70 MHz | 129.70 MHz (PASS at 60.00 MHz) | 合った |
| 20K の `top.fs` | 4,618,824 バイト | 同じ | 合った |
| 範囲の比較で書いた版の LUT4 (20K) | 2,283 (表にした版は 900) | 2,283 / 20,736 (11 %)。表にした版は 900 | 合った |
| 9K の nextpnr の使用量 | IOB 8・LUT4 900・ALU 196・DFF 477 | 同じ | 合った |
| 9K の 60 MHz の最高の周波数 | 69.03 MHz | 69.03 MHz (PASS at 60.00 MHz) | 合った |
| 範囲の比較で書いた版の LUT4 (9K) | 2,283 | 2,283 / 8,640 (26 %) | 合った |

確かめていない数: PC の端末に出る行、実物の LAN のフレームを読めること (実機が要る)。

## 出典

自作。UART は [7-1](../07-serial/01-uart-tx.md) の `uart_tx`、ボードの USB シリアルは [8-26](../08-fpga-board/26-usb-uart.md)。

参考: [Ethernet frame — Wikipedia (英語)](https://en.wikipedia.org/wiki/Ethernet_frame) (宛先・送り元・EtherType の並びと FCS)、
[Cyclic redundancy check — Wikipedia (英語)](https://en.wikipedia.org/wiki/Cyclic_redundancy_check) (CRC-32 の多項式と、右へずらす形の `0xEDB88320`)

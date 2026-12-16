---
book: fpga
chapter: 16
id: 16-5
title: ARP と ping に答える — 状態機械だけで IP アドレスを持たせる
tier: 300
source: 自作
board: PF
device: FPGA
hwtest: 2026-12-17
---

# 16-5 ARP と ping に答える — 状態機械だけで IP アドレスを持たせる

> [!WARNING]
> **この題は、外の回路を実機で組んでいない。** 返事を作る回路は Verilator で動かした。PC の役の送信が ARP の問い合わせと ping を送り、
> 返ってきたフレームを Python で読み下して、一から組み立てた返事・FCS・検査和と突き合わせた (全部一致)。
> 合成・配置配線・ビットストリーム作りまで手元の PC で通した。
> FPGA の中の動きは、Tang Nano 20K で確かめた (2026-12-17、下の「実機での結果」)。PC の `ping` が通るかは確かめていない。

基板は [16-3](03-rx-manchester.md) のまま使う。回路図と実体配線図は 16-3 の図1・図2 で、この題では載せない (足すのは Verilog だけ)。
オシロと Logic の図も載せない。見る物は PC の `ping` の結果で、線の上の時刻は下の表に数で書いた。
Tang Nano 9K で組むときは、合成・配置配線の節の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

## ねらい

PC から `ping 192.168.1.251` と打って、**返事が返る**ようにする。CPU もプログラムも無い。フレームを受けて、決まった所を書き換えて送り返す回路だけで足りる。

`ping` が通るまでに、PC は 2 つの事をする。回路はその両方に答える。

1. **ARP の問い合わせ** — 「192.168.1.251 を持っているのは誰?」と全員に尋ねる (ブロードキャスト)。回路は「それは `02:00:00:00:00:02`」と答える
2. **ICMP のエコー要求** — 答えで分かった MAC に宛てて、データを付けて送る。回路は同じデータを付けて送り返す (エコー応答)

「IP アドレスを持つ」とは、この 2 つに答える事だと分かる。5-5 では Pico 2 の C のプログラムがした仕事。

## 返事は、来たフレームの書き換えで作れる

どちらの返事も、来たフレームとほとんど同じ中身をしている。**来たフレームをメモリに覚え、送るときに決まった所だけ差し替える。**
表の「番号」はフレームの頭 (宛先 MAC) からのバイトの番号。

ARP (42 バイト。60 バイトまで 0 で埋める):

| 番号 | 中身 | 返事では |
| --- | --- | --- |
| 0〜5 | 宛先 MAC | 来たフレームの 6〜11 (相手の MAC) |
| 6〜11 | 送り元 MAC | 自分の MAC |
| 12〜19 | EtherType (`0806`)・種類と長さ | そのまま |
| 20〜21 | 問い合わせ (`0001`) | 応答 (`0002`) |
| 22〜31 | 送る側の MAC と IP | 自分の MAC と IP (**これが答え**) |
| 32〜41 | 尋ねる相手の MAC と IP | 来たフレームの 22〜31 (相手の MAC と IP) |

ping (エコー要求。長さは来たとおり):

| 番号 | 中身 | 返事では |
| --- | --- | --- |
| 0〜11 | 宛先 MAC・送り元 MAC | ARP と同じ入れ替え |
| 12〜25 | EtherType (`0800`)・IP ヘッダの前半 (検査和まで) | そのまま |
| 26〜29 | IP の送り元 | 来たフレームの 30〜33 |
| 30〜33 | IP の宛先 | 来たフレームの 26〜29 |
| 34 | ICMP の種類 (8 = 要求) | 0 = 応答 |
| 36〜37 | ICMP の検査和 | 来た値 + `0x0800` |
| 38〜 | 識別子・番号・データ | そのまま |

### 検査和を計算し直さなくてよいわけ

IP と ICMP の検査和は「16 ビットずつ足した和の、ビットを反転した物」。足し算は順番を変えても答えが同じなので、次の事が言える。

- **IP ヘッダの検査和は変えなくてよい。** 送り元と宛先を入れ替えただけで、足す数の集まりは同じ
- **ICMP の検査和は `0x0800` を足すだけでよい。** 種類を 8 から 0 に変えると、足す数が 1 つだけ `0x0800` 減る。
  和が `0x0800` 減れば、その反転は `0x0800` 増える。16 ビットからあふれた 1 は、下に足し戻す (1 の補数の足し算の決まり)

だから、長いデータを足し直す回路は要らない。16 ビットの足し算が 1 つだけ。

## 受けながら見分ける

返事をするのは次のときだけ。16-4 と同じく、バイトが来るたびに 1 つずつ比べて、合わなければ旗を下ろす。

| 見る所 | ARP の問い合わせ | ping |
| --- | --- | --- |
| 宛先 MAC (0〜5) | 自分かブロードキャスト | 同じ |
| EtherType (12〜13) | `0806` | `0800` |
| 種類 | 20〜21 が `0001` (問い合わせ) | 14 が `45` (IPv4、ヘッダ 20 バイト)、23 が `01` (ICMP)、34 が `08` (要求) |
| 自分の IP か | 38〜41 | 30〜33 |
| 壊れていないか | CRC (16-4) | 同じ |

フレームの終わりで旗が残っていて CRC が合えば、10 µs (マイクロ秒) 待ってから送り始める (フレームとフレームの間は 9.6 µs 以上あける決まり)。

## Verilog

`eth_reply.v`。受けたフレームを 2,048 バイトのメモリ (ブロック RAM。8-11) に書き、16-2 の `eth_tx` が `rd_idx` で求めるバイトを `rd_data` で返す。

```verilog
// ARP の問い合わせと ping (ICMP のエコー要求) に答える。受けたフレームをメモリに覚え、決まった所だけ書き換えて送り返す。
//   ARP  : 「192.168.1.251 は誰?」 → 「それは 02:00:00:00:00:02」 (60 バイト)
//   ping : エコー要求 (type 8) → エコー応答 (type 0)。宛先と送り元を入れ替え、検査和に 0x0800 を足す
// 送信は 16-2 の eth_tx。eth_tx が出す rd_idx (次に要るバイトの番号) に、ここが rd_data で答える
module eth_reply #(
    parameter [47:0] MY_MAC = 48'h02_00_00_00_00_02,
    parameter [31:0] MY_IP  = {8'd192, 8'd168, 8'd1, 8'd251},
    parameter [9:0]  GAP_CLK = 10'd600    // 受け終わってから送り始めるまで。10 µs (フレームの間は 9.6 µs 以上あける)
) (
    input             clk,
    input             rst,
    input             rx_sof,
    input      [7:0]  rx_data,
    input             rx_valid,
    input             rx_eof,
    output reg        tx_start,
    output reg [10:0] tx_len,
    input      [10:0] rd_idx,
    output     [7:0]  rd_data,
    input             tx_busy,
    output reg        replied     // 返事を送り始めたら 1 クロックだけ 1
);
    localparam [31:0] CRC_RESIDUE = 32'hDEBB20E3;       // 16-4
    localparam S_LISTEN = 2'd0, S_GAP = 2'd1, S_SEND = 2'd2;
    localparam K_ARP = 1'b0, K_PING = 1'b1;

    function [31:0] crc_byte(input [31:0] c, input [7:0] d);     // 16-4 と同じ
        integer i;
        reg [31:0] r;
        begin
            r = c;
            for (i = 0; i < 8; i = i + 1)
                r = {1'b0, r[31:1]} ^ ((r[0] ^ d[i]) ? 32'hEDB88320 : 32'h0);
            crc_byte = r;
        end
    endfunction

    function [7:0] mac_byte(input [2:0] i);       // MY_MAC の i バイトめ (0 が先頭)
        case (i)
            3'd0:    mac_byte = MY_MAC[47:40];
            3'd1:    mac_byte = MY_MAC[39:32];
            3'd2:    mac_byte = MY_MAC[31:24];
            3'd3:    mac_byte = MY_MAC[23:16];
            3'd4:    mac_byte = MY_MAC[15:8];
            default: mac_byte = MY_MAC[7:0];
        endcase
    endfunction

    function [7:0] ip_byte(input [1:0] i);        // MY_IP の i バイトめ
        case (i)
            2'd0:    ip_byte = MY_IP[31:24];
            2'd1:    ip_byte = MY_IP[23:16];
            2'd2:    ip_byte = MY_IP[15:8];
            default: ip_byte = MY_IP[7:0];
        endcase
    endfunction

    reg [7:0]  mem [0:2047];     // 受けたフレーム (宛先 MAC から FCS まで)
    reg [1:0]  state;
    reg [10:0] count;            // 受けたバイトの数
    reg [31:0] crc;
    reg        mine;             // ここまで、宛先 MAC が自分の MAC と同じ
    reg        bcast;            // ここまで、宛先 MAC が全部 1 (ブロードキャスト)
    reg        sending;          // eth_tx が送り始めたのを見た
    reg        arp_ok;           // ここまで、自分の IP を尋ねる ARP の問い合わせの形
    reg        ping_ok;          // ここまで、自分宛てのエコー要求の形
    reg        kind;
    reg [15:0] cksum;            // ICMP の検査和 (受けた値)
    reg [9:0]  gap;

    wire [16:0] cksum_add = {1'b0, cksum} + 17'h0800;
    wire [15:0] cksum_new = cksum_add[15:0] + {15'd0, cksum_add[16]};    // あふれた 1 を下に足し戻す

    // 受ける側: バイトの番号ごとに、決まった値と比べる
    always @(posedge clk)
        if (rst) begin
            state    <= S_LISTEN;
            count    <= 11'd0;
            crc      <= 32'hFFFFFFFF;
            mine     <= 1'b0;
            bcast    <= 1'b0;
            sending  <= 1'b0;
            arp_ok   <= 1'b0;
            ping_ok  <= 1'b0;
            kind     <= K_ARP;
            cksum    <= 16'd0;
            gap      <= 10'd0;
            tx_start <= 1'b0;
            tx_len   <= 11'd60;
            replied  <= 1'b0;
        end else begin
            tx_start <= 1'b0;
            replied  <= 1'b0;
            case (state)
                S_LISTEN: begin
                    if (rx_sof) begin
                        count   <= 11'd0;
                        crc     <= 32'hFFFFFFFF;
                        mine    <= 1'b1;
                        bcast   <= 1'b1;
                        arp_ok  <= 1'b1;
                        ping_ok <= 1'b1;
                    end else if (rx_valid) begin
                        mem[count] <= rx_data;
                        crc <= crc_byte(crc, rx_data);
                        if (count != 11'd2047) count <= count + 11'd1;
                        if (count < 11'd6) begin                                // 宛先 MAC
                            if (rx_data != mac_byte(count[2:0])) mine  <= 1'b0;
                            if (rx_data != 8'hFF)                bcast <= 1'b0;
                        end
                        case (count)
                            11'd12: begin if (rx_data != 8'h08) begin arp_ok <= 1'b0; ping_ok <= 1'b0; end end
                            11'd13: begin if (rx_data != 8'h06) arp_ok <= 1'b0; if (rx_data != 8'h00) ping_ok <= 1'b0; end
                            11'd14: if (rx_data != 8'h45) ping_ok <= 1'b0;      // IPv4、ヘッダは 20 バイト
                            11'd20: if (rx_data != 8'h00) arp_ok  <= 1'b0;      // ARP の問い合わせ (0x0001)
                            11'd21: if (rx_data != 8'h01) arp_ok  <= 1'b0;
                            11'd23: if (rx_data != 8'h01) ping_ok <= 1'b0;      // ICMP
                            11'd30, 11'd31, 11'd32, 11'd33:                     // IP の宛先
                                if (rx_data != ip_byte(count[1:0] - 2'd2)) ping_ok <= 1'b0;
                            11'd34: if (rx_data != 8'h08) ping_ok <= 1'b0;      // エコー要求
                            11'd36: cksum[15:8] <= rx_data;
                            11'd37: cksum[7:0]  <= rx_data;
                            11'd38, 11'd39, 11'd40, 11'd41:                     // ARP が尋ねている IP
                                if (rx_data != ip_byte(count[1:0] - 2'd2)) arp_ok <= 1'b0;
                            default: ;
                        endcase
                    end else if (rx_eof) begin
                        if ((mine || bcast) && crc == CRC_RESIDUE && count >= 11'd64 && (arp_ok || ping_ok)) begin
                            kind   <= arp_ok ? K_ARP : K_PING;
                            tx_len <= arp_ok ? 11'd60 : count - 11'd4;          // ping は来た長さのまま (FCS を除く)
                            gap    <= 10'd0;
                            state  <= S_GAP;
                        end
                    end
                end
                S_GAP: begin
                    gap <= gap + 10'd1;
                    if (gap == GAP_CLK) begin
                        tx_start <= 1'b1;
                        replied  <= 1'b1;
                        sending  <= 1'b0;
                        state    <= S_SEND;
                    end
                end
                default: begin                                                  // S_SEND: 送り終わるまで、次を受けない
                    if (tx_busy) sending <= 1'b1;
                    else if (sending) state <= S_LISTEN;
                end
            endcase
        end

    // 送る側: rd_idx のバイトを、メモリのどこから読むか (use_mem = 1)、決まった値にするか (use_mem = 0) を決める
    reg [10:0] addr;
    reg        use_mem;
    reg [7:0]  fixed;
    always @(*) begin
        addr    = rd_idx;
        use_mem = 1'b1;
        fixed   = 8'h00;
        if (rd_idx < 11'd6) begin
            addr = rd_idx + 11'd6;                                  // 宛先 MAC ← 相手の送り元 MAC
        end else if (rd_idx < 11'd12) begin
            use_mem = 1'b0;
            fixed   = mac_byte(rd_idx[2:0] - 3'd6);                 // 送り元 MAC ← 自分
        end else if (kind == K_ARP) begin
            if (rd_idx == 11'd21) begin
                use_mem = 1'b0; fixed = 8'h02;                      // 応答 (0x0002)
            end else if (rd_idx >= 11'd22 && rd_idx < 11'd28) begin
                use_mem = 1'b0; fixed = mac_byte(rd_idx[2:0] - 3'd6);   // 答えの MAC ← 自分
            end else if (rd_idx >= 11'd28 && rd_idx < 11'd32) begin
                use_mem = 1'b0; fixed = ip_byte(rd_idx[1:0]);       // 答えの IP ← 自分
            end else if (rd_idx >= 11'd32 && rd_idx < 11'd42) begin
                addr = rd_idx - 11'd10;                             // 尋ねた相手の MAC と IP
            end else if (rd_idx >= 11'd42) begin
                use_mem = 1'b0;                                     // 60 バイトまで 0 で埋める
            end
        end else begin
            if (rd_idx >= 11'd26 && rd_idx < 11'd30)      addr = rd_idx + 11'd4;    // IP の送り元 ← 来た宛先
            else if (rd_idx >= 11'd30 && rd_idx < 11'd34) addr = rd_idx - 11'd4;    // IP の宛先 ← 来た送り元
            else if (rd_idx == 11'd34) begin use_mem = 1'b0; fixed = 8'h00; end     // エコー応答
            else if (rd_idx == 11'd36) begin use_mem = 1'b0; fixed = cksum_new[15:8]; end
            else if (rd_idx == 11'd37) begin use_mem = 1'b0; fixed = cksum_new[7:0]; end
        end
    end

    // メモリは番地を出した次のクロックで読める (ブロック RAM)。決まった値も同じだけ遅らせる
    reg [7:0] mem_q;
    reg       use_mem_q;
    reg [7:0] fixed_q;
    always @(posedge clk) begin
        mem_q     <= mem[addr];
        use_mem_q <= use_mem;
        fixed_q   <= fixed;
    end
    assign rd_data = use_mem_q ? mem_q : fixed_q;
endmodule
```

- 前半が受ける側。`arp_ok` と `ping_ok` はフレームの頭で 1 にし、合わないバイトが来たら 0 にする。最後まで残った方が返事の種類になる
- 後半が送る側。`rd_idx` ごとに「メモリのどこを読むか」(`addr`) か「決まった値」(`fixed`) かを選ぶ。**上の 2 つの表を、そのまま `if` に書いた物**
- メモリは番地を出した次のクロックで読める。`eth_tx` が 1 バイトを取り込むのは 48 クロックに 1 回なので、この 1 クロックの遅れは効かない (16-2 で `rd_idx` を早めに出す形にしたのは、このため)
- 状態は 3 つ。聞く (`S_LISTEN`)・間をあける (`S_GAP`)・送る (`S_SEND`)。送っている間は次のフレームをメモリに書かない (返事の中身を壊さないため)
- 自分の MAC と IP は `parameter`。IP アドレスはルータの LAN に合わせて書き換える

最上位 `top_reply_20k` は、受信 (16-3)・ヘッダの表示 (16-4)・この回路・送信 (16-2) をつなぐだけ。16-2 から続けてきた「1 秒ごとの UDP」は外した
(リンクパルスは `eth_tx` が出し続ける)。`tx_busy` を IO42 (ヘッダの並び 36) に出す。16-3・16-4 で `rx_active` を出していたピンで、
この題では `rx_active` を外に出さないので、測る線をこちらに替えた。全文は `sim/05-arp-ping-20k.v`、制約は `sim/05-arp-ping-20k.cst`。

## シミュレーション

試験台 (`sim/05-arp-ping-tb.v`) には `eth_tx` を 2 つ置く。1 つは**PC の役**で、フレームを送る。もう 1 つは回路の送信。

| 何個め | PC が送る物 | 回路の返事 |
| --- | --- | --- |
| 1 | よその IP (192.168.1.1) を尋ねる ARP | 無し |
| 2 | 192.168.1.251 を尋ねる ARP | ARP の応答 (60 バイト) |
| 3 | ping (エコー要求。データ 32 バイト、全部で 74 バイト) | エコー応答 (74 バイト) |

PC が送るフレームと、返ってくるはずのフレームは `sim/05-arp-ping-frames.py` が作る。**返事の期待値は、回路のやり方 (書き換え) をなぞらず、
一から組み立てる** (検査和も全部を足し直す)。回路の「`0x0800` を足すだけ」が正しければ、2 つは 1 バイトも違わないはず。

```bash
# WSL2 の bash
python3 -I 05-arp-ping-frames.py gen .
verilator --binary --timing --top-module tb_reply tb.v eth_tx.v eth_rx.v eth_reply.v
./obj_dir/Vtb_reply
python3 -I 05-arp-ping-frames.py check dump.txt arp ping
```

```text
返事を送り始めた: PC のフレームの終わりから 603 クロック、長さ 60 バイト
返事を送り終えた: 19554 クロックめ
返事を送り始めた: PC のフレームの終わりから 603 クロック、長さ 74 バイト
返事を送り終えた: 32898 クロックめ
返事の数: 2
合った  返ってきたフレームの数: 2 (期待 2)
--- arp の返事
合った  プリアンブルと SFD: 55555555555555d5
合った  中身 60 バイト (一から組み立てた返事と): 0200000000100200…
合った  FCS (zlib.crc32 と): dc76a636
--- ping の返事
合った  プリアンブルと SFD: 55555555555555d5
合った  中身 74 バイト (一から組み立てた返事と): 0200000000100200…
合った  FCS (zlib.crc32 と): 74f95e78
合った  IP ヘッダの検査和 (足し直すと 0): 0
合った  ICMP の検査和 (足し直すと 0): 0
```

よその IP を尋ねる ARP には答えず、返事は 2 個。どちらも 1 バイトも違わなかった。

### 線の上の時刻 (ping の 1 往復)

| 出来事 | 長さ | 根拠 |
| --- | --- | --- |
| PC のエコー要求 (プリアンブル 8 + 74 + FCS 4 バイト) | 68.8 µs + TP_IDL 0.3 µs | 86 バイト × 0.8 µs |
| 間 | 10.05 µs | 試験台の 603 クロック |
| 回路のエコー応答 | 69.1 µs | 要求と同じ長さ |
| 要求の頭から応答の終わりまで | 148 µs ほど | 上の和 |

AD3 の Logic で見るなら、DIO0 を `RXD` (16-3 の図2 の紫の丸)、DIO1 を IO42 (`tx_busy`) に当て、DIO1 の立ち上がりでトリガをかける。
`RXD` が黙ってから `tx_busy` が上がるまでが「間」。

## 合成・配置配線

手順は 16-4 と同じ (最上位は `top_reply_20k`、ファイルに `eth_reply.v` を足す)。この最上位のままの書き込みは未実行。

| 見る所 | 結果 |
| --- | --- |
| nextpnr の使った量 | IOB 8 / 66・LUT4 1,281 / 20,736・ALU 364 / 15,552・DFF 572 / 15,552・**BSRAM 1 / 46**・rPLL 1 / 2 |
| 60 MHz の最高の周波数の見積り | 126.23 MHz (PASS at 60.00 MHz) |
| `top.fs` の大きさ | 7,261,512 バイト |

2,048 バイトのメモリはブロック RAM 1 個になった。LUT は 20K の 6 % ほど。

### Tang Nano 9K で組むとき

<details><summary>9K のピンの表・最上位と制約・合成の結果</summary>

9K (8-2) でも基板は 16-3 の 9K の基板 (16-3 の図4・図5) のまま使い、`eth_reply.v` は 1 行も変えない。違うのはピンの番号だけ。

| 信号 | 20K のピン (ヘッダの番号) | 9K のピン (ヘッダの番号) |
| --- | --- | --- |
| `rxd` | IO41 (並び 35) | IO49 (並び 29) |
| `tx_busy` | IO42 (並び 36) | IO48 (並び 30) |
| `tx_p`・`tx_m` | IO71・IO72 (並び 23・24) | IO32・IO31 (並び 27・28) |
| `uart_txd` (ボードの USB シリアル) | 69 | 17 |
| `clk` (ボードの 27 MHz) | 4 | 52 |
| `led_lock_n`・`led_reply_n` (ボードの LED) | 15・16 | 10・11 |

9K の最上位は `top_reply` (置き場は `sim/05-arp-ping.v`)、制約は `sim/05-arp-ping.cst`。合成・配置配線は、機種の名前を替えて打つ (16-3 の 9K の小節と同じ)。
**nextpnr には `--seed 19` を足す。** 9K では 60 MHz に余裕が無く、付けないと 59.00 MHz で FAIL になる。

| 見る所 | 結果 |
| --- | --- |
| nextpnr の使った量 | IOB 8 / 71・LUT4 1,281 / 8,640・ALU 364 / 6,480・DFF 572 / 6,480・**BSRAM 1 / 26**・rPLL 1 / 2 |
| 60 MHz の最高の周波数の見積り | 69.27 MHz (`--seed 19`、PASS at 60.00 MHz) |

`--seed` を 1〜24 まで振ると 59.24〜69.27 MHz で、21 回が PASS、3 回が FAIL だった。Verilog を書き換えたら、種も選び直す。

LUT は 9K の 15 % ほど。見るべき値は、ピンと LED の番号を上の表で読み替える。

</details>

## 動かす

PC を同じルータにつなぎ、`ping` を打つ。IP アドレスは `MY_IP` に合わせる。

```bash
# Linux の PC の bash (WSL2 は既定の NAT で LAN に直に出ないため)
ping -c 4 192.168.1.251
ip neigh show 192.168.1.251
```

## 見るべき値

計算値と道具の値。実機で測っていない。

| 何を | 値 | 根拠 |
| --- | --- | --- |
| `ping` の結果 | 4 個送って 4 個返る。時間は 1 ms より短い見込み | 線の上は 148 µs。残りは PC とルータの中の時間 |
| `ip neigh` の表 | `192.168.1.251 … lladdr 02:00:00:00:00:02` | ARP の応答 |
| 16-4 の端末の行 | `T=0806` (ARP) が 1 行、続いて `T=0800` (ping) が 1 秒ごと | `eth_hdr` |
| ボードの LED (16 番) | 返事を送るたびに反転 | `replied` |
| 受け終わりから送り始めまで | 10.05 µs (9.6 µs 以上) | 試験台の 603 クロック |
| nextpnr の使った量 | LUT4 1,281・DFF 572・BSRAM 1 | 配置配線の出力 |

## 返らないとき

1. **16-4 の端末に行が出るか** — `T=0806` の行が出なければ、ARP の問い合わせが届いていない (16-3・16-4 に戻る)
2. **`T=0806` は出るが LED が変わらない** — 尋ねられている IP が `MY_IP` と違う。PC とルータの LAN の範囲 (192.168.1.x か 192.168.0.x か) を見る
3. **LED は変わるが `ip neigh` に MAC が出ない** — 返事が PC に届いていない。送信 (16-2) の「届かないとき」と同じ手順で見る
4. **ARP は通るが `ping` が返らない** — `ping -s 1472` のような大きなデータや、IP のオプション付きは見分けの表から外れる。まず既定の大きさで試す
5. **ときどき返らない** — 回路は相手が送っている最中でも送る (衝突を見ていない)。ルータは半二重とみなしているので、重なったフレームは落ちる (16-7)

## シミュレーションでの確かめ (対象外を含む)

Verilator 5.053・Python 3 (`zlib`)・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack (Apicula 0.37.dev29) で、本文と 9K の小節のファイルを走らせた。
置き場は `sim/05-arp-ping-eth-reply.v` `sim/05-arp-ping-tb.v` `sim/05-arp-ping-frames.py`、
20K は `sim/05-arp-ping-20k.v` `sim/05-arp-ping-20k.cst` (PLL は `sim/01-link-pulse-pll60-20k.v`)、9K は `sim/05-arp-ping.v` `sim/05-arp-ping.cst`。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`eth_reply.v`、`-Wall`) | 警告 0 件 | 0 件 (`-Wno-DECLFILENAME`) | 合った |
| よその IP を尋ねる ARP | 答えない | 返事の数 2 (3 個送って) | 合った |
| ARP の応答 | 一から組み立てた 60 バイトと同じ | 同じ。FCS `dc76a636` も `zlib.crc32` と一致 | 合った |
| エコー応答 | 一から組み立てた 74 バイトと同じ | 同じ。FCS `74f95e78` も一致 | 合った |
| IP・ICMP の検査和 | 足し直すと 0 | どちらも 0 | 合った |
| 受け終わりから送り始めまで | 10.05 µs | 603 クロック | 合った |
| 20K の nextpnr の使用量 (`GW2AR-LV18QN88C8/I7`) | IOB 8・LUT4 1,281・ALU 364・DFF 572・BSRAM 1・rPLL 1 / 2 | 同じ | 合った |
| 20K の 60 MHz の最高の周波数 | 126.23 MHz | 126.23 MHz (PASS at 60.00 MHz) | 合った |
| 20K の `top.fs` | 7,261,512 バイト | 同じ | 合った |
| 9K の nextpnr の使用量 | IOB 8・LUT4 1,281・ALU 364・DFF 572・BSRAM 1 | 同じ | 合った |
| 9K の 60 MHz の最高の周波数 | 69.27 MHz (`--seed 19`) | 同じ (PASS at 60.00 MHz)。`--seed` 指定なしは 59.00 MHz (FAIL) | 合った |

確かめていない数: PC の `ping` が通ること、`ping` の時間、ルータを通ったときの振る舞い (実機が要る)。
試験のフレームは Python で作った物で、実物の PC が出す ARP・ICMP の細かい違い (IP のオプション、VLAN の札) は試していない。

## 実機での結果

2026-12-17 に、Tang Nano 20K で自動の実機テスト ([`tests/fpga-hw/`](../../tests/fpga-hw/README.md)、`npm run fpga:hw -- 16-5`) を走らせた。
外の回路はつないでいない。PC で作った `RXD` の波形を FPGA の中で 60 MHz で流し、TX+・TX− を 16,384 クロック記録して、PC で読み下した。

| 入れた物 | 実機の返事 | 受け終わりから返事まで |
| --- | --- | --- |
| FCS の壊れた `ping` のあとに、検査和があふれる `ping` | 2 個めにだけ、正しいエコー応答 | 602 クロック (10.03 µs) |
| よその IP の ARP のあとに、自分の IP の ARP | 2 個めにだけ、正しい ARP の応答 | 602 クロック |
| よその MAC 宛ての `ping` のあとに、上のシミュレーションと同じ `ping` | 2 個めにだけ、正しいエコー応答 | 602 クロック |
| 上のシミュレーションと同じ `ping`、相手のクロックが 1 % 速い | 正しいエコー応答 | 602 クロック |
| 同じ `ping`、相手のクロックが 1 % 遅い | 正しいエコー応答 | 603 クロック |

- 返事は FCS まで、Python で一から組み立てた物と 1 バイトも違わない。TX+・TX−・`tx_busy` のピン (71・72・42) を FPGA の中へ読み戻した 0 と 1 も、シミュレーションと同じだった
- 「検査和があふれる `ping`」は、`0x0800` を足すと 16 ビットを超える物。**あふれた 1 を足し戻さない回路は、上のシミュレーションの `ping` では合格してしまう。** この `ping` を足して、初めて不合格になった

### 別の水晶で動く相手から送り続ける

上の試験は、相手の波形も回路と同じ 60 MHz で流した。本物の PC やルータは別の水晶で動くので、`RXD` は回路のクロックと関係のない時刻に変わる。
そこで、ボードのクロック生成 IC の MS5351 ([15-9](../15-tang-nano/09-ms5351-clock.md)) で動く「相手の役」を FPGA の中に作り、160 µs ごとに `ping` を送り続けた
(`npm run fpga:hw -- 16-5-clk`、2026-12-17)。4 回に 1 回は FCS の壊れた `ping` で、これには答えないのが正しい。返事は全部のクロックを期待値と比べて数えた。
右の列は、**`rxd` を `sync` の FF で受けず、そのまま使うように壊した受信回路**の結果で、数は回すたびに少し変わる。

| 相手のクロック | 送った正しい `ping` (20 秒) | 本文の回路で、返事の抜けと間違い | 壊した受信回路で、来なかった返事 |
| --- | --- | --- | --- |
| 60 MHz | 93,750 個 | 0 | 14,632 個 (16 %) |
| 100 ppm 遅い | 93,740 個 | 0 | 47,022 個 (50 %) |
| 100 ppm 速い | 93,759 個 | 0 | 44,412 個 (47 %) |
| 1 % 遅い | 92,813 個 | 0 | 全部 (正しい返事は 0 個) |
| 1 % 速い | 94,687 個 | 0 | 全部 (正しい返事は 0 個) |

- 受け終わりから返事までは 599〜603 クロックで、位相によって動いた。どれも 9.6 µs (576 クロック) より長い
- 「60 MHz」と頼んでも、2 つの水晶は 5 ppm (毎秒 300 クロック) ずれていた。頼んだ周波数を変えなくても、位相は動き続ける
- **壊した受信回路は、シミュレーションでは 1 個も落とさず、上の「同じ 60 MHz の相手」の実機テストでも合格した。** 落ちたのは、別の水晶の相手を流したときだけ。
  `rxd` を直に使うと、`gap` と `shift` のたくさんの FF が少しずつ違う時刻の値を取り込み、ある FF は「変わった」、別の FF は「まだ」と見る。`sync` の FF を通すのはこのため (9-6)

- **見ていない物:** `rxd` のピン (41) と 74HC14、ピンの電圧、線路とルータ。相手の役も FPGA の中にあるので、線路で波形が崩れたときの、変わり目のずれ (ジッタ) は試していない。
  試験の種類ごとの違いは [8-4 のおまけ](../08-fpga-board/04-test-levels/README.md)

## 出典

自作。

参考: [RFC 826 (An Ethernet Address Resolution Protocol)](https://www.rfc-editor.org/rfc/rfc826) (ARP のフレームの並びと、問い合わせへの答え方)、
[RFC 792 (Internet Control Message Protocol)](https://www.rfc-editor.org/rfc/rfc792) (エコー要求と応答。種類 8 と 0、検査和)、
[RFC 1624 (Computation of the Internet Checksum via Incremental Update)](https://www.rfc-editor.org/rfc/rfc1624) (検査和を足し直さずに直す計算)、
[OpenCores の cheap_ethernet](https://opencores.org/projects/cheap_ethernet) (FPGA のピンから ARP・ICMP・UDP に答える先行例)

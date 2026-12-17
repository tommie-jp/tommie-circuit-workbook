---
book: fpga
chapter: 16
id: 16-2
title: フレームを 1 個送る — マンチェスターと CRC-32 を回路で作り、FCS をシミュレーションで確かめる
tier: 300
source: 自作。フレームの中身は番外 5-2 と同じ形
board: PF
device: FPGA
hwtest: 2026-12-17
---

# 16-2 フレームを 1 個送る — マンチェスターと CRC-32 を回路で作り、FCS をシミュレーションで確かめる

> [!WARNING]
> **この題は実機で組んでいない。** 送信の回路は Verilator で動かし、出てきた TX+・TX− の列を Python で読み下して、CRC を別の計算 (zlib) と突き合わせた。
> 合成・配置配線・ビットストリーム作りまで手元の PC で通した。書き込みと、PC に UDP が届くかの確かめ、AD3 での測定は実行していない。

基板は [16-1](01-link-pulse.md) のまま使う。回路図と実体配線図は 16-1 の図1・図2 で、この題では載せない (足すのは Verilog だけ)。
オシロの図も載せない。見る物が 0 と 1 の並びなので、Logic の画面にした (線路の波形は 16-1 の図5 と番外 5-2 の図6)。
Tang Nano 9K で組むときは、合成・配置配線の節の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

## ねらい

16-1 のリンクパルスに、**フレーム**を足す。1 秒ごとに UDP のブロードキャストを 1 個送り、同じルータにつないだ PC で受ける。
5-2 では Pico 2 の CPU がフレームを 4 倍の長さのシンボルの列に直して PIO に渡した。ここでは CPU が無いので、3 つの仕事を回路でする。

1. **順番に送る** — プリアンブル・SFD・データ・FCS・終わりの印を、状態機械で順に出す
2. **マンチェスター符号にする** — 1 ビットを 2 つのシンボルにする。XOR が 1 つ
3. **CRC-32 を計算する** — データを送りながら 1 ビットずつ計算し、最後の 4 バイト (FCS) として送る

FCS が 1 ビットでも違うフレームは、PC の LAN の口が**黙って捨てる** (Wireshark にも出ない)。実機で「届かない」と悩む前に、
シミュレーションで FCS が合うことを確かめておくのが、この題の進め方。

## フレームの形

線の上を流れる順に並べる。バイトの中は **LSB (下の桁) が先**。

| 区間 | 長さ | 中身 |
| --- | --- | --- |
| プリアンブル | 7 バイト | `0x55`。線の上では 1, 0, 1, 0, … で、受ける側がクロックを合わせる |
| SFD | 1 バイト | `0xD5`。線の上では 1, 0, 1, 0, 1, 0, 1, 1。最後の 1, 1 がフレームの始まりの印 |
| データ | 60 バイト | 宛先 MAC 6・送り元 MAC 6・EtherType 2・IP ヘッダ 20・UDP ヘッダ 8・UDP のデータ 18 |
| FCS | 4 バイト | データ 60 バイトの CRC-32 |
| TP_IDL | 300 ns | HIGH を 6 シンボル。フレームの終わりの印 |

- データは 60 バイトが下限 (FCS と合わせて 64 バイト)。短いフレームは 0 で埋めて 60 バイトにする。この題は UDP のデータを 18 バイトにして、ちょうど 60 バイトにした
- フレームの長さは (8 + 60 + 4) バイト × 8 ビット × 100 ns = **57.6 µs** (マイクロ秒)。TP_IDL を足して 57.9 µs
- フレームとフレームの間は 9.6 µs 以上あける。リンクパルスは、最後のフレームから 16 ms たってから出す

## マンチェスター符号は XOR が 1 つ

1 ビット (100 ns) を前半と後半の 2 つのシンボル (50 ns ずつ) に分け、**真ん中で必ず向きを変える**。
1 は LOW → HIGH、0 は HIGH → LOW。受ける側は真ん中の変わり目からクロックを取り出せる (16-3)。

| ビット | 前半 (`half` = 0) | 後半 (`half` = 1) |
| --- | --- | --- |
| 1 | LOW | HIGH |
| 0 | HIGH | LOW |

表を式にすると `(ビット ^ half) ? LOW : HIGH`。ビットと `half` が違うときが LOW、同じときが HIGH になる。

## CRC-32 を 1 ビットずつ計算する

5-2 の C のプログラムは、1 バイトごとに 8 回まわるループで CRC を計算した。回路では、**送るビットが 1 つ出るたびに 1 回**だけ計算する。

```text
次の crc = (crc を右へ 1 ビットずらす) ^ ((crc[0] ^ 送るビット) ? 0xEDB88320 : 0)
```

- 最初の値は `0xFFFFFFFF`。データの 480 ビットを送り終えたときの `crc` を**反転した物が FCS**
- FCS は下の桁から送る。回路では `crc` を右へずらしながら `~crc[0]` を 32 回送るだけで、別のレジスタは要らない
- `0xEDB88320` は CRC-32 の多項式 `0x04C11DB7` の上下を逆にした数。LSB から送る並びに合わせると、右へずらす形になる

## Verilog

`eth_tx.v` が送信の全部。16-1 の `nlp_tx` を置き換える (リンクパルスもこの中で出す)。

```verilog
// 10BASE-T の送信。start でフレームを 1 個送り、何も送らない間は 16 ms ごとにリンクパルス (NLP) を出す。
// 送る順: プリアンブル 7 バイト (0x55)・SFD (0xD5)・データ len バイト・FCS 4 バイト (CRC-32)・TP_IDL (HIGH を 300 ns)。
// シンボルは 2 ビット: 00 = アイドル、01 = LOW (TX- が H)、10 = HIGH (TX+ が H)。16-1 と同じ決め
module eth_tx #(
    parameter INTERVAL_SYM = 320000   // リンクパルスの間隔。320,000 シンボル × 50 ns = 16 ms
) (
    input             clk,      // PLL の 60 MHz
    input             rst,
    input             start,    // 1 クロックの間 1 にすると、フレームを 1 個送る
    input      [10:0] len,      // データのバイト数 (宛先 MAC から FCS の手前まで。60 以上)
    output reg [10:0] rd_idx,   // 次に要るデータのバイトの番号。rd_data は 1 バイト分の時間のうちに用意すればよい
    input      [7:0]  rd_data,
    output reg        tx_p,     // TX+
    output reg        tx_m,     // TX-
    output            busy      // フレームを送っている間 1
);
    localparam S_IDLE = 3'd0, S_PRE = 3'd1, S_DATA = 3'd2, S_FCS = 3'd3, S_TPIDL = 3'd4;
    localparam IDLE = 2'b00, LOW = 2'b01, HIGH = 2'b10;
    localparam GAP_SYM = 19'd194;      // リンクパルスの 2 シンボル + フレームの間の 9.6 µs (192 シンボル)

    reg [1:0]  phase;                  // 60 MHz を 3 つに割る
    reg [2:0]  state;
    reg        pending;                // start を受けて、送り始めるのを待っている
    reg [18:0] idle_sym;               // アイドルに入ってからのシンボルの数
    reg [7:0]  cur;                    // いま送っているバイト
    reg [2:0]  bitcnt;                 // バイトの中の何ビットめか (LSB から送る)
    reg        half;                   // ビットの前半 (0) か後半 (1) か
    reg [10:0] nbyte;                  // その区間で送り終えたバイトの数
    reg [31:0] crc;

    wire sym_en = (phase == 2'd2);
    wire tx_bit = (state == S_FCS) ? ~crc[0] : cur[bitcnt];
    // マンチェスター: 1 は LOW → HIGH、0 は HIGH → LOW (ビットの真ん中で必ず変わる)
    wire [1:0] manchester = (tx_bit ^ half) ? LOW : HIGH;
    wire [31:0] crc_next = {1'b0, crc[31:1]} ^ ((crc[0] ^ tx_bit) ? 32'hEDB88320 : 32'h0);
    wire byte_end = half && (bitcnt == 3'd7);

    assign busy = (state != S_IDLE);

    always @(posedge clk)
        if (rst) begin
            phase    <= 2'd0;
            state    <= S_IDLE;
            pending  <= 1'b0;
            idle_sym <= 19'd0;
            cur      <= 8'h55;
            bitcnt   <= 3'd0;
            half     <= 1'b0;
            nbyte    <= 11'd0;
            crc      <= 32'hFFFFFFFF;
            rd_idx   <= 11'd0;
            tx_p     <= 1'b0;
            tx_m     <= 1'b0;
        end else begin
            phase <= sym_en ? 2'd0 : phase + 2'd1;
            if (start) pending <= 1'b1;
            if (sym_en) begin
                case (state)
                    S_IDLE: begin
                        {tx_p, tx_m} <= (idle_sym < 19'd2) ? HIGH : IDLE;       // 先頭の 2 シンボルがリンクパルス
                        idle_sym <= (idle_sym == INTERVAL_SYM - 1) ? 19'd0 : idle_sym + 19'd1;
                        if (pending && idle_sym >= GAP_SYM) begin
                            state   <= S_PRE;
                            pending <= 1'b0;
                            cur     <= 8'h55;
                            bitcnt  <= 3'd0;
                            half    <= 1'b0;
                            nbyte   <= 11'd0;
                            crc     <= 32'hFFFFFFFF;
                            rd_idx  <= 11'd0;
                        end
                    end
                    S_TPIDL: begin
                        {tx_p, tx_m} <= HIGH;                                   // フレームの終わりの印。HIGH を 6 シンボル
                        nbyte <= nbyte + 11'd1;
                        if (nbyte == 11'd5) begin
                            state    <= S_IDLE;
                            idle_sym <= 19'd2;                                  // 次のリンクパルスは 16 ms 後
                        end
                    end
                    default: begin                                              // S_PRE・S_DATA・S_FCS
                        {tx_p, tx_m} <= manchester;
                        half <= ~half;
                        if (half) begin
                            bitcnt <= bitcnt + 3'd1;
                            if (state == S_DATA) crc <= crc_next;
                            if (state == S_FCS)  crc <= {1'b0, crc[31:1]};
                        end
                        if (byte_end) begin
                            nbyte <= nbyte + 11'd1;
                            case (state)
                                S_PRE:
                                    if (nbyte == 11'd7) begin                   // SFD まで送った
                                        state  <= S_DATA;
                                        nbyte  <= 11'd0;
                                        cur    <= rd_data;
                                        rd_idx <= 11'd1;
                                    end else begin
                                        cur <= (nbyte == 11'd6) ? 8'hD5 : 8'h55;
                                    end
                                S_DATA:
                                    if (nbyte == len - 11'd1) begin
                                        state <= S_FCS;
                                        nbyte <= 11'd0;
                                    end else begin
                                        cur    <= rd_data;
                                        rd_idx <= rd_idx + 11'd1;
                                    end
                                default:                                        // S_FCS
                                    if (nbyte == 11'd3) begin
                                        state <= S_TPIDL;
                                        nbyte <= 11'd0;
                                    end
                            endcase
                        end
                    end
                endcase
            end
        end
endmodule
```

- 状態は 5 つ (アイドル・プリアンブル・データ・FCS・TP_IDL)。プリアンブルからFCS までは同じ「1 ビットを 2 シンボルで送る」仕掛けを使い、違いは**送るビットの出所**だけ (`tx_bit`)
- データは外から 1 バイトずつもらう。`rd_idx` に「次に要るバイトの番号」を出しておき、バイトの変わり目で `rd_data` を取り込む。
  1 バイトは 48 クロックかかるので、外の回路はゆっくり用意すればよい。この形は 16-5 で受けたフレームを書き換えて送り返すときにも使う
- CRC はデータの区間だけ計算する (プリアンブルと SFD は入れない)。FCS の区間に入ったら、同じレジスタを右へずらして送る
- フレームを送ったあとは `idle_sym` を 2 に戻す。リンクパルスは最後に送った物から 16 ms 後になり、フレームのすぐ後ろには出ない
- `start` はいつ来てもよい。リンクパルスの直後なら、`GAP_SYM` (9.7 µs) たつまで待ってから送る

最上位 `top_tx_20k` は、60 バイトのフレームを `$readmemh` で読んだ表 (8-24) に置き、1 秒ごとに `start` を出す。
`tx_busy` (IO42) はフレームを送っている間 1 になり、AD3 のトリガに使う。16-1 の `beat` と同じピンで、役目だけが替わる。
全文は `sim/02-tx-frame-20k.v`、制約は `sim/02-tx-frame-20k.cst`。PLL は 16-1 の `pll60.v` (20K の版) をそのまま使う。

```verilog
    reg [7:0] frame [0:63];
    initial $readmemh("frame.hex", frame);

    always @(posedge clk60) begin
        rd_data <= frame[rd_idx[5:0]];
        // (略) timer が 60,000,000 を数えるごとに start を 1 クロックだけ 1 にする
    end

    eth_tx tx (.clk(clk60), .rst(rst_sync[1]), .start(start), .len(11'd60),
               .rd_idx(rd_idx), .rd_data(rd_data), .tx_p(tx_p), .tx_m(tx_m), .busy(tx_busy));
```

### フレームの 60 バイトを作る

IP ヘッダの検査和は中身が決まっていれば決まった数なので、回路では計算せず、PC で計算して表に書いておく。
`sim/02-tx-frame-frame.py` の `gen` が 60 バイトを 1 行 1 バイトの 16 進で書き出す。

```bash
# WSL2 の bash
python3 -I 02-tx-frame-frame.py gen > frame.hex
```

| 項目 | 値 |
| --- | --- |
| 宛先 MAC | `ff:ff:ff:ff:ff:ff` (ブロードキャスト。相手の MAC を知らなくてよい) |
| 送り元 MAC | `02:00:00:00:00:02` (ローカル管理のアドレス) |
| IP | 192.168.1.251 → 255.255.255.255、TTL 64、UDP |
| UDP | ポート 1234 → 1234、検査和は 0 (IPv4 では省ける) |
| UDP のデータ | `FPGA 10BASE-T 16-2` (18 バイト) |

送り元の IP アドレスはルータの LAN に合わせて、スクリプトの `SRC_IP` を書き換える (ルータが 192.168.0.1 なら 192.168.0.251)。

## シミュレーションで FCS を確かめる

試験台 (`sim/02-tx-frame-tb.v`) は `eth_tx` にフレームを 1 個送らせ、TX+ と TX− を 1 クロックごとにファイルへ書き出す。
それを同じスクリプトの `check` が読み下す。**回路と別の計算で確かめる**ため、CRC は Python の `zlib.crc32` で計算し直す。

```bash
# WSL2 の bash
verilator --lint-only -Wall eth_tx.v
verilator --binary --timing --top-module tb_tx tb.v eth_tx.v
./obj_dir/Vtb_tx
python3 -I 02-tx-frame-frame.py check dump.txt
```

```text
フレームの長さ: 3474 クロック (busy の幅)
合った  シンボルの数 (プリアンブルから FCS まで): 1152
合った  TP_IDL の HIGH のシンボルの数: 6
合った  プリアンブルと SFD: 55555555555555d5
合った  データ 60 バイト: ffffffffffff0200…
合った  FCS (zlib.crc32 と): 83fb6662
合った  IP ヘッダの検査和 (足し直すと 0): 0
宛先 ff:ff:ff:ff:ff:ff  送り元 02:00:00:00:00:02  EtherType 0x0800
IP 192.168.1.251 → 255.255.255.255  UDP 1234 → 1234  データ 'FPGA 10BASE-T 16-2'
```

3,474 クロックは 1,158 シンボル = 57.9 µs で、上の表の計算と同じ。

## 合成・配置配線

手順は 16-1 と同じ (最上位は `top_tx_20k`、ファイルに `eth_tx.v` を足す)。書き込みは未実行。

```bash
# WSL2 の bash
yosys -p "read_verilog top_tx_20k.v pll60.v eth_tx.v; synth_gowin -family gw2a -top top_tx_20k -json tx.json"
nextpnr-himbaechel --json tx.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=tx.cst --freq 60
gowin_pack -d GW2A-18C -o tx.fs pnr.json
```

| 見る所 | 結果 |
| --- | --- |
| nextpnr の使った量 | IOB 6 / 66・LUT4 367 / 20,736・ALU 112 / 15,552・DFF 126 / 15,552・BSRAM 0 / 46・rPLL 1 / 2 |
| 60 MHz の最高の周波数の見積り | 174.83 MHz (PASS at 60.00 MHz) |
| `tx.fs` の大きさ | 4,618,824 バイト |

60 バイトの表はブロック RAM にならず、LUT で組まれた (BSRAM 0)。使った LUT は 20K の 2 % ほど。

### Tang Nano 9K で組むとき

<details><summary>9K のピンの表・最上位と制約・合成の結果</summary>

9K (8-2) でも基板は 16-1 の 9K の基板 (16-1 の図7) のまま使い、`eth_tx.v` は 1 行も変えない。違うのはピンの番号だけ。

| 信号 | 20K のピン (ヘッダの番号) | 9K のピン (ヘッダの番号) |
| --- | --- | --- |
| `tx_p`・`tx_m` | IO71・IO72 (並び 23・24) | IO32・IO31 (並び 27・28) |
| `tx_busy` | IO42 (並び 36) | IO48 (並び 30) |
| `clk` (ボードの 27 MHz) | 4 | 52 |
| `led_lock_n`・`led_tx_n` (ボードの LED) | 15・16 | 10・11 |

9K の最上位は `top_tx` (置き場は `sim/02-tx-frame.v`)、制約は `sim/02-tx-frame.cst`、PLL は 16-1 の 9K の `pll60.v`。

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "tx_p" 32;
IO_PORT "tx_p" IO_TYPE=LVCMOS33 DRIVE=24;
IO_LOC "tx_m" 31;
IO_PORT "tx_m" IO_TYPE=LVCMOS33 DRIVE=24;
IO_LOC "tx_busy" 48;
IO_PORT "tx_busy" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "led_lock_n" 10;
IO_PORT "led_lock_n" PULL_MODE=UP DRIVE=8;
IO_LOC "led_tx_n" 11;
IO_PORT "led_tx_n" PULL_MODE=UP DRIVE=8;
```

9K の合成・配置配線は、機種の名前を替えて打つ (`synth_gowin` の `-family` を外し、`--device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C`、`gowin_pack -d GW1N-9C`)。

| 見る所 | 結果 |
| --- | --- |
| nextpnr の使った量 | IOB 6 / 71・LUT4 367 / 8,640・ALU 112 / 6,480・DFF 126 / 6,480・BSRAM 0 / 26・rPLL 1 / 2 |
| 60 MHz の最高の周波数の見積り | 100.52 MHz (PASS at 60.00 MHz) |

計器の設定と見るべき値は、ピンと LED の番号を上の表で読み替える (ロジアナの GND は Y11)。

</details>

## 計器の設定

計器は Analog Discovery 3 の Logic (3.3 V、125 MS/s)。つなぎ方は 16-1 と同じで、DIO2 だけ `beat` から `tx_busy` に役目が替わる。

| 項目 | 設定 |
| --- | --- |
| Logic | DIO2 = IO42 (`tx_busy`)、DIO1 = IO71 (`tx_p`)、DIO0 = IO72 (`tx_m`)、GND = Tang Nano 20K の GND (並び 26) |
| 標本化 | 125 MS/s (8 ns)。1 シンボル 50 ns に 6 標本 |
| トリガ | DIO2 の立ち上がり。フレームは 1 秒ごとに来る |
| 時間軸 | フレーム全体は 10 µs/div (図1)、プリアンブルの頭は 100 ns/div (図2) |

125 MS/s で撮れる長さは 262 µs なので、フレーム 1 個 (57.9 µs) は 1 回で撮れる。

### Logic に見えるはずの画面

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/16-ethernet-10base-t/logic/02-tx-frame-1.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図1 フレーム 1 個 — tx_busy が H の間は 57.9 µs
device: ad3
time: 10us/div
sample: 125MHz
signals:
  tx_busy: dio2 pulse 10us 57.9us
cursors: [15us, 72.9us]
trigger: tx_busy rising at 10us
```

</details>

図1 は `tx_busy` だけを載せた (10 µs/div では `tx_p` と `tx_m` の変わり目が細かすぎて読めない)。
X1 は立ち上がりの 5 µs 後、X2 は立ち下がりの 5 µs 後に置いたので、ΔX (Δ はデルタ) = 57.9 µs が H の長さと同じになる。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/16-ethernet-10base-t/logic/02-tx-frame-2.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 プリアンブルの頭 — 1 ビット 100 ns、tx_p と tx_m はいつも逆
device: ad3
time: 100ns/div
sample: 125MHz
signals:
  tx_busy: dio2 pulse 50ns 5us
  tx_p: dio1 pattern 0001100110011001100110 bit 50ns
  tx_m: dio0 pattern 0010011001100110011001 bit 50ns
cursors: [225ns, 325ns]
trigger: tx_busy rising at 50ns
```

</details>

プリアンブル (`0x55` = LSB から 1, 0, 1, 0, …) の頭。ビット 1 は LOW → HIGH (`tx_m` が H、次に `tx_p` が H)、ビット 0 はその逆。
1 と 0 が交互なので、同じ向きのシンボルが 2 つ続き、**変わり目は 100 ns ごとのビットの真ん中だけ**になる。
カーソルはシンボルの真ん中に 100 ns あけて置いた。ΔX が 1 ビットの長さ。

## 見るべき値

計算値と道具の値。実機で測っていない。

| 何を | 値 | 根拠 |
| --- | --- | --- |
| フレームの長さ (図1 の ΔX) | 57.9 µs (57.6 µs + TP_IDL 0.3 µs) | 試験台の 3,474 クロック |
| 1 ビットの長さ (図2 の ΔX) | 100 ns (1/ΔX は 10 MHz) | 6 クロック |
| FCS | `83 fb 66 62` (送る順) | `zlib.crc32` と一致 |
| フレームの間隔 | 1 s | `PERIOD_CLK` |
| ボードの LED (16 番) | 1 秒ごとに点いたり消えたりする | `led_tx_n` |
| PC で受かる UDP | 192.168.1.251:1234 → 255.255.255.255:1234、`FPGA 10BASE-T 16-2` | `frame.hex` |
| nextpnr の使った量 | LUT4 367・DFF 126 | 配置配線の出力 |

PC で受けるには、同じルータにつないだ PC (Linux) で次を動かす。1 秒ごとに 1 行ずつ出れば成功。Wireshark でも見える (`udp.port == 1234`)。

```bash
# Linux の PC の bash (WSL2 は既定の NAT で LAN に直に出ないため)
nc -ul 1234
```

## 届かないとき

1. **ルータの LED が点いているか** — 点いていなければ 16-1 に戻る (リンクパルスは同じ回路から出ている)
2. **16 番の LED が 1 秒ごとに変わるか** — 変わらなければ `start` が出ていない
3. **図1・図2 が出るか** — `tx_busy` の幅が 57.9 µs で、プリアンブルの頭が図2 の形か
4. **PC の LAN の口が誤りを数えていないか** — FCS の違うフレームは LAN の口とドライバが捨て、Wireshark には出ない。
   `ethtool -S <LAN の口の名前>` で、CRC の誤りの数 (名前はドライバごとに違う) がフレームを送るたびに増えるかを見る。
   増えるなら、フレームは届いていて中身が壊れている (線路の振幅か、変わり目の時刻)
5. **PC のファイアウォール** — ブロードキャストの UDP を落としていないか。Wireshark に出ていて `nc` に出ないなら、ここ

## シミュレーションでの確かめ (対象外を含む)

Verilator 5.053・Python 3 (`zlib`)・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack (Apicula 0.37.dev29) で、本文と 9K の小節のファイルを走らせた。
置き場は `sim/02-tx-frame-eth-tx.v` `sim/02-tx-frame-tb.v` `sim/02-tx-frame-frame.py` `sim/02-tx-frame-frame.hex`、
20K は `sim/02-tx-frame-20k.v` `sim/02-tx-frame-20k.cst` (PLL は `sim/01-link-pulse-pll60-20k.v`)、9K は `sim/02-tx-frame.v` `sim/02-tx-frame.cst`。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`eth_tx.v`、`-Wall`) | 警告 0 件 | 0 件 (`-Wno-DECLFILENAME`) | 合った |
| フレームの長さ | 57.9 µs | 3,474 クロック = 1,158 シンボル | 合った |
| プリアンブルから FCS まで | (8 + 60 + 4) × 16 = 1,152 シンボル | 1,152 | 合った |
| TP_IDL | HIGH を 6 シンボル | 6 | 合った |
| プリアンブルと SFD | `55` × 7、`d5` | 同じ | 合った |
| データ 60 バイト | `frame.hex` と同じ | 同じ | 合った |
| FCS | `zlib.crc32` と同じ | `83fb6662` で一致 | 合った |
| IP ヘッダの検査和 | 足し直すと 0 | 0 | 合った |
| 20K の nextpnr の使用量 (`GW2AR-LV18QN88C8/I7`) | IOB 6・LUT4 367・ALU 112・DFF 126・BSRAM 0・rPLL 1 / 2 | 同じ | 合った |
| 20K の 60 MHz の最高の周波数 | 174.83 MHz | 174.83 MHz (PASS at 60.00 MHz。2 回走らせて同じ) | 合った |
| 20K の `tx.fs` | 4,618,824 バイト | 同じ | 合った |
| 9K の nextpnr の使用量 | IOB 6・LUT4 367・ALU 112・DFF 126・BSRAM 0 | 同じ | 合った |
| 9K の 60 MHz の最高の周波数 | 100.52 MHz | 100.52 MHz (PASS at 60.00 MHz) | 合った |

確かめていない数: 線路の波形、ルータが受けて PC へ配ること、PC の `nc` に出ること (実機が要る)。

## 出典

自作。フレームの中身と、PC で受ける手順は番外 [5-2](../../05-etc/05-ethernet-10base-t/02-tx-link-pulse.md) と同じ形。

参考: [Ethernet frame — Wikipedia (英語)](https://en.wikipedia.org/wiki/Ethernet_frame) (プリアンブル・SFD・LSB から送る順・最小 64 バイト・CRC-32)、
[fpga4fun.com の 10BASE-T FPGA interface](https://www.fpga4fun.com/10BASE-T.html) (FPGA のピンから UDP を送る先行例)、
[DP83848C のデータシート (Texas Instruments)](https://www.ti.com/lit/ds/symlink/dp83848c.pdf) (TP_IDL の長さの実装値。標準 300 ns)、
[UNH-IOL の 10BASE-T MAU の試験仕様 (v5.1)](https://www.iol.unh.edu/sites/default/files/testsuites/ethernet/CL14_MAU/MAU_Test_Suite_v5.1.pdf) (フレームの間の 9.6 µs)、
[Netdev features — Linux カーネルの文書](https://www.kernel.org/doc/html/latest/networking/netdev-features.html) (FCS の違うフレームは既定で捨てられる。`rx-fcs` と `rx-all`)

# おまけ: Tang Nano 20K の USB シリアルは何 bps まで通るか — BL616 を実物で測る

[8-26 ボードの USB シリアルで PC と話す](../26-usb-uart.md) のおまけ。題ではないので、目次と進み具合の表には出ない。

8-27 (LiteX で SoC を組む) の `serialboot` (自分の C を USB シリアルで載せる) をどこまで速くできるかは、ボードの USB シリアル (BL616) で決まる。Sipeed の資料に上限の記載が見つからなかったので、
試験の回路を FPGA に書き込んで測った (2026-12-12、作者の PC。回路と台本はこのフォルダ)。

| 試験 | FPGA の回路 | PC の台本 | 見ること |
| --- | --- | --- | --- |
| PC → FPGA の片道 | `sink` (数・合計・フレームエラーを数える) | 乱数 200 000 字を続けて送る | 数と合計が合うか |
| FPGA → PC の片道 | `source` (決まった並びを 100 000 字、間を空けずに送る) | 受けて並びと比べる | 欠けと違いが無いか |
| `serialboot` の形 | `frame` (251 字受けるごとに合計の下 8 ビットを 1 字返す) | 乱数 251 字を送り、答えの 1 字を待つ。200 回 | 答えが合うか、1 秒に何 KB 進むか |
| エコー | `wire` (`txd = rxd` の線 1 本) | 1 回に 64〜256 字送る | 送った字がそのまま返るか |

```bash
# WSL2 の bash (このフォルダで。921 600 bps の例)
sh build.sh sink 921600   && python3 -I sink.py   /dev/ttyUSB1 921600 200000
sh build.sh source 921600 && python3 -I source.py /dev/ttyUSB1 921600
sh build.sh frame 921600  && python3 -I frame.py  /dev/ttyUSB1 921600 200
sh build.sh wire          && python3 -I echo.py   /dev/ttyUSB1 115200
```

回路は 27 MHz を半クロック単位で割って 1 ビットを作る (2 Mbps は 1 ビット 13.5 クロックなので、整数では割り切れない)。

## 結果

| 速さ | PC → FPGA (200 000 字) | FPGA → PC (100 000 字)、WSL2 | FPGA → PC、Windows | 区切り 251 字 + 答え 1 字、WSL2 |
| --- | --- | --- | --- | --- |
| 115 200 bps | 全部届いた | 全部届いた | 全部届いた | 9.8 KB/s |
| 230 400 bps | 全部届いた | 全部届いた | 全部届いた | 15.2 KB/s |
| 460 800 bps | 全部届いた | 全部届いた | **73 155 字で欠けた** | 20.9 KB/s |
| 921 600 bps | 全部届いた | 全部届いた (4 回とも) | **41 240 字で欠けた** | 41.9 KB/s |
| 1 000 000 bps | 全部届いた | **約 93 400 字で欠けた** (4 回とも) | 試していない | 41.9 KB/s |
| 1 500 000 bps | 全部届いた | **65 118 字で欠けた** | 試していない | 41.9 KB/s |
| 2 000 000 bps | 全部届いた | **51 205 字で欠けた** | 試していない | 41.8 KB/s |
| 3 000 000 bps | 全部届いた (Windows でも) | **37 185 字で欠けた** | **18 392 字で欠けた** | 41.8 KB/s |

- WSL2 は usbipd-win で Linux の `ftdi_sio` につないだ道、Windows は COM ポート (`COM7`) を Python (pyserial 3.5) で直に開いた道。どの欄も、断りが無ければ 1 回ずつ
- **PC → FPGA は 3 Mbps まで 1 字も落ちなかった。** `serialboot` で大きく流れるのはこの向き
- **FPGA → PC は、流れが続くと 1 秒に約 100 KB (WSL2)・約 35〜40 KB (Windows) で頭打ちになり、それを超えた分が落ちる。** 欠けは途中から始まる (初めの 1 万〜5 万字は合っている)。USB の側が受け取るのが間に合わず、BL616 の中の置き場があふれると見られる (中身までは確かめていない)
- **`serialboot` の形では、区切り 1 つに約 6 ms かかる所で頭打ちになる (WSL2)。** 921 600 bps より上げても 41.9 KB/s のままで、得は無い。答えの 1 字が PC に届くまでの待ちと見られる。Windows では区切り 1 つに 17 ms かかり、921 600 bps でも 3 Mbps でも 14.8 KB/s だった (FTDI のドライバの待ち時間の既定 16 ms にあたる値)
- 答えの違いは、どの速さでも 0 個だった (WSL2 は 200 区切り × 8 通りと 921 600 bps の 2000 区切り、Windows は 400 区切り × 2 通り)

## 決めた値

| 使い方 | 速さ | 理由 |
| --- | --- | --- |
| WSL2 から `serialboot` | 921 600 bps | 両方の向きが欠けずに通る上限。区切りの往復もここで頭打ち。1 MB は約 25 秒の見当 (115 200 bps の約 4 倍) |
| Windows から `serialboot` | 230 400 bps | FPGA → PC が欠けない上限。区切りの往復は 17 ms で頭打ちなので、速くしても 15 KB/s ほど (1 MB に約 70 秒) |

- 見当の時間は `frame` の試験の値から。`litex_term` の SFL は区切りに番地と CRC が付くので、同じにはならない (**`litex_term` では測っていない**)
- 1 Mbps 以上でも `serialboot` の送りは通る見込みだが、BIOS が長い出力 (`mem_read` の大きな表など) を出すと、PC の側で字が落ちる

## 送りと受けを同時に流すと字が落ちる

`wire` (FPGA の中は `txd = rxd` の線 1 本) に 1 回で 80 字以上を送ると、初めの 32 字と終わりの 33 字しか返らなかった。

| 1 回に送る字数 | 返った字数 |
| --- | --- |
| 64・65 | 全部 |
| 80・96・128・129・192・256 | 65 字 (初めの 32 字 + 終わりの 33 字) |

- 115 200 bps でも 1 Mbps でも、WSL2 でも Windows でも同じ。速さのせいではなく、BL616 が送りながら受けるときに、受けた字を落とす
- 上の表のとおり、片道ずつなら落ちない。`serialboot` や BIOS の端末のように「送って、答えを待つ」使い方は困らない
- [8-26](../26-usb-uart.md) のエコーを 20K で試すときは、1 回に 64 字までにする

## UART の道だけが止まったとき

試験の途中で 1 度、書き込み (JTAG) は `DONE` まで通るのに、UART は何も返らなくなった (出荷時の LiteX に戻しても `ident` に答えない)。
USB のケーブルを抜いて挿し直すと直った。

- 止まる前に、FPGA の送信の線 (`txd`) が 0 に張り付いた回路を書き込んでいた (PC には 0x00 が途切れずに届いていた)。これがきっかけかは切り分けていない (見たのは 1 度)
- 2026-12-15 にも、0x00 を流し続ける回路 (8-26 の自動リセットが無かった版) のあとで同じことが起きた。BL616 の端末 (15-9) で `reboot` と打っても直った (USB は 1 度切れる)
- 書き込みは通るのに字が返らないときは、回路を疑う前に 1 度挿し直す

## 道具と置き場

| ファイル | 中身 |
| --- | --- |
| `sink.v`・`source.v`・`frame.v`・`wire.v` | 試験の回路 (最上位は `top`)。`DIV2` が 1 ビットの長さ (半クロック単位) |
| `top.cst` | 20K のピン (クロック 4・ボタン 88・`rxd` 70・`txd` 69・LED 15) |
| `build.sh` | 合成・配置配線・ビットストリーム・SRAM への書き込み。`NOLOAD=1` で書き込まない |
| `sink.py`・`source.py`・`frame.py`・`echo.py` | PC の側の台本 (Python 3 と pyserial)。Windows では `/dev/ttyUSB1` の所に `COM7` などを書く |

- 道具は 8-3 と同じ (OSS CAD Suite 2026-10-14 の Yosys・nextpnr-himbaechel・`gowin_pack`・openFPGALoader v1.1.1)。PC の側は pyserial 3.5
- 回路は SRAM に書くので、USB を挿し直すと出荷時の LiteX に戻る
- Windows で測るときは、WSL2 で書き込んでから `usbipd detach --busid <BUSID>` でボードを Windows に戻す (FPGA の中身は電源が続く限り残る)

## 出典

自作。

- UART のピンの番号: litex-boards の [`platforms/sipeed_tang_nano_20k.py`](https://github.com/litex-hub/litex-boards/blob/master/litex_boards/platforms/sipeed_tang_nano_20k.py)
- 区切りの大きさ (251 字) と往復の形: LiteX の [`tools/litex_term.py`](https://github.com/enjoy-digital/litex/blob/master/litex/tools/litex_term.py)

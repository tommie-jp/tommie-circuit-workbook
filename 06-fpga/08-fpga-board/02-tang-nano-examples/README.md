# おまけ: Sipeed のサンプル集を読む — Tang Nano 9K・20K の例の対応表と、この本の Verilog との読み比べ

[8-2 おすすめの FPGA ボード](../02-recommended-boards.md) のおまけ。題ではないので、目次と進み具合の表には出ない。

Sipeed は、ボードごとに例のリポジトリを公開している。

- [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example) (以下「9K の例」)
- [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) (以下「20K の例」)

ほとんどの例に合成済みのファイル (`.fs`) が付いているので、届いたボードの部品が動くかをすぐ試せる。
ここでは、どの例で何が動き、この本のどの題で詳しく学べるかを表にし、LED・WS2812・UART の 3 つは Verilog を読み比べる。

> [!WARNING]
> **例の書き込みは実機でしていない。** 「動く物」の列は README とソースからの読み。3〜5 節の数は PC のシミュレーションで出した。

ソースへのリンクは、読んだ時の版 (9K は 2024-04-08、20K は 2026-07-08 のコミット) に固定した。

> [!CAUTION]
> **例のソースには、そのまま手本にすると困る所がある。** 写す前に、次の 4 つを見る。
>
> - **20K の `ws2812`**: LED 1 個の設定なのに 48 ビット (2 個分) 送る。下の位から送るので、初めの色は青の 15 でなく緑の 240 になる (4 節)
> - **20K の `uart`**: 字の数え違いで、挨拶の頭に毎回 `00` が混ざる (5 節)
> - **20K の `led`**: 点滅の間隔が 0.5 秒より 1 クロック長い (3 節)
> - **9K の `spi_lcd`**: シミュレーション用の短い待ち時間が、合成で使われる側に入っているように見える。ソースを読んだだけで、動かして確かめていない (6 節)

## 1. 合成済みの `.fs` を書き込んで試す

道具は 8-3 の手順 2 で入れた openFPGALoader だけでよい。Gowin EDA は要らない。

```bash
# WSL2 の bash
git clone https://github.com/sipeed/TangNano-20K-example
cd TangNano-20K-example
openFPGALoader -b tangnano20k led/blink_leds/blink_leds.fs
```

9K なら、リポジトリを `TangNano-9K-example`、ボードの名前を `tangnano9k`、ファイルを `led/9K_LED_project.fs` に替える。

- この打ち方は SRAM に書くので、**電源を切れば前の回路に戻る** ([8-12](../12-sram-vs-flash.md))。20K の出荷時の LiteX も消えない
- 9K の `.fs` を 20K に、20K の `.fs` を 9K に書かない。FPGA が違う
- シリアルの端末を開いたままだと書き込めない、と両方の README にある。書き込む前に端末を閉じる
- `.fs` が今のソースから作られたかは確かめていない。動きがソースと違ったら、自分で合成した物と比べる

## 2. どの例で何が動くか

### 両方のボードにある例

| 例 | 動く物 | 要る物 | 詳しく学ぶ題 |
| --- | --- | --- | --- |
| `led` ([9K](https://github.com/sipeed/TangNano-9K-example/tree/c3b795799f23de91982be52db4273a8eea100cdb/led)・[20K](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/led)) | ボードの LED。9K は 1 個ずつ流れる。20K は 1 個の点滅・6 個の点滅・流れる、の 3 つ (流れる `flow_led` だけ `.fs` が無い) | ボードだけ | [8-4](../04-blink-flow.md)・[8-25](../25-port-to-9k.md) |
| `uart` ([9K](https://github.com/sipeed/TangNano-9K-example/tree/c3b795799f23de91982be52db4273a8eea100cdb/uart)・[20K](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/uart)) | 1 秒ごとに挨拶を送り、待つ間に届いた字を返す。115 200 bps | PC の端末 | [7-1](../../07-serial/01-uart-tx.md)・[8-26](../26-usb-uart.md) |
| `hdmi` ([9K](https://github.com/sipeed/TangNano-9K-example/tree/c3b795799f23de91982be52db4273a8eea100cdb/hdmi)・[20K](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/hdmi)) | 9K は 640 × 480 の試験の絵。20K は 1280 × 720 で、ボタン S2 で絵が替わる | HDMI のモニタ | [8-19](../19-hdmi.md)・[15-4](../../15-tang-nano/04-framebuffer-hdmi.md) |
| RGB 液晶 (9K の [`lcd_4.3`](https://github.com/sipeed/TangNano-9K-example/tree/c3b795799f23de91982be52db4273a8eea100cdb/lcd_4.3)・[`lcd_led`](https://github.com/sipeed/TangNano-9K-example/tree/c3b795799f23de91982be52db4273a8eea100cdb/lcd_led)、20K の [`rgb_lcd`](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/rgb_lcd)) | 色の帯など。480 × 272 用と 800 × 480 用がある (20K の 800 × 480 のフォルダ名は `lcd_800_400`) | 40 ピンの RGB 液晶 | [15-5](../../15-tang-nano/05-rgb-lcd.md) |
| PicoRV32 (9K の [`picotiny`](https://github.com/sipeed/TangNano-9K-example/tree/c3b795799f23de91982be52db4273a8eea100cdb/picotiny)、20K の [`picorv32`](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/picorv32)) | RISC-V の CPU が UART に字を出す。9K は HDMI にも出す | PC の端末 (9K は HDMI のモニタも) | 11-17 (計画だけ) |

### 片方のボードだけの例

| 例 | 動く物 | 要る物 | 詳しく学ぶ題 |
| --- | --- | --- | --- |
| 9K の [`spi_lcd`](https://github.com/sipeed/TangNano-9K-example/tree/c3b795799f23de91982be52db4273a8eea100cdb/spi_lcd) | 1.14 インチ (240 × 135) の SPI 液晶に 3 色の帯 | 同じ型の液晶 | 15-12 (計画だけ)。SPI は [7-4](../../07-serial/04-spi-master.md) |
| 20K の [`ws2812`](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/ws2812) | ボードの RGB LED の色が 0.1 秒ごとに替わる | ボードだけ | [15-1](../../15-tang-nano/01-ws2812-onboard.md) |
| 20K の [`audio`](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/audio) | ボードのアンプから正弦波の音。README に「少し音が大きい」とある | スピーカー | [15-10](../../15-tang-nano/10-i2s-audio.md) |
| 20K の [`litex`](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/litex) | LiteX の端末 | PC の端末 | [8-27](../27-litex-soc.md) |
| 20K の [`linux`](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/linux) | RISC-V の Linux (Linux-on-LiteX-VexRiscv) | PC の端末 | 同じ物は無い。別のコアを PC で動かすのが [第 13 章](../../13-linux/) |
| 20K の [`nestang`](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/nestang) | ファミコン互換のゲーム機 | HDMI のモニタ・TF カード・コントローラ | 無い ([wiki のおまけ](../02-tang-nano-wiki/README.md) で紹介) |

初めてなら、`led` → `uart` → 20K は `ws2812`、の順がよい。どれもボードと PC だけで試せる。

## 3. LED の点滅 — 数え終わりの 1 クロック

どの例も、27 MHz のクロックを 0.5 秒分数えて LED を替える。数え終わりの書き方で、間隔が 1 クロック違う。

| ソース | 数え方 | LED が替わる間隔 |
| --- | --- | --- |
| 20K の [`blink_led.v`](https://github.com/sipeed/TangNano-20K-example/blob/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/led/blink_led/src/blink_led.v#L9-L18) | 13 500 000 まで数え、次のクロックで 0 に戻す | 13 500 001 クロック |
| 9K の [`LED.v`](https://github.com/sipeed/TangNano-9K-example/blob/c3b795799f23de91982be52db4273a8eea100cdb/led/src/LED.v#L9-L25) | 13 499 999 まで数えて 0 に戻す | 13 500 000 クロック |
| この本の `blink` ([2-7](../../02-sequential/07-blink-1hz.md)) | 9K の例と同じ | 13 500 000 クロック |

0 から N まで数えると、状態は N + 1 個ある。ちょうど N クロックにするには N − 1 で戻す。
目で見る点滅なら、0.07 ppm のずれは分からない。時計やボーレートのように、短い周期を割るほど効いてくる。

もう 1 つの違いはリセット。20K の `led` にはリセットの入力が無く、宣言に書いた初期値 (`= 'd0`) から動き始める。
9K の `led` は、ボタン S1 (4 番ピン、押すと 0) でリセットする。

## 4. WS2812 — 待ち時間の計算と、送る順番

20K の [`ws2812.v`](https://github.com/sipeed/TangNano-20K-example/blob/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/ws2812/src/ws2812.v) は、時間 (µs) とクロックの周波数から、待つクロック数を式で出している ([11〜15 行](https://github.com/sipeed/TangNano-20K-example/blob/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/ws2812/src/ws2812.v#L11-L15))。
この本の `ws2812_tx` ([7-12](../../07-serial/12-ws2812.md)) は、クロック数をじかにパラメータで渡す。

| ビットの時間 | 20K の例 | この本の `ws2812_tx` |
| --- | --- | --- |
| 1 を送る (1 の時間 + 0 の時間) | 23 + 12 クロック (0.852 + 0.444 µs) | 22 + 12 クロック (0.815 + 0.444 µs) |
| 0 を送る (1 の時間 + 0 の時間) | 11 + 24 クロック (0.407 + 0.889 µs) | 11 + 23 クロック (0.407 + 0.852 µs) |
| 1 ビットの長さ | 35 クロック | 34 クロック |

例の式には小数 (0.85・0.40) が入るので、境目は 21.95 や 9.8 になる。「それより小さい間は待つ」と比べるので、実際の長さは式を見ただけでは読みにくく、動かして数えるほうが早い。
0 の時間が 1 クロック長いのは、ビットの間に次のビットを選ぶ状態 (`DATA_SEND`) を通るため。

動かすと、読んだだけでは気づきにくい点が 2 つ出た。

- **LED 1 個の設定で、48 ビット送る。** LED 1 個分は 24 ビット。`WS2812_NUM` (0 から数える) が 0 でも、
  [終わりの条件](https://github.com/sipeed/TangNano-20K-example/blob/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/ws2812/src/ws2812.v#L48)が `data_send > WS2812_NUM` なので、24 ビットを 2 回送る。
  WS2812 は自分の 24 ビットを取ると残りを次の LED へ流すので、1 個のボードでは害が無い。LED をつなげるときに 1 個余分に光る
- **下の位のビットから送る。** [`WS2812_data[bit_send]`](https://github.com/sipeed/TangNano-20K-example/blob/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/ws2812/src/ws2812.v#L66) は 0 番のビットから読む。WS2812 は緑・赤・青の順に、上の位から受ける。
  初めの値 `24'b1111` は、青の 15 ではなく**緑の 240** として届く。この本は上の位から送るので、`{g, r, b}` と並べた値がそのまま色になる

明るさも違う。この本の 15-1 は 1 色を 31 (一杯の約 1/8) までに抑えた。例は 240 まで上がるので、近くでじかに見つめない。

## 5. UART — 送る字の数を間違えると 0x00 が混ざる

送信の部品 (`uart_tx.v`) は 9K と 20K で同じ。27 MHz ÷ 115 200 = 234.375 を切り捨てて、1 ビットは 234 クロック。この本の送信 (8-26) と同じ長さになる。

最上位の [`uart_top.v`](https://github.com/sipeed/TangNano-20K-example/blob/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/uart/src/uart_top.v) は、送る字を 1 本の長い信号に入れて、上から 1 バイトずつ切り出す。長さは手で数えて `DATA_NUM` に書く ([91〜94 行](https://github.com/sipeed/TangNano-20K-example/blob/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/uart/src/uart_top.v#L91-L94))。
20K の例 (`example_1`) を動かすと、こう出た。

```text
00 e4 bd a0 e5 a5 bd 20 54 61 6e 67 20 4e 61 6e 6f 20 32 30 4b 0d 0a
```

字は「你好 Tang Nano 20K」と改行で 22 バイトだが、`DATA_NUM` は 23。足りない 1 バイトは頭に 0 が入り、**毎回はじめに `00` を送る**。
端末には見えないことが多いので、16 進で表示すると分かる。

- 9K の例も挨拶は「20K」のまま。どちらのボードでも `Tang Nano 20K` と出るので、ボードの見分けには使えない
- 届いた字を返すのは 1 秒の待ちの間だけ。いつでも返すエコーは 8-26
- リセットのボタンは、20K は S1 (88 番、押すと 1)、9K は S2 (3 番、押すと 0)。20K の例は中で反転して、残りを 9K と同じ形にそろえている。8-25 と同じ手

## 6. 自分の設計に使うとき

- **制約ファイル (`.cst`) はピンの番号の手本になる。** この本の番号もここと突き合わせた ([8-5](../05-constraints.md))。20K の `.cst` は 2026 年 7 月にも直されているので、新しい版を見る
- **Gowin EDA で `PR2017` のエラーが出たら**、その専用ピンを普通の IO として使う設定を入れる (9K の例の README)
- **ライセンスはリポジトリ全体には付いていない。** フォルダごとに違い、`nestang` は GPL v3、9K の `hdmi` の中の SVO はソースの頭に許諾の文がある。何も書かれていない例のコードを、自分の公開物に写すのは避ける。このおまけでもコードは写さず、行へのリンクで示した
- **`spi_lcd` は待ち時間の切り替えが逆に見える。** [`ifdef MODELTECH`](https://github.com/sipeed/TangNano-9K-example/blob/c3b795799f23de91982be52db4273a8eea100cdb/spi_lcd/src/top.v#L104-L118) の、100 ms などの長い値がシミュレータ用の側に、
  「シミュレーションを速くする」と注釈した 27 クロック (1 µs) などの短い値が、合成で使われる側にある。このソースを合成して液晶が出ないときは、まずここを疑う

## シミュレーションでの確かめ

3〜5 節の数は、例のソースに手を加えず、このフォルダの試験台で動かして出した (Verilator 5.053、2026-12-15)。
例のソースは警告が多いので、`-Wno-fatal` などで警告のまま進める。

```bash
# WSL2 の bash (このおまけのフォルダ 06-fpga/08-fpga-board/02-tang-nano-examples で)
EX=~/TangNano-20K-example      # 例を clone した所
OPT="--binary --timing -Wno-fatal -Wno-lint -Wno-style --top-module tb"
verilator $OPT -Mdir /tmp/ex-led  led-tb.v    $EX/led/blink_led/src/blink_led.v && /tmp/ex-led/Vtb
verilator $OPT -Mdir /tmp/ex-ws   ws2812-tb.v $EX/ws2812/src/ws2812.v           && /tmp/ex-ws/Vtb
verilator $OPT -Mdir /tmp/ex-uart uart-tb.v   $EX/uart/src/uart_*.v             && /tmp/ex-uart/Vtb
```

| 試験台 | 結果 |
| --- | --- |
| `led-tb.v` | LED の間隔 13 500 001 クロック |
| `ws2812-tb.v` | 48 ビット。1 は 23 + 12、0 は 11 + 24 クロック。はじめの 4 ビットが 1 |
| `uart-tb.v` | 23 バイト。はじめが `00` |

9K の `LED.v` の 13 500 000 クロックは、別の試験台で数えた (Icarus Verilog)。

## 出典

説明と試験台は自作。例のコード・図・写真は写していない。

- 例の一覧・動き・注意: Sipeed の [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example/tree/c3b795799f23de91982be52db4273a8eea100cdb) と [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222) の README とソース (2026-12-15 に読んだ)
- この本の側の数: 2-7・7-12・8-26・15-1

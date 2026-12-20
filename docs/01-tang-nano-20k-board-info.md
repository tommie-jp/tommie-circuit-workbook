# Tang Nano 20K のスペック表示と個別 ID (メモ)

**作者の覚え書きで、題ではない。** 将来、Tang Nano 20K のスペックを表示するコマンドを作るための下調べをまとめる。
コマンドはまだ作っていない。目次・front matter・`npm run check` の対象には入らない (見るのは `npm run lint` だけ)。
題の番号 (8-3・15-6 など) は [FPGA の教科書](../06-fpga/README.md) の題を指す。

このメモでは、どこまで確かめたかを 3 つの印で書き分ける。

| 印 | 意味 |
| --- | --- |
| 実測 | 2026-12-21 に、作者の PC (WSL2) と手元の Tang Nano 20K 1 枚で出た値 |
| 資料 | 出典に挙げた資料やソースを読んで確かめたこと |
| 未確認 | 推測か、資料でも実機でも確かめていないこと |

## 欲しいもの

- **スペック表示:** FPGA のメーカー・種類・型番などを出す Linux のコマンド
- **簡易ヘルスチェック:** ボードが生きているかを手早く見るコマンド
- **個別 ID:** ボード 1 枚ごとに違う番号を読む手段 (下の「個別 ID が読めると便利なこと」)

## 今ある道具で出せるもの

書き込みの道具 openFPGALoader (8-3) の 3 つの打ち方で、スペックのかなりの部分が出る。3 つとも終了コードは 0 だった (実測)。
openFPGALoader の版はこのとき書き留めていない (8-3 で 2026-12-16 に見た版は v1.1.1)。

### 書き込み器の一覧

```bash
openFPGALoader --scan-usb
```

```text
Bus device vid:pid       probe_type manufacturer serial     product
001 002    0x0403:0x6010 FTDI2232   SIPEED       2025030317 USB Debugger
```

- 上の出力は実測。`--scan-usb` は、つながっている書き込み器を並べるオプション (資料: `main.cpp` の説明は "scan USB to display connected probes")
- `serial` の `2025030317` は、8-3 の `/dev/serial/by-id/` の名前に出る番号と同じ
- 同じボードを Windows 側から見たときは `USB Debugger A`・シリアル `2025030317A` と、末尾に A が付いていた (実測)。
  A は Windows の FTDI のドライバが口の区別に付けた字だと考えているが、未確認
- ボードの上の BL616 は、PC からは FTDI の FT2232 (`0403:6010`) に見える (実測)。openFPGALoader のボードの表も 20K のケーブルを `ft2232` と書く (資料: `board.hpp`)。
  Sipeed のページは BL616 が JTAG と USB シリアルを受け持つと書くが、FT2232 に見せるファームウェアだとは書いていない (資料)。中の仕組みは未確認

### FPGA の型番

```bash
openFPGALoader -b tangnano20k --detect
```

```text
Jtag frequency : requested 6.00MHz    -> real 6.00MHz
index 0:
    idcode 0x81b
    manufacturer Gowin
    family GW2A
    model  GW2A(R)-18(C)
    irlength 8
```

- 上の出力は実測 (8-3 の 2026-12-12 の出力と同じ)。字下げは実物ではタブで、ここでは空白に直した
- メーカー・ファミリー・型番は FPGA から読んだ字ではない。JTAG で読んだ IDCODE を、openFPGALoader の中の表で引いた字である
  (資料: `part.hpp` の `0x0000081b` の行が `Gowin`・`GW2A`・`GW2A(R)-18(C)`・IR の長さ 8)
- ボードに載っている石の型番は GW2AR-LV18QN88C8/I7 (資料: Sipeed のページ)。パッケージや速度の等級は IDCODE からは出ない

### フラッシュの ID

```bash
openFPGALoader -b tangnano20k -f --detect
```

```text
write to flash
Jtag frequency : requested 6.00MHz    -> real 6.00MHz
Detect flash:
Erase SRAM DONE
Jtag probe limited to 6000000 Hz
Jtag frequency : requested 10.00MHz   -> real 6.00MHz
Detail:
Jedec ID          : 0b
memory type       : 40
memory capacity   : 17
RDSR : 0x00
WIP  : 0
WEL  : 0
BP   : 0
TB   : 0
SRWD : 0
Done
```

- 上の出力は実測。`--detect` に `-f` を足すと、つながっているフラッシュも表示する (資料: `main.cpp` の説明は "detect FPGA, add -f to show connected flash")
- **この打ち方は FPGA の SRAM を一度消す。** 出力に `Erase SRAM DONE` と出ていて (実測)、ソースでも Gowin のフラッシュに触る前に必ず SRAM を消している
  (資料: `detect_flash` → `prepare_flash_access` → `eraseSRAM`)。**動いている回路は止まる。情報を見るだけのつもりで打たない**
- 読み終えると openFPGALoader は FPGA に読み直しの命令 (`RELOAD`) を送る (資料: `post_flash_access` → `reset`)。
  フラッシュに入っている回路はこれで動き直すはずだが、今回は動き直したかを見ていない (未確認)。SRAM にだけ書いた回路は戻らないはず (未確認)。
  回路が動いていなければ USB を挿し直す
- 1 行目の `write to flash` は `-f` を付けると出る字で (資料: `main.cpp`)、この打ち方はフラッシュへは書かない。ソースでは ID と状態を読むだけである (資料: `detect_flash`)
- ID の 3 バイト `0B 40 17` は、15-6 で回路から読んだ値と同じ。`0B` がメーカー (XTX)、`40 17` が種類と容量 (64 Mbit) で、XT25F64B に当たる (15-6 の出典)
- `Detected: ...` ではなく `Detail:` の形で出るのは、openFPGALoader のフラッシュの表に `0x0b4017` の行が無いため
  (資料: `spiFlashdb.hpp` にある XTX の行は `0x0b4016` の XT25F32B-S だけ。表に無い ID は `spiFlash.cpp` の `read_id` が 3 バイトをそのまま出す)

### openFPGALoader に無いもの

- **状態レジスタを読むオプション:** `--read-register` は Xilinx 専用 (資料: 説明が "Read Status Register(Xilinx FPGA only)")。
  Gowin の状態レジスタは、書き込みや消去の途中 (主に `--verbose` を付けたとき) に出るだけで、読むだけのオプションは見当たらない (資料: `gowin.cpp` の `displayReadReg` の呼び出し)
- **FPGA の個体番号を読むオプション:** `--read-dna` も Xilinx 専用 (資料: 説明が "Read DNA (Xilinx FPGA only)")
- **フラッシュの固有 ID を読むオプション:** 無い。命令 0x4B は `spiFlash.cpp` に名前 (`FLASH_ROTP`) があるだけで、使われていない (資料)
- **ヘルスチェック:** Gowin 向けの既成のものは見当たらなかった

ここまでの「資料」は、openFPGALoader の v1.1.1 と 2026-12-17 の master (e408369) のソースで見た。`--detect`・`--scan-usb`・`--read-register` の説明は v0.13.1 でも同じ。

## 個別 ID の候補

| 候補 | ボードごとに違うか | 印 |
| --- | --- | --- |
| JTAG の IDCODE (`0x0000081b`) | 違わない。品種の番号で、openFPGALoader はこの値から型番を引く | 資料 |
| JTAG の USERCODE | ビットストリームに書く値なので、同じビットストリームなら同じはず | 未確認 |
| FPGA 自体の個体番号 (Xilinx の Device DNA に当たるもの) | Gowin の GW2A に在るかどうかを資料で確かめられなかった。openFPGALoader の Gowin の命令の一覧にも無い | 未確認 |
| USB のシリアル (`2025030317`) | 8-3 は「ボードごとの番号」と書いているが、このメモでは 2 枚を見比べていない | 未確認 |
| SPI フラッシュの固有 ID (16 バイト) | データシートは「デバイスごとに固有」と書く。手元では 1 枚しか読んでいない | 資料 (同じ系列の別の石)・実測 (1 枚) |

個体の見分けには、SPI フラッシュの固有 ID が一番有力。

## フラッシュの固有 ID

手元の 20K から読めた 16 バイト (実測。3 回読んで 3 回とも同じ):

```text
41 50 35 43 39 39 32 FF FF FF FF 04 00 48 00 3C
```

- **読み方 (実測):** 作者の PC の自作のスクリプト `read_flash_uid.py` で、JTAG を通して SPI フラッシュに直接、命令 0x4B を送った。
  命令のあとにダミーを 4 バイト送り、続く 16 バイトを読む。フラッシュには書き込んでいない。
  スクリプトはこのリポジトリに入れていない。読むときに FPGA の SRAM を消したかどうかは書き留めていない (未確認)
- **命令と長さ (資料):** XTX の XT25F08F (同じ系列の 8 Mbit の石) のデータシート Rev 1.0 に、命令 4Bh の Read Unique ID がある。
  ダミー 4 バイトのあとに、工場で書かれた読み出し専用の 128 ビットの番号が出て、デバイスごとに固有だと書いてある。16 バイトという長さはこれと合う
- **20K の石 (XT25F64B) の資料は開けなかった (未確認)。** 64 Mbit の石でも同じ命令だという根拠は、今のところ上の実測だけ
- **16 バイトの内訳はデータシートに書かれていない (資料)。** 下の表は値を見ての推測

| バイト | 値 | 推測 (未確認) |
| --- | --- | --- |
| 0〜6 | `41 50 35 43 39 39 32` | ASCII で `AP5C992`。ウェハーのロット番号らしい並び |
| 7〜10 | `FF FF FF FF` | 使っていない埋め |
| 11 | `04` | ロットの中のウェハーの番号 |
| 12〜13 | `00 48` | ウェハーの上の位置 X = 72 |
| 14〜15 | `00 3C` | ウェハーの上の位置 Y = 60 |

- 推測のとおりなら、同じロットのボードは前半が同じで、後ろの 5 バイトだけが違う。**個体の見分けには 16 バイト全部を使う**
- 別のボードで値が変わるかは、1 枚しか無いので未確認。2 枚めが手に入ったら見比べる

## 個別 ID が読めると便利なこと

同じビットストリームのまま、ボードごとに違う扱いができる。

- **ボードの見分け:** PC に何枚もつないだとき、どのボードと話しているかを確かめられる。書き込み先やログの取り違えを防げる
- **ネットワークの番号:** イーサネット (FPGA の教科書の 16 章) の MAC アドレスやノードの番号を ID から作れる。MAC にするときは、ローカル管理アドレスのビットを立てて使う
- **個体ごとの校正の値:** 発振器のずれやアナログの部分の誤差をボードごとに測り、ID と対にして PC やフラッシュに残せる
- **配ったボードの台帳:** 教材や大会で配ったボードを ID で控えておけば、不具合の報告や対戦のログがどのボードの物かをたどれる
- **動かすボードを限る:** 控えた ID のボードでだけ動く回路にできる。ただし ID は誰でも読めて、回路も書き換えられるので、強いコピー防止にはならない

## 表示コマンドの案

まだ作っていない。出したい項目と、今分かっている取り方を並べる。

| 項目 | 取り方 | 動いている回路 |
| --- | --- | --- |
| 書き込み器 (USB の番号・シリアル) | `--scan-usb` と同じ読み方 | 止めないはず (未確認) |
| FPGA のメーカー・ファミリー・型番・IDCODE | `--detect` と同じ読み方 (IDCODE を読んで表を引く) | 止めないはず (未確認) |
| フラッシュのメーカー・種類・容量 | `-f --detect` と同じ読み方 (命令 0x9F) | **止まる** (SRAM を消す。実測) |
| フラッシュの固有 ID | 命令 0x4B (自作のスクリプトと同じ読み方) | 未確認 |
| 簡易ヘルスチェック | 上の値を期待値 (IDCODE `0x0000081b`・フラッシュの ID `0B 40 17`) と比べる | 読み方による |

- **状態レジスタ:** ヘルスチェックには、Gowin の JTAG の状態レジスタ (命令 0x41) も使えそうである。
  openFPGALoader は書き込みのあとに 13 番のビット (`Done Final`) を見て `DONE` と出している (資料: `gowin.cpp`)。この読み方が回路を止めないかは未確認
- **回路の中から読む道:** PC から JTAG でフラッシュに触ると、openFPGALoader と同じ道では SRAM が消える。
  15-6 の回路は、動いたままフラッシュの ID (命令 0x9F) を読んで USB シリアルで PC へ送っている。
  同じ形で命令 0x4B を足せば、回路を止めずに固有 ID を出せるはずである (未確認)
- **止まる項目は分ける:** 回路を止める読み方は、既定では走らせず、名指ししたときだけ走らせるのがよい
- 言語と置き場は決めていない

## 確かめていないこと

- 別のボードで、フラッシュの固有 ID と USB のシリアルが変わるか (1 枚しか見ていない)
- XT25F64B のデータシートでの、命令 0x4B と固有 ID の長さ
- 固有 ID の 16 バイトの内訳 (ロット・ウェハー・位置という読みは推測)
- Gowin の GW2A に、FPGA 自体の個体番号があるかどうか
- BL616 が FT2232 に見える仕組み
- `-f --detect` のあと、回路が動き直すか
- `--detect` と `--scan-usb` が、動いている回路に影響しないこと
- 実測のときの openFPGALoader の版

## 出典

- オプションの説明 (`--detect`・`--scan-usb`・`--read-register`・`--read-dna`): openFPGALoader の [main.cpp](https://github.com/trabucayre/openFPGALoader/blob/v1.1.1/src/main.cpp)
- IDCODE の表: [part.hpp](https://github.com/trabucayre/openFPGALoader/blob/v1.1.1/src/part.hpp)。ボードの表: [board.hpp](https://github.com/trabucayre/openFPGALoader/blob/v1.1.1/src/board.hpp)
- フラッシュを読む前に SRAM を消すこと・読み直しの命令・状態レジスタのビット: [gowin.cpp](https://github.com/trabucayre/openFPGALoader/blob/v1.1.1/src/gowin.cpp) と
  [spiInterface.cpp](https://github.com/trabucayre/openFPGALoader/blob/v1.1.1/src/spiInterface.cpp)
- フラッシュの ID の出し方と表: [spiFlash.cpp](https://github.com/trabucayre/openFPGALoader/blob/v1.1.1/src/spiFlash.cpp) と
  [spiFlashdb.hpp](https://github.com/trabucayre/openFPGALoader/blob/v1.1.1/src/spiFlashdb.hpp)
- 命令 4Bh (Read Unique ID) と 128 ビットの番号: XTX の [XT25F08F のデータシート Rev 1.0](https://atta.szlcsc.com/upload/public/pdf/source/20240718/31A150ADB605ACD42FBB474B5E5D2FAA.pdf)
- ボードの仕様 (BL616・GW2AR-LV18QN88C8/I7・64 Mbit のフラッシュ): Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- 道具の入れ方とボードの見つけ方: [8-3](../06-fpga/08-fpga-board/03-tang-nano-20k-first-test.md)。フラッシュの石の名前と、回路からの読み方: [15-6](../06-fpga/15-tang-nano/06-spi-flash-read.md)

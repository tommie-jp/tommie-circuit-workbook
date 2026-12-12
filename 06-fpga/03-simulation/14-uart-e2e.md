---
book: fpga
chapter: 3
id: 3-14
title: プロトコルの E2E 回帰 — UART の字を流して確かめる
tier: 200
source: 自作
board: —
device: SIM
---

# 3-14 プロトコルの E2E 回帰 — UART の字を流して確かめる

ここまでの試験は、回路の入力のピンに値を置き、出力のピンの値を比べた。
通信の回路では、それだけでは足りない。受信・待ち合わせ・送信がつながって、**線に流した字が、線から正しく返ってくるか** を見たい。
入口から出口までを通して試すことを **E2E** (end to end) の試験と呼ぶ。

この題では、7-7 のエコーバック (受けた字を返す回路) を箱のまま使い、C++ で書いた UART の送り手と受け手で字の列を流す。
いくつかの場面 (場合) を表にして毎回まとめて流し、前と同じ結果になるかを確かめる。これを **回帰試験** (regression test) と呼ぶ。
直したつもりの所や別の所を壊していないかを、直すたびに確かめるためのものだ。

この題は組まない題で、実体配線図と Analog Discovery 3 は付けない。PC の中だけで動かす (`device: SIM`)。

## 説明

- テスト対象は 7-7 の `echo_top` (7-1 の `uart_tx` と 7-2 の `uart_rx` を含む)。中を読まなくても、「4800 bps・8N1 の字を受けて返す箱」として扱える
- テストベンチの中に、**C++ の UART の送り手と受け手** を置く。送り手は 1 ビット 16 クロックで `rxd` を動かし、受け手は毎クロック `txd` を見て、
  立ち下がりから 8 クロック後 (スタートビットの真ん中) とそこから 16 クロックごとにビットを読む
- 場合 (case) ごとに、送った字の列と返った字の列を比べる。全部一致し、ストップビットが 1 (フレームエラーが無い) なら PASS
- **既知の失敗** の印を持つ場合は、落ちるのが今の正しい姿だ。落ちれば XFAIL (予想どおりの失敗)、通れば XPASS (直った、または試験が壊れた) と言う。
  回帰試験は「予想と違う結果」の数で合否を言い、終了コードで返す
- クロックは 7-7 と同じ 76,923 Hz (1 クロック 13 µs) で、1 ビットは 16 クロック = 208 µs (4800 bps)

## 流れの図

図 1 は、1 つの場合を流す流れだ。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/03-simulation/plantuml/14-uart-e2e.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 C++ の送り手が rxd に字を流し、C++ の受け手が txd から拾い、送った列と比べる

rectangle "場合の表\n(字の列・字の間・既知の失敗)" as CASES #FFF8E1
rectangle "C++ の送り手\n8N1・16 クロック/ビット" as TX #FFF8E1
rectangle "echo_top (7-7)\nuart_rx → 待ち場所 → uart_tx" as DUT #E6F4EA
rectangle "C++ の受け手\nビットの真ん中で読む" as RX #FFF8E1
rectangle "比べる\nPASS / FAIL / XFAIL / XPASS" as CMP

CASES --> TX
TX --> DUT : rxd
DUT --> RX : txd
RX --> CMP : 返った字の列
CASES --> CMP : 送った字の列
@enduml
```

</details>

## テストベンチ

全体は `sim/14-uart-e2e-tb.cpp`。場合の表と、C++ の受け手を抜き出す。

```cpp
// tb_e2e.cpp (抜き出し)
const std::vector<Case> cases = {
    {"text-gap4",    text, 4, false},       // "Hello, FPGA!\r\n" の 14 字、字の間 4 クロック
    {"all256-gap4",  all,  4, false},       // 0x00〜0xFF の 256 字
    {"text-gap0",    text, 0, false},       // 字の間をあけない
    {"all256-gap0",  all,  0, true},        // 7-7: 字の間が 0 だと 3 字落ちる (既知の失敗)
};

struct Receiver {                           // C++ の UART の受け手
    void step(int line) {                   // 毎クロック txd を渡す
        if (count < 0) {
            if (prev == 1 && line == 0) { count = 0; bit = 0; shreg = 0; }   // スタートビットの頭
        } else {
            count++;
            if (count == kBit / 2 + bit * kBit) {                        // ビットの真ん中 (kBit = 16)
                if (bit >= 1 && bit <= 8) shreg |= line << (bit - 1);
                if (bit == 9) {                                         // ストップビット
                    if (line == 1) got.push_back(shreg);
                    else frame_errors++;
                    count = -1;
                }
                bit++;
            }
        }
        prev = line;
    }
};
```

- 送り手は `{ストップ, データ 8 ビット, スタート}` の 10 ビットを下から順に、1 ビット 16 クロックずつ `rxd` に置く。字の後に `gap` クロックだけ 1 を置く
- 1 つの場合ごとに `rst` を 4 クロック 1 にしてから始める。受け手はリセットの後から動かす (リセット中の `txd` を字と見誤らないため)
- 最後の字を送った後、30 ビットぶん待ってから比べる
- 最初の場合 (`text-gap4`) の、リセット後 6 ms までの `rxd`・`txd` を `trace.txt` に書く。図 2 に使った

## 動かす

7-7 の 3 つのファイルをそのまま使う。

```bash
# WSL2 の bash
E=../07-serial/sim
verilator --lint-only -Wall --top-module echo_top $E/07-echo.v $E/01-uart-tx.v $E/02-uart-rx.v
verilator -Wall --cc --exe --build --top-module echo_top \
          $E/07-echo.v $E/01-uart-tx.v $E/02-uart-rx.v tb_e2e.cpp
./obj_dir/Vecho_top ; echo "終了コード $?"
```

lint はファイル名の `DECLFILENAME` のほかに警告を出さなかった。結果は次のとおりで、終了コードは 0 だった。

```text
PASS  text-gap4      送った  14 字、返った  14 字、フレームエラー 0、err=0
PASS  all256-gap4    送った 256 字、返った 256 字、フレームエラー 0、err=0
PASS  text-gap0      送った  14 字、返った  14 字、フレームエラー 0、err=0
XFAIL all256-gap0    送った 256 字、返った 253 字、フレームエラー 0、err=1、最初の違いは 81 字め (送った 0x51、返った 0x52)
4 件中、予想と違う結果 0 件
```

- 字の間をあけない 14 字 (`text-gap0`) は通った。7-7 の取りこぼしは、遅れが 1 字ぶんたまる 80 字ほど先で起きるので、14 字では起きない
- 256 字 (`all256-gap0`) は 7-7 の結果と同じく 253 字が返り、81 字め (0x51) が抜けた。既知の失敗なので XFAIL で、全体の合否には数えない
- 4 つの場合の全部で、この PC (WSL2) で 0.01 秒かからなかった

### 送信を壊して回帰を落とす

7-1 の `uart_tx` の写しに、1 ビットのクロック数を 1 つ少なく数える間違いを入れた (`sim/14-uart-e2e-bad-tx.v`)。1 ビットが 15 クロック (195 µs) になり、6 % ほど速く送る。

```text
-    localparam integer LAST = DIV - 1;
+    localparam integer LAST = DIV - 2;
```

`uart_tx` をこのファイルに替えて同じ回帰試験を流すと、次のとおりだった。終了コードは 1。

```text
FAIL  text-gap4      送った  14 字、返った  14 字、フレームエラー 0、err=0、最初の違いは 0 字め (送った 0x48、返った 0x88)
FAIL  all256-gap4    送った 256 字、返った 256 字、フレームエラー 0、err=0、最初の違いは 0 字め (送った 0x00、返った 0x80)
FAIL  text-gap0      送った  14 字、返った  14 字、フレームエラー 0、err=0、最初の違いは 0 字め (送った 0x48、返った 0x88)
XFAIL all256-gap0    送った 256 字、返った 256 字、フレームエラー 0、err=0、最初の違いは 0 字め (送った 0x00、返った 0x80)
4 件中、予想と違う結果 3 件
```

- 受け手は 16 クロックごとに読むので、15 クロックのビットに対して 1 ビットごとに 1 クロックずつ遅れて読む。
  8 ビットめを読むころには 8 クロック (半ビット) ずれ、データの最上位にストップビットの 1 が入る (0x00 → 0x80)
- 字の数とフレームエラーだけを見る試験なら、この間違いは通ってしまう。**字の中身まで比べる** のが E2E の役目だ
- 4 つめは XFAIL のままだった。しかし落ち方が違う (253 字・`err=1` ではなく、256 字が全部違う)。
  既知の失敗の印は「落ちる」ことしか見ないので、新しい間違いを隠すことがある。既知の失敗には、落ち方 (返る字の数など) も書いておき、それも比べるのがよい

## 計器の設定

組まない題なので、計器は使わない。正しい回路の `text-gap4` の始めの 5 ms を、`trace.txt` からロジックアナライザの画面と同じ形の図 2 に描き、
UART の読み下し (4800 bps・8N1) を付ける。実機で測った波形ではない。時刻はリセットを外したときを 0 にした。
カーソル X1 は `rxd` の 1 字めのスタートビットの頭 (429 µs)、X2 は `txd` の返しのスタートビットの頭 (2,470 µs) に置いた。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/03-simulation/logic/14-uart-e2e.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 text-gap4 の始め。rxd に H・e を送り、txd から H が返る (4800 bps)
device: generic
window: 5ms
axis: ms
signals:
  rxd: edges 0us=1 429us=0 1261us=1 1469us=0 1885us=1 2093us=0 2301us=1 2561us=0 2769us=1 2977us=0 3185us=1 3393us=0 3809us=1 4225us=0 4433us=1 4693us=0
  txd: edges 0us=1 2470us=0 3302us=1 3510us=0 3926us=1 4134us=0 4342us=1 4602us=0
decode:
  RX: uart rxd baud 4800 8N1 ascii
  TX: uart txd baud 4800 8N1 ascii
cursors: [429us, 2470us]
```

</details>

## 見るべき値

| 見る所 | 値 | 読み方 |
| --- | --- | --- |
| 1 字の長さ | 10 ビット × 208 µs = 2,080 µs | `rxd` の 1 字め 429 µs から 2 字めの頭 2,561 µs までは 2,132 µs (字の間 4 クロック = 52 µs を含む) |
| X1 → X2 | 2,041 µs | 送った字の頭から、返しの頭まで。受信がストップビットの真ん中で字を確定してから送るため、ほぼ 1 字ぶん遅れる |
| 読み下し | RX: `H`・`e`、TX: `H` | 5 ms の窓に入りきるフレームだけが読める |
| 正しい回路の回帰 | PASS 3・XFAIL 1、予想と違う結果 0 件 | 終了コード 0 |
| 送信を壊した回路の回帰 | FAIL 3・XFAIL 1、予想と違う結果 3 件 | 終了コード 1 |

- 7-7 の Verilog のテストベンチでは、同じ遅れを 2,047.5 µs と測っている。送り手の始め方 (クロックの位相) が違うので、1 クロックの半分ほど違う
- 実機の AD3 の Protocol を相手にした回帰は、7-7 で回路を組んでから行う。この題の場合の表は、そのまま実機の試験の手順にも使える

## シミュレーションでの確かめ

Verilator 5.042 で、7-7 の `sim/07-echo.v`・`sim/01-uart-tx.v`・`sim/02-uart-rx.v` (07-serial の sim/) と `sim/14-uart-e2e-tb.cpp` を組んで走らせ直した。
間違えた回路は、`01-uart-tx.v` を `sim/14-uart-e2e-bad-tx.v` に替えて作った。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| 正しい回路の 4 つの場合 | PASS・PASS・PASS・XFAIL (253 字、81 字め、err=1)、終了コード 0 | 同じ | 合った |
| 取りこぼしの字数 | 7-7 と同じ 253 字 | 同じ | 合った |
| 壊した回路 | FAIL 3 件 (0x48 → 0x88、0x00 → 0x80)、XFAIL 1 件 (256 字)、終了コード 1 | 同じ | 合った |
| 図 2 の時刻 | rxd 429 µs、txd 2,470 µs | `trace.txt` と一致 | 合った |
| 図 2 の読み下し | RX `H`・`e`、TX `H` | `check` の読み下しと一致 | 合った |
| lint | `DECLFILENAME` だけ | 同じ | 合った |

## 出典

自作。テスト対象は、この本の 7-1・7-2・7-7 の回路。

参考: [UART (Wikipedia)](https://ja.wikipedia.org/wiki/UART)、[回帰テスト (Wikipedia)](https://ja.wikipedia.org/wiki/%E5%9B%9E%E5%B8%B0%E3%83%86%E3%82%B9%E3%83%88)、[Verilator のマニュアル](https://www.verilator.org/guide/latest/)

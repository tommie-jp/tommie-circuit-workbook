---
book: fpga
chapter: 8
id: 8-18
title: 開いた道具とメーカーの道具で結果を比べる
tier: 200
source: 自作
board: BB
device: FPGA
---

# 8-18 開いた道具とメーカーの道具で結果を比べる

> [!WARNING]
> **この題は半分だけ実行した。** 開いた道具 (yosys・nextpnr・gowin_pack) の側は手元の PC で実際に回して数を取った。
> **メーカーの道具 (Gowin EDA) は手元に入っておらず、一度も走らせていない。** メーカーの道具の欄はすべて「測って書く」で、
> 数を決め打ちしていない。書き込みと、実機での動作の比べも実行していない。

この本は、第 8 章の合成から書き込みまでを**開いた道具** (中身が公開されている道具) で通してきた (8-4)。
FPGA のメーカーも自前の道具を配っていて、Tang Nano 20K の FPGA (GW2AR-18) なら Gowin の **Gowin EDA** である。
同じ Verilog と同じ制約ファイルを両方に通すと、使う LUT の数も、最高の周波数の見積りも同じにはならない。
この題では、比べる物と比べ方を決め、開いた道具の側の数を取る。メーカーの道具の側は、手順を書いて空けておく。
Tang Nano 9K の数は、下の「Tang Nano 9K で組むとき」に畳んである。

Analog Discovery 3 の設定と `logic` の図は入れない (道具の出力を比べるのが主で、信号の形は 8-13 と同じ)。
実体配線図は、2 つの `.fs` を書き込んで 8-13 の 3 つの周波数を測るとき (下の手順の 4) の配線を描く (図2)。

## 2 つの道筋

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/plantuml/18-open-vs-vendor.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 同じ Verilog と .cst から、2 つの道筋でビットストリーム (.fs) を作る

rectangle "Verilog\n+ 制約ファイル (.cst)" as SRC
rectangle "yosys\nsynth_gowin" as Y #E6F4EA
rectangle "nextpnr-himbaechel" as N #E6F4EA
rectangle "gowin_pack\n(Apicula)" as P #E6F4EA
rectangle "Gowin EDA\n(合成・配置配線・\nビットストリーム)" as G #FFF8E1
rectangle ".fs" as FS1
rectangle ".fs" as FS2
rectangle "openFPGALoader\nで書き込む" as L

SRC --> Y
Y --> N
N --> P
P --> FS1
SRC --> G
G --> FS2
FS1 --> L
FS2 --> L
@enduml
```

</details>

| 段 | 開いた道具 (この本) | メーカーの道具 |
| --- | --- | --- |
| 合成 | yosys の `synth_gowin` | Gowin EDA |
| 配置配線 | nextpnr-himbaechel | Gowin EDA |
| ビットストリーム | `gowin_pack` (Apicula。FPGA の中の設定の並びを、メーカーの資料ではなく調べて作った物) | Gowin EDA |
| 書き込み | openFPGALoader | Gowin の Programmer (この本では openFPGALoader に寄せる。8-3) |
| 中の信号を見る | 自分で書く (8-16) | GAO (8-16) |
| 入手 | 無料。OSS CAD Suite にまとめて入る (0-10) | Standard 版はライセンスが要り、Education 版は無料で、対応する FPGA と IP が少ない (Sipeed の手引き) |
| 中身 | 読める | 読めない |

制約ファイル (`.cst`) の書き方は Gowin の物で、nextpnr はそれを読む (8-5)。同じファイルを両方に渡せる。

## 比べる物

| 比べる物 | 開いた道具のどこに出るか | なぜ比べるか |
| --- | --- | --- |
| LUT4・ALU・DFF・ブロック RAM の数 | nextpnr の `Device utilisation` (8-8) | 合成の腕の差が出る。FF の数は回路が決めるので、どちらでも同じはず (8-8) |
| 最高の周波数の見積り | nextpnr の `Max frequency` (9-3) | 遅れのモデルが違う。メーカーの道具はメーカーの遅れの資料で計算する |
| 道具を通す時間 | (手で計る) | 書き直して試す回数に効く |
| 実機で動くか・測った周波数 | AD3 (8-7) | 見積りではなく本物 |

**同じ道具の中でも数は揺れる。** yosys の版で LUT の数が変わり (8-8)、nextpnr は配置の乱数の種 (`--seed`) で最高の周波数が変わる (9-3)。
道具どうしの差を言う前に、片方の中の揺れの大きさを知っておく。

## 開いた道具の側を回す

この章の 3 つの回路の 20K 版 (8-4・8-13・8-16 の `top_…_20k` と `-20k.cst`) を、同じ打ち方 (8-4) で通した。
道具は yosys 0.70+16、nextpnr-himbaechel 0.11.1-179、`--freq 27`。nextpnr は `--seed` を 1・2・3 にして 3 回回した。

```bash
# WSL2 の bash
yosys -p "read_verilog top_div_20k.v clkdiv.v; synth_gowin -family gw2a -top top_div_20k -json div.json"
for s in 1 2 3; do
  nextpnr-himbaechel --json div.json --write div-p$s.json \
      --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27 --seed $s
done
gowin_pack -d GW2A-18C -o div.fs div-p1.json
```

| 回路 | LUT4 | ALU | DFF | BSRAM | 最高の周波数 (seed 1 / 2 / 3) |
| --- | --- | --- | --- | --- | --- |
| 8-4 の点滅 (`top`) | 41 | 26 | 25 | 0 | 286.20 / 284.09 / 350.75 MHz |
| 8-13 の分周 (`top_div_20k`) | 74 | 42 | 21 | 0 | 189.11 / 192.90 / 204.42 MHz |
| 8-16 の中のロジックアナライザ (`top_ila_20k`) | 581 | 210 | 296 | 2 | 170.88 / 165.84 / 176.80 MHz |

- 資源の数は種で変わらなかった (3 回とも同じ)。変わるのは配置と、そこから来る最高の周波数である
- **最高の周波数は種だけで 7〜23 % 揺れた** (8-4 は 284.09〜350.75 MHz、8-13 は 189.11〜204.42 MHz、8-16 は 165.84〜176.80 MHz)。道具どうしでこれより小さい差は、差と言えない
- nextpnr は周波数を 2 度出す。配線の前の `Estimated post-place max frequency` と、配線のあとの `Max frequency` で、上の表は**あとの行**
- `.fs` の大きさは 8-4 と 8-13 が 4,618,824 バイト、ブロック RAM を使う 8-16 が 7,261,512 バイト。中身の詰め方は道具が決めるので、メーカーの道具の `.fs` と大きさが同じとは限らない
- この PC では、どれも合成が 1 秒以下、配置配線 3 回で 8 秒以下、`gowin_pack` が 1 秒以下だった (目安。PC で変わる)

## メーカーの道具の側 — 手順だけ

Gowin EDA は手元に無いので、次の手順で数を取り、上の表の隣に書き足す。

1. Gowin EDA で新しいプロジェクトを作り、FPGA を `GW2AR-LV18QN88C8/I7` にする。
   Sipeed の手引きの表は、Tang Nano 20K をこの型番と `GW2AR-LV18` で示し、Education 版で合成と書き込みができるボードに入れている
   (表の日付は 2023-05-29。手元の版で選べるかを先に確かめる)
2. 上の 3 つの回路の 20K 版の Verilog と `.cst` をそのまま加え、最上位のモジュールの名前を指定する
3. 合成と配置配線を走らせ、資源の表 (LUT・ALU・FF・ブロック RAM) と、タイミングの報告の最高の周波数を写す。27 MHz のクロックの制約の書き方は 9-9 を見る
4. できた `.fs` を openFPGALoader で書き込み (8-4)、8-13 の 3 MHz・1 MHz・100 kHz を AD3 で測って、開いた道具の `.fs` と同じ周波数になるかを見る

| 回路 | LUT | ALU | FF | BSRAM | 最高の周波数 | 実機の周波数 |
| --- | --- | --- | --- | --- | --- | --- |
| 8-4 の点滅 | 測って書く | 測って書く | 測って書く | 測って書く | 測って書く | 測って書く |
| 8-13 の分周 | 測って書く | 測って書く | 測って書く | 測って書く | 測って書く | 測って書く |
| 8-16 のロジックアナライザ | 測って書く | 測って書く | 測って書く | 測って書く | 測って書く | 測って書く |

読むときの注意:

- **FF の数は同じになるはず。** 違えば、どちらかが使わないレジスタを消した (8-23) か、FF を複製した。報告で名前を追う
- **LUT の数は違ってよい。** 数え方も違う。nextpnr の `LUT4` には ALU の数も入っている (8-8)。メーカーの道具の表がどう数えるかを先に読む
- **最高の周波数は、遅れのモデルが違うので、そのままでは比べられない。** どちらも見積りで、本物は実機でしか分からない (9-4 のリングオシレータで FPGA の遅れを測る)
- 27 MHz で使うかぎり、上の 3 つはどちらの道具でも余裕がある (開いた道具の見積りで 6 倍以上) はずである。差が効くのは、PLL で速いクロックを使うとき (8-10) である

### 2 つの `.fs` を測るときの配線

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/18-open-vs-vendor-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図2 配線は 8-13 のまま。i10・i11・i14 を DIO0〜DIO2 へ
board: half
parts:
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky b1 b5 1N5819 cap=above
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, DIO1, DIO2, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - -t30 -- -b30 black
  - AD.GND -- -b27 black
  - AD.DIO0 -- i10 green
  - AD.DIO1 -- i11 yellow
  - AD.DIO2 -- i14 orange
```

</details>

- 8-13 の図3 と同じ配線 (`@ b10`)。IO73・IO74・IO77 はヘッダの並び 01・02・05 で、下の列の 10・11・14 列
- D<sub>1</sub> は USB と電池を同時につないだときの逆流止め (8-3)。`5V` から入れて動くかは未確認
- どちらの `.fs` も同じ配線で測る。書き込むたびに USB-C のケーブルが要る

### Tang Nano 9K で組むとき

<details><summary>9K の開いた道具の数・Gowin EDA の型番・実体配線図 (図3)</summary>

9K (8-2) でも同じ比べができる。開いた道具の側は、9K 版の最上位 (`top`・`top_div`・`top_ila`) と制約ファイル (接尾辞の無い `.cst`) で、次のように打つ。

```bash
# WSL2 の bash
yosys -p "read_verilog top_div.v clkdiv.v; synth_gowin -top top_div -json div.json"
for s in 1 2 3; do
  nextpnr-himbaechel --json div.json --write div-p$s.json \
      --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=top.cst --freq 27 --seed $s
done
gowin_pack -d GW1N-9C -o div.fs div-p1.json
```

| 回路 | LUT4 | ALU | DFF | BSRAM | 最高の周波数 (seed 1 / 2 / 3) |
| --- | --- | --- | --- | --- | --- |
| 8-4 の点滅 (`top`) | 42 | 26 | 25 | 0 | 147.97 / 163.59 / 151.03 MHz |
| 8-13 の分周 (`top_div`) | 75 | 42 | 21 | 0 | 105.33 / 110.83 / 101.61 MHz |
| 8-16 の中のロジックアナライザ (`top_ila`) | 582 | 210 | 296 | 2 | 86.93 / 82.91 / 82.24 MHz |

- 資源の数は 20K とほぼ同じ (LUT4 が 1 つ多いだけ) で、最高の周波数の見積りは 20K の半分ほど。9K と 20K の比べは 15-8
- 種による揺れは 6〜11 %。`.fs` の大きさは 8-4 と 8-13 が 2,069,362 バイト、8-16 が 3,556,722 バイト
- Gowin EDA では FPGA を `GW1NR-LV9QN88PC6/I5` にする。Sipeed の手引きの表は、Tang Nano 9K をこの型番と `GW1NR-9C` で示し、Education 版のボードに入れている
- 27 MHz に対する余裕は、開いた道具の見積りで 3 倍以上

配線は 8-13 の「Tang Nano 9K で組むとき」の図6 に、8-3 と同じ電池の配線を足した物。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/18-open-vs-vendor-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図3 9K。配線は 8-13 のまま。j10〜j12 を DIO0〜DIO2 へ
board: full
parts:
  U1: tang-nano-9k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky c1 c5 1N5819 cap=above
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, DIO1, DIO2, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - -t39 -- -b39 black
  - AD.GND -- -b15 black
  - AD.DIO0 -- j10 green
  - AD.DIO1 -- j11 yellow
  - AD.DIO2 -- j12 orange
```

</details>

</details>

## 見るべき値

開いた道具の側は道具の出力 (測った値ではない)。メーカーの道具の側は「測って書く」。値は 20K の物 (9K は上の畳んだ小節)。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| 3 つの回路の LUT4・ALU・DFF・BSRAM | 上の表 (種で変わらない) | nextpnr 0.11.1-179 |
| 種による最高の周波数の揺れ | 7〜23 % (20K)・6〜11 % (9K) (いちばん低い値に対して) | 同上 (seed 1〜3) |
| `.fs` の大きさ | 4,618,824 バイト (8-4・8-13)・7,261,512 バイト (8-16) | gowin_pack |
| Gowin EDA の資源の数と最高の周波数 | 「測って書く」 | 上の手順 |
| 2 つの `.fs` を書き込んだときの 8-13 の周波数 | 「測って書く」 | AD3 (8-13 の配線) |

## シミュレーションでの確かめ

新しい Verilog は無い。20K は 8-4 の `sim/04-blink-flow-20k.v` `sim/04-blink-flow-blink.v` `sim/04-blink-flow-20k.cst`、
8-13 の `sim/13-divide-for-breadboard-20k.v` `sim/13-divide-for-breadboard-clkdiv.v` `sim/13-divide-for-breadboard-20k.cst`、
8-16 の `sim/16-internal-la-20k.v` `sim/16-internal-la-20k.cst` (と 12-6 の `la` 一式) を、9K は同じ題の接尾辞の無いファイルを、
Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack で通した (2026-12-16)。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| 20K の 8-4 の資源と seed 1〜3 | LUT4 41・ALU 26・DFF 25、286.20・284.09・350.75 MHz | 同じ (IOB 4) | 合った |
| 20K の 8-13 の資源と seed 1〜3 | LUT4 74・ALU 42・DFF 21、189.11・192.90・204.42 MHz | 同じ (IOB 5) | 合った |
| 20K の 8-16 の資源と seed 1〜3 | LUT4 581・ALU 210・DFF 296・BSRAM 2、170.88・165.84・176.80 MHz | 同じ (IOB 9) | 合った |
| 20K の `.fs` の大きさ | 4,618,824・4,618,824・7,261,512 | 同じ | 合った |
| 9K の 8-4 の資源と seed 1〜3 | LUT4 42・ALU 26・DFF 25、147.97・163.59・151.03 MHz | 同じ (IOB 4) | 合った |
| 9K の 8-13 の資源と seed 1〜3 | LUT4 75・ALU 42・DFF 21、105.33・110.83・101.61 MHz | 同じ (IOB 5) | 合った |
| 9K の 8-16 の資源と seed 1〜3 | LUT4 582・ALU 210・DFF 296・BSRAM 2、86.93・82.91・82.24 MHz | 同じ (IOB 9) | 合った |
| 9K の `.fs` の大きさ | 2,069,362・2,069,362・3,556,722 | 同じ | 合った |
| Gowin EDA | (走らせていない) | — | 対象外 |

20K の 8-4 と 8-13 の資源の数は、8-4 (LUT4 41) と 8-16 の表 (LUT4 74) と同じだった。9K の 8-4 は 8-8 の表の `top` の行と同じだった。

## 出典

自作。

- Gowin EDA の Standard 版と Education 版、Tang Nano 20K と 9K の FPGA の型番 (`GW2AR-LV18QN88C8/I7`・`GW1NR-LV9QN88PC6/I5`) と Education 版のボードの表: Sipeed の [Install Gowin IDE](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-Doc/install-the-ide.html)
- Gowin EDA と Programmer の配布: Gowin の [サポートの頁](https://www.gowinsemi.com/en/support/home/)
- 開いた道具: [Yosys](https://github.com/YosysHQ/yosys)・[nextpnr](https://github.com/YosysHQ/nextpnr)・[Apicula](https://github.com/YosysHQ/apicula)・[openFPGALoader](https://github.com/trabucayre/openFPGALoader)

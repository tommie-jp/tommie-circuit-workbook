---
book: fpga
chapter: 9
id: 9-16
title: 配線の遅れつきのシミュレーション — 配置配線の結果を PC で動かし、最高の周波数を当てる
tier: 200
source: 自作
board: —
device: SIM
---

# 9-16 配線の遅れつきのシミュレーション — 配置配線の結果を PC で動かし、最高の周波数を当てる

この題は実体配線図と Analog Discovery 3 の図を付けない。PC のシミュレーションだけの題で、組む物が無いから。比べる実機の値は、9-3 と 11-17 で Tang Nano 20K を使って測った物を使う。

9-3 の見積り (静的タイミング解析、STA) は、回路の中で**一番遅い経路**の遅れから最高の周波数を出す。
11-17 で CPU を実機で回すと、見積りの 1.2〜2 倍の周波数まで動いた。見積りは、その経路をプログラムが通るかどうかを見ないからである。

この題では、**配置配線の済んだ回路を、配線の遅れつきで PC の上で動かす。** 実機に書いたのとまったく同じ回路を、実機と同じプログラムで回す。
信号が何 ps (ピコ秒) 後にどこへ届くかを 1 つずつ計算し、答えが合う一番短い周期を探す。
11-17 の 41 の配置で、実機の限界はこのシミュレーションの 0.99〜1.16 倍 (平均 1.07 倍) だった。見積りに対しては 1.17〜2.02 倍である。

## 材料: 配置配線の結果の 2 つのファイル

nextpnr に `--write pnr.json --sdf pnr.sdf` を付けると、配置配線の結果が 2 つのファイルに出る。

| ファイル | 中身 |
| --- | --- |
| `pnr.json` | どの LUT がどの真理値表を持ち、どの線がどこへつながるか。ALU (桁上げの鎖)・FF・RAM も同じ |
| `pnr.sdf` | 遅れの一覧 (SDF、Standard Delay Format)。配線 1 本ごとの遅れ (`INTERCONNECT`)、部品のピンから出力までの遅れ (`IOPATH`)、FF のセットアップ (`SETUPHOLD`)。単位は ps で、`最小:標準:最大` の 3 つ |

たとえば、下の図1 の FF (DFFP) の所は次のように書いてある (名前は略した)。
CLK から Q までが標準で 216 ps、D のセットアップが 35 ps である。

```text
(INSTANCE s_DFF_..._DFFP_D)
  (IOPATH CLK Q (201:216:231) (201:216:231))
  (SETUPHOLD (posedge D) (posedge CLK) (35:35:35) (10:10:10))
(INTERCONNECT ..._ALU_SUM/SUM ..._LUT3_F/I0 (488:488:488) (488:488:488))
```

TD4 の配置で、配線は 2,811 本、部品は 2,130 個が書いてある。

## 最高周波数を推測する仕組み

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/plantuml/16-ev-sim-1.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam defaultFontName "Noto Sans CJK JP"
left to right direction
rectangle "pnr.json\n(つながりと真理値表)" as J
rectangle "pnr.sdf\n(配線と部品の遅れ)" as S
rectangle "16-ev-net.py\n表に直す" as N
rectangle "16-ev-sim\nイベント駆動で回す" as E
rectangle "16-ev-search.py\n正常動作する周期を二分探索" as Q
J --> N
S --> N
N --> E : 網の表
E --> Q : 指紋
Q --> E : 周期
@enduml
```

</details>

1. 信号が変わったら、行き先のピンごとに「t ps 後に値 v が届く」という予定を積む。t は配線の遅れと、そのピンから部品の出力までの遅れの和
2. 予定を時刻の早い順に取り出し、届いたピンの部品だけを計算し直す。出力が変われば、また先へ予定を積む。変わらなければそこで止まる (**イベント駆動**)
3. FF は、クロックの端より**セットアップの時間だけ前**に届いていた値を取り込む。間に合わなかった値は、そのクロックでは取り込まれない。実機が答えを間違える仕組みと同じである
4. 実機と同じプログラムを 32,768 クロック回し、**指紋** (回した結果を 32 ビットにまとめた値。下の「指紋」) を正解と比べる。正解は、周期を 200 ns と長くして回した値
5. 周期を 1 ps の刻みで詰め、指紋が合う一番短い周期を探す (下の「周期の二分探索」)

扱う部品は、LUT1〜4、MUX2_LUT5〜8、ALU、10 種の FF (非同期のクリアとプリセットを含む)、分散 RAM (RAM16SDP4)、ブロック RAM (SP、幅 9・18 ビット)。
回すのは速いクロックの側だけで、遅いクロック (11-17 の JTAG の 27 MHz の側) の FF は初めの値で止める。そこから入る開始の合図 `go` だけを、8 クロックめに 1 にする。
クロックは全部の FF に同じ時刻に届くとみなす。

道具は [`16-ev-net.py`](sim/16-ev-net.py) (JSON と SDF を網の表に直す)・[`16-ev-sim.cpp`](sim/16-ev-sim.cpp) (シミュレーションの芯、C++ で 280 行)・[`16-ev-search.py`](sim/16-ev-search.py) (周期を探す)。
PicoRV32 の 3 万クロック (約 1,000 万回の信号の変化) が 1〜2 秒で回る。

### 指紋

**指紋は、3 万クロックの間の CPU の動きを 32 ビットの 1 つの値にまとめた物である。** 途中のどこかで計算を間違えたかどうかを、最後に 1 つの値を比べるだけで知るために使う。
長い入力を短い決まった長さの値に縮めるので、**ハッシュの一種**である。回路の試験では、この形 (ずらしながら入力を XOR で混ぜるレジスタ) を MISR (multiple-input signature register) と呼び、縮めた値をシグネチャと呼ぶ。

これは回路の試験の定番の手法である。IC が自分を試験する仕組み (BIST、built-in self-test) では、回路の出力を全部は覚えておけないので、[MISR で縮めたシグネチャ](https://en.wikipedia.org/wiki/Linear-feedback_shift_register)を正解と比べる。
CPU の試験でも、結果を「シグネチャ」にして手本と比べるやり方は定番で、RISC-V の適合試験 ([riscv-arch-test](https://github.com/riscv-non-isa/riscv-arch-test)) がそうである。ただしこちらは縮めず、試験のプログラムがメモリに書いた値をそのまま手本のモデルの値と比べる。

指紋を作るのは、CPU の隣に置いた 32 ビットのレジスタ `sig` で、実機に書く回路にも入っている (11-17 の [`cpu-top.v`](../11-cpu/sim/17-fmax/cpu-top.v))。
毎クロック、`sig` を 1 ビットずらして 4 つのビットの XOR を入れ、そこへ CPU の番地とデータを 1 クロック前に写した値 (`s`) を XOR で混ぜる。

```verilog
sig <= {sig[30:0], sig[31] ^ sig[21] ^ sig[1] ^ sig[0]} ^ s;
```

ほかの確かめ方と比べると、表のとおりである。

| 確かめ方 | 優れている点 | 弱点 |
| --- | --- | --- |
| 最後の計算の答えだけを正解と比べる | 足す回路がほとんど要らない | 途中で信号が違っても、答えに効かなければ分からない。答えを書く共通の置き場が無い CPU (TD4 など) では使えない |
| 毎クロックの信号をすべて記録して比べる | どのクロックのどの線が違ったかまで分かる | 3 万クロック分の置き場が FPGA の中に要る。速いクロックのまま外へ出すこともできない |
| 指紋 (この題) | 途中の 1 クロックの違いも最後の値に残る。足すのは 32 ビットのレジスタ 1 つで、CPU と同じ速いクロックで回せる | どこで違ったかは分からない (合う・合わないだけ)。混ぜていない線の間違いは見えない。たまたま同じ値になることがある |

この題で「どこで違ったか」を言えるのは、シミュレーションの側が網の変化を全部記録できるからである (「タイミング図」の節)。実機の側は、指紋の合う・合わないしか分からない。

「データ」は、CPU の中のレジスタの値そのものではない。**CPU の外へ出る線 (バス) に載った値**で、メモリへ書く値や出力ポートの値である。混ぜる線は CPU ごとに違う (11-17 の `dut-*.v`)。

| CPU | 混ぜる線 |
| --- | --- |
| TD4・TD4X | 入力ポート・プログラムカウンタ・出力ポート (各 4 ビット)。TD4X はフラグ 2 つも |
| CPU8・CPU8i | 番地・メモリへ書く値・出力ポート・書き込みの合図・状態。CPU8i は割り込みの合図 2 つも |
| 6502 | 番地・メモリへ書く値 (書くクロックだけ)・書き込みの合図・命令の頭の合図 |
| 8080 | 番地・メモリへ書く値 (書くクロックだけ)・読み書きの合図 |
| PDP-11 | 番地・メモリへ書く値 (読むクロックは読み出しの合図) |
| RV4・RV8・PicoRV32 (RV32I) | 番地と、メモリへ書く値の上下 16 ビットを入れ替えた物の XOR |

レジスタの値は、番地として使われたときと、メモリやポートへ書かれたときに、はじめて指紋に入る。メモリから読んだ値は混ぜていない (TD4 の入力ポートは混ぜる)。

- 混ぜた値は後のクロックへ残り続ける。途中の 1 クロックでも番地かデータが違えば、最後の `sig` はほぼ必ず違う値になる
- 縮めるので、違う動きがたまたま同じ指紋になることがある (エイリアシング)。その割合は、32 ビットなので約 43 億分の 1 (2 の 32 乗分の 1) と見てよい
- 見えるのは、上の線に出た間違いだけである。レジスタの中だけで起きた間違いも線に出るように、11-17 のプログラムは計算の結果をメモリやポートへ書き出しながら回る
- このシミュレーションでは、回し終えたときの `sig` の 32 個の FF の値を並べて、16 進の 8 けたで出す。実機は、回路の中で `sig` を正解と比べ、間違えた回数を JTAG で読む (11-17)

11-17 の `rv-build.sh` で作る PicoRV32 の配置は `sig` を使わず、プログラムの答え (`code`)・かかったクロック数 (`cyc`)・止まったか (`halt`) の FF の値を並べて比べる。11-17 の実機の測り方に合わせた。

### 周期の二分探索

**答えが合う一番短い周期を、探す範囲を半分ずつに狭めて見つける。** 道具は `16-ev-search.py` である。

1. 周期 200 ns (十分に遅い) で回し、その指紋を正解にする
2. 探す範囲の両端を決める。下の端は 1,000 ps (速すぎて正常動作しない)、上の端は 40,000 ps (合う)。両端がそうならなければ、そこで止める
3. 両端の真ん中の周期で回し、指紋を正解と比べる。合えば上の端を真ん中へ動かす (限界はもっと短い側にある)。合わなければ下の端を真ん中へ動かす
4. 両端の差が 1 ps になるまで 3 を繰り返す。上の端が限界の周期である

1,000〜40,000 ps を 1 ps ずつ試すと 39,000 回かかる。半分ずつに狭めれば 16 回で済む (2 の 16 乗 = 65,536 > 39,000)。1 回が 1〜2 秒なので、1 つの配置が数十秒で終わる。

二分探索は「限界より長い周期は必ず合い、短い周期は必ず正常動作しない」ことを当てにしている。これが崩れる配置もあり、そのときに出る値は合う・合わないの境目の 1 つである (「このシミュレーションが言わないこと」)。

## この手法は新しくない

配置配線の結果に SDF の遅れを載せてイベント駆動で回すことは、**SDF つきのゲートレベルシミュレーション** (タイミングシミュレーション) と呼ばれ、昔からある。この題の道具は、それを小さく作り直した物である。

| 先行の例 | していること |
| --- | --- |
| 商用のシミュレータ (VCS・Xcelium・Questa など) | Verilog の `$sdf_annotate` で SDF の遅れを網に載せて回す |
| FPGA の会社の道具 ([Vivado](https://docs.amd.com/r/en-US/ug900-vivado-logic-simulation) の配置配線後のタイミングシミュレーション、Gowin EDA の配置配線後の網と SDF) | 純正の配置配線の結果と SDF を書き出し、上のシミュレータで回す |
| [Icarus Verilog](https://github.com/steveicarus/iverilog/blob/master/vpi/sdf_parse.y) | オープンソース。SDF の `IOPATH` と `INTERCONNECT` を読む |
| [VTR](https://docs.verilogtorouting.org/en/latest/tutorials/timing_simulation/) (研究用の配置配線) | 配置配線後の網と SDF を書き出し、シミュレータで回す手順がある |
| [GATSPI](https://arxiv.org/abs/2203.06117) | 遅れつきのゲートレベルシミュレーションを GPU で速くする研究 |
| [Razor](https://doi.org/10.1109/MICRO.2003.1253179) (2003 年) | 一番遅い経路はめったに通らないことを使う CPU の研究。最悪の見積りの余裕を削って (電源の電圧を下げて) 回し、取り込みの誤りを検出して直す |

それでも自作したのは、次の 3 つのためである。

- **仕組みを読めるようにする。** 上の 1〜5 が 280 行に収まり、予定の積み方とセットアップの扱いを追える
- **Yosys と nextpnr の Gowin の流れには、そのまま回せる網が無い。** Yosys にはブロック RAM のモデルが無く、nextpnr は足し算を `RAW_ALU_LUT` に詰め直す。iverilog で回すにも、網を作り直す道具が要った (「別のシミュレータと突き合わせる」の節)
- **別の作りの 2 つで検算する。** 自作と iverilog が同じ時刻に同じ値を出せば、どちらの誤りも見つかる

## タイミング図: 間に合う周期と、間に合わない周期

TD4 (11-17、種 0 の配置) を、周期 4.4 ns と 4.3 ns で回した。このシミュレーションの限界は 4,347 ps (230.0 MHz) である。
図1は、59 クロックめに一番遅れて値が決まった経路の網を、シミュレーションの記録からさかのぼって並べた物。
時刻は 59 クロックめの端から測る。59 クロックめの端までは、周期 4.4 ns でも 4.3 ns でも同じ時刻に変わる。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/plantuml/16-ev-sim-2.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam defaultFontName "Noto Sans CJK JP"
title 図1 TD4 の一番遅い経路 (59 クロックめ。時刻はクロックの端からの ps)
scale 500 as 110 pixels
binary "CLK_4400ps" as CLK_4400ps
binary "CLK_4300ps" as CLK_4300ps
binary "Q" as Q
binary "LUT3" as LUT3
binary "MUX7a" as MUX7a
binary "MUX7b" as MUX7b
binary "COUT1" as COUT1
binary "COUT3" as COUT3
binary "SUM" as SUM
binary "D" as D
@0
CLK_4400ps is high
CLK_4300ps is high
Q is high
LUT3 is high
MUX7a is low
MUX7b is low
COUT1 is low
COUT3 is low
SUM is low
D is high
@216
Q is low
@888
LUT3 is low
@1054
MUX7a is high
@1122
MUX7a is low
@1914
COUT1 is high
@1945
MUX7b is high
@1959
COUT1 is low
@2013
MUX7b is low
@2150
CLK_4300ps is low
@2200
CLK_4400ps is low
@2580
COUT3 is high
@2807
COUT3 is low
@2905
COUT1 is high
@2930
SUM is high
@2959
COUT3 is high
@2973
COUT1 is low
@3027
COUT3 is low
@3157
SUM is low
@3309
SUM is high
@3377
SUM is low
@3864
D is low
@4091
D is high
@4243
D is low
@4300
CLK_4300ps is high
@4311
D is high
@4400
CLK_4400ps is high
@4500
highlight 4265 to 4365 #FFF2CC : 取り込む時刻
@enduml
```

</details>

上から、周期 4.4 ns と 4.3 ns のクロック (`CLK_4400ps`・`CLK_4300ps`)、経路の始まりの FF の出力 `Q`、LUT と MUX、ALU の桁上げ (`COUT1`・`COUT3`) と和 (`SUM`)、行き先の FF (DFFP) の `D`。
色を付けた幅の左の端 (4.265 ns) が周期 4.3 ns で、右の端 (4.365 ns) が周期 4.4 ns で値を取り込む時刻である。

- Q が 0.216 ns (CLK→Q の遅れ) に変わり、LUT・MUX・ALU の桁上げの鎖を通って、D が 4.311 ns に正しい 1 に落ち着く。各段の遅れは SDF の値の和である
- 途中で何度も揺れる。59 クロックめに、SUM は 4 回、D も 4 回変わる。桁上げが下の桁から遅れて届くたびに、計算し直した値が出るからで、9-5 のグリッチと同じ物である
- 60 クロックめは Q が変わらないので、桁上げの鎖の途中から 48 ps の短い揺れが来るだけで、D は 7.757 ns に落ち着く。取り込む 8.765 ns まで約 1 ns 余る。一番遅い経路を通るのは、一部のクロックだけである
- FF が値を取り込むのは、端の 35 ps 前。周期 4.4 ns なら 4.365 ns で、D は 1 (間に合う)。周期 4.3 ns なら 4.265 ns で、D は揺れの途中の 0 (間に合わない)。この FF が 0 を取り込み、その先の計算が正常動作しなくなり、指紋が変わる
- 限界を決めたのも同じ FF だった。71 クロックめは桁上げの通り方が違い、D が 1 ps 遅い 4.312 ns に落ち着く。4.312 + 0.035 = 4.347 ns が、二分探索の限界 4,347 ps (4.347 ns ちょうどで合い、1 ps 短いと 71 クロックめで正常動作しなくなる) と一致する

見積り (STA) では、この経路は見えても、**値がいつ落ち着くか**と、**途中の揺れ**は見えない。プログラムが経路を通らないクロックでは、遅れは効かない。

## 別のシミュレータと突き合わせる

このシミュレーションは自作なので、作りの誤りで変化の時刻がずれていないかを、別の作りのシミュレータと比べた。

- **相手**: 同じ `pnr.json` と `pnr.sdf` を一から読み直し、Verilog の網にした物を iverilog で回す。部品の働きは Yosys の Gowin の部品のモデル (`cells_sim.v`) を使う。ブロック RAM だけは Yosys にモデルが無いので、Gowin のシミュレーション用ライブラリ (`prim_sim.v`) の `SPX9` を使う
- **遅れ**: 各ピンの前に、同じ遅れを入れた遅れの部品を置く (輸送遅れ。細いパルスも通す)。FF は、クロックと入力を同じだけ遅らせて、出力が端から CLK→Q の後に変わるようにした
- **ALU の詰め物**: nextpnr は、片方の入力が定数の足し算を、`RAW_ALU_LUT` という 16 ビットの値に詰め直す。これは nextpnr の `pack_luts.cc` の表から元の足し算に戻した。シミュレーションの側は、詰めた値のビットを直に読んでいる (読み方が別)
- **比べ方**: 網が変わった時刻と値をすべて書き出し、網ごと・時刻ごとに突き合わせる。同じ時刻に何度も変わった網は、その時刻の最後の値を見る

結果は表1のとおり。CPU 8 種、18 通りで、すべての変化が 1 ps まで一致した。限界より短い (正常動作しない) 周期でも同じである。

表1 突き合わせの結果 (11-17 の配置)

| CPU | 周期 (遅れ) | クロック数 | 網の変化の数 | 一致 |
| --- | --- | --- | --- | --- |
| TD4 | 5 ns (標準)・4 ns (標準)・5 ns (最大) | 400〜3,000 | 61,327・494,655・323,553 | 全部 |
| CPU8 | 9 ns・7 ns (標準) | 2,000 | 690,863・614,233 | 全部 |
| CPU8i | 9 ns (最大) | 2,000 | 954,144 | 全部 |
| 6502 | 15 ns・11 ns (標準) | 2,000 | 1,621,656・1,642,249 | 全部 |
| 8080 | 12 ns・7 ns (標準) | 2,000 | 291,270・291,270 | 全部 |
| PDP-11 | 13 ns・8 ns (標準)・12 ns (最大) | 2,000 | 1,074,153・105,072・1,071,109 | 全部 |
| RV8 | 9 ns・6 ns (標準) | 3,000 | 565,119・156,276 | 全部 |
| PicoRV32 (総和) | 8 ns・5 ns (標準)・8 ns (最大) | 3,000 | 929,132・66,024・931,378 | 全部 |

比べ方が違いを見落とさないかも試した。TD4 の Verilog の網で、遅れの部品 1 つ (815 ps) を 816 ps に変えると、148 か所の変化が食い違った。

この突き合わせで確かめたのは、**同じ遅れの決め方のもとで、計算に誤りが無いこと**である。遅れの決め方 (SDF の値、クロックが同時に届くこと、輸送遅れ) が実機に合っているかは、実機と比べる (次の節)。

## 実機と比べる

11-17 で実機の「失敗 0 の最高」を測った CPU で、限界を比べた (詳しい表は 11-17 の[おまけ](../11-cpu/17-picorv32-fpga/README.md))。

| | 実機 ÷ 見積り (STA) | 実機 ÷ このシミュレーション (標準の遅れ) |
| --- | --- | --- |
| 41 の配置の幅 | 1.17〜2.02 | 0.99〜1.16 |
| 平均 | — | 1.07 |

- このシミュレーションは、見積りよりずっとよく当たる。実機は平均で 7 % 速い。温度・電圧・個体の違いと、SDF の値の丸めが入っていない
- 最大の遅れで計算しても、PDP-11 は見積りの 1.72〜1.77 倍、6502 は 1.31〜1.37 倍まで動いた。一番遅い経路を、プログラムが通っていない
- プログラムによる違いも出る。RV8 は、プログラムが違うと実機で 112 MHz と 144 MHz、このシミュレーションで 100 MHz と 135 MHz だった。見積りはプログラムを見ないので、この違いを出せない

## このシミュレーションが言わないこと

- **ふだん使うクロックは、見積りの内側にする。** このシミュレーションの限界は「このプログラムで、この配置なら」の値で、別のプログラムは遅い経路を通るかもしれない
- クロックの配線の遅れ (FF ごとのずれ) とホールドは入れていない
- 遅れは SDF の値で固定。温度と電圧で変わる分は入らない
- 周期を詰めても、失敗が単調に増えるとは限らない。82 回の探索のうち 6 回で、境目より短い周期でも指紋が合う所があった

## 見るべき値

| 項目 | 値 | どこで得たか |
| --- | --- | --- |
| TD4 (種 0) の限界 | 4,347 ps (230.0 MHz) | シミュレーションの値 |
| 図1 の D が落ち着く時刻 | 4.311 ns | シミュレーションの値 (iverilog も同じ) |
| D のセットアップ | 35 ps | SDF の値 |
| 4.3 ns と 4.4 ns の取り込みの時刻 | 4.265 ns・4.365 ns | 計算値 |
| 実機 ÷ シミュレーション | 0.99〜1.16 (平均 1.07) | 実機の値 (11-17) ÷ シミュレーションの値 |
| 別のシミュレータとの突き合わせ | 18 通りで全部一致 | シミュレーションの値 |

## シミュレーションでの確かめ

この題の数は、すべて上の道具を回して得た。g++ 13・Python 3.12・Yosys 0.70・nextpnr-himbaechel 0.11.1-179・iverilog 14.0 (devel)。
配置は 11-17 の `cpu-build.sh` で作る (TD4 の種 0)。

```bash
# WSL2 の bash (06-fpga/09-timing/sim で打つ)
(cd ../../11-cpu/sim/17-fmax && OUT=/tmp/cpu sh cpu-build.sh td4)   # 配置配線 (pnr.json と pnr.sdf)
python3 16-ev-search.py /tmp/cpu/td4/s0 typ                          # 限界を探す
OUT=/tmp/xcheck bash 16-xcheck.sh /tmp/cpu/td4/s0 4300 3000 typ      # iverilog と突き合わせる
```

突き合わせの道具は [`16-xcheck-net.py`](sim/16-xcheck-net.py) (Verilog の網に直す)・[`16-xcheck-cmp.py`](sim/16-xcheck-cmp.py) (記録を比べる)・[`16-xcheck.sh`](sim/16-xcheck.sh)。
ブロック RAM のある配置は、Gowin の `prim_sim.v` の場所を `GOWIN_PRIM_SIM` に入れる (Gowin EDA に入っている。教科書には入れていない)。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| TD4 (種 0) の限界 | 4,347 ps | 4,347 ps = 230.0 MHz | 合った |
| 4.4 ns の一番遅い入力 | — | 4,371 ps (取り込みに間に合う) | — |
| 図1 の経路 (59 クロックめ) | 4.311 ns に 1 | 4.311 ns に 1。4.3 ns では 4.265 ns に 0 を取り込む | 合った |
| 限界を決めた所 | 71 クロックめに 4.312 ns | 4,346 ps で最初に正常動作しなくなるのは 71 クロックめの同じ FF。D は 4.312 ns に 1 | 合った |
| 突き合わせ (TD4、4.3 ns、3,000 クロック) | 全部一致 | 486,092 の変化が全部一致 | 合った |

確かめていない数: 温度と電圧を変えたときの実機の限界、クロックの配線の遅れを入れたときの差。

## 出典

自作。

- 配置配線と SDF の書き出し: [nextpnr](https://github.com/YosysHQ/nextpnr) (nextpnr-himbaechel 0.11.1-179)
- `RAW_ALU_LUT` などの ALU の詰め方: nextpnr の [`himbaechel/uarch/gowin/pack_luts.cc`](https://github.com/YosysHQ/nextpnr/blob/master/himbaechel/uarch/gowin/pack_luts.cc)
- ALU の 16 ビットの値の意味: [Apicula](https://github.com/YosysHQ/apicula) の `chipdb.py`・`gowin_pack.py`
- 部品のモデル: Yosys の [`techlibs/gowin/cells_sim.v`](https://github.com/YosysHQ/yosys/blob/main/techlibs/gowin/cells_sim.v)。ブロック RAM は [Gowin EDA](https://www.gowinsemi.com/en/support/download_eda/) の `prim_sim.v`
- 突き合わせのシミュレータ: [Icarus Verilog](https://steveicarus.github.io/iverilog/)
- 指紋 (MISR とシグネチャ): Wikipedia の [Linear-feedback shift register](https://en.wikipedia.org/wiki/Linear-feedback_shift_register) (BIST の出力を縮める使い方)、RISC-V の適合試験 [riscv-arch-test](https://github.com/riscv-non-isa/riscv-arch-test)
- 先行の例 (「この手法は新しくない」の表): [Vivado Design Suite User Guide: Logic Simulation (UG900)](https://docs.amd.com/r/en-US/ug900-vivado-logic-simulation)・Icarus Verilog の [`vpi/sdf_parse.y`](https://github.com/steveicarus/iverilog/blob/master/vpi/sdf_parse.y)・VTR の [Post-Implementation Timing Simulation](https://docs.verilogtorouting.org/en/latest/tutorials/timing_simulation/)・[GATSPI](https://arxiv.org/abs/2203.06117) (Zhang ほか、2022 年)・[Razor](https://doi.org/10.1109/MICRO.2003.1253179) (Ernst ほか、MICRO 2003)
- SDF の形: [IEEE 1497](https://standards.ieee.org/ieee/1497/2160/)
- 見積り: 9-3。実機の測定: 11-17

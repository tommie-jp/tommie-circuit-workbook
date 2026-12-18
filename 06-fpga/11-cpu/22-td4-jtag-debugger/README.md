# おまけ: JTAG の仕組み — IR で相手を選び、DR でビットを押し出す

[11-22 TD4 を JTAG で止めて中を見る](../22-td4-jtag-debugger.md) のおまけ。題ではないので、目次と進み具合の表には出ない。

11-22 は、書き込みに使う JTAG の線で TD4 を止め、レジスタを読み書きした。同じ線が、書き込みにも、FPGA の ID を読むのにも、自作の回路と話すのにも使える。
ここでは、なぜそうできるのかを 4 枚の図で見る。JTAG の決まりは IEEE 1149.1 で、Tang Nano 20K の FPGA (GW2AR-18) もこれに従う。

## 1. 口の中身 — 命令で DR を選ぶ

JTAG の線は 4 本 (TCK・TMS・TDI・TDO) である。FPGA の中で、この 4 本は **TAP** (Test Access Port) という口につながる。
TAP の中には、命令の番号を入れる **IR** (命令レジスタ) と、データを入れる **DR** (データレジスタ) の候補がいくつもある。
**IR に入れた番号で、TDI と TDO の間につながる DR が 1 本だけ選ばれる。** 線は 4 本のままで、話す相手が替わる。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/11-cpu/22-td4-jtag-debugger/plantuml/README-1.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 TAP の中身。IR の番号で、TDI と TDO の間につながる DR が替わる

rectangle "PC\n(OpenOCD)" as PC #FFFFFF

rectangle "FPGA (GW2AR-18)" {
  rectangle "TAP の口 (4 本)\nTCK: クロック\nTMS: 状態を進める\nTDI: 入るビット\nTDO: 出るビット" as PINS #FFFFFF
  rectangle "TAP コントローラ\n(16 状態の状態機械)\nTMS で状態を選ぶ" as CTRL #E3F2FD
  rectangle "IR (命令レジスタ)\n8 ビット" as IR #E3F2FD

  rectangle "DR の候補 (どれか 1 本だけが TDI-TDO 間につながる)" as DRS {
    rectangle "BYPASS\n1 ビット" as BYP #F5F5F5
    rectangle "IDCODE\n32 ビット\n0x0000081b" as IDC #F5F5F5
    rectangle "バウンダリスキャン\n(足ごとに 1 段)" as BSR #F5F5F5
    rectangle "設定用\n(書き込み・リードバック)" as CFG #FDECEA
    rectangle "ユーザー用 0x42・0x43\n→ GW_JTAG → 自作回路" as USR #E6F4EA
  }
  rectangle "TDO の切り替え\n(IR の番号で選ぶ)" as MUX #E3F2FD
}

PC -right-> PINS : USB → JTAG
PINS --> CTRL : TCK・TMS
CTRL --> IR : IR スキャン中
CTRL --> DRS : DR スキャン中\n(Capture・Shift・Update)
IR --> MUX : 命令の番号
PINS --> BYP : TDI
PINS --> IDC : TDI
PINS --> BSR : TDI
PINS --> CFG : TDI
PINS --> USR : TDI
BYP --> MUX
IDC --> MUX
BSR --> MUX
CFG --> MUX
USR --> MUX
MUX --> PINS : TDO
@enduml
```

</details>

| 命令の種類 | 例 | 選ばれる DR | 決めている所 |
| --- | --- | --- | --- |
| 規格で決まった命令 | `BYPASS`・`IDCODE`・`SAMPLE`・`EXTEST` | 1 ビットの素通し・ID の 32 ビット・足の値 | IEEE 1149.1 |
| 設定用の命令 | 書き込み・消去・リードバック | 設定メモリ・SPI フラッシュへの道 | メーカー |
| ユーザー用の命令 | Gowin の 0x42 (ER1)・0x43 (ER2) | **自分で作った回路のシフトレジスタ** | 番号はメーカー、中身は使う人 |

8-3 で `openFPGALoader --detect` が読んだ `0x0000081b` は、IDCODE の DR の中身である。書き込みは設定用の命令を使う。
11-22 のデバッガはユーザー用の命令を使う。ユーザー用の命令を選ぶと、DR は TAP の中ではなく FPGA の論理の側にある。
TAP の信号を論理の側に渡す部品が `GW_JTAG` で、Xilinx の `BSCANE2`、Intel の Virtual JTAG も同じ役目をする。

LUT の中身 (真理値表) は設定メモリの側にあり、ユーザー用の命令では見えない。11-22 で読めるのは、自分で番地を付けて配線したフリップフロップとメモリだけである。

## 2. TAP コントローラ — TMS で 16 の状態を渡る

TAP コントローラは 16 の状態を持つ状態機械である。TCK の立ち上がりごとに TMS を 1 ビット読み、次の状態へ移る。
**TMS の 0 と 1 の並びだけで、「いま IR を扱うか DR を扱うか」と「取り込む・送る・確定する」を選ぶ。**

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/11-cpu/22-td4-jtag-debugger/plantuml/README-2.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title 図2 TAP コントローラの 16 状態。矢印の数字は TCK の立ち上がりで読む TMS の値

state "Test-Logic-Reset\n(TMS=1 を 5 回で必ずここ)" as TLR
state "Run-Test/Idle\n(待つ所)" as RTI

state "DR の列 (データ)" as DRCOL {
  state "Select-DR-Scan" as SDR
  state "Capture-DR\n(値を取り込む)" as CDR #E6F4EA
  state "Shift-DR\n(1 TCK で 1 ビット送る)" as SHDR #E6F4EA
  state "Exit1-DR" as E1DR
  state "Pause-DR" as PDR
  state "Exit2-DR" as E2DR
  state "Update-DR\n(値を確定する)" as UDR #E6F4EA
}

state "IR の列 (命令)" as IRCOL {
  state "Select-IR-Scan" as SIR
  state "Capture-IR" as CIR #E3F2FD
  state "Shift-IR\n(命令の番号を送る)" as SHIR #E3F2FD
  state "Exit1-IR" as E1IR
  state "Pause-IR" as PIR
  state "Exit2-IR" as E2IR
  state "Update-IR\n(命令を切り替える)" as UIR #E3F2FD
}

[*] --> TLR : 電源投入
TLR --> TLR : 1
TLR --> RTI : 0
RTI --> RTI : 0
RTI --> SDR : 1

SDR --> CDR : 0
SDR --> SIR : 1
CDR --> SHDR : 0
CDR --> E1DR : 1
SHDR --> SHDR : 0
SHDR --> E1DR : 1
E1DR --> PDR : 0
E1DR --> UDR : 1
PDR --> PDR : 0
PDR --> E2DR : 1
E2DR --> SHDR : 0
E2DR --> UDR : 1
UDR --> RTI : 0
UDR --> SDR : 1

SIR --> CIR : 0
SIR --> TLR : 1
CIR --> SHIR : 0
CIR --> E1IR : 1
SHIR --> SHIR : 0
SHIR --> E1IR : 1
E1IR --> PIR : 0
E1IR --> UIR : 1
PIR --> PIR : 0
PIR --> E2IR : 1
E2IR --> SHIR : 0
E2IR --> UIR : 1
UIR --> RTI : 0
UIR --> SDR : 1
@enduml
```

</details>

- **IR の列と DR の列は同じ形をしている。** 要所は Capture (取り込む)・Shift (送る)・Update (確定する) の 3 つで、図では色を付けた
- **TMS=1 を 5 回送れば、どの状態からでも Test-Logic-Reset に戻る。** PC は、相手がいまどの状態にいるか分からなくても、ここから始められる
- Pause は、送る側の都合でシフトを一時止めるための状態である。長いビット列を、送る側の手持ちが切れるたびに区切って送れる

OpenOCD の `irscan` と `drscan` は、この状態の渡り方を TMS の並びに直して送る。使う人が TMS を 1 ビットずつ書くことは無い。

## 3. 1 回のやり取り — 11-22 の 40 ビット

11-22 のデバッガ (`tests/fpga-hw/rtl/hw-jtag.v`) は、ユーザー用の命令を 2 つ使う。
**0x43 (ER2) で `{番地, 値}` の 40 ビットを送り、0x42 (ER1) で `{番地, 値}` の 40 ビットを読む。** 番地の一番上のビットが 1 なら書く。
台本 (`tests/fpga-hw/hw_jtag.py`) が OpenOCD に送るのは、`irscan gw.tap 0x43` → `drscan` → `irscan gw.tap 0x42` → `drscan` の 4 つである。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/11-cpu/22-td4-jtag-debugger/plantuml/README-3.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title 図3 ユーザー用の命令で、番地を送ってから値を読む (11-22 の 40 ビット)

participant "PC\n(OpenOCD)" as PC
participant "TAP\nコントローラ・IR" as TAP
participant "GW_JTAG" as GJ
participant "自作の\nシフトレジスタ\n(40 ビット)" as SR
participant "hw_jtag_bus\n→ td4_debug" as BUS

== 1 往復め: 0x43 (ER2) で {番地, 値} を送る ==
PC -> TAP : irscan 0x43\n(Shift-IR で 8 ビット)
TAP -> GJ : Update-IR: enable_er2 が立つ
PC -> TAP : drscan 40 ビット
TAP -> GJ : Shift-DR の印 (40 TCK)
PC -> SR : TDI から {番地, 値} を 1 ビットずつ
TAP -> GJ : Update-DR の印
SR -> BUS : 番地を渡す。一番上のビットが 1 なら値を書く
BUS -> BUS : 27 MHz の側で、その番地の値を\n{番地, 値} として控える (snap)

== 2 往復め: 0x42 (ER1) で {番地, 値} を読む ==
PC -> TAP : irscan 0x42
TAP -> GJ : Update-IR: enable_er1 が立つ
PC -> TAP : drscan 40 ビット
TAP -> GJ : Capture-DR の印
BUS -> SR : 控えた {番地, 値} を取り込む
TAP -> GJ : Shift-DR の印 (40 TCK)
SR --> PC : TDO から {番地, 値} を 1 ビットずつ\n(TDI からは 0 を送る)

note over PC, BUS
  Shift-DR では、送るのと受けるのが同時に起こる。シフトレジスタを 1 周回すと、
  入れたビットが中に残り、中にあったビットが外へ出る。読むときに送る 0 は捨てられる
end note
@enduml
```

</details>

値は 1 往復めの直後に控えるので、書いたときは書いた後の値が返る。番地も付いて返るので、PC は「どの番地の値か」を取り違えない。11-22 の「仕組み」で、レジスタを 32 ビットの 1 語にまとめて読むのは、
この 1 回のやり取りで全部を同じ時刻に控えるためである。

## 4. 1 ビットの送り方 — 立ち上がりで読み、立ち下がりで出す

Shift-DR の間、TCK の 1 周期で 1 ビットずつ進む。IEEE 1149.1 は、**TDI と TMS を TCK の立ち上がりで読み、TDO を立ち下がりで変える**と決めている。
PC の側は、TDO が変わってから半周期おいて、次の立ち上がりで読める。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/11-cpu/22-td4-jtag-debugger/plantuml/README-4.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam defaultFontName "Noto Sans CJK JP"
title 図4 Shift-DR で 3 ビット送る。TDI と TMS は TCK の立ち上がりで読まれ、TDO は立ち下がりで次のビットに変わる

binary "TCK" as TCK
binary "TMS" as TMS
concise "TAP の状態" as ST
concise "TDI (PC → FPGA)" as TDI
concise "TDO (FPGA → PC)" as TDO

@0
TCK is low
TMS is low
ST is "Select-DR"
TDI is "-"
TDO is "-"
@10
TCK is high
ST is "Capture-DR"
@20
TCK is low
@30
TCK is high
ST is "Shift-DR"
@40
TCK is low
TDI is "a0"
TDO is "b0"
@50
TCK is high
@60
TCK is low
TDI is "a1"
TDO is "b1"
@70
TCK is high
@80
TCK is low
TDI is "a2"
TDO is "b2"
TMS is high
@90
TCK is high
ST is "Exit1-DR"
@100
TCK is low
TDI is "-"
TDO is "-"
@110
TCK is high
ST is "Update-DR"
@120
TCK is low
@enduml
```

</details>

- 最後のビット (a2) は TMS=1 と一緒に送る。その立ち上がりで a2 が入り、同時に Shift-DR を抜けて Exit1-DR へ移る。抜けるための余分な 1 周期は要らない
- 横軸は TCK の順番を示すだけで、時間の値ではない。実機の TCK の速さは OpenOCD の設定で決まり、この図では測っていない
- 11-22 の回路は、`GW_JTAG` から受けた TDI を**立ち下がりで**受けている (`hw-jtag.v`)。立ち上がりで受けると、配置によってビットが化けた (`tests/fpga-hw/README.md`)。
  規格の上の読み方 (図4) と、FPGA の論理の側での受け方は別の話である

## 確かめていないこと

- IR が 8 ビット・IDCODE が `0x0000081b`・ユーザー用の命令が 0x42 と 0x43 なのは、8-3 と 11-22 の実機の表示と台本から取った。Gowin の資料では確かめていない
- 図4 は IEEE 1149.1 の決まりを描いた物で、Tang Nano 20K の線の波形は計器で見ていない

## 出典

- JTAG の全体と TAP の状態機械: Wikipedia の [JTAG](https://en.wikipedia.org/wiki/JTAG)
- Tang Nano 20K の `GW_JTAG` とユーザー用の命令: 11-22 の出典の [JTAG on the Tang Nano 20k](https://retroramblings.net/?p=2042) (retroramblings.net)
- 11-22 のやり取りの形: [`tests/fpga-hw/rtl/hw-jtag.v`](../../../tests/fpga-hw/rtl/hw-jtag.v) と [`tests/fpga-hw/hw_jtag.py`](../../../tests/fpga-hw/hw_jtag.py)

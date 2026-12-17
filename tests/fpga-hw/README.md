# Tang Nano 20K の実機テスト

**作者が題を確かめるための道具。** 教科書を読むのに、これを動かす必要は無い。中のロジックアナライザの仕組みは 8-16 と 12-6 で扱う。

題の回路を Tang Nano 20K に書き込み、FPGA が数えた値をボードの USB シリアルで受けて、PC で合否を決める。
LED を目で数える代わりで、バッチでも AI でも回せる。ボードが要るので `npm run all` と CI には入れない。

```bash
# WSL2 の bash (リポジトリの根で)
npm run fpga:hw                  # 全部の題 (長い 3 つを除く)
npm run fpga:hw -- 9-8-long 15-3-wait 16-5-clk   # 長い物。名指ししたときだけ回る (約 80 秒・約 4 分・約 2 分)
npm run fpga:la                  # 中のロジックアナライザで波形を照合する題を全部 (7-2・7-10・9-8・10-2・10-3・10-4・10-13・16-5)
npm run fpga:hw -- 2-7 8-26      # 題を選ぶ
npm run fpga:hw -- 2-7 --broken  # わざと壊した回路。不合格になるのが正しい
npm run fpga:hw -- --build-only  # ビットストリームを作るだけ (ボード無しで回る)
npm run fpga:test                # この道具の試験 (ボード無しで回る)
```

要る物は OSS CAD Suite (8-3 の 2) と pyserial。書くのは SRAM だけで、電源を入れ直すと元の回路に戻る。

## 結果

| 表示 | 終了コード | 意味 |
| --- | --- | --- |
| 合格 | 0 | 全部の数が期待値に合った |
| 不合格 | 1 | 回路IDとビルドIDは合ったが、数が合わないか、回路が答えない |
| 測れない | 2 | ビルド・書き込み・USB の失敗か、別の回路が動いている。回路の良し悪しは分からない |

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/tests/fpga-hw/plantuml/README-1.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam ConditionEndStyle hline
title 図1 1 題の流れ。回路の良し悪しを言えるのは、回路IDとビルドIDが合ってから

start
:中身と Yosys・nextpnr の版からビルドIDを計算;
if (同じビルドIDの .fs がある?) then (ある)
  :前の .fs を使う;
else (無い)
  :yosys → nextpnr → gowin_pack;
endif
:openFPGALoader で SRAM に書く;
:回路IDとビルドIDを読む;
if (書いた回路の ID と同じ?) then (はい)
  :題の check\n数を読み、期待値と比べる;
  if (道具・USB・治具は正常?) then (はい)
    if (数が全部合う?) then (はい)
      :<back:#C8E6C9>合格 (0)</back>;
    else (いいえ・答えない)
      :<back:#FFCDD2>不合格 (1)</back>;
    endif
  else (いいえ)
    :<back:#FFE0B2>測れない (2)</back>;
  endif
else (違う・来ない)
  :<back:#FFE0B2>測れない (2)</back>;
endif
stop
@enduml
```

</details>

記録は `out/fpga-hw/<id>.json`、ビルドの記録は `out/fpga-hw/build/` に残る。中身の同じ回路は作り直さない。

`npm run fpga:hw` は、ロジックアナライザを使わない題も含めて全部を回す。`SLOW = True` の題は名指ししたときだけ回す。どちらも最後に「まとめ」の 1 行を出す。

3 題 (2-7・8-26・15-9) は 2026-12-16 に手元の 20K で合格し、`--broken` では 3 題とも不合格になった。ビルド済みなら 3 題で約 30 秒。

## 仕組み

- FPGA は 1 秒に 1 回 `@T id=2-7 build=0x… period=0x…` の行を送る (`rtl/hw-report.v`)。`id` が回路ID (題の番号)、`build` がビルドID。数は 16 進 8 桁。**FPGA は合否を言わない**
- ビルドIDは、Verilog と制約ファイルなどの中身から作る印。書いた物と違えば「測れない」にする (前の回路が残ったまま合格にしない)
- もともと UART で話す回路は、15-9 では `hw_handover` が先に回路IDとビルドIDを送り、PC から 1 字届いたら回路の `txd` につなぎ替える。8-26 は JTAG で読む (次の節)
- 本文の回路は変えない。端子や監視を足すのは `rtl/` の包みの側

## JTAG の窓口 (8-26)

題が UART を使うとき、回路IDとビルドIDと測った数は JTAG で読む。題の `rxd`・`txd` は、初めからボードの USB シリアルにつないだままにできる。
USB のケーブルは 1 本で足り、書き込みの石 (BL616) が両方を受け持つ。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/tests/fpga-hw/plantuml/README-2.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図2 USB 1 本の中に、題の UART と、数を読む JTAG が別々に通る

rectangle "PC" as PC #E8F0FE {
  rectangle "シリアルポート\n256 字を送って受ける" as SER
  rectangle "OpenOCD\n番地を送って値を読む" as OCD
}
rectangle "BL616\n(USB ⇔ UART・JTAG)" as BL #F3E5F5
rectangle "FPGA" as FPGA {
  rectangle "題の回路\n256 字のエコー" as DUT #E6F4EA
  rectangle "hw_line × 2\n立ち下がりの回数\n一番短い 0 の幅" as LINE #FFF8E1
  rectangle "GW_JTAG と hw_jtag\n回路IDとビルドID\n測った数" as JTAG #FFF8E1
}

SER <--> BL : USB
OCD <--> BL : USB
BL <--> DUT : UART\n(rxd・txd)
BL <--> JTAG : JTAG
DUT --> LINE : rxd と txd を見る
LINE --> JTAG : 数
@enduml
```

</details>

- `rtl/hw-jtag.v` の `hw_jtag` に値を並べ、`cases/` の `JTAG` に同じ順で名前を書く。PC は OpenOCD (OSS CAD Suite に入っている) で読む
- `hw_line` が `rxd` と `txd` の立ち下がりの回数と、一番短い 0 の幅を測る。字が返らないとき、この数で分ける:
  FPGA に届いていないか、FPGA は送ったのに PC に届いていなければ「測れない」。届いたのに FPGA が正しく答えなければ「不合格」(図3)
- FPGA からは送れない。PC が読みに行く。書き込み (openFPGALoader) と同時には使えない
- **TCK は `BUFG` に載せ、入力は立ち下がりで受ける。** どちらかを欠いた回路は、配置によってビットが化けた。nextpnr の報告では合格だったので、合成が通っただけでは信用しない
- OpenOCD を使うと `/dev/ttyUSB0` (JTAG 側) が消え、USB を挿し直すまで戻らない。UART の側と、openFPGALoader の書き込みには響かない
- 書くときは IR `0x43` で {番地, 値} の 40 ビットを送る (`hw_jtag_bus`)。番地の一番上のビットが 1 なら書く。使うのは TD4 のデバッガだけ
- `GW_JTAG` は FPGA に 1 個しか無い。Gowin のロジックアナライザ (GAO) とは一緒に使えない

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/tests/fpga-hw/plantuml/README-3.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam ConditionEndStyle hline
title 図3 8-26 の判定。線を通った数で、道の失敗と回路の失敗を分ける

start
if (rxd の立ち下がりが期待の回数?) then (はい)
  if (256 字がそのまま返った?) then (はい)
    if (txd の数・err_n なども合う?) then (はい)
      :<back:#C8E6C9>合格</back>;
    else (いいえ)
      :<back:#FFCDD2>不合格</back>;
    endif
  else (いいえ)
    if (txd の回数と幅は正しい?) then (はい)
      :<back:#FFE0B2>測れない</back>\n<back:#FFE0B2>FPGA → PC の道で化けた</back>;
    else (いいえ)
      :<back:#FFCDD2>不合格</back>\n<back:#FFCDD2>FPGA が正しく答えていない</back>;
    endif
  endif
else (いいえ)
  :<back:#FFE0B2>測れない</back>\n<back:#FFE0B2>PC → FPGA の道で化けた</back>;
endif
stop
@enduml
```

</details>

2026-12-16 に手元の 20K で 4 回とも合格し、`--broken` (ボーレートが半分) では 2 回とも不合格になった。「測れない」に分ける所は、ボード無しの試験でしか確かめていない。

## TD4 のデバッガ (11-1)

11-1 の TD4 を JTAG で止め、1 命令ずつ進め、レジスタとプログラムを読み書きする。昔の ICE に当たる物 (CPU の中から操作するので、正しくはオンチップデバッガ)。

```bash
# WSL2 の bash (リポジトリの根で)
npm run fpga:td4 -- --load       # 回路を SRAM に書いて、1 行ずつ打つ (help で命令の一覧)
npm run fpga:td4                 # 書いてある回路につなぐ
npm run fpga:td4 -- --sim        # ボードの代わりにシミュレーションとつなぐ
npm run fpga:td4 -- "halt; load 06-fpga/11-cpu/sim/06-td4-timer.s; break 3; run; wait; trace 3"
npm run fpga:hw -- 11-1          # 実機テスト。でたらめなプログラムを 1 命令ずつ、Python のモデルと突き合わせる
```

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/tests/fpga-hw/plantuml/README-4.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図4 td4_core は変えず、クロック・リセット・命令・IN を外から握る

rectangle "PC\ntd4dbg.py と td4.py" as PC #E8F0FE
rectangle "FPGA" as FPGA {
  rectangle "hw_jtag_bus\n番地つきの読み書き" as BUS #FFF8E1
  rectangle "実行の制御\n停止・再開・n 命令\nブレークポイント" as CTL #FFF8E1
  rectangle "プログラム\n16 番地 × 8 ビット" as PROG #FFF8E1
  rectangle "渡す命令\nINJECT" as INJ #FFF8E1
  rectangle "命令の切り替え" as MUX #FFF8E1
  rectangle "IN の切り替え\nJTAG の値かピン" as INSEL #FFF8E1
  rectangle "td4_core\n(11-1 のまま)" as CPU #E6F4EA
}
rectangle "DIP スイッチ" as DIP

PC <--> BUS : OpenOCD\n(JTAG)
BUS --> CTL
BUS --> PROG
BUS --> INJ
BUS --> INSEL
DIP --> INSEL
PROG --> MUX : ふだん
INJ --> MUX : レジスタを書くとき
CTL --> CPU : cpu_clk と\nリセット
MUX --> CPU : 命令
INSEL --> CPU : IN
CPU --> BUS : PC・A・B・OUT・桁上げ
@enduml
```

</details>

- `rtl/td4-debug.v` が回路、`td4.py` が操作、`td4dbg.py` が CLI。端子と制約ファイルは 8-22 と同じ。DIP スイッチはつながなくても動く
- **`td4_core` は変えない。** 1 命令が 1 クロックなので、止める・1 命令進めるのは、CPU のクロックを出す数で決まる
- レジスタを書く口は無い。止めている間に、ROM の代わりに `MOV A,Im` などの命令を渡して 1 クロック進める。
  渡した命令も PC と桁上げを変えるので、最後に PC と桁上げを合わせる (`inject_ops`)。A・B・OUT が全部 15 で桁上げが 1 の状態だけは作れないが、TD4 がその状態になることも無い
- 書けるのは止まっている間だけ。回路の側でも断る。レジスタは 1 語にまとめて読むので、走っている間に読んでも別々の時刻の値は混ざらない
- TD4 にデータのメモリは無いので、読み書きできるのは 16 番地のプログラムだけ

2026-12-16 に手元の 20K で、OSS CAD Suite 2026-12-15 を使って 3 回とも合格し、`--broken` (PC が 2 ずつ進む) では 2 回とも不合格になった。

## 道具の版

**Yosys は 0.70+16 (OSS CAD Suite 2026-10-14)、nextpnr と gowin_pack は 2026-12-15 の版を使う。** TD4 のデバッガは、2026-10-14 の nextpnr では動かなかった。古い版では回路IDとビルドIDは読めるのに CPU がリセットから出ず、「5 秒待っても止まらない」になる。

- 同じ合成結果 (`top.json`) を配置配線し直すと、2026-10-14 の nextpnr は 4 回とも誤動作、2026-12-15 は 3 回とも正しく動いた。合成後の回路のシミュレーションは正しく、nextpnr の時間の報告も合格だった
- 誤動作した回路では、リセットと停止の網を、nextpnr が「is routed using segments」と言う長い線に通していた。その後の版で Apicula が GW2A の segment を減らしている ([apicula #565](https://github.com/YosysHQ/apicula/pull/565))。ただし、これが直した変更かどうかは確かめていない
- シミュレーションと実機が合わないときは、新しい版でも試す。ビルドの使い回しは Yosys と nextpnr の版も見るので、版を替えれば作り直す
- Yosys まで 2026-12-15 の版 (0.72+2) にすると、15-7 の合成が内部エラーで止まる ([yosys #6676](https://github.com/YosysHQ/yosys/issues/6676))
- 15-9 も、Yosys 0.72+2 で作ると実機で数え間違えた。25・50・100 MHz を入れても `CLK0=101392 CLK1=4096 CLK2=13376` のまま動かない (4 回書いて 20 行とも同じ)。同じ nextpnr でも Yosys 0.70+16 なら 20 行とも正しい。どちらの道具の不具合かは確かめていない (2026-12-16)
- 上の組み合わせで、14 題は全部合格し、`--broken` は全部不合格になった (2026-12-16)
- 2 つの版を混ぜるには、両方の版をほどき、新しい版の `nextpnr-himbaechel` と `gowin_pack` だけを呼ぶ小さなスクリプトを、`PATH` で古い版より前に置く。gowin_pack は nextpnr と同じ版にそろえる
- 2026-12-15 の nextpnr は、hold 違反 (信号が速く着き過ぎる) も見つけて止まる。このとき `hw.py` は配置の種を変えて 3 回までやり直す。それでも違反が残れば「測れない」になる

## 波形の照合 (7-2・7-10・10-2・10-3・10-4)

数えた値だけでは分からない、1 クロック単位のずれを見る。治具 (`rtl/hw-wave.v`) がパターンを再生しながら、同じクロックで信号を記録する。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/tests/fpga-hw/plantuml/README-5.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam sequenceMessageAlign center
title 図5 同じ STIM を実機とシミュレーションに流し、1 クロックずつ比べる

participant "iverilog\n(PC の中)" as SIM
participant "hw_wave.py" as PC #E8F0FE
participant "治具 hw_wave" as JIG #FFF8E1
participant "題の回路\nwave_dut" as DUT #E6F4EA

PC -> SIM : STIM
SIM --> PC : 期待値
PC -> JIG : 回路IDとビルドIDの行を止める (1 字)
PC -> JIG : L 16 進の STIM E
JIG --> PC : L 語の数と CRC
note over PC : CRC が違えば測れない
loop 3 回
  PC -> JIG : G
  JIG -> DUT : リセット 8 クロック
  loop 記録の長さ (1024 クロック)
    JIG -> DUT : stim を 1 語
    DUT --> JIG : probe を記録
  end
  JIG --> PC : D 何回めか・語の数・記録・CRC
end
note over PC : 期待値と比べ、VCD を残す
@enduml
```

</details>

1. `hw_wave.py` が `STIM` を 16 進の字で送る。FPGA は受けた語の数と CRC を返し、PC が確かめる
2. `G` で 8 クロックのリセットのあと再生する。記録は CRC と、何回めかの番号を付けて返る
3. 同じ `STIM` を iverilog に流した結果と、1 クロックずつ比べる。シミュレーションで決まらない所 (x) は比べない
4. 食い違えば、最初のクロックと信号の名前を出す。`out/fpga-hw/<id>-run<n>.vcd` に実機 (`hw`) と期待 (`sim`) を並べて残す

- パターンの化け・記録の化け・前の回の記録・クロックの番号の抜けは「不合格」でなく「測れない」にする。
  probe に写した `stim` (`ECHO`) が入れたパターンと違うとき、期待値の 1 割より多くが x のときも同じ
- シミュレーションと実機が同じ間違いをすることもある。題の `check` に、本文の決まりから手で書いた確かめも入れる
- 分かるのは 1 クロック (37 ns) 単位まで。セットアップ / ホールドは nextpnr の報告、ピンの波形は AD3 で見る
- 題の UART は治具につなぎ、ピンには出さない (7-2・7-10)。ピンと USB シリアルの道は 8-26 が見る
- 治具の受信と送信は 7-1・7-2 の物なので、7-2 は自分と同じ回路も治具に使っている

足すときは `rtl/10-03.v` と `cases/10-03.py` を写す。`wave_dut` に題の回路を入れ、`probe` の並びを `SIGNALS` (下のビットから) に書く。
`probe` には `stim` の写しも入れ、`ECHO` に書く。`BREAK` は 1 クロック遅らせる形か、本文に書いた誤りにする。`STIM_BITS` と `SIGNALS` の合計は 4 の倍数にする。

- 再生を待つ間も、題の回路には `STIM` の最初の語が入り続け、クロックも動いている。書き込みのある回路では、最初の語を休みにする (10-2)
- RAM の中身はリセットで消えず、前の回の物が残る。書く前の番地を読む所は、シミュレーションで x になるので比べない (10-2)
- UART は 1 ビット 16 クロックまでしか縮められず、1024 クロックには 6 字しか入らない。7-10 は記録を 2048 クロックに延ばし、題のままの回路 (FIFO 16 字) と、
  FIFO を 2 字にして送信だけ遅くした回路を並べて、あふれて字を捨てる所まで見る。題のままの 16 字の FIFO があふれるのは 1296 字目で、記録に入らない。そこは 7-10-long で数える
- 記録を延ばすには、題の `DEPTH` と、包みの `hw_wave` の `AW` (2<sup>AW</sup> クロック) をそろえて変える
- 記録に入らない量は、回路IDとビルドIDの行で別に送れる。10-4 は電源を入れた直後に 8 ビット × 8 ビットの 65 536 通りを全部掛け、積を順に足した数を送る。
  FPGA は合否を言わず、PC が自分で計算した数と比べる。合計が偶然合う間違いを見逃さないように、2 つの回路の積が違った組の数も送る。
  `--broken` は `mcand` を 14 ビットにした回路で、a と b がどちらも 128 以上の組だけが違う

5 題とも 2026-12-16 に手元の 20K で合格し、`--broken` では不合格になった。7-2 の壊した回路は、読めた字は全部正しく、波形の照合だけが遅れを見つけた。

## クロックが 2 つの題 (9-8・10-13)

読む側のクロックに MS5351 (15-9。27 MHz とは別の水晶) を使い、`rtl/hw-wave2.v` で読む側の再生と記録を足す。`hw-wave.v` は変えない。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/tests/fpga-hw/plantuml/README-6.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam sequenceMessageAlign center
title 図6 偶数回めで試験し、次の奇数回めに読む側の記録を取り出す

participant "PC" as PC #E8F0FE
participant "hw_wave\n(27 MHz の側)" as W #FFF8E1
participant "題の FIFO" as DUT #E6F4EA
participant "hw_rclk_side\n(読む側の記録)" as R #FFF8E1

PC -> W : L STIM E
PC -> W : G (1 回め)
W -> R : 読む側のパターンを控える
W --> PC : D (使わない)
loop 10.125 MHz と 25 MHz で 5 回ずつ
  group 偶数回め = 試験
    PC -> W : G
    W -> DUT : 27 MHz で書く
    R -> DUT : rclk で読む
    DUT --> R : 読む側を記録
    DUT --> W : 書く側を記録
    W --> PC : D 書く側の記録
  end
  group 奇数回め = 取り出し
    PC -> W : G
    W -> R : 次の試験のパターンを控える
    R --> W : 貯めた記録
    W --> PC : D 読む側の記録
  end
  note over PC : 両方の記録を決まりと比べる
end
@enduml
```

</details>

- 再生は 2 回で 1 組。偶数回めが試験で、次の奇数回めに、読む側の記録を取り出す。1 回めは読む側のパターンを控えるだけ
- 動いている間に治具がクロックをまたがせるのは、始まりの合図 1 ビットと、グレイコードにしたクロックの番号だけ。相手の番号も一緒に記録する
- 位相は毎回違うので、iverilog との 1 クロックずつの照合はしない。`judge` に書いた決まりだけで合否を決める:
  届いた列が書いた列と同じか、空と満杯が「2 段で受けた相手の位置」から決まる値か (相手の番号で ±1 クロックまで許す)
- 読む側の記録の番号が続かないときと、番号の進みが頼んだ周波数と合わないときは「測れない」
- 題の 10.125 MHz と、27 MHz に近い 25 MHz で 5 回ずつ試す。題の PLL (9K 用の設定) は使っていない
- **見ていない物:** メタステーブルの起きる割合と、グレイコードの位置そのもの (外に出ていない)。
  受ける段数の間違いは、書く位置 (空の判定) ならシミュレーションで見つかるが、**読む位置 (満杯の判定) を 1 段で受けても合格する** (±1 クロックの許しに隠れる)。
  `--broken` は満杯を出さない回路

10-13 (2 ポートの RAM) は、同じパターンを 3 つの RAM に入れる。

- 書き口も読み口も 27 MHz の 2 つ (16 語は LUT の RAM、256 語はブロック RAM) は、波形の照合と同じに iverilog と 1 クロックずつ比べる
- 読み口だけ MS5351 の 1 つ (256 語のブロック RAM) は、読んだ瞬間の書く側のクロックの番号から、読めるはずの語を決めて比べる
- **同じクロックで同じ番地を書きながら読むと、ブロック RAM でも書く前の語が出た** (本文のとおり)。`--broken` は、書いている語を出す回路
- **別のクロックで同じ番地の書きと読みが重なると、前の語と後の語のビットが混ざった語が読めることがある。** 130 回の試験で、重なった読み 3 343 回のうち 2 回あり、
  中身を見た 1 回は `01101000` を `10010000` に書き換える瞬間の `00010000` だった。だから 1 クロックの内に重なった所は合否に使わない

2 題とも 2026-12-16 に手元の 20K で合格し、`--broken` では不合格になった。

## 外の相手の役を PC がする (16-5)

10BASE-T の受信と返事を、外の回路をつながずに試す。PC が相手 (PC とルータ) の出す `RXD` の波形を作り、治具がそれを 60 MHz で流して、送信の 2 本を記録する。

- **相手の役は、題の回路を使わずに書く** (`hw_eth.py`)。題の送信と受信を向かい合わせるだけだと、両方が同じ読み違いをしても合格する
- 治具は PLL の 60 MHz で動かす。`hw_wave` と `hw_handover` の `CLK_HZ` を 60 MHz にするだけで、`hw-wave.v` は変えていない。題には `FREQ = 60` を書く
- 記録は 16,384 クロック (273 µs)。`ping` の 1 往復が 148 µs なので、2048 では入らない。1 回ぶんの記録を受けるのに約 6 秒かかる。ブロック RAM は題の 1 個を入れて 18 / 46
- 場面は 5 つ (題の「実機での結果」の表)。`iverilog` との 1 クロックずつの照合のほかに、`judge` が波形を読み下し、`sim/05-arp-ping-frames.py` が一から組み立てた返事と比べる
- `--broken` は検査和のあふれた 1 を足し戻さない回路。本文の `ping` では合格するので、あふれる番号の `ping` を入れて見つける
- **出力のピンの読み戻し** (`rtl/hw-pin.v`): `IOBUF` を常に出力にして、同じピンの入力側を 2 段で受ける。線は要らない。TX+・TX−・`tx_busy` の 3 本に使った。
  ピンの番号が違っていても合格する。ピンに重い物をつなぐと、回路が正しくても不合格になりうるので、外の回路は外して回す
- **見ていない物:** `rxd` のピンと 74HC14、電圧、ルータ、`eth_hdr` の表示 (16-4)、16 ms ごとのリンクパルスの間隔 (見るのはリセットの直後の 1 個の幅だけ)。PLL の `locked` は見ず、周波数も数えていない (シリアルの字が読めることで、大きなずれが無いと分かるだけ)。
  波形は題の回路と同じクロックで流すので、1 % の速さの違いは 60 MHz の刻みに丸まる。別の水晶の相手は、次の 16-5-clk で見る

2026-12-17 に手元の 20K で合格し、`--broken` では不合格になった。

### 別の水晶の相手を流し続ける (16-5-clk)

相手の役も FPGA の中に作り、MS5351 の CLK1 (11 番ピン) の約 60 MHz で動かす。PC は 1 字も送らず、1 秒ごとの数だけを読む。

- 相手は 160 µs ごとに `ping` を送る。4 回で 1 組 (`ping`・検査和があふれる `ping`・FCS の壊れた `ping`・検査和があふれる `ping`)。前のフレームと必ず中身が違うので、古い中身を返せば分かる
- 返事は、出始めから TP_IDL の終わりまで、全部のクロックを期待値と比べる。1 回ごとに、正しい (`ok`)・来ない (`silent`)・壊れた物に答えなかった (`ignored`)・違う (`wrong`) のどれかに数える。
  返事が 16 ms 途切れると `eth_tx` がリンクパルスを出し、それも `wrong` に入る
- フレームと返事の定数は Python で組み立てた物。回路の中の字が Python と同じことを `test_hw_eth.py` が見る
- 相手の速さは 5 通り (60 MHz・±100 ppm・±1 %)。20 秒ずつ数える。実際の周波数は `stamp` (回路の 60 MHz の番号) から出し、頼んだ値から 40 ppm を超えて違うか、位相が 100 周も動かなければ「測れない」
- **`--broken` は `rxd` を FF で受けずに使う回路。** シミュレーションでは合格する。この受信回路を 16-5 に入れても、実機で合格した。クロックが別のときだけ落ちる
- **見ていない物:** `rxd` のピンと 74HC14。線路で崩れた波形の、変わり目のずれ (ジッタ)。2 段の FF でも残るメタステーブルの割合 (約 47 万個では 1 度も出なかった、としか言えない)

2026-12-17 に手元の 20K で 3 回合格し、`--broken` では不合格になった。

## PLL と SDRAM (8-10・15-3)

シミュレーションでは代われない所を見る。PLL の中身はシミュレーションできず、SDRAM は自作のモデルでしか試せない。

- **8-10:** 題の `top_pll` の 2 MHz と、同じ設定の PLL をもう 1 つ置いた 108 MHz を、ボードの 27 MHz で 1 秒ずつ数える。
  どちらも水晶の整数倍なので、ずれは窓の境目の 1 クロックしか許さない。`locked` が落ちた回数も数える。
  2 MHz の H と L の幅は、もう 1 つの PLL の 108 MHz で、`locked` の約 1 ms あとから数える (書き込んだ直後は 23〜28 クロックに乱れた)。水晶のずれとピンの波形は、この試験では見ていない。`--broken` は 4 倍を 3 倍にした回路 (81 MHz)
- **15-3:** 題の `top` に全 2 097 152 語の試験を繰り返させ、4 回以上の合格と、最後の回の長さがモデルの値 (31 738 515 クロック) と同じことを見る。
  1 回ごとにバンクの線を 1 本裏返す。書く値は番地だけで決まるので、こうしないと、書けていなくても前の回の中身を読んで合格しかねない。
  `--broken` は書き込みの命令を抜いた回路で、全部の回が `FAIL` になる
- **15-3 で、シミュレーションと違った所:** データを取るのを 1 クロック遅らせた回路 (`RD_LAT` = 3) は、モデルでは全部の語が違うが、実機では全部正しく読めた。
  通常のリフレッシュの命令を抜いた回路も、書いてから読むまでが約 0.6 秒なので合格した。この 2 つは 15-3-wait で見る
- **15-3 で見ていない物:** 温度や電源を変えたときの余裕

2 題とも 2026-12-16 に手元の 20K で合格し、`--broken` では不合格になった。

## SPI フラッシュを別の道の値と比べる (15-6)

フラッシュの中身はボードごとに違うので、期待値を題に書けない。**回路を書く前に、PC の openFPGALoader が JTAG から同じ番地を読み、それを正解にする。** 約 5 秒で終わる。

- 題の `top_20k` と、番地だけを替えた `flash_read` 6 個を並べ、PC から届いた 1 字で 1 つずつ動かす。答えは題の `txd` のまま USB シリアルで受け、命令の数は JTAG で読む
- 本文の番地 0x100000 は、書く前はどこも 0xFF なので、これだけでは番地の線の固まりを 1 つも見つけられない。7 か所にすると、23 本のどれが 0 か 1 に固まっても見つかる (手元の 20K の中身で計算した)
- **フラッシュには書かない。** openFPGALoader に渡すのは `--dump-flash` だけで、`rtl/15-06.v` の `spi_watch` が、ピンに出た命令に 0xAB・0x9F・0x03 のほかが無いことを数える
- 中身がほとんど同じ値のフラッシュ (消したまま) では「測れない」になる。番地の間違いを見分けられないため
- `--broken` は、番地の一番上のバイトに一番下のバイトを送る回路。出る命令は変わらないので、フラッシュは書き換わらない
- 見ていない物: フラッシュへの書き込み、SCK の上限、寝ているフラッシュを起こす所

2026-12-17 に手元の 20K で 3 回合格し、`--broken` では不合格になった。`test_hw_flash.py` が、フラッシュのモデルをつないだ同じ試験をボード無しで回す。

## 輪の遅れを測る (9-4)

題の `top_ring` を 12 個 (3・5・7・9 段を 3 個ずつ) 置き、1 個ずつ発振させて、1/1024 の出力を 27 MHz で 0.25 秒ずつ数える。

- 遅れの値は石・温度・配置で変わるので記録だけ。合否は、全部発振する・`en` が 0 なら止まる・1 段が 100〜2000 ps・段数を増やすと周期の平均が伸びる、で見る
- 一度に回すのは 1 個だけ。ほかの輪を混ぜない
- わざと作った輪なので、題の `NEXTPNR` で nextpnr に `--ignore-loops` を渡す
- `--broken` は 1 段目を AND にした回路。反転が偶数個になり、発振しない。`rtl/09-04-tb.v` は 1 段 0.5 ns のモデルで、数え方をボード無しに確かめる

2026-12-17 に手元の 20K で合格し、`--broken` では不合格になった。

## 長く流す・条件を変える (7-10-long・9-8-long・15-3-wait)

題の試験では届かない所を、別の回路で見る。題の Verilog は変えない。

- **7-10-long:** 送り手も FPGA の中に作り、2,000 字を休みなく送る。あふれ始める字・返った字・落とした字を、題の本文の数と比べる。送り手の速さは 4 通り。
  7-2 の受信を 27 MHz・9600 bps で動かした 256 字も見る。`--broken` は FIFO を 15 字で満杯と言う回路
- **9-8-long:** 題の FIFO に 27 MHz で数を流し続け、MS5351 の 3 通りの周波数で 20 秒ずつ読んで、順番の食い違いを数える。8 ビットの数え上げをグレイと 2 進で渡した値の飛び、
  題の最上位 `top_afifo` (PLL は 20K の設定に替える) も一緒に見る。`--broken` はグレイへの変換を抜いた回路
- 位置を 2 進のまま渡す FIFO 8 個では、順番は 1 度も狂わなかった。満杯と空を「等しいか」だけで決めるためと考えられる。位置の引き算で出した中身の数は、深さを超えた
- **15-3-wait:** PC が 1 字で、リフレッシュの有無・読む時刻・待つ長さ (0〜64 秒) を指定する。読む時刻は、コントローラを `RD_LAT` = 7 で作り、線の値を 6 クロック前まで控えて選ぶ。
  `--broken` はリフレッシュを出さない回路で、64 秒待つと中身が消える。`rtl/15-03-wait-tb.v` で、ボード無しに順番を見られる
- 石の個体や温度で変わる数は `hw.note` で記録だけ残し、合否にしない

3 つとも 2026-12-17 に手元の 20K で合格し、`--broken` では不合格になった。

## ボタンを FPGA の中で作る (8-9)

人が押す代わりに、包み (`rtl/08-09.v`) が跳ねる押しを決まった時間で 16 回作り、題の 20K の最上位に入れる。題の回路は 27 MHz・20 ms のまま。

- 1 回ごとに、離したあとで 19 ms だけの押しも入れる。20 ms に足りないので数えないのが正しい。`--broken` は待ち時間が 10 ms の回路で、これを数えてしまう
- 見るのは、押すたびの数字 (1 から F を通って 0)、数字が変わった回数、押したままにしてから変わるまでのクロック数
- **見ていない物:** ピンの `btn_n` (使っていない) とプルアップ、本物のボタンの跳ね方、7 セグの光と配線。`seg` はピンにも出るので、8-9 の配線があれば数字が進むのは目で見える

2026-12-16 に手元の 20K で 3 回合格し、`--broken` では不合格になった。

## 題のロジックアナライザを使う (8-16)

8-16 は題そのものがロジックアナライザなので、治具は使わず、12-6 の `la.py` の関数で取って 4,096 個の標本を全部比べる。見られる側は 8-13 の分周 3 本なので、8-13 の中の数 (周期と H の長さ) も一緒に見る。

- 期待値は 8-13 の表から式で作る。取り始めの位置は毎回違うので、270 通りのうち一番合う始まりで比べる
- 前に残す数・速さ・パターンのトリガ・起こらないトリガで待つこと・`F` で止めることを続けて試す。`--broken` は並びの頭が 1 個ずれる回路
- la の返事には CRC が無い。長さか頭の字が違えば「測れない」にするが、途中の 1 字だけ化けたときは「不合格」になる
- **見ていない物:** ピンの波形 (AD3 で見る)、2 段で受けるときに ±1 標本ずれること (見られる側が同じクロックなので起きない)

2026-12-16 に、`F` で止めると標本が 1 個抜ける 12-6 の不具合をこの試験で見つけた。直したあとは 4 回とも合格し、`--broken` では不合格になった。

## 題を足す

1. `rtl/<章>-<題>.v` に包み `hw_top` を書く。20K の制約ファイルが `sim/` にあればそれを使い、足りないピンだけ `rtl/*.cst` に足す
2. `cases/<章>-<題>.py` に `ID`・`VERILOG`・`CST`・`BREAK` (壊す 1 か所) と `check(hw)` を書く。期待値は題の「見るべき値」から取る。
   回路を書く前に PC で調べる期待値は `prepare()` で返し、`check` で `hw.prepared` から読む。gowin_pack に足す指定は `PACK` に書く (どちらも 15-6)
3. `--broken` で不合格になることを見てから、合格を信じる

## 見ていない物

試験の種類ごとの、分かること・分からないことの表は [8-4 のおまけ](../../06-fpga/08-fpga-board/04-test-levels/README.md) にある。

- LED の光・画面・音・ピンの電圧。FPGA の中の数しか見ない。**合格しても、題の `measured:` は付けない**。代わりに front matter に `hwtest: <合格した日>` を書く
- 水晶のずれ。FPGA は同じ 27 MHz で自分を数える。2-7 は行の間隔を PC の時計でも見るが、2 % までの粗い確かめ。
  1 度だけ、2026-12-17 に NTP の時刻と約 10 分比べ、差は 5 ppm 以内だった。WSL2 の時計は途中で進み方が変わる (600 ppm ほど) ので、物差しにしない

## 「回路IDとビルドIDの行が来ない」とき

壊れた回路が 0x00 を流し続けると、ボードの USB シリアル (BL616) が黙り、そのあとはどの回路を書いても字が来ない。
2026-12-15 には、BL616 の端末も答えず、USB のバスリセットでも戻らなかった。**USB のケーブルを挿し直す。**
`hw_handover` は、回路が送り過ぎると線を切る。2026-12-16 に、自動リセットを抜いて 0x00 を流し続ける 8-26 を 3 回書いて確かめた。
毎回 0.36 秒・4,095 字で切れ、次に書いた 2-7 の行は 3 回とも届いた。切らない回路との比べはしていないので、黙る原因が送り過ぎだとまでは言えない。

端末が答えるなら、挿し直さずに戻せる。2026-12-16 に、全題を続けて回す途中の 8-16 から字が来なくなったときは、端末は答え、`choose uart` では戻らず、端末の `reboot` (BL616 だけの再起動) で戻った。
止まったきっかけは分からない。戻したあとに同じ順で回すと、14 題とも止まらずに合格した。

**この再起動は `run.py` が自動でする。** ボードから 1 字も届かなければ、BL616 だけを再起動し、その題を一度だけ測り直す。約 30 秒かかる。

- 再起動した題は最後の「USB シリアルのチップを再起動した題」に出て、`out/fpga-hw/<id>.json` の `usb_restarted` に理由が残る。同じ題で何度も出るなら、その回路が BL616 を止めていないかを疑う
- 測り直しても字が来なければ「測れない」。不合格・化けた字・別の回路のときは再起動しない
- 測っている途中で字が止まると、回路が答えないのと見分けられず「不合格」になる。JTAG だけで測る 11-1 は、字が来なくても分からない
- 端末も答えなければ戻せないので、USB のケーブルを挿し直す
- 2026-12-16 に、BL616 を端末の側に残して字が来ない状態を作り、2-7 が自動で戻って合格することを確かめた。8-26 の見分けは、ボード無しの試験だけで確かめた。自然に止まった状態からは、まだ手で打った `reboot` でしか確かめていない

手で戻すときは次のようにする。

1. シリアルの端末から 16 進の `18`、`03`、`03` を 0.1 秒ずつあけて送り、`TangNano20K />` が出るのを見る
2. `reboot` を打つ。USB がいったん切れる
3. ポートがまた見えるまで待つ (WSL2 で約 30 秒。自動でつなぎ直す設定が無ければ、`usbipd attach` をやり直す)

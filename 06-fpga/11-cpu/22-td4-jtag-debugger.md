---
book: fpga
chapter: 11
id: 11-22
title: TD4 を JTAG で止めて中を見る — 1 命令ずつ進め、レジスタとプログラムを書き換える
tier: 200
source: 自作 (TD4 は 11-1 の td4_core をそのまま使う。JTAG で CPU を止める形と、命令を流し込む形は出典の先例にならった)
board: —
device: FPGA
hwtest: 2026-12-17
---

# 11-22 TD4 を JTAG で止めて中を見る — 1 命令ずつ進め、レジスタとプログラムを書き換える

> [!WARNING]
> **Tang Nano 20K の実機で確かめたのは、PC に返る表示だけである** (2026-12-17、OSS CAD Suite 2026-12-15。下の枠は実機の表示の写し)。
> ボードの LED の光は誰も見ていない。5 Hz の速さも目や計器では測っていない (FPGA が数えたクロックの数だけを見た)。
> Tang Nano 9K は確かめていない。合成の数と最高の周波数は nextpnr の見積り、図2 はシミュレーションの値である。
>
> **nextpnr と gowin_pack が OSS CAD Suite 2026-10-14 の版だと、この回路は実機だけ誤動作する。** 名乗りは読めるのに CPU がリセットから出ず、
> `halt` が「5 秒待っても止まらない」と言う。シミュレーションは正しく、nextpnr の時間の報告も合格になる。nextpnr と gowin_pack を 2026-12-15 の版にする (下の「準備」)。

11-2 では、TD4 の中を紙の上と波形で 1 命令ずつ追った。この題では、**FPGA の上で走っている TD4 を PC から止め、1 命令ずつ進め、
レジスタとプログラムを書き換える**。道具は USB-C のケーブル 1 本で、書き込みに使う JTAG をそのまま使う。
打つ命令と返る表示を順に見て、そこから何が読めるかを書く。仕組みは後ろに短く置く。

回路図・実体配線図・Analog Discovery 3 は入れない。ボードにつなぐのは USB-C のケーブル 1 本で、外に部品が無いため
(DIP スイッチと LED をつなぐ形は 8-22 の図1。つながなくても動く)。Tang Nano 20K 専用で、9K は確かめていない。

## 構成

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/11-cpu/plantuml/22-td4-jtag-debugger.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 PC から TD4 までの道。デバッグ回路はクロック・リセット・ROM の 3 つを握る (td4_core は変えない)

rectangle "PC\ntd4dbg.py\n(OpenOCD)" as HOST #FFFFFF
rectangle "BL616\n(ボードの\n書き込みの石)" as BL #FFFFFF
rectangle "FPGA (GW2AR-18)" {
  rectangle "GW_JTAG\n(JTAG の口)" as TAP #E6F4EA
  rectangle "番地つきの読み書き\n(hw_jtag_bus)" as BUS #E6F4EA
  rectangle "デバッグ回路 (td4_debug)\nクロックを出す数・ブレークポイント\nプログラム 16 語・流し込む命令" as DBG #FFF8E1
  rectangle "TD4\n(11-1 の td4_core)" as CPU #FFF8E1
}

HOST --> BL : USB-C
BL --> TAP : JTAG
TAP --> BUS : 40 ビット\n{番地, 値}
BUS --> DBG : 書く
DBG --> BUS : 読む
DBG --> CPU : cpu_clk・リセット・命令
CPU --> DBG : PC・A・B・OUT・桁上げ
@enduml
```

</details>

道具は `tests/fpga-hw/` にある。回路は [`rtl/td4-debug.v`](../../tests/fpga-hw/rtl/td4-debug.v) と [`rtl/hw-jtag.v`](../../tests/fpga-hw/rtl/hw-jtag.v)、
PC の側は [`td4.py`](../../tests/fpga-hw/td4.py) と [`td4dbg.py`](../../tests/fpga-hw/td4dbg.py)。この題には要点だけを載せる。

## 準備

1. この教科書のリポジトリを取ってくる (`git clone https://github.com/tommie-jp/tommie-circuit-workbook`)。Python 3 と Node.js (`npm`) が要る
2. **nextpnr と gowin_pack を 2026-12-15 の版にする**。8-3 の 2 の 2 段目まで済ませてあれば、そのままでよい (Yosys は 2026-10-14 の版のまま)
3. Tang Nano 20K を USB-C でつなぐ (WSL2 なら 8-3 の usbipd まで)

```bash
# WSL2 の bash (tommie-circuit-workbook の根で)
npm run fpga:td4 -- --load       # 合成して SRAM に書き、td4> で 1 行ずつ打つ (help で一覧、quit で終わる)
npm run fpga:td4                 # 2 回め以降。書いてある回路につなぐ
npm run fpga:td4 -- --sim        # ボード無し。同じ回路のシミュレーション (iverilog) につなぐ
```

- 書くのは SRAM だけなので、電源を入れ直すと元の回路に戻る (8-12)
- `--sim` でも同じ命令が打てる。下の手順は、IN の値と最初の `halt` の行を除いて同じ表示になる
- 書いた直後の TD4 は、11-1 のプログラム (A を 1 ずつ増やして OUT に出す) を 5 Hz で走っている

## 手順

下の枠は、2026-12-17 に実機で打った 1 続きの記録である。字は変えていない。プログラムの一覧の 5〜F 番地 (どれも `00  ADD A, 0`) だけを省いた。
表示の 1 行は、PC・A・B・OUT (16 進 1 桁)・桁上げ C・入力 IN と、**次に実行する命令** (まだ実行していない) である。

### 1. 止めてプログラムを入れる

```text
td4> halt
PC=0 A=0 B=0 OUT=0 C=0 IN=0  次: ADD A, 1  [停止]
td4> reset
PC=0 A=0 B=0 OUT=0 C=0 IN=0  次: ADD A, 1  [停止]
td4> load 06-fpga/11-cpu/sim/06-td4-timer.s
>  0: 90  OUT B
   1: 51  ADD B, 1
   2: E0  JNC 0
   3: BF  OUT 15
   4: F4  JMP 4
```

- `halt` の行は、止めた時刻の値なので毎回違う。`reset` はリセットして止めたままにする
- `load` は 11-6 のアセンブラでアセンブリ (`.s`) を 16 語にして入れ、リセットする。`>` が次に実行する番地
- 入れたのは 11-6 の `timer.s`。B を OUT に出して 1 を足し、桁上げが無ければ 0 番地へ戻る。16 回めに桁上げが出たら 3 番地へ抜けて OUT を 15 にし、4 番地で止まる
- IN は DIP スイッチのピンの値 (何もつながない実機では、プルアップで 0。シミュレーションでは 5)。このプログラムは IN を使わない。
  ピンを IO26 にすると、ボードの上の 5.1 kΩ で GND に引かれ、何もつながなくても 1 のビットに読まれる (8-2。2026-12-17 に直す前の割り当てでは IN=4 になった)

### 2. 1 命令ずつ進める

```text
td4> trace 4
PC=1 A=0 B=0 OUT=0 C=0 IN=0  次: ADD B, 1  [停止]
PC=2 A=0 B=1 OUT=0 C=0 IN=0  次: JNC 0  [停止]
PC=0 A=0 B=1 OUT=0 C=0 IN=0  次: OUT B  [停止]
PC=1 A=0 B=1 OUT=1 C=0 IN=0  次: ADD B, 1  [停止]
```

`trace 4` は 1 命令進めては読むのを 4 回くり返す (`step` は進めるだけ)。各行は**命令を 1 つ実行した後**の値である。
2 行めで B が 1 になり、3 行めで `JNC 0` が 0 番地へ飛び、4 行めで `OUT B` が OUT を 1 にした。
11-2 で紙に書いた表と同じ物を、実物の回路が 1 行ずつ返している。

### 3. ブレークポイントまで走らせる

```text
td4> break 3
ブレークポイント: 3
td4> speed 1000
1000 Hz
td4> run
再開 (1000 Hz)
td4> wait
PC=3 A=0 B=0 OUT=F C=0 IN=0  次: OUT 15  [ブレークポイントで停止]
td4> regs
PC=3 A=0 B=0 OUT=F C=0 IN=0  次: OUT 15  [ブレークポイントで停止]  48 クロック目
```

- `break 3` は「3 番地の命令を実行する**前**に止まる」。`wait` は止まるまで待つ (既定 5 秒)
- 止まったのはリセットから 48 クロック目。ループは 3 命令で、B が 0 から 15 まで 16 回まわるので 3 × 16 = 48。**計算と合う**
- B は 15 に 1 を足して 0 に戻り、OUT は最後に出した F。`OUT 15` はまだ実行していない
- C が 0 なのは誤りではない。`ADD B, 1` が立てた桁上げを `JNC` が見て飛ばず、その `JNC` 自身 (0 + 0) が桁上げを 0 に書き直した。TD4 は毎クロック桁上げを書く (11-1)

### 4. レジスタを書いて途中から続ける

16 回めの境目だけをもう一度見たい。48 クロックを 1 命令ずつ進める代わりに、B を 14 に、PC を 1 に書いて境目の手前から始める。

```text
td4> set b 14 pc 1
PC=1 A=0 B=E OUT=F C=0 IN=0  次: ADD B, 1  [停止]
td4> break clear
ブレークポイント: 無し
td4> trace 3
PC=2 A=0 B=F OUT=F C=0 IN=0  次: JNC 0  [停止]
PC=0 A=0 B=F OUT=F C=0 IN=0  次: OUT B  [停止]
PC=1 A=0 B=F OUT=F C=0 IN=0  次: ADD B, 1  [停止]
td4> set a 99
a は 0〜15: 99
```

- `set` で言わなかった A・OUT・C は元の値のまま。書けるのは `a` `b` `out` `pc` `c`
- B が F になり、`JNC` はまだ飛ぶ。次の `ADD B, 1` が桁上げを出す番である
- 範囲の外の値 (`set a 99`) は、回路に送る前に断る

### 5. 合成し直さずにプログラムを替える

3 番地の `OUT 15` (BF) を `JMP 0` (F0) に書き換えると、16 回で止まらず、数え続けるプログラムになる。

```text
td4> poke 3 0xF0
   0: 90  OUT B
>  1: 51  ADD B, 1
   2: E0  JNC 0
   3: F0  JMP 0
   4: F4  JMP 4
```

合成・配置配線・書き込みをやり直さず、1 行で済む。直し方の見当を付けたら `poke` で試し、合っていたら `.s` を直す。
`poke` と `set` は止まっている間だけ効く (走っていれば「走っている。先に halt で止める」と断る)。電源を入れ直すと、書き換えは消える。

### 6. 5 Hz で走らせたまま覗く

```text
td4> speed 5
5 Hz
td4> reset
PC=0 A=0 B=0 OUT=0 C=0 IN=0  次: OUT B  [停止]
td4> run
再開 (5 Hz)
td4> regs
PC=1 A=0 B=0 OUT=0 C=0 IN=0  次: ADD B, 1  [実行中]  1 クロック目
PC=0 A=0 B=2 OUT=1 C=0 IN=0  次: OUT B  [実行中]  6 クロック目
PC=2 A=0 B=4 OUT=3 C=0 IN=0  次: JNC 0  [実行中]  11 クロック目
PC=1 A=0 B=5 OUT=5 C=0 IN=0  次: ADD B, 1  [実行中]  16 クロック目
PC=0 A=0 B=7 OUT=6 C=0 IN=0  次: OUT B  [実行中]  21 クロック目
PC=2 A=0 B=9 OUT=8 C=0 IN=0  次: JNC 0  [実行中]  26 クロック目
PC=1 A=0 B=A OUT=A C=0 IN=0  次: ADD B, 1  [実行中]  31 クロック目
PC=0 A=0 B=C OUT=B C=0 IN=0  次: OUT B  [実行中]  36 クロック目
PC=2 A=0 B=E OUT=D C=0 IN=0  次: JNC 0  [実行中]  41 クロック目
```

`regs` を 9 回読んだ表示を続けて並べた (`td4> regs` の行は最初の 1 つだけ残した)。`regs` は止めずに読める。

- クロックの数が 5 ずつ増えている。5 Hz で 5 クロックなので、読んだ間隔は 1 秒
- どの行も、命令表から計算した値と合う。たとえば 41 クロック目は 13 周 (39 クロック) と 2 命令で、OUT は D、B は E、PC は 2
- B と OUT が 1 つずれる行 (B=2・OUT=1) は、`ADD B, 1` の後で `OUT B` の前を読んだ行。**1 行の中の値は同じ時刻の物**である (下の「仕組み」)
- ボードの LED (15〜18 番ピン) は OUT を写すので、2 進で数え上がって見えるはずである (見ていない)

### 虫を探すときの順

動かないプログラムは、次の順で追う。

1. 症状を言葉にする (「OUT が 15 にならない」「途中で止まる」)。`run` して `regs` を何度か読み、PC が回っている範囲を見る
2. 怪しい番地の手前に `break` を置いて `run`・`wait`。**止まらなければ、そこへ来ていない**。止まれば、来るまでのクロックの数を計算と比べる (手順 3)
3. 止まった所から `trace`。1 行ごとにレジスタを自分の予想と比べる。**最初に食い違った行の、1 つ前の行の「次:」の命令が虫**である (手順 2)
4. 何周も後に起きる症状は、`set` でレジスタを書いて手前から始める (手順 4)。`in 5` で入力も PC から決められる
5. 直し方は `poke` で試す (手順 5)。直ったら `.s` を直して `load` し、`reset` から通しで確かめる

## 仕組み

**JTAG の線は、IR に入れた命令の番号で話す相手を替える。** 書き込み・ID の読み出しとは別の「ユーザー用の命令」(0x42・0x43) を選ぶと、
TDI と TDO の間に自作の回路のシフトレジスタがつながる。TAP の状態機械と 1 回のやり取りの図は [おまけ: JTAG の仕組み](22-td4-jtag-debugger/README.md)。

**クロックを握れば止まる。** TD4 は 1 命令が 1 クロックで、途中の状態が無い (11-1)。デバッグ回路は 27 MHz で動き、TD4 のクロック `cpu_clk` を自分で 1 周期ずつ作る。
出さなければ止まり、1 周期だけ出せば 1 命令進む。走るときは `speed` の速さで出し続ける。**`td4_core` は 1 行も変えていない。**

```verilog
// tests/fpga-hw/rtl/td4-debug.v (抜粋。t は次に cpu_clk を動かすまでの待ち)
td4_core u_cpu (.clk(cpu_clk), .reset_n(~cpu_rst), .in_port(in_port), .rom_addr(pc),
                .rom_data(inj ? inj_op : op),               // 流し込むときだけ、ROM の代わりに inj_op
                .out_port(out_port), .reg_a(a), .reg_b(b), .c_n(c_n));
wire want = run || (left != 16'd0) || inj;                  // 走る・進める命令が残っている・流し込む

always @(posedge clk) begin
    if (t != 32'd0) t <= t - 32'd1;
    else if (cpu_raw) begin cpu_raw <= 1'b0; inj <= 1'b0; t <= span; end    // 立ち下げる
    else if (want && !cpu_rst) begin
        if (!inj && breaks[pc] && !skip) begin                              // 上げる前に番地を見る
            run <= 1'b0; left <= 16'd0; at_break <= 1'b1;
        end else begin
            cpu_raw <= 1'b1; t <= span;                                     // 1 命令ぶん立ち上げる
            if (!inj) begin skip <= 1'b0; cycles <= cycles + 32'd1; if (left != 16'd0) left <= left - 16'd1; end
        end
    end
end
```

- **ブレークポイント**は、クロックを上げる前に PC を見る。だから、その番地の命令を実行する前に止まる。`skip` は、止まった番地から `run` し直すときに最初の 1 命令だけ見逃す印
- **プログラム**は ROM ではなく 16 語のレジスタにした。PC から書けて、TD4 は同じクロックの中で読める
- **レジスタは 1 語にまとめて読む。** PC・A・B・OUT・桁上げ・次の命令を 32 ビットの 1 語に並べ、JTAG の 1 回のやり取りで控える。走行中に読んでも、別々の時刻の値は混ざらない

**レジスタは、命令を流し込んで書く。** TD4 のレジスタには外から書く口が無い。止めている間に、ROM の代わりに命令を 1 つ渡して 1 クロックだけ進める。
`set b 14 pc 1` は 4 命令になる (図2)。流し込んだ命令も PC を 1 進め、桁上げを書き直すので、**最後の `JMP` で PC を合わせる**。
この 4 命令は足す元が 0 なので、桁上げは 0 になる。桁上げを 1 にしたいときは、1 つ前の番地へ `JMP` してから、15 にしておいたレジスタへ足して桁上げを出す 1 命令で終える。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/11-cpu/logic/22-td4-jtag-debugger.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 set b 14 pc 1 で流し込む 4 命令と PC・B (シミュレーションの値)
device: generic
window: 5ms
start: 500us
signals:
  cpu_clk: edges 0s=0 100us=1 400us=0 1100us=1 1500us=0 2100us=1 2500us=0 3100us=1 3500us=0 4100us=1 4500us=0
  inj: edges 0s=0 1ms=1 1500us=0 2ms=1 2500us=0 3ms=1 3500us=0 4ms=1 4500us=0
  P: counter bits 4 on cpu_clk rising sequence 3 4 5 6 1
  B: counter bits 4 on cpu_clk rising sequence 0 0 14 14 14
buses:
  PC: P3..P0 hex
  reg_b: B3..B0 hex
cursors: [1750us, 2750us]
notes:
  - text below: 流し込む命令は順に 30 (MOV A, 0)・7E (MOV B, 14)・BF (OUT 15)・F1 (JMP 1)。0.1 ms が 27 MHz の 1 クロック\n命令と命令の間は詰めて描いた。シミュレーションでは 15.4 µs
style:
  width: 1600
```

</details>

図2 は、手順 4 と同じ命令をシミュレーションに打って取った値である。`inj` が立つ間、TD4 は ROM ではなく流し込んだ命令を見る。
`inj` が立った 1 クロック後に `cpu_clk` が立ち、その 4 クロック後に両方が下がる。
命令と命令の間は JTAG のやり取りで決まる。シミュレーションでは 15.4 µs (マイクロ秒) で、図では詰めた。実機の間隔は測っていない。

- 1 つめの `MOV A, 0` と 3 つめの `OUT 15` は元の値 (A=0・OUT=F) を書き直すだけで、A と OUT は変わらない (図には描いていない)。PC は 3 → 4 → 5 → 6 と進み、`JMP 1` で 1 になる
- 2 つめの `MOV B, 14` の立ち上がりで B が 0 から E になる (カーソル X1 と X2 の間)
- A・B・OUT が全部 15 で桁上げが 1 の状態だけは作れない。TD4 がその状態になることも無いので困らない (道具の試験で確かめてある)

## ICE とオンチップデバッガ

昔の **ICE** (In-Circuit Emulator) は、基板のソケットから CPU を抜き、代わりに装置のプラグを挿して、装置が CPU の働きを真似た (emulate)。
止める・進める・中を見る仕掛けは装置の側にあった。今のマイコンは同じ仕掛けを CPU のチップの中に持ち、JTAG などの数本の線で外から操作する (オンチップデバッガ)。
この題の回路は CPU と同じ FPGA の中にあるので、後者である。ICE という呼び名は、JTAG につなぐ今の道具にも残っている。

## 限界

- **TD4 にデータのメモリは無い。** 読み書きできるのはレジスタと 16 番地のプログラムだけ
- **毎クロックの波形は取れない。** 走行中に読めるのは、PC が読みに行った時の値だけ (手順 6 では 5 クロックに 1 回)。1 クロックも落とさずに見るなら、8-16 の中のロジックアナライザの形にする
- **`GW_JTAG` は FPGA に 1 個しか無い。** Gowin のロジックアナライザ (GAO、8-16) とは一緒に使えない。書き込み (openFPGALoader) とも同時には使えない
- 1 命令 1 クロックでない CPU (11-12 の 6502 など) は、クロックを止めるだけでは命令の途中で止まる。命令の境目を待つ仕掛けが要る

## 見るべき値

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| `trace 4` の PC・B・OUT (手順 2) | PC 1 → 2 → 0 → 1、B は 2 行めで 1、OUT は 4 行めで 1 | 実機 (2026-12-17) |
| `break 3` で止まるまで (手順 3) | 48 クロック (3 命令 × 16 回)。B=0・OUT=F | 実機 |
| `set b 14 pc 1` の後 (手順 4) | PC=1・B=E、ほかは元のまま | 実機 |
| 5 Hz で 1 秒おきの `regs` (手順 6) | クロックが 5 ずつ増える。41 クロック目に B=E・OUT=D | 実機 (間隔は時計で測っていない) |
| 流し込む 4 命令の PC (図2) | 3 → 4 → 5 → 6 → 1 | シミュレーション |
| 自動の実機テスト (`npm run fpga:hw -- 11-1`) | でたらめなプログラム 8 本 × 40 命令が、別に書いた Python のモデルと全部同じ。PC が 2 ずつ進むように壊した回路は不合格 | 実機 (2026-12-17) |
| 合成の量 (デバッグ回路込み) | LUT4 1146・ALU 224・DFF 489・IOB 15・BSRAM 0 | nextpnr の報告 (OSS CAD Suite 2026-12-15) |
| `clk` の最高の周波数 | 114.23 MHz (27 MHz で使う) | nextpnr の見積り |
| ボードの LED が数え上がる | 「見て書く」 | 手順 6 |

8-22 の、TD4 と分周だけの回路は LUT4 72・DFF 39 だった。デバッグ回路は TD4 よりずっと大きい。増えた分の大半はレジスタで、Verilog で数えると 32 ビットのカウンタ 3 本 (待ち・速さ・クロックの数)、
レジスタにしたプログラム 128 ビット、JTAG の 40 ビットのレジスタ 4 本で 384 ビットある。

## シミュレーションでの確かめ

`npm run fpga:td4 -- --sim` (Icarus Verilog 14.0) に、手順の命令を同じ順で打った。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| 手順 1〜6 の表示 | 上の枠 | IN が 5、最初の `halt` の行が違う (止めた時刻の値)。手順 6 の `regs` は 1 回だけ読んだ。ほかは 1 字も違わない | 合った |
| 図2 の値 | PC 3・4・5・6・1、B は 2 つめで E、命令は 30・7E・BF・F1 | VCD から同じ。命令の間は 15.37 µs | 合った |
| 道具の試験 (`npm run fpga:test`) | — | 合格 (ボード無し) | 合った |

確かめていない物: LED の光、5 Hz の速さ (時計・計器で)、Tang Nano 9K、DIP スイッチをつないだときの IN。

## 出典

自作。TD4 は 11-1、アセンブラは 11-6、端子と制約ファイルは 8-22 の物。

- Tang Nano 20K の `GW_JTAG` で自作の CPU をデバッグした先例: [JTAG on the Tang Nano 20k](https://retroramblings.net/?p=2042) (retroramblings.net)。IR の 0x42・0x43 が使えることもここにある
- 止めた CPU に命令を流し込んでレジスタを読み書きする先例: Nyuzi Processor の [JTAG On-Chip Debugging Support](https://github.com/jbush001/NyuziProcessor/wiki/JTAG-On-Chip-Debugging-Support)
- ICE の呼び名: Wikipedia の [In-circuit emulation](https://en.wikipedia.org/wiki/In-circuit_emulation)
- 版による違いの手がかり: [apicula #565](https://github.com/YosysHQ/apicula/pull/565) (GW2A の長い線の扱い。これが直した変更かどうかは確かめていない。`tests/fpga-hw/README.md` の「道具の版」)

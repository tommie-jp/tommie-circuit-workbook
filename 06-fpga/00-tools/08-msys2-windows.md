---
book: fpga
chapter: 0
id: 0-8
title: Windows (MSYS2) で道具を入れる
tier: 200
source: 自作
board: —
device: SIM
---

# 0-8 Windows (MSYS2) で道具を入れる

0-2 は道具を Docker のコンテナに入れた。Docker が使えない Windows の PC や、コンテナの外で波形ビューアの窓を開きたいときのために、
**MSYS2** で Windows に直接入れる手順を書く。入れる物は Verilator・Icarus Verilog・Yosys・GTKWave で、第 1〜3 章の題はこれで足りる。
入れ終わったら、この本の回路 (0-7 と 1-6) で道具ごとに 1 つずつ確かめる。

この題は組まない題で、実体配線図と Analog Discovery 3 は付けない。PC に道具を入れるだけの題なので、ロジックアナライザの画面の図も付けない。

> [!NOTE]
> この題の手順は、**Windows では打っていない**。パッケージの名前と版は MSYS2 のパッケージの頁で確かめ (2026-11-29)、
> 確かめに使うスクリプトは Linux で回した。Windows で出る値は「測って書く」として空けてある。

## 説明

- **MSYS2** は、Windows の上で Linux と同じようなコマンド (bash・pacman) を使える環境。道具は `pacman` という仕組みで入れる
- MSYS2 には「環境」がいくつかある。この本では **UCRT64** を使う。スタートメニューの「MSYS2 UCRT64」で開く端末だ。
  パッケージの名前の頭に `mingw-w64-ucrt-x86_64-` が付く物が、UCRT64 用の道具になる
- 環境を混ぜない。別の環境 (MINGW64・CLANG64 など) の端末で打つと、入れた道具が見つからない
- Windows の `C:\Users\…` は、MSYS2 の中では `/c/Users/…` と書く
- Pico SDK (第 5 章から) はこの題で入れない。0-2 の Docker のコンテナを使う

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/00-tools/plantuml/08-msys2-windows.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "MSYS2 を入れる\n(msys2.org の\nインストーラ)" as I #FFF8E1
rectangle "UCRT64 の端末で\npacman -Syu\n(全部を最新に)" as U #E8F0FE
rectangle "pacman -S で\n道具を入れる" as S #E8F0FE
rectangle "check-tools.sh で\n5 つを確かめる" as C #E6F4EA

I --> U
U --> S
S --> C
@enduml
```

</details>

## 1. MSYS2 を入れる

1. [MSYS2 の頁](https://www.msys2.org/) からインストーラを取り、既定の場所 (`C:\msys64`) に入れる
2. スタートメニューから **MSYS2 UCRT64** を開く
3. 全部を最新にする。途中で端末を閉じるよう言われたら、閉じてから UCRT64 を開き直し、もう一度打つ

```bash
# MSYS2 UCRT64 の端末 (Windows)
pacman -Syu
```

## 2. 道具を入れる

```bash
# MSYS2 UCRT64 の端末 (Windows)
pacman -S --needed \
    mingw-w64-ucrt-x86_64-verilator \
    mingw-w64-ucrt-x86_64-gcc \
    mingw-w64-ucrt-x86_64-python \
    make \
    mingw-w64-ucrt-x86_64-iverilog \
    mingw-w64-ucrt-x86_64-yosys \
    mingw-w64-ucrt-x86_64-gtkwave \
    git
```

| パッケージ | 何に使うか | 頁の版 (2026-11-29) |
| --- | --- | --- |
| `mingw-w64-ucrt-x86_64-verilator` | lint と C++ への変換 (0-7・第 1〜3 章) | 5.054-1 |
| `mingw-w64-ucrt-x86_64-gcc` | Verilator が作った C++ を組む | 16.2.0-7 |
| `mingw-w64-ucrt-x86_64-python` | `--build` の途中で Verilator が呼ぶ (下の注) | (頁で確かめる) |
| `make` | `--build` の途中で Verilator が呼ぶ | (頁で確かめる) |
| `mingw-w64-ucrt-x86_64-iverilog` | Verilog で書くテストベンチ (3-6) | 1~13.0-2 |
| `mingw-w64-ucrt-x86_64-yosys` | 合成と回路の大きさ (5-24・8-8) | 0.66-1 |
| `mingw-w64-ucrt-x86_64-gtkwave` | 波形ビューア (0-6) | 3.3.128-1 |

- `--needed` は、入っている物を入れ直さない
- MSYS2 の頁で、Verilator の依存は `perl` と `libwinpthread` だけだった。`--build` で C++ を組むには、コンパイラと `make` が別に要る。
  Python は、Linux で `--build` を回したときに Verilator が `verilator_includer` (Python のスクリプト) を呼んでいたので足した (推定。Windows では確かめていない)
- 版は、この本の確かめに使った版 (Verilator 5.042・Icarus Verilog 12.0・Yosys 0.70+16) と違う。lint の警告の数 (0-7) や合成の数 (8-8) は版で変わることがある

## 3. 確かめる

教科書のリポジトリを取ってきて、`06-fpga` の中で確かめのスクリプトを回す。

```bash
# MSYS2 UCRT64 の端末 (Windows)
cd /c/Users/<名前>
git clone https://github.com/tommie-jp/tommie-circuit-workbook.git
cd tommie-circuit-workbook/06-fpga
sh 00-tools/sim/08-msys2-check.sh
```

スクリプトは 5 つを順に回し、どれかが落ちるとそこで止まる (`set -eu`)。

```sh
# check-tools.sh  (抜粋)
verilator --lint-only -Wall -Wno-DECLFILENAME 00-tools/sim/07-verilator-lint-good.v
verilator -Wall -Wno-DECLFILENAME --cc --exe --build -j 2 --Mdir "$B/obj" --top-module full_adder \
    "$PWD/01-combinational/sim/06-adders.v" "$PWD/01-combinational/sim/06-adders-tb.cpp" > "$B/build.log"
"$B/obj/Vfull_adder"
iverilog -o "$B/a.vvp" 01-combinational/sim/06-adders.v 01-combinational/sim/06-adders-tb.v
vvp -n "$B/a.vvp"
yosys -p "read_verilog 01-combinational/sim/06-adders.v; synth_gowin -top full_adder; tee -q -o $B/stat.txt stat" > "$B/yosys.log"
```

- `$B` は `mktemp -d` で作った作業用のフォルダ。教科書のフォルダを汚さない
- sim のファイルは `06-adders.v` のように番号付きで、module の名前 (`full_adder`) と違う。lint の `DECLFILENAME` (0-7) は、そのために黙らせた
- `.cpp` は `"$PWD/…"` と絶対の場所で渡す。Verilator の版によっては、相対の場所だと組み立てに失敗する (0-11)

GTKWave は窓を開く道具なので、スクリプトでは確かめない。0-6 の VCD を開いて、波形の窓が出ることを目で見る。

## 見るべき値

Linux (Verilator 5.042・Icarus Verilog 12.0・Yosys 0.70+16) で回した結果と、Windows で書き込む欄。

| 確かめること | Linux で出た物 | Windows (MSYS2 UCRT64) で出た物 |
| --- | --- | --- |
| 1 版 | `Verilator 5.042`・`Icarus Verilog version 12.0`・`Yosys 0.70+16` | 測って書く |
| 2 lint (0-7 の `good.v`) | 警告なし、`lint ok` | 測って書く |
| 3 全加算器を組んで回す | 1-6 と同じ 8 行 (`1 1 1 1 1` まで) | 測って書く |
| 4 Icarus Verilog | `sum ok 8/8` | 測って書く |
| 5 Yosys の合成 | `9 cells`・`2   LUT3` | 測って書く (版が違うので数が変わることがある) |
| 最後 | `all ok`、終了コード 0 | 測って書く |

- 3 の 8 行は、1-6 の「動かす」の表示と同じになる。`# a b cin sum cout` の見出しのあと、`0 0 0 0 0` から `1 1 1 1 1` まで
- 5 の 9 個の内訳は、LUT3 が 2 (sum と cout)、入力のバッファ 3・出力のバッファ 2 と、階層の名前の印 `$scopeinfo` 2 (回路の部品ではない)
- 落ちたら、落ちた番号の道具を入れ直す。3 だけ落ちるなら、コンパイラ・`make`・Python のどれかが足りないことが多い (推定)

## シミュレーションでの確かめ (Windows は対象外)

確かめのスクリプトは `sim/08-msys2-check.sh` に置いた。Linux (WSL2 の Ubuntu) の `06-fpga` で回し、本文の「Linux で出た物」の欄の値を得た。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| 1 版 | 5.042・12.0・0.70+16 | 同じ | 合った |
| 2 lint | 警告なし | 警告なし | 合った |
| 3 全加算器 | 8 行 | 1-6 の表と同じ 8 行 | 合った |
| 4 Icarus Verilog | `sum ok 8/8` | 同じ | 合った |
| 5 Yosys | 9 個・LUT3 2 | 同じ | 合った |
| 全体 | `all ok`、終了コード 0 | 同じ | 合った |
| パッケージの名前と版 | 表のとおり | MSYS2 のパッケージの頁で 8 つとも 200 で開け、版を読んだ | 合った |

確かめていないもの。

- Windows の MSYS2 で `pacman` を打つこと、入れた道具でスクリプトが通ること (Windows の PC を使っていない)
- Python と `make` が本当に要るか (Linux の組み立ての記録からの推定)

## 出典

自作。MSYS2 の入れ方は [MSYS2 の頁](https://www.msys2.org/)、環境の違いは [MSYS2 Environments](https://www.msys2.org/docs/environments/)、
パッケージの版と依存は [mingw-w64-ucrt-x86_64-verilator](https://packages.msys2.org/packages/mingw-w64-ucrt-x86_64-verilator) などの MSYS2 のパッケージの頁による。

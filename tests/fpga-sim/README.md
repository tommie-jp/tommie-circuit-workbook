# FPGA の冊のテストベンチの試験

06-fpga の各題のテストベンチ (`06-fpga/<章>/sim/*-tb.v`・`*-tb.cpp`) を全部回し、出力を期待値と比べる。
回路やテストベンチを書き換えて出力が変わったら、ここで落ちる。

**実機の置き換えではない。** 実機との照合は `tests/fpga-hw/` (`npm run fpga:hw`)。

## 回し方

```bash
# WSL2 の bash (リポジトリの根で)
npm run fpga:deps                     # 外部の物を out/fpga-deps/ に取る (初めの 1 回)
npm run fpga:sim                      # 全部 (npm run all にも入っている)
npm run fpga:sim -- 07-serial         # キーの一部で絞る
npm run fpga:sim -- 07-serial/02 --update   # 期待値を書き直す
npm run fpga:sim -- --list            # 各題の道具・top・回路のファイルを見る
```

道具は OSS CAD Suite の iverilog・Verilator・Yosys。版は CI (`.github/workflows/check.yml` の `fpga-sim`) と同じ
2026-10-14 にそろえる。版が違うと、乱数 (`$random`) の並びや `$finish` の行が変わり、期待値と合わなくなる。
道具が無いときは SKIP する (CI では落とす)。

外部の物は `tests/fpga-sim/fetch-deps.sh` が決めたコミットで取る。

| 置き場 | 中身 | 使う題 |
| --- | --- | --- |
| `out/fpga-deps/soft-fpga` | [soft-fpga](https://github.com/tommie-jp/soft-fpga) (harness.cpp と、サブモジュールの 6502・8080 の RTL) | 4 章・11 章 |
| `out/fpga-deps/picorv32` | [PicoRV32](https://github.com/YosysHQ/picorv32) | 11-13・11-17 |
| `out/fpga-deps/z80pack-cpm.bin` | [z80pack](https://github.com/udo-munk/z80pack) の CP/M 2.2 の像 | 11-9 |

環境変数 `SOFT_FPGA`・`PICORV32`・`Z80PACK_CPM` で別の場所を指してもよい。
11-9 は Z80 のアセンブラ `z80asm` も使う (`sudo apt install z80asm`)。10-9・10-10・12-5 の FFT は numpy を使う
(`sudo apt install python3-numpy`)。`python3` は oss-cad-suite の物でなく、numpy の入った物が先に見つかるようにする。

## 決め方

- **題の拾い方**: `sim/` の `NN-…-tb.v` と `NN-…-tb.cpp` を全部拾う。1 本が 1 つの試験 (キーは `<章>/<ファイル名>`)
- **既定の組み方**: 同じ番号 (`NN-`) の `.v` のうち、テストベンチと `-bad…` を除いた物を全部入れる。
  top は、テストベンチのファイルの中で別の module から使われていない module (C++ は `#include "V<top>.h"`)
- **既定の道具**: 題の本文の ```` ```bash ```` の枠に `verilator … --binary` があれば Verilator (同じ `--timescale` も使う)、
  無くて `iverilog` があれば iverilog、どちらも無ければ Verilator。C++ のテストベンチは Verilator の `--cc --exe --build`
- **作業場所**: `out/fpga-sim/<キー>/` に、その章の `sim/` の全ファイルを貼ってから回す。`$readmemh` や VCD は sim/ を汚さない
- **期待値**: `expected/<章>/<テストベンチの名前>.txt`。出力をそのまま写した物で、`--update` が書く
- **比べない行**: 走らせるたびに変わる行を消してから比べる。全題に効くのは `scripts/fpga-sim-lib.mjs` の `VOLATILE`
  (Verilator の `walltime`・`speed` の行、VCD を開いた知らせ)。作業場所と外部の物のパスは `<tmp>`・`<root>`・`<SOFT_FPGA>` に置き換える。
  題ごとに消したい行は `ignore:` に正規表現で書く

本文の数とは比べない。本文のコマンドは本文のファイル名 (`gates.v`) で書かれていて sim/ の名前と合わないこと、
出力の抜粋や版の違う道具の数が載っていることがあるため。期待値を作るときに、本文の ```` ```text ```` の枠と見比べる。

## 題を足すとき

1. `sim/NN-…-tb.v` を置いて `npm run fpga:sim -- <章>/NN --update` を回す
2. できた `expected/…txt` を開き、本文の数と同じかを目で確かめる (FAIL・NG・`Unable to open` が出ていないかも)
3. 組めない・本文と違う回し方をするときは、`cases.yaml` に例外を書く
4. 回路を直して出力が変わったら、`--update` で書き直し、差分が意図どおりかを `git diff` で見てからコミットする

## cases.yaml の鍵

キーは `<章>/<テストベンチのファイル名>`。書かない鍵は既定のまま。

| 鍵 | 中身 |
| --- | --- |
| `src` | 回路のファイルの並び (既定を置き換える)。sim と同じ場所は名前だけ、ほかの章は `../../07-serial/sim/01-uart-tx.v`、外部は `${SOFT_FPGA}/…` |
| `top` | top の module |
| `tool` | `verilator`・`iverilog`・`shell`・`script` |
| `flags` | 組むときに足す引数 (`--timescale 1us/1ns`・`-DX`・`-CFLAGS -DX`・`--prefix Vx`) |
| `plusargs` | 回すときの引数 (`+rom=prog.hex`) |
| `files` | 作業場所に本文の名前で貼るファイル (`{rom.hex: 11-block-ram-rom.hex}`) |
| `gowin` | `true` で Yosys の Gowin の部品のモデル (`cells_sim.v`) を足す |
| `pre` | 組む前に作業場所で打つコマンド (`yosys -q -s …ys` でネットリストを作る、など) |
| `post` | 回した後に打つコマンド。出力は期待値に入る (`python3 -I …py check dump.txt`) |
| `run` | `tool: shell` で打つコマンドの並び。本文が何通りかを回す題 (`-GSKEW=…` のループ、正しい回路と間違えた回路) に使う。`$BOOK` が 06-fpga を指す |
| `script` | `tool: script` で回す sim/ のスクリプト |
| `env` | 足す環境変数 |
| `exit` | 期待する終了コード (既定 0。止まることを確かめる題は 1 など) |
| `timeout` | 秒 (既定 300) |
| `skip` | 回さない理由 (書くと回さない。理由は必ず書く) |
| `ignore` | 比べない行の正規表現の並び |

## 見ていない物

合成・配置配線 (Yosys の合成は `pre:` でネットリストを作る題だけ)、lint (`--lint-only -Wall`)、本文の図 (`logic`・`scope`) の値、実機。

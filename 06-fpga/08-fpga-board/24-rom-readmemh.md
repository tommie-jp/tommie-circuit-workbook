---
book: fpga
chapter: 8
id: 8-24
title: ROM の初期値を $readmemh で入れる — ブロック RAM に入れるか LUT にするか
tier: 100
source: 自作
board: —
device: FPGA
hwtest: 2026-12-18
---

# 8-24 ROM の初期値を $readmemh で入れる — ブロック RAM に入れるか LUT にするか

> [!WARNING]
> **この題は組まない。** 表の数は合成 (yosys) の結果。初期値が読めるかは、Tang Nano 20K の中で読んで確かめた
> (2026-12-18、「実機で読んだ値」)。ピンには出していない。9K では読んでいない。Verilog は Verilator でも動かして確かめた。

8-11 ではブロック RAM に入る RAM の書き方を合成の報告で読んだ。この題では、書き込みのポートが無い ROM に初期値を入れ、
それがブロック RAM に入るか LUT になるかを読む。

**組まない題である。** 実体配線図・Analog Discovery 3・`logic` の図は入れない。
メモリの配置の話で、ピンを使う回路は作らないため。

## 初期値を入れる — `$readmemh`

ROM の中身は、16 進のファイルから `$readmemh` で入れる (10-1)。ここでは、中身が `i × 7 + 3` の下位 8 ビットのファイル (`rom.hex`。
0 番地から 03・0a・11・18 …) で、256 語 × 8 の ROM を作る。

```verilog
// 256 語 × 8 ビットの ROM。中身は rom.hex から読む
module rom256 (
    input            clk,
    input      [7:0] addr,
    output reg [7:0] dout
);
    reg [7:0] mem [0:255];

    initial $readmemh("rom.hex", mem);

    always @(posedge clk) dout <= mem[addr];
endmodule
```

lint は警告 0 件。0・1・2・255 番地を読むと、`03` `0a` `11` `fc` が出た (255 × 7 + 3 = 1788 の下位 8 ビットは 0xfc)。

合成した結果は、**ブロック RAM でなく LUT** だった。

| 書き方 | 結果 (yosys 0.70+16) |
| --- | --- |
| そのまま (`reg [7:0] mem [0:255];`) | LUT 33 + MUX2_LUT 26 + DFF 8 |
| `(* rom_style = "block" *)` を付ける | SPX9 × 1 |

- 書き込みのポートが無い (ROM の) メモリは、yosys は LUT の表に直す。256 語では LUT が 33 個ほど
- `(* rom_style = "block" *)` を `reg` の前に付けると、ブロック RAM 1 個になった。`(* ram_style = "block" *)` でも同じ結果だった
- 付けたときの SPX9 の初期値のパラメータ (`INIT_RAM_00`) の先頭の 3 語は、`rom.hex` と同じ `03` `0a` `11` だった (`top.json` の中身を読んだ)。
  ブロック RAM の初期値はビットストリームに入って、電源を入れたときから入っている
- 小さな ROM は LUT に直すほうが、読みが速く、ブロックを使わない。大きな ROM を `block` にすると、LUT が空く

## 見るべき値

合成の結果と、20K の中で読んだ値。道具は yosys 0.70+16。ピンに出して Logic で見るのは、この題では行っていない。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| ROM 0・1・2・255 番地 | `03` `0a` `11` `fc` | Verilator |
| 256 語 × 8 の ROM | 既定で LUT 33 個、`rom_style = "block"` で SPX9 1 個 | yosys の `stat` |
| 書き込んだ直後の 0・1・2・255 番地 | `03` `0a` `11` `fc` (LUT 版・ブロック RAM 版とも) | 20K の中で読んだ (「実機で読んだ値」) |

### 実機で読んだ値

Tang Nano 20K に、本文の `rom256` (そのまま) と、`(* rom_style = "block" *)` を付けた写しを並べて入れ、
27 MHz で 0〜255 番地を回し続けて読んだ (`npm run fpga:hw -- 8-24`、2026-12-18)。
`rom256.v` と `rom.hex` は本文のまま変えていない。ビットストリームは SRAM に書いた (フラッシュには書いていない)。
読んだ値は FPGA の中で `i × 7 + 3` と比べ、違った数を ROM ごとに数えた。

| 項目 | LUT 版 (そのまま) | ブロック RAM 版 (`rom_style = "block"`) |
| --- | --- | --- |
| 入った所 (そのビルドの `stat`) | LUT | SPX9 × 1 (ブロック RAM は全部で 1 個) |
| 書き込んだ直後の 1 周めの 0・1・2・255 番地 | `03` `0a` `11` `fc` | `03` `0a` `11` `fc` |
| 10 秒の読み (1,054,688 周 = 約 2.7 億語) のうち違った数 | 0 回 | 0 回 |

- **初期値は、書き込んで動き出した最初の 1 周から読めた。** LUT 版もブロック RAM 版も同じ。初期値はビットストリームに入っていて、
  回路を動かしてから別に書き込む手順は要らない
- ブロック RAM 版の読みも、LUT 版と同じく 1 クロック遅れで出た (同じ時刻の期待と比べて、違った数が 0 回)
- 電源を入れ直してフラッシュから読ませる形は試していない
- わざと壊した回路 (`rom.hex` の 0 番地を `03` から `04` にする) では、両方の 1 周めが `04` `0a` `11` `fc` になり、
  違った読みが 1 周に 1 回ずつ出て不合格になった

## シミュレーションでの確かめ

Verilator 5.042・Yosys 0.70+16 で、本文の `rom256.v` を走らせ直した。`rom.hex` は `i × 7 + 3` の下位 8 ビットで作った。
置き場は 8-11 と同じ並びの `sim/11-block-ram-rom.v` `sim/11-block-ram-rom.hex` `sim/11-block-ram-rom-tb.v`。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`rom256.v`) | 警告 0 件 | 0 件 | 合った |
| ROM 0・1・2・255 番地 | 03・0a・11・fc | 同じ | 合った |
| ROM の合成 (そのまま) | LUT 33 + MUX2_LUT 26 + DFF 8 | 同じ | 合った |
| ROM に `rom_style` / `ram_style = "block"` | SPX9 × 1 | 同じ | 合った |

## 出典

自作。

- `rom_style` / `ram_style` の属性: yosys の `memory_libmap` が受けた (結果を `stat` で確かめた)
- ブロック RAM の形 (`SPX9` ほか): OSS CAD Suite (2026-10-14) の yosys の `share/yosys/gowin/brams.txt` ([GitHub の原本](https://github.com/YosysHQ/yosys/blob/main/techlibs/gowin/brams.txt))

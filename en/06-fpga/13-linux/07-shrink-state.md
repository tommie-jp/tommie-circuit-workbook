---
book: fpga
chapter: 13
id: 13-7
title: Making the Save File Small — 336 MB Becomes 8.3 MB with gzip
tier: 300
source: 自作 (道具は tommie-jp/soft-fpga-riscv-linux、Apache-2.0。コアは mmRISC-2 (Munetomo Maruyama、Apache-2.0)。保存した状態の中の Linux は GPL-2.0、OpenSBI は BSD-2-Clause、BusyBox は GPL-2.0。どれもこの題には写さない)
board: —
device: SIM
ja: 49b9a5591a85ea6722a692f46ab651f035134499
---

# 13-7 Making the Save File Small — 336 MB Becomes 8.3 MB with gzip

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside a PC, and there is nothing to build.

In 13-6 we saved the model, booted up to the shell prompt, to one file. It is 336,024,967 bytes (about 336 MB).
That is fine for restoring inside the PC, but too large to put on the page opened in a browser (13-1).

- Over a 10 Mbps line, 336 MB takes about 4.5 minutes (calculated value). Nobody waits that long between opening the page and seeing the shell
- GitHub does not accept files over 100 MB, so it cannot be put on GitHub Pages as one file

In this exercise we count the contents of the save file, confirm that "almost all of it is 0", and see that compression alone shrinks it to 8.3 MB.
We compare 6 ways of shrinking it and write down why gzip was chosen as the form to distribute.

## Contents of the save file

The save file holds every variable of the model (13-6). The main memory and the SD card image are Verilog arrays too, so they go in as they are.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/13-linux/plantuml/07-shrink-state.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Layout of the save file, and the way to the browser

rectangle "Save file (.state) 336,024,967 bytes" as F {
  rectangle "Core and peripheral variables\n340,561 bytes" as A #FFF8E1
  rectangle "Main memory array\n256 MiB\n(4.75 % non-zero)" as M #E6F4EA
  rectangle "SD card image array\n64 MiB\n(2.14 % non-zero)" as S #E6F4EA
  rectangle "Remaining variables\nabout 140,000 bytes" as B #FFF8E1
}
rectangle "state.gz\n8,297,821 bytes" as G
rectangle "Browser Worker\nDecompressionStream('gzip')" as W
rectangle "Wasm model\n(restored in 13-8)" as V

A -right-> M
M -right-> S
S -right-> B
F -down-> G : gzip -9\n(once, on the PC)
G -right-> W : fetch
W -right-> V : bytes restored\nto 336 MB
@enduml
```

</details>

- The main memory is a 256 MiB array (64 bits × 32 M words) and the SD card image a 64 MiB array. Together they are 320 MiB, 99.86 % of the file
- The layout was confirmed by searching for byte sequences whose contents are known. The start of OpenSBI (`fw_jump.bin`) is at byte 340,561 of the file,
  and the start of the kernel (`Image`) is exactly 2 MiB after it (main memory addresses `0x8000_0000` and `0x8020_0000`).
  The start of the SD card image is at byte 268,915,313
- The order in which Verilator writes the variables changes with the version of the model. The offsets above hold only for this model (`67c16bf6` in the save file's name)

## Procedure

Get soft-fpga-riscv-linux and make the save file with the procedure of 13-6 (`make linux-sd-save`, about 14 minutes).
The counting script is this exercise's `sim/07-state-stats.py`. It only reads the save file and never rewrites it.

```bash
# bash on WSL2
STATE=$(make -s -C soft-fpga-riscv-linux/sim state-name)   # state/mmrisc2-<md5>.state
python3 sim/07-state-stats.py "$STATE" --compress \
  --region mem:340561:268435456 --region sd:268915313:67108864
```

```text
size            336024967 bytes (320.5 MiB)
zero bytes      321585680 (95.70 %)
non-zero bytes  14439287 (13.8 MiB)
4 KB pages      82038, all-zero 75827 (92.43 %), used 6211 (24.3 MiB)
1 MiB blocks    321, with any non-zero byte 41
non-zero bytes per 16 MiB: 8.74 2.03 0.34 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 1.19 1.47 0.00 0.00 0.00 0.00
region mem   268435456 bytes at 340561, non-zero 12759088 (4.75 %)
region sd    67108864 bytes at 268915313, non-zero 1434853 (2.14 %)
outside regions 480647 bytes
gzip -1      9999166 bytes ( 9.54 MiB, 1/33.6)  compress   0.8 s  decompress 0.83 s
gzip -6      8330573 bytes ( 7.94 MiB, 1/40.3)  compress   1.2 s  decompress 1.11 s
gzip -9      8297798 bytes ( 7.91 MiB, 1/40.5)  compress   2.2 s  decompress 1.13 s
zstd -3      7962255 bytes ( 7.59 MiB, 1/42.2)  compress   0.2 s  decompress 0.41 s
zstd -19     6714812 bytes ( 6.40 MiB, 1/50.0)  compress   7.8 s  decompress 0.58 s
xz -6        6155192 bytes ( 5.87 MiB, 1/54.6)  compress   7.8 s  decompress 0.83 s
```

`make state-gz` makes the distributed form (`gzip -9 -k`). `make web`, which assembles the browser version, puts it under the name `state.gz`.

## What the numbers show

### Almost all of it is 0

95.70 % of the save file is zero bytes. Only 14,439,287 bytes (13.8 MiB) are non-zero.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/13-linux/graph/07-shrink-state.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 2 Non-zero bytes in each 4 MiB of the save file
x: Position in the file MiB 0..324
y: Non-zero bytes MiB 0..4
lines:
  Non-zero MiB:
    - 0 2.02
    - 4 3.81
    - 8 1.94
    - 12 0.97
    - 16 0.17
    - 20 0.69
    - 24 0.47
    - 28 0.70
    - 32 0.34
    - 36 0
    - 248 0
    - 252 1.19
    - 256 0.11
    - 260 0.47
    - 264 0.89
    - 268 0
    - 320 0
notes:
  - text 130 3MiB: Main memory (0.3 to 256.3 MiB)
  - text 286 2MiB: SD (from 256.5 MiB)
```

</details>

- Each point on the horizontal axis is the start of a 4 MiB block. If none of it were 0, the vertical value would be 4. Even the densest block, 4–8 MiB, is 3.81; the kernel body is there (the 15,464,960-byte `Image`, from 2.3 MiB)
- Only the first 36 MiB and the last 4 MiB (252–256 MiB) of the main memory are used. Not a single byte of the 216 MiB between them has been written.
  The memory a freshly booted Linux uses is only the kernel body and what it allocated during the boot
  (`free` in the browser also shows 228 MB free out of 243 MB; 13-1)
- What is in the last 4 MiB of the main memory has not been checked (we take it to be something the kernel allocates from high addresses)
- The SD card image is an 18 MiB image loaded into a 64 MiB array, and 1.4 MiB of it is non-zero. Most of the contents are the single BusyBox binary (1.6 MB) and the ext4 management areas

Counted in 4 KB pieces, 75,827 of the 82,038 pages (92.43 %) are all zero.
6,211 pages (24.3 MiB) have at least one non-zero byte.

### Compression alone was enough

At first there were 2 ideas.

1. Compress the whole file
2. Leave the main memory and the SD card out of the save, and write only the written pages separately (the SD card keeps only the difference from the original image)

Idea 2 means changing how the model and the save are built. Trying 1 first gave a result far below the 30 MB we had aimed for, so 2 was not done.

| Method | Size | Fraction of the original | Time to compress | Time to decompress |
| --- | --- | --- | --- | --- |
| raw | 336,024,967 bytes | 1 | — | — |
| gzip -1 | 9,999,166 bytes (9.54 MiB) | 1/33.6 | 0.8 s | 0.8 s |
| gzip -6 | 8,330,573 bytes (7.94 MiB) | 1/40.3 | 1.2 s | 1.1 s |
| gzip -9 (distributed form) | 8,297,798 bytes (7.91 MiB) | 1/40.5 | 2.2 s | 1.1 s |
| zstd -3 | 7,962,255 bytes (7.59 MiB) | 1/42.2 | 0.2 s | 0.4 s |
| zstd -19 | 6,714,812 bytes (6.40 MiB) | 1/50.0 | 7.8 s | 0.6 s |
| xz -6 | 6,155,192 bytes (5.87 MiB) | 1/54.6 | 7.8 s | 0.8 s |

- The times were measured once, from piping into the command until the output came back. They were taken on a PC running other simulations, so read them as rough guides
- The distributed `state.gz` is 8,297,821 bytes, 23 bytes more than gzip -9 in the table. When made from a file, gzip writes the original file name at the head (22 characters and a terminating byte)
- Even gzip comes out smaller than the non-zero bytes (13.8 MiB). The non-zero parts, kernel machine code and strings, compress well too.
  So idea 2 alone (keeping only the written pages raw, 24.3 MiB) loses to gzip. Doing 2 would mean compressing on top of it
- Runs of 0 shrink with every method, but not to nothing. Deflate inside gzip can express one match of at most 258 bytes,
  so even where 0 continues for 216 MiB, about 1/1000 of the size remains (estimate: about 0.2 MiB for 216 MiB)

### Why gzip is the distributed form

xz is the smallest, and zstd -3 is the fastest to compress and decompress. gzip was still chosen because the browser can decompress it as standard.

```javascript
// from web/worker.js (soft-fpga-riscv-linux, Apache-2.0)
async function fetchGunzip(url) {
    const res = await fetch(url);
    if (!res.ok) throw new Error(`${url}: ${res.status}`);
    const stream = res.body.pipeThrough(new DecompressionStream('gzip'));
    return new Uint8Array(await new Response(stream).arrayBuffer());
}
```

- `DecompressionStream` is a standard browser interface, and every browser can decompress `gzip`. No decompression library has to be added to the page
- zstd -19 would save 1.6 MB, but a Wasm or JS decoder would have to be distributed separately, which narrows the gap. 8.3 MB already fits within a bearable wait, so we did not add one
- The decompressed 336 MB sits whole in the browser's memory once. It is released after the model has read it (13-8)
- When trying it in Node, `gunzipSync` of `zlib` decompresses the same file. Reading and decompressing the 8.3 MB took 0.4 s

The server could send it with HTTP `Content-Encoding: gzip`, but this is not used. We cannot decide which files GitHub Pages compresses when sending,
so the compressed file is placed as it is and the page decompresses it.

### How much it saved

| Line | Raw (336 MB) | state.gz (8.3 MB) |
| --- | --- | --- |
| 10 Mbps | about 269 s | about 6.6 s |
| 100 Mbps | about 27 s | about 0.7 s |

Both are calculated values of size ÷ line speed. The browser version needs this `state.gz` and the Wasm model (about 1 MB), under 10 MB in total.

## Values to check

The save file `mmrisc2-67c16bf6.state` of a model built from soft-fpga-riscv-linux fd1efd5 (mmRISC-2 at Rev.02-4-gc9587f7) with Verilator 5.042
was counted on 2026-11-11.

| Item | Value | Kind |
| --- | --- | --- |
| Size of the save file | 336,024,967 bytes (320.5 MiB) | checked by running |
| Main memory and SD card arrays | 256 MiB + 64 MiB = 335,544,320 bytes (99.86 %) | calculated value (array sizes) |
| Other variables | 480,647 bytes | calculated value (subtraction) |
| Zero bytes | 321,585,680 (95.70 %) | checked by running |
| Non-zero bytes | 14,439,287 (13.8 MiB). 12,759,088 in main memory, 1,434,853 in SD | checked by running |
| All-zero 4 KB pages | 75,827 of 82,038 (92.43 %) | checked by running |
| gzip -9 | 8,297,798 bytes. `state.gz` with the name is 8,297,821 bytes (1/40.5 of the original) | checked by running |
| zstd -19, xz -6 | 6,714,812 bytes, 6,155,192 bytes | checked by running |
| Reading and decompressing `state.gz` in Node | 0.4 s | checked by running |
| Fetching and decompressing `state.gz` in the browser | 0.7–1.6 s (local HTTP) | measured on 2026-10-30 with a model built the same way |
| Time to fetch at 10 Mbps | raw 269 s, `state.gz` 6.6 s | calculated value |

## Verification by simulation (including items out of scope)

`sim/07-state-stats.py` was run as in the procedure above and compared with the numbers in the text (2026-11-11).
The script checks that, for every method, the compressed data decompresses back to the same byte sequence as the original.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| Size of the save file | 336,024,967 bytes | same | Agrees |
| Share of zero bytes | 95.70 % | 321,585,680 ÷ 336,024,967 = 95.70 % | Agrees |
| Sum of main memory, SD and the rest | non-zero bytes 14,439,287 | 12,759,088 + 1,434,853 + 245,346 = 14,439,287 | Agrees |
| All-zero pages | 75,827 / 82,038 | same | Agrees |
| Points of Fig. 2 | 13 non-zero values per 4 MiB | same as the values counted the script's way | Agrees |
| `state.gz` is the output of `gzip -9` | 8,297,821 bytes | not a single byte differs from the output of `gzip -9 -c` | Agrees |
| 23 bytes for the name | 8,297,821 − 8,297,798 | `mmrisc2-67c16bf6.state` is 22 characters, plus 1 terminating zero byte | Agrees (calculation) |
| Location of OpenSBI and the kernel | byte 340,561 and 2 MiB after it | searching for the first 4 KB of `fw_jump.bin` and `Image` found each in exactly one place | Agrees |
| Location of the SD card image | byte 268,915,313 | worked back from the start of BusyBox in the image; the first 512 bytes of the image match | Agrees |
| Time on the line | 269 s, 6.6 s | 336,024,967 × 8 ÷ 10⁷ = 268.8 s, 8,297,821 × 8 ÷ 10⁷ = 6.6 s | Agrees (calculation) |
| Deflate match length | up to 258 bytes | RFC 1951 section 3.2.5 | checked in the document |
| Time to fetch and decompress in the browser | 0.7–1.6 s | needs a browser | out of scope |

## Sources

- Original work. The tools that make the save file and `worker.js` are [tommie-jp/soft-fpga-riscv-linux](https://github.com/tommie-jp/soft-fpga-riscv-linux) (Apache-2.0).
  The browser version is the [public page](https://tommie-jp.github.io/soft-fpga-riscv-linux/)
- Core: [mmRISC-2](https://github.com/munetomo-maruyama/mmRISC-2) (Munetomo Maruyama, Apache-2.0). The saved state contains the Linux (GPL-2.0) and OpenSBI (BSD-2-Clause) included there,
  and BusyBox from Debian (GPL-2.0)
- Save and restore: [Save/Restore](https://verilator.org/guide/latest/checkpoint.html) in the Verilator manual
- The browser interface for decompression: MDN [DecompressionStream](https://developer.mozilla.org/en-US/docs/Web/API/DecompressionStream)
- gzip and Deflate formats: [RFC 1952](https://www.rfc-editor.org/rfc/rfc1952) (the original file name can be written at the head), [RFC 1951](https://www.rfc-editor.org/rfc/rfc1951) (match length 3 to 258 bytes)
- File size limit: GitHub's [About large files on GitHub](https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-large-files-on-github) (files over 100 MB are not accepted)

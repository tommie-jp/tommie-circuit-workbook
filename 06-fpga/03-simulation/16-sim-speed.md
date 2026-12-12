---
book: fpga
chapter: 3
id: 3-16
title: シミュレーションの速さを測る — 1 秒に何クロックか
tier: 200
source: 自作
board: —
device: SIM
---

# 3-16 シミュレーションの速さを測る — 1 秒に何クロックか

3-13 の 65,536 組の試験は、184 万クロックを 0.07 秒で回し終えた。回路が大きくなると、同じ試験に何分も何時間もかかるようになる。
試験をどこまで増やせるかを決めるには、**シミュレータが 1 秒に何クロック回せるか** を知っておく必要がある。
この数は、Soft-FPGA (第 5 章) で Pico 2 の中で回路を回すときの速さにも、そのままつながる。

この題では、32 ビットのカウンタを 1 個から 1,024 個まで並べた回路を作り、Verilator と Icarus Verilog で 1 秒あたりのクロック数を測る。
波形を書き出すと、どれだけ遅くなるかも測る。

この題は組まない題で、実体配線図と Analog Discovery 3 は付けない。PC の中だけで動かす (`device: SIM`)。
速さという 1 つの数を測る題で、時間で変わる波形を見ないので、ロジックアナライザの図も付けない (代わりにグラフを付ける)。

## 説明

- **速さ = 回したクロック数 ÷ かかった時間**。単位は「クロック/秒」で、実物の回路の周波数 (Hz) と比べられる
- 時間は、テストベンチの C++ の中で `std::chrono::steady_clock` で測る。Verilator で作る時間 (コンパイル) は入れない
- Icarus Verilog は、外から `time` で測る。数クロックだけ回したときは 0.00 秒だったので、起動の時間は無視できる
- 回路の規模は、32 ビットのカウンタの数 N で変える。全部の出力の XOR を 1 本の出力にまとめ、どのカウンタも最適化で消されないようにした
- 測った数は **この PC の数** だ (Intel Core Ultra 9 285K、WSL2 の Ubuntu、1 スレッド)。PC が違えば変わる。比べるのは同じ PC の中の数どうしにする

## Verilog

全体は `sim/16-speed.v`。カウンタを `generate` で N 個並べる。

```verilog
// speed_top.v (抜き出し)
generate
    for (i = 0; i < N; i = i + 1) begin : g
        reg [31:0] cnt;
        always @(posedge clk) begin
            if (!rst_n) cnt <= 32'd0;
            else        cnt <= cnt + (2 * i + 1);   // カウンタごとに足す数を変える
        end
        assign q[i] = cnt;
    end
endgenerate
// x[i + 1] = x[i] ^ q[i] の鎖で、全部の XOR を out にまとめる
```

Verilator の lint (`-Wall`、N = 1 と 16) は、ファイル名の `DECLFILENAME` のほかに警告を出さなかった。
N = 4,096 は、Verilator がループの展開の上限 (3,075) を超えると言って作れなかったので、1,024 までにした。

## テストベンチ

全体は `sim/16-speed-tb.cpp` (Verilator) と `sim/16-speed-tb.v` (Icarus)。C++ の測る所を抜き出す。

```cpp
// tb_speed.cpp (抜き出し)
const auto t0 = std::chrono::steady_clock::now();
for (long c = 0; c < n; c++) {
    if (c == 2) top.rst_n = 1;
    top.clk = 1;
    top.eval();
    top.clk = 0;
    top.eval();
}
const auto t1 = std::chrono::steady_clock::now();
const double sec = std::chrono::duration<double>(t1 - t0).count();
std::printf("%ld クロック、%.3f 秒、%.3g クロック/秒、out=0x%08x\n", n, sec, n / sec, top.out);
```

- `-CFLAGS -DTRACE` を付けて `--trace` で作ると、反転ごとに VCD に書く (`vcd.dump()`)。書く分だけ遅くなるのを測る
- 最後に `out` を表示する。N = 1 で 1,000 万クロック回すと `out = 0x0098967e` (= 9,999,998) で、リセットの 2 クロックを除いた数を数えたことが確かめられる

## 動かす

```bash
# WSL2 の bash
for N in 1 16 256 1024; do
  verilator -Wall --cc --exe --build --top-module speed_top -GN=$N -Mdir obj$N speed_top.v tb_speed.cpp
  ./obj$N/Vspeed_top 10000000
done
verilator -Wall --cc --exe --build --trace -CFLAGS -DTRACE --top-module speed_top -GN=16 -Mdir objtr speed_top.v tb_speed.cpp
./objtr/Vspeed_top 1000000
iverilog -g2012 -DN=16 -o i16.vvp speed_top.v tb_speed.v && time vvp -n i16.vvp +n=200000
```

Verilator 5.042 で 1,000 万クロックずつ、3 回ずつ回した。N = 1 の出力は次のとおり。

```text
10000000 クロック、0.318 秒、3.15e+07 クロック/秒、out=0x0098967e
```

Icarus Verilog 12.0 は遅いので、1 回が数秒から十数秒で終わるようにクロック数を減らし (N = 1 で 200 万、16 で 20 万、256 で 2,000、1,024 で 200)、2 回ずつ回した。

## 見るべき値

| N (カウンタの数) | Verilator (クロック/秒) | Icarus Verilog (クロック/秒) | Icarus に対する Verilator の速さ |
| --- | --- | --- | --- |
| 1 | 3.15 × 10<sup>7</sup> (0.316〜0.318 秒) | 1.96 × 10<sup>6</sup> (1.02〜1.03 秒) | 約 16 倍 |
| 16 | 3.0 × 10<sup>7</sup> (0.329〜0.335 秒) | 5.2 × 10<sup>4</sup> (3.79〜3.83 秒) | 約 580 倍 |
| 256 | 1.0 × 10<sup>7</sup> (0.996〜1.006 秒) | 160〜240 (8.19〜12.79 秒) | 4〜6 万倍 |
| 1,024 | 2.8 × 10<sup>6</sup> (3.53〜3.59 秒) | 約 17 (11.80〜12.13 秒) | 16 万倍ほど |

| 波形 (N = 16、100 万クロック) | 速さ | VCD の大きさ |
| --- | --- | --- |
| 書かない | 3.0 × 10<sup>7</sup> クロック/秒 | — |
| VCD に書く (`--trace`) | 1.2〜1.5 × 10<sup>6</sup> クロック/秒 (0.66〜0.82 秒) | 1,748,640,448 バイト (約 1.7 GB) |

図 1 は、上の表の速さを対数のグラフにしたもの (Icarus の 256 は 2 回の真ん中の 200 にした)。● が測った点で、線で結んだ。横の破線は Tang Nano 9K の発振器の 27 MHz。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/03-simulation/graph/16-sim-speed.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図1 回路の規模とシミュレーションの速さ (この PC、1 スレッド)
x: カウンタの数 個 log 1..1024
y: 速さ Hz log 10..100M
lines:
  Verilator Hz:
    - 1 31.5M: 31.5 MHz
    - 16 30M: 30 MHz
    - 256 10M: 10 MHz
    - 1024 2.8M: 2.8 MHz
  Icarus Verilog Hz:
    - 1 1.96M: 1.96 MHz
    - 16 52k: 52 kHz
    - 256 200: 200 Hz
    - 1024 17: 17 Hz
notes:
  - level 27MHz
```

</details>

- Verilator は、N = 1 と 16 でほとんど変わらず、毎秒 3,000 万クロックほど回った。1 クロックぶんの計算より、`eval()` を呼ぶ手間のほうが大きい。
  N が 256・1,024 と増えると、ほぼ回路の大きさに比例して遅くなる (256 → 1,024 で 4 倍の回路に 3.5 倍の時間)
- N = 1 の Verilator は、実物の Tang Nano 9K のクロック (27 MHz の発振器) と同じ桁で回った。回路が大きくなると、実物より何桁も遅くなる
- Icarus は、N が 16 倍になるたびに数十〜数百倍遅くなった。Icarus は、値が変わるたびに、その値を使う所を計算し直す (イベント駆動)。
  この回路は XOR を鎖につないだので、1 つのカウンタが変わるたびに鎖の残りを計算し直す。どのカウンタも毎クロック変わるので、仕事が N より速く増える
- Verilator は、どの式を計算するかを作るときに決めて、毎クロック全部を一度ずつ計算する。値の変わり方に左右されにくい
- 波形を全部書くと、N = 16 で 20 倍ほど遅くなり、100 万クロックで 1.7 GB になった。長い試験は波形を書かずに回し、失敗した所だけを書き直す
  (3-9 の種、3-13 の組を表示しておけば、そこだけを再現できる)

5-5・5-6 では、同じことを Pico 2 の Soft-FPGA で測る。PC の 1 スレッドの数字が、そこでの比べる元になる。

## シミュレーションでの確かめ

Verilator 5.042 と Icarus Verilog 12.0 で、`sim/16-speed.v` を `sim/16-speed-tb.cpp`・`sim/16-speed-tb.v` と組んで、上のとおり回し直した。
グラフの値は、この表の測った値を丸めたもの。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| Verilator N = 1・16・256・1,024 | 3.15e7・3.0e7・1.0e7・2.8e6 クロック/秒 | 3 回の表示 (3.15〜3.16e7、2.99〜3.04e7、9.94e6〜1e7、2.79〜2.84e6) | 合った |
| N = 1 の out | 0x0098967e | 同じ (3 回とも) | 合った |
| Verilator の波形あり | 1.2〜1.5e6 クロック/秒、VCD 1,748,640,448 バイト | 1.22e6・1.52e6・1.52e6、`ls -l` の大きさ | 合った |
| Icarus N = 1・16・256・1,024 | 1.02〜1.03・3.79〜3.83・8.19〜12.79・11.80〜12.13 秒 | 同じ (`time` の経過時間) | 合った |
| Icarus の起動 | 1 クロックで 0.00 秒 | 同じ | 合った |
| N = 4,096 | Verilator で作れない (展開の上限) | `Loop unrolling took too long ... --unroll-count above 3075` | 合った |

## 出典

自作。速さの数はこの PC で測った値で、どの PC でも同じになる数ではない。

参考: [Verilator のマニュアル](https://www.verilator.org/guide/latest/)、[Icarus Verilog のドキュメント](https://steveicarus.github.io/iverilog/)、[Discrete-event simulation (Wikipedia 英語版)](https://en.wikipedia.org/wiki/Discrete-event_simulation)

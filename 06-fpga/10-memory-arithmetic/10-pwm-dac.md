---
book: fpga
chapter: 10
id: 10-10
title: PWM の DAC とひずみ
tier: 200
source: 自作
board: BB
device: FPGA
---

# 10-10 PWM の DAC とひずみ

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は Verilator で 0.2 秒ぶん回し、出たビット列を Python で RC に通して FFT した。
> 合成・配置配線・ビットストリーム作りまで手元の PC で通した。書き込みと AD3 での測定はしていない。
> 「見るべき値」はシミュレーションと計算の値で、測った値ではない。

10-9 の 1 ビットの ΔΣ の代わりに、**PWM** (パルス幅変調。2-11) で 1 kHz の正弦を出す。
1 周期の中の 1 の長さを、正弦の値に比べて変える。平均の電圧は ΔΣ と同じ式 (3.3 V × 1 の割合) になるのに、
同じ RC で均すと、**ひずみ** (2 kHz・3 kHz の高調波) と、PWM の周期の**さざ波** (リプル) がずっと大きく残る。
この題では、10-9 と同じ回路のまま Verilog だけを PWM に替え、8 ビットと 6 ビットの PWM を ΔΣ と数で比べる。

実体配線図・回路図・AD3 のつなぎは 10-9 と同じ (前の題の基板をそのまま使い、Verilog だけを替える題)。10-9 の図2・図3 を見る。
ピンも同じで、`out_rc` (IO69) を R<sub>1</sub> = 10 kΩ・C<sub>1</sub> = 10 nF へ、同じビットを `out_la` (IO68) から Logic の DIO0 へ出す。

## 説明

- **PWM の DAC**: 3 MHz の刻みで数えるカウンタ `cnt` (BITS ビット) を回し、`cnt` が `duty` より小さい間だけ 1 を出す。
  `duty` は、1 周期 (2<sup>BITS</sup> 刻み) の終わりに、正弦の表の値の上 BITS ビットで決め直す
- **周期と分解能の取り合い**: 刻みは 3 MHz に決めた (ブレッドボードの 3 MHz の決まり。8-13) ので、ビット数を増やすと周期が延びる

| BITS | 段の数 | PWM の周期 | PWM の周波数 (さざ波の周波数) | 1 kHz の 1 周期に何回決め直すか |
| --- | --- | --- | --- | --- |
| 8 | 256 | 85.33 µs (マイクロ秒) | 11.72 kHz | 11.7 回 |
| 6 | 64 | 21.33 µs | 46.88 kHz | 46.9 回 |
| (ΔΣ、10-9) | 256 | — | 雑音は 1.5 MHz まで広がる | 毎刻み |

- **さざ波**: RC (f<sub>c</sub> = 1.59 kHz) は 11.72 kHz を 1/7.4 (−17.4 dB) にしか減らせない。1 次の RC は 10 倍の周波数で 1/10 にしか減らさないので、
  PWM の周波数を信号から十分に離すか、RC の段を重ねる。ΔΣ は 1 と 0 を細かく混ぜるので、変わり目の成分の大半が 100 kHz より上にあり、同じ RC で十分に減る
- **ひずみ**: この PWM は、周期の頭で `duty` を決め、頭から 1 を出す。幅が広がると、1 の真ん中 (パルスの重心) が後ろへずれる。
  正弦の値によって時刻のずれ方が変わるので、2 倍・3 倍の周波数の成分 (高調波) が生まれる。ずれは PWM の周期に比例するので、**PWM の周波数を 4 倍にすると、2 次の高調波はおよそ 1/4 (−12 dB) になる** (下の表の 8 ビットと 6 ビットの差)
- **量子化**: 6 ビットでは段が 64 しかなく、正弦を細かく出せない。表の値の下 2 ビットを捨てる (切り捨て) ので、平均の電圧も 3.3 V × 1.5 ÷ 256 = 19 mV 下がる

## Verilog

```verilog
// pwmdac.v  PWM の DAC。10-9 の dsdac と同じピン・同じ 3 MHz の刻み・同じ 1 kHz の正弦で、
//   ΔΣ の代わりに PWM を出す。BITS ビットの PWM の 1 周期は 2^BITS 刻み (8 ビットで 11.72 kHz、6 ビットで 46.88 kHz)
module pwmdac #(
    parameter        BITS = 8,          // PWM の分解能 (1〜8)
    parameter [23:0] FTW  = 24'd5592    // 999.93 Hz (10-9 と同じ)
) (
    input      clk,                     // 52 番ピン。27 MHz
    input      rst_n,                   // 4 番ピン
    output reg out_rc,                  // IO69。RC へ
    output reg out_la,                  // IO68。同じビットを Logic へ
    output     sync                     // IO57
);
    reg [3:0]      div;
    wire           ce = (div == 4'd0);  // 3 MHz の刻み
    reg [23:0]     phase;
    reg [7:0]      sine [0:255];
    reg [BITS-1:0] cnt;                 // PWM の周期を数える
    reg [BITS-1:0] duty;                // この周期の 1 の刻みの数

    initial $readmemh("sine256.hex", sine);

    always @(posedge clk)
        if (!rst_n) begin
            div <= 4'd0; phase <= 24'd0; cnt <= {BITS{1'b0}}; duty <= {BITS{1'b0}};
            out_rc <= 1'b0; out_la <= 1'b0;
        end else begin
            div <= (div == 4'd8) ? 4'd0 : div + 4'd1;
            if (ce) begin
                phase <= phase + FTW;
                cnt   <= cnt + 1'b1;
                if (cnt == {BITS{1'b1}})                        // 周期の終わりで、次の周期の幅を決める
                    duty <= sine[phase[23:16]][7 -: BITS];      // 表の値の上 BITS ビット
                out_rc <= (cnt < duty);                         // 周期の頭から duty 刻みだけ 1
                out_la <= (cnt < duty);
            end
        end

    assign sync = ~phase[23];
endmodule
```

- 10-9 の `dsdac` と、ポートの名前・ピン・制約ファイル (`sim/09-delta-sigma.cst`)・表 (`sim/09-delta-sigma-sine.hex`) が同じ。書き込むビットストリームだけを替える
- `duty` が 255 のとき、1 は 255 刻みで、1 刻み (333 ns) だけ 0 が残る。`duty` を 8 ビットで持つ限り、ずっと 1 にはならない
- リセットの直後の 1 周期は `duty` = 0 なので、出力は 0 のまま (図1)

## 動かす (シミュレーション)

テストベンチ (`sim/10-pwm-dac-tb.v`) は 10-9 の `tb_ds` と同じ形で、刻みごとのビットを `pwm_bits.txt` に書く。BITS は `-GBITS=6` で替える。
FFT は 10-9 の `sim/09-delta-sigma-fft.py` を同じ RC (10 kΩ・10 nF) で使った。

```bash
# WSL2 の bash
verilator --lint-only -Wall pwmdac.v
verilator --lint-only -Wall -GBITS=6 pwmdac.v
verilator --binary --timing --top-module tb_pwm -GBITS=8 pwmdac.v tb_pwm.v
./obj_dir/Vtb_pwm && python3 ds_rc_fft.py pwm_bits.txt
```

2 つの lint は警告 0 件 (Verilator 5.042)。8 ビットの結果は次のとおり。

```text
600000 ビットのうち 1 は 298744 (平均 0.4979)
fo 999.93 Hz amp 1.3792 Vp = 12.79 dBm, mean 1.6437 V
 h2 133.5842 mV -20.3 dBc -7.5 dBm
 h3 19.2639 mV -37.1 dBc -24.3 dBm
 h4 3.5556 mV -51.8 dBc -39.0 dBm
 h5 0.5591 mV -67.8 dBc -55.1 dBm
 other max 0-20000: 11720 Hz -23.0 dBc -10.2 dBm
 other max 20000-100000: 23440 Hz -34.2 dBc -21.4 dBm
 other max 100000-1.5e+06: 105470 Hz -59.0 dBc -46.2 dBm
 fit amp 1.3793 V, resid rms 160.02 mV, resid pp 889.8 mV, SNR 15.7 dB
```

6 ビット (`-GBITS=6`) では、1 の割合 0.4922、2 次 −32.2 dBc、3 次 −58.3 dBc、46.87 kHz に −36.3 dBc、SN 比 27.9 dB だった。

## 3 つを比べる

同じ RC (10 kΩ・10 nF)、同じ 1 kHz の正弦、同じ 3 MHz の刻みで比べた値 (シミュレーション + RC の計算)。

| 方式 | 1 kHz の振幅 | 2 次 | 3 次 | いちばん大きいさざ波の線 | 正弦を引いた残り | SN 比 |
| --- | --- | --- | --- | --- | --- | --- |
| PWM 8 ビット | 1.379 V<sub>p</sub> | **−20.3 dBc** | −37.1 dBc | 11.72 kHz に −23.0 dBc | 160 mV<sub>rms</sub>・890 mVpp | 15.7 dB |
| PWM 6 ビット | 1.390 V<sub>p</sub> | −32.2 dBc | −58.3 dBc | 46.87 kHz に −36.3 dBc | 39.8 mV<sub>rms</sub>・217 mVpp | 27.9 dB |
| ΔΣ (10-9) | 1.392 V<sub>p</sub> | −86.8 dBc | −68.0 dBc | 8.29 kHz に −77.7 dBc | 3.20 mV<sub>rms</sub>・14.1 mVpp | 49.8 dB |

- 8 ビットの PWM は、2 次の高調波が基本波の 1/10 (−20 dB) もある。同じ平均を出していても、波形は正弦から大きく崩れる
- 6 ビットにして PWM の周波数を 4 倍にすると、2 次は 12 dB 減った (上の「ひずみ」の見込みどおり)。さざ波も減ったが、段が 64 に粗くなった
- ΔΣ は、ひずみもさざ波も小さい。SN 比は表の 8 ビットの量子化で決まる上限 (49.9 dB) に近い
- PWM を良くする手は、ほかにもある: RC を 2 段にする、パルスを周期の真ん中に置く (両側を動かす)、刻みを速くする (ブレッドボードの外で)。この題では試していない

## Logic に見えるはずの画面

テストベンチがクロックの番号で出した変わり目を、1 クロック = 1/27 µs で時刻に直して描いた (8 ビット。測った値ではない)。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/logic/10-pwm-dac.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図1 最初の 1 周期は 0 で 2 周期目から幅が 190 238 255 刻みと広がる
device: ad3
time: 33us/div
sample: 20MHz
signals:
  PWM: dio0 edges 0s=0 85.37us=1 148.704us=0 170.704us=1 250.037us=0 256.037us=1
  SYNC: dio1 high
cursors: [85.37us, 148.704us]
```

</details>

- X1 = 85.37 µs (2 周期目の頭) から X2 = 148.70 µs (幅の終わり) まで ΔX = 63.33 µs で、190 刻み (× 333 ns)。
  1 周期目の終わり (255 刻み目) の位相で引いた表の 21 番地の値 190 が、そのまま幅になった
- 3 周期目は 238 刻み、4 周期目は 255 刻み (最後に 333 ns だけ 0)。正弦の頂上に近づくほど幅が広がる

## Spectrum に見えるはずの画面

8 ビットの PWM の FFT から、大きい順に 5 本を選んで描いた (計算値)。直流 (1.64 V) と細かな線は描いていない。

![スペクトラムアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/spectrum/10-pwm-dac.svg)

<details><summary>図の元 (spectrum フェンス)</summary>

```spectrum
# スペクトラムアナライザの画面 (tommie-fence の spectrum フェンス)
title: 図2 8 ビットの PWM は 2 kHz が 20 dB 下に立ち 11.72 kHz にさざ波の線
device: ad3
sweep: 0-20kHz
samples: 8192
window: flattop
unit: dBm
signal:
  - sine 999.93Hz 1.3792V
  - sine 1999.9Hz 133.58mV
  - sine 2999.8Hz 19.264mV
  - sine 3999.7Hz 3.5556mV
  - sine 11720Hz -10.2dBm
markers: [1kHz, 2kHz, 3kHz, 11.72kHz]
```

</details>

## 見るべき値

シミュレーションと計算の値。実機で測っていない。

| 項目 | 見るべき値 (8 ビット) | 6 ビット | 測った値 |
| --- | --- | --- | --- |
| 1 kHz の振幅 | 1.379 V<sub>p</sub> (12.79 dBm) | 1.390 V<sub>p</sub> (12.86 dBm) | 測って書く |
| 2 kHz (2 次) | −20.3 dBc (−7.5 dBm) | −32.2 dBc (−19.4 dBm) | 測って書く |
| 3 kHz (3 次) | −37.1 dBc (−24.3 dBm) | −58.3 dBc (−45.5 dBm) | 測って書く |
| さざ波の線 | 11.72 kHz に −10.2 dBm | 46.87 kHz に −23.5 dBm | 測って書く |
| RC の出力の平均 | 1.644 V | 1.625 V | 測って書く |
| PWM の周期 (Logic) | 85.33 µs | 21.33 µs | 測って書く |

46.87 kHz の線を AD3 の Spectrum で見るには、範囲を 0〜100 kHz に広げる。Scope の時間軸 200 µs/div で、8 ビットのさざ波 (約 0.9 Vpp) は正弦の上にはっきり見えるはず。

## 合成・配置配線

10-9 と同じ制約ファイルで、8-4 と同じ 3 手を通した (`BITS` = 8。書き込みは未実行)。

| 見る所 | yosys 0.33 | yosys 0.70+16 |
| --- | --- | --- |
| nextpnr の LUT4・ALU・DFF | 197・48・42 | 174・48・42 |
| nextpnr の最高の周波数の見積り | 166.97 MHz (27 MHz で PASS) | 229.78 MHz (27 MHz で PASS) |

BSRAM と乗算器 (DSP) はどちらの版でも 0。`gowin_pack` はエラー無しで `.fs` を書いた。

## シミュレーションでの確かめ

Verilator 5.042・Python 3 (NumPy)・Yosys 0.33・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63・gowin_pack で、
`sim/10-pwm-dac.v` (`pwmdac`)・`sim/10-pwm-dac-tb.v` (`tb_pwm`) と、10-9 の `sim/09-delta-sigma-sine.hex`・`sim/09-delta-sigma.cst`・`sim/09-delta-sigma-fft.py` を走らせた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`、BITS = 8 と 6) | 警告 0 件 | 0 件 | 合った |
| 1 の割合 | 0.4979 (8 ビット)・0.4922 (6 ビット) | 同じ | 合った |
| RC の後の振幅・高調波・さざ波・SN 比 | 上の「3 つを比べる」の表 | `09-delta-sigma-fft.py` の出力と同じ | 合った |
| 図1の幅 | 190・238・255 刻み | クロックの番号の差 ÷ 9 (1 710・2 142・2 295 クロック) と同じ | 合った |
| 合成・配置配線 | 上の表 | 同じ | 合った |

「PWM の周波数を 4 倍にすると 2 次はおよそ 1/4」は、8 ビットと 6 ビットの 2 点 (−20.3 dBc と −32.2 dBc、差 11.9 dB) で確かめただけで、式から導いてはいない。
RC は理想の 1 次のモデルで、ピンの出力抵抗・H と L の電圧の違いは入れていない。実機は無いので、実機で出る数は確かめていない。

## 出典

自作。PWM の周期の頭から幅を出す形 (片側だけを動かす形) は、2-11 の PWM と同じ。

参考: [パルス幅変調 (Wikipedia)](https://ja.wikipedia.org/wiki/パルス幅変調)、[Pulse-width modulation (Wikipedia)](https://en.wikipedia.org/wiki/Pulse-width_modulation)

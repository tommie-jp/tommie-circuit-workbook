# おまけ: 3-5 の水晶を VNA で見る — 直列共振と並列共振

[3-5 水晶発振 — CMOS インバータ + 水晶](../05-crystal-oscillator.md) のおまけ。題ではないので、目次と進み具合の表には出ない。

発振回路に組む前に、水晶そのものの共振を LiteVNA64 の S21 で確かめられる (下限 50 kHz なので 4 MHz は範囲に入る)。
NanoVNA の教科書の 3-1 の直列治具のように水晶を CH0 と CH1 の間に直列に挿し、校正のあと S21 の Log Mag を 3.99〜4.02 MHz で掃引する。
直列共振 f<sub>s</sub> では信号がよく通り、そのすぐ上の並列共振 f<sub>p</sub> では通らない。
発振回路の周波数は、この 2 つの間 (22 pF の負荷容量で決まる所) に来る。測り方と読み方の詳細は
03-nanovna/04-components/06-crystal.md (4-6)。

見えるはずの画面 (理想のモデル。HC-49/U の 4 MHz の典型値として C<sub>m</sub> = 31.66 fF、L<sub>m</sub> = 50 mH、R<sub>m</sub> = 50 Ω、C<sub>0</sub> = 5 pF を仮定した目安で、実測ではない)。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/03-oscillators/05-crystal-vna/vna/README.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: litevna64
sweep: 3.99M-4.02M 401
title: 図1 4 MHz 水晶の S21 — fs (通る) と fp (通らない)
dut:
  - series C 31.66f esl 50m esr 50 cp 5p
traces:
  - S21 logmag
markers:
  - 4.0001M
  - 4.0127M
```

</details>

f<sub>p</sub> = f<sub>s</sub>·√(1 + C<sub>m</sub>/C<sub>0</sub>) ≈ 4.0127 MHz で、f<sub>s</sub> との差は約 13 kHz。
図の読み値は、f<sub>s</sub> (4.000 MHz) で −4.0 dB (R<sub>m</sub> = 50 Ω が 50 Ω の 2 つの間に直列に入るため 0 dB にはならない)、
f<sub>p</sub> (4.013 MHz) で −76 dB。
水晶の刻印 (4.000 MHz) は、負荷容量 (ここでは C1・C2 の直列 約 11 pF) を付けた状態の周波数なので、
単体で測る f<sub>s</sub> と f<sub>p</sub> の間に収まるのが正しい。

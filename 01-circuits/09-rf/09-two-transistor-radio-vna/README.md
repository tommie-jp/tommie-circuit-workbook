# おまけ: 9-9 の同調回路を VNA で見る — バーアンテナの並列共振

[9-9 2 石ラジオ — 高周波増幅 + 低周波増幅](../09-two-transistor-radio.md) のおまけ。題ではないので、目次と進み具合の表には出ない。

W1 の代わりに LiteVNA64 を使うと、バーアンテナの 1 次 (約 530 µH) と同調の容量 (VC1 と C<sub>T</sub> を合わせた約 48 pF) の
並列だけを、放送の電波なしで測れる。この並列を回路から外し、CH0 と CH1 の間に**直列**に挿して、S21 の Log Mag を 0.8〜1.2 MHz で掃引する。
並列共振ではインピーダンスが非常に大きくなって信号が通らないので、f<sub>0</sub> だけ深い谷になる。
03-nanovna/03-fixtures/01-series-fixture.md (3-1) の直列治具が使える。

見えるはずの画面 (理想のモデル。コイルの損失を並列の 333 kΩ (Q = 100) とした目安で、実測ではない)。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/09-two-transistor-radio-vna/vna/README.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: litevna64
sweep: 0.8M-1.2M 401
title: 図1 同調回路 (T1 の 1 次 530 µH ∥ 48 pF) の S21 — f0 で深い谷
dut:
  - series L 530u cp 48p rp 333k
traces:
  - S21 logmag
markers:
  - 0.998M
```

</details>

- 谷の位置は f<sub>0</sub> = 1 / (2π√(530 µH × 48 pF)) ≈ 0.998 MHz で、図の読み値は 0.998 MHz で約 −70 dB。VC1 を回すと動く
- 実物は図ほど深くならない。コイルの Q、バーアンテナの置き方、治具の漏れで浅くなり、手や金属を近づけても動く

## LTspice での確かめ

谷は式で確かめた (走らせていない)。f<sub>0</sub> = 1/(2π√(LC)) = 0.998 MHz、深さは 2Z<sub>0</sub>/(R<sub>p</sub> + 2Z<sub>0</sub>) = −70.5 dB で、図1 の読み値 (0.998 MHz、約 −70 dB) と合う。

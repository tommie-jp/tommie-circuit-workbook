# 電験三種の教科書

> [!WARNING]
> この教科書は AI (Claude) が書いたもので、人間の専門家の校正を受けていない。
> 回路・数値・手順が間違っている可能性がある。組む前に自分で確かめてほしい。

第三種電気主任技術者試験 (電験三種) の 4 科目の範囲を、机の上の低い電圧の実験で
確かめる。第 0〜13 章。式を覚える前に、測った値が式どおりになるのを見る。

**試験の回路図は新 JIS (JIS C 0617、IEC 60617 準拠) で描かれている。** 抵抗は箱、
コイルは半円の連なり、コンデンサは 2 本の平行線。「抵抗はギザギザ、コイルは巻線」は
1999 年に廃止された旧 JIS C 0301 の記号で、問題用紙には出ない。古い参考書や
電子工作の本で覚えた人は、まず記号を読み替える。この本の回路図も試験と同じ新 JIS で描く。

| 規格 | 抵抗 | コイル | 状態 |
| --- | --- | --- | --- |
| 旧 JIS C 0301 | ギザギザ | 巻線 (ループ) | 1999 年に廃止 |
| 新 JIS C 0617 | 長方形 (箱) | 半円の連なり | 1997・1999 年に制定、現行。試験の図はこれ |

- **章の名前の頭は科目**: 理論 (第 1〜7 章)・機械 (第 8〜11 章)・電力 (第 12 章)・
  法規 (第 13 章)。科目ごとに受けるなら、その科目の章だけ読めばよい。
  理論はほかの科目の土台なので先に読む
- **章の順は 理論 → 機械 → 電力 → 法規**。試験の並び (理論・電力・機械・法規) と違い、
  機械を電力の前に置いた。電力の実験で機械の章の発電機・変圧器・チョッパを使うため
- **過去問は載せない**。試験の範囲
  ([電気技術者試験センターの試験概要](https://www.shiken.or.jp/chief/third/overview/))
  の単元に沿って実験を組んだ。問題演習は試験センターが公開している過去問で行う
- **回路図は試験の図と同じ新 JIS** (上の表)。フェンスの `style:` に `standard: jis` を書く
- **基板の印**: BB = ブレッドボード、PF = perfboard、— = 基板を使わない
  (コイル・磁石・モータ・水槽など)
- **計器**: テスターと Analog Discovery (AD)。電力は AD の Math で v × i を平均して測る。
  回路図には試験の図と同じく電流計・電力計の記号を描くことがあり、本文に AD での測り方を書く
- **安全**: 商用電源 (AC 100 V) に直に繋がない。交流は AD の波形発生器
  (**AD3 の仕様で 30 mA まで** (歪みなし。40 mA で保護が働く)。この本の回路は余裕を見て
  10 mA 以内で組む。0-1) か、それを OP アンプで受けたバッファ (0-4)、または AC 出力の
  AC アダプタ (二次側 12 V 以下) から取る。三相は AD の 2 ch と OP アンプで作る (4-1)
- **直流の電源は 5 V が既定** (USB の 5 V、AD の Supplies、単 3 電池 3 本の 4.5 V)。
  外すのは、2 電源の題の 2 つ目 (見分けるため 3 V、1-3・1-4)、0.2〜0.5 A を流す
  電磁気の題のコイルの側 (抵抗の発熱を抑えるため 3 V、2-4・2-5・2-9・2-10)、電池そのものを
  測る題 (単 3 を 1 本、1-7)、電圧を段で変える題 (電池 1〜3 本、9-1)、AC アダプタの二次側
  (12 V 前後の交流) そのものを測る題 (0-5) だけ
- [回路の教科書](../01-circuits/README.md) と重なる回路もある。あちらは組んで動かす本、
  こちらは測って式を確かめる本で、同じ回路でも見る値が違う
- **ほかの冊に任せた単元**: 次の単元は同じ実験がほかの冊にあるので、この冊では題にしない。
  抵抗の温度係数は [01-circuits 1-16](../01-circuits/01-basics/16-lamp-nonlinear.md)、
  熱電効果は [1-15](../01-circuits/01-basics/15-thermocouple.md)、
  RC の移相発振は [3-11](../01-circuits/03-oscillators/11-phase-shift.md)、
  周波数の測定は [0-9](../01-circuits/00-measure/09-frequency-counter.md)、
  フリップフロップとカウンタは [10-5](../01-circuits/10-logic/05-d-flip-flop.md)、
  R-2R のはしご回路は [06-fpga 12-5](../06-fpga/12-projects/05-dds.md)

<!-- toc:start -->

必須・入門・中級・発展は計画の数で、入れ子で数える (入門は必須を含み、中級は入門を含み、発展は全部)。
済 は書き終えた題の数。書き終えた題は link になっている。

| 章 | 題名 | 必須 | 入門 | 中級 | 発展 | 済 |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | 道具と安全 | 3 | 6 | 10 | 10 | 10 |
| 1 | 理論 — 直流回路 | 6 | 10 | 15 | 15 | 15 |
| 2 | 理論 — 静電気と電磁気 | 5 | 10 | 18 | 18 | 18 |
| 3 | 理論 — 交流回路 | 7 | 13 | 21 | 21 | 21 |
| 4 | 理論 — 三相交流 | 4 | 8 | 16 | 16 | 16 |
| 5 | 理論 — 過渡現象 | 3 | 6 | 10 | 10 | 10 |
| 6 | 理論 — 電子回路 | 4 | 9 | 13 | 13 | 13 |
| 7 | 理論 — 電気計測 | 4 | 8 | 13 | 13 | 13 |
| 8 | 機械 — 変圧器 | 3 | 6 | 12 | 12 | 12 |
| 9 | 機械 — 回転機 | 3 | 7 | 15 | 15 | 15 |
| 10 | 機械 — パワーエレクトロニクス | 3 | 6 | 13 | 13 | 13 |
| 11 | 機械 — 照明・電熱・電気化学・制御・情報 | 2 | 5 | 12 | 12 | 12 |
| 12 | 電力 — 発電・送配電・蓄電 | 2 | 4 | 11 | 11 | 11 |
| 13 | 法規 — 保安と施設管理 | 1 | 2 | 5 | 5 | 5 |
| **計** | | **50** | **100** | **184** | **184** | **184** |

## 第 0 章 道具と安全

| # | 題 | 段 | 基板 |
| --- | --- | --- | --- |
| 0-1 | [安全の約束 — 商用電源に触れない。低圧の交流の作り方と電流の上限](00-tools/01-safety-promise.md) | 必須 | BB |
| 0-2 | [テスターの直流と交流 — 平均値形と真の実効値形で方形波の読みが違う](00-tools/02-tester-ac-dc.md) | 必須 | BB |
| 0-3 | [電圧と電流を同時に見る — シャント抵抗で電流を電圧に、AD の 2 ch](00-tools/03-shunt-2ch.md) | 必須 | BB |
| 0-4 | [低圧の交流電源を作る — AD の波形発生器を OP アンプとプッシュプルで受ける](00-tools/04-opamp-push-pull-ac.md) | 入門 | BB |
| 0-5 | [AC 出力の AC アダプタ — 無負荷と負荷で二次電圧が変わる](00-tools/05-ac-adapter-regulation.md) | 入門 | BB |
| 0-6 | [ヒューズと電流制限 — シャントの発熱も測る](00-tools/06-fuse-current-limit.md) | 入門 | BB |
| 0-7 | [電験の図記号と tommie-fence の記号の対応 — 1 枚の図に並べる](00-tools/07-symbols.md) | 中級 | — |
| 0-8 | [データロガー — 長い時間の変化を記録 (電池の放電・温度上昇)](00-tools/08-data-logger.md) | 中級 | — |
| 0-9 | [人体の抵抗を 3 V で測る — 乾いた手と濡れた手](00-tools/09-body-resistance.md) | 中級 | BB |
| 0-10 | [測った値のまとめ方 — 有効数字、表とグラフ、式との突き合わせ](00-tools/10-data-summary.md) | 中級 | — |

## 第 1 章 理論 — 直流回路

| # | 題 | 段 | 基板 |
| --- | --- | --- | --- |
| 1-1 | [オームの法則 — 電圧・電流・抵抗を同時に測る](01-dc-circuits/01-ohms-law.md) | 必須 | BB |
| 1-2 | [直列・並列の合成抵抗と分圧・分流](01-dc-circuits/02-series-parallel.md) | 必須 | BB |
| 1-3 | [キルヒホッフの法則 — 2 電源の回路で節点の電流と閉路の電圧](01-dc-circuits/03-kirchhoff.md) | 必須 | BB |
| 1-4 | [重ね合わせの理 — 電源を 1 つずつ残して足す](01-dc-circuits/04-superposition.md) | 必須 | BB |
| 1-5 | [テブナンの定理 — 開放電圧と内部抵抗を測って等価回路を作る](01-dc-circuits/05-thevenin.md) | 必須 | BB |
| 1-6 | [ホイートストンブリッジの平衡条件](01-dc-circuits/06-wheatstone-bridge.md) | 必須 | BB |
| 1-7 | [電池の内部抵抗 — 負荷を変えて端子電圧の直線を引く](01-dc-circuits/07-battery-internal-resistance.md) | 入門 | BB |
| 1-8 | [最大電力の伝達 — 負荷抵抗 = 内部抵抗](01-dc-circuits/08-maximum-power-transfer.md) | 入門 | BB |
| 1-9 | [電線の電圧降下 — 細く長い電線で負荷の電圧が下がる](01-dc-circuits/09-line-voltage-drop.md) | 入門 | BB |
| 1-10 | [Δ-Y 変換 — 端子間の抵抗が同じになることを測る](01-dc-circuits/10-delta-y-conversion.md) | 入門 | BB |
| 1-11 | [ミルマンの定理 — 並列の電源の電圧](01-dc-circuits/11-millman.md) | 中級 | BB |
| 1-12 | [ノートンの定理 — 電流源と電圧源の等価変換](01-dc-circuits/12-norton.md) | 中級 | BB |
| 1-15 | [ジュールの法則 — 抵抗の発熱と温度上昇](01-dc-circuits/15-joule-heating.md) | 中級 | BB |
| 1-17 | [対称な回路 — 立方体に組んだ抵抗 12 本の合成抵抗](01-dc-circuits/17-cube-resistors.md) | 中級 | PF |
| 1-18 | [非線形抵抗の動作点 — 電球と抵抗の直列を負荷線で](01-dc-circuits/18-lamp-load-line.md) | 中級 | BB |

## 第 2 章 理論 — 静電気と電磁気

| # | 題 | 段 | 基板 |
| --- | --- | --- | --- |
| 2-1 | [コンデンサの直列・並列 — 合成容量と分担電圧](02-electromagnetism/01-capacitors-series-parallel.md) | 必須 | BB |
| 2-2 | [平行平板コンデンサ — アルミ箔の面積・間隔・誘電体で容量が変わる](02-electromagnetism/02-parallel-plate-capacitor.md) | 必須 | — |
| 2-3 | [電磁誘導 — 磁石をコイルに出し入れして起電力 (レンツの法則)](02-electromagnetism/03-electromagnetic-induction.md) | 必須 | BB |
| 2-4 | [電流が作る磁界 — 電線の周りの方位磁針 (右ねじの法則)](02-electromagnetism/04-magnetic-field-of-current.md) | 必須 | — |
| 2-5 | [電磁力 — 磁石の間の電線が動く (フレミングの左手)](02-electromagnetism/05-electromagnetic-force.md) | 必須 | — |
| 2-6 | [自己インダクタンス — 巻数と鉄心でコイルの L が変わる](02-electromagnetism/06-self-inductance.md) | 入門 | BB |
| 2-7 | [相互インダクタンスと結合係数 — 2 つのコイルの距離](02-electromagnetism/07-mutual-inductance.md) | 入門 | BB |
| 2-8 | [和動接続と差動接続 — コイルの直列で極性を変える](02-electromagnetism/08-series-aiding-opposing.md) | 入門 | BB |
| 2-9 | [電磁石の吸引力 — 電流と巻数で変わる](02-electromagnetism/09-electromagnet-force.md) | 入門 | — |
| 2-10 | [ホール効果 — ホール素子で磁束密度を測る](02-electromagnetism/10-hall-effect.md) | 入門 | BB |
| 2-11 | [磁気回路 — 鉄心のすき間で磁束が減る](02-electromagnetism/11-magnetic-circuit.md) | 中級 | — |
| 2-12 | [ヒステリシス — 鉄心の B-H 曲線を XY 表示で](02-electromagnetism/12-hysteresis-bh-curve.md) | 中級 | BB |
| 2-13 | [うず電流 — 磁石がアルミ管の中をゆっくり落ちる](02-electromagnetism/13-eddy-current-tube.md) | 中級 | — |
| 2-14 | [静電誘導と静電遮へい — 誘導電圧が金網で消える](02-electromagnetism/14-electrostatic-shielding.md) | 中級 | — |
| 2-15 | [コンデンサの蓄えるエネルギー — 充電して LED を何秒光らせるか](02-electromagnetism/15-capacitor-energy-led.md) | 中級 | BB |
| 2-16 | [比誘電率 — 同じ電極で空気・紙・プラスチック](02-electromagnetism/16-relative-permittivity.md) | 中級 | — |
| 2-17 | [ファラデーの法則 — 磁石を落とす速さと起電力](02-electromagnetism/17-faraday-law-drop.md) | 中級 | — |
| 2-18 | [コイルの蓄えるエネルギー — 切った瞬間の逆起電力](02-electromagnetism/18-inductor-energy-flyback.md) | 中級 | BB |

## 第 3 章 理論 — 交流回路

| # | 題 | 段 | 基板 |
| --- | --- | --- | --- |
| 3-1 | [正弦波の最大値・実効値・平均値 — √2 と 2/π を測る](03-ac-circuits/01-sine-wave-values.md) | 必須 | BB |
| 3-2 | [R・L・C の電圧と電流の位相](03-ac-circuits/02-rlc-phase.md) | 必須 | BB |
| 3-3 | [RL 直列 — インピーダンスとベクトル図](03-ac-circuits/03-rl-series.md) | 必須 | BB |
| 3-4 | [RC 直列 — 電圧の和はベクトルの和](03-ac-circuits/04-rc-series.md) | 必須 | BB |
| 3-5 | [RLC 直列共振 — 共振周波数で電流が最大](03-ac-circuits/05-series-resonance.md) | 必須 | BB |
| 3-6 | [有効電力・無効電力・皮相電力と力率](03-ac-circuits/06-power-triangle.md) | 必須 | BB |
| 3-7 | [力率改善 — コンデンサを並列にして線電流を減らす](03-ac-circuits/07-power-factor.md) | 必須 | BB |
| 3-8 | [RLC 並列共振 — 共振で電流が最小](03-ac-circuits/08-parallel-resonance.md) | 入門 | BB |
| 3-9 | [リアクタンスの周波数特性 — X_L は f に比例、X_C は反比例](03-ac-circuits/09-reactance-frequency.md) | 入門 | BB |
| 3-10 | [記号法を測って確かめる — RL と C の並列の合成インピーダンス](03-ac-circuits/10-symbolic-impedance.md) | 入門 | BB |
| 3-11 | [Q と帯域幅 — 共振の鋭さを R で変える](03-ac-circuits/11-q-bandwidth.md) | 入門 | BB |
| 3-12 | [瞬時電力 — v × i の波形は 2 倍の周波数で脈打つ](03-ac-circuits/12-instantaneous-power.md) | 入門 | BB |
| 3-13 | [歪み波 — 方形波を FFT で基本波と高調波に分ける](03-ac-circuits/13-square-wave-fft.md) | 入門 | BB |
| 3-14 | [歪み波の実効値 — 各調波の実効値の二乗和の平方根](03-ac-circuits/14-distorted-rms.md) | 中級 | BB |
| 3-16 | [直列共振の電圧拡大 — L と C の電圧が電源より大きい](03-ac-circuits/16-voltage-magnification.md) | 中級 | BB |
| 3-17 | [直流と交流の重ね合わせ — 実効値の合成](03-ac-circuits/17-dc-ac-superposition.md) | 中級 | BB |
| 3-18 | [相互誘導回路の等価回路 — T 形に置き換える](03-ac-circuits/18-mutual-t-equivalent.md) | 中級 | BB |
| 3-19 | [位相の進み遅れをリサジュー図形で](03-ac-circuits/19-lissajous-phase.md) | 中級 | BB |
| 3-20 | [50 Hz と 60 Hz — 同じ負荷でリアクタンスと力率が変わる](03-ac-circuits/20-50hz-60hz.md) | 中級 | BB |
| 3-21 | [移相回路 — RC で位相を 90° ずらす](03-ac-circuits/21-rc-phase-shifter.md) | 中級 | BB |
| 3-22 | [ベクトル軌跡 — R を変えたときの電流の先端は円を描く](03-ac-circuits/22-vector-locus.md) | 中級 | BB |

## 第 4 章 理論 — 三相交流

| # | 題 | 段 | 基板 |
| --- | --- | --- | --- |
| 4-1 | [三相の信号を作る — AD の 2 ch (位相 120°) と OP アンプで 3 相目](04-three-phase/01-three-phase-source.md) | 必須 | BB |
| 4-2 | [Y 結線 — 線間電圧は相電圧の √3 倍、位相は 30° 進む](04-three-phase/02-star-connection.md) | 必須 | BB |
| 4-3 | [Δ 負荷 — 線電流は相電流の √3 倍](04-three-phase/03-delta-load.md) | 必須 | BB |
| 4-4 | [平衡負荷の中性線 — 平衡なら中性線の電流は 0](04-three-phase/04-neutral-wire.md) | 必須 | BB |
| 4-5 | [三相電力 — P = √3 VI cos θ](04-three-phase/05-three-phase-power.md) | 入門 | BB |
| 4-6 | [不平衡負荷 — 中性線の電流](04-three-phase/06-unbalanced-load.md) | 入門 | BB |
| 4-7 | [負荷の Y-Δ 変換 — 同じ線電流になる抵抗](04-three-phase/07-y-delta-conversion.md) | 入門 | BB |
| 4-8 | [二電力計法 — 2 つの読みの和が三相電力](04-three-phase/08-two-wattmeter.md) | 入門 | BB |
| 4-9 | [相順 — コンデンサと 2 つのランプで相回転を見分ける](04-three-phase/09-phase-sequence.md) | 中級 | BB |
| 4-10 | [V 結線 — 2 台で三相を作る、出力は Δ の 1/√3](04-three-phase/10-open-delta.md) | 中級 | BB |
| 4-11 | [回転磁界 — 3 つのコイルと方位磁針](04-three-phase/11-rotating-field.md) | 中級 | — |
| 4-12 | [三相交流を発電する — 小型 BLDC を回して 3 つの波形](04-three-phase/12-bldc-generator.md) | 中級 | — |
| 4-13 | [欠相 — 1 線が切れたときの各相の電圧](04-three-phase/13-open-phase.md) | 中級 | BB |
| 4-14 | [中性点の移動 — 中性線を外した不平衡 Y](04-three-phase/14-neutral-shift.md) | 中級 | BB |
| 4-15 | [三相の瞬時電力は一定 — 3 つの v × i の和](04-three-phase/15-instantaneous-power.md) | 中級 | BB |
| 4-16 | [三相の力率改善 — Δ に入れたコンデンサ](04-three-phase/16-three-phase-pf.md) | 中級 | BB |

## 第 5 章 理論 — 過渡現象

| # | 題 | 段 | 基板 |
| --- | --- | --- | --- |
| 5-1 | [RC の充電 — 時定数 τ = CR で 63 %](05-transients/01-rc-charging.md) | 必須 | BB |
| 5-2 | [RC の放電 — τ で 37 %](05-transients/02-rc-discharging.md) | 必須 | BB |
| 5-3 | [RL の電流の立ち上がり — τ = L / R](05-transients/03-rl-current-rise.md) | 必須 | BB |
| 5-4 | [方形波で繰り返し見る — 時定数と周期の比](05-transients/04-square-wave-period.md) | 入門 | BB |
| 5-5 | [RLC の過渡 — R で減衰振動・臨界・過制動](05-transients/05-rlc-transient.md) | 入門 | BB |
| 5-6 | [切り替えの瞬間 — C の電圧と L の電流は急に変わらない](05-transients/06-continuity-at-switching.md) | 入門 | BB |
| 5-7 | [微分回路と積分回路](05-transients/07-differentiator-integrator.md) | 中級 | BB |
| 5-8 | [充電したコンデンサ同士をつなぐ — エネルギーの半分が消える](05-transients/08-capacitor-charge-sharing.md) | 中級 | BB |
| 5-9 | [突入電流 — コンデンサ入力の整流で電源を入れた瞬間](05-transients/09-inrush-current.md) | 中級 | BB |
| 5-10 | [LC の自由振動 — 周波数と減衰](05-transients/10-lc-free-oscillation.md) | 中級 | BB |

## 第 6 章 理論 — 電子回路

| # | 題 | 段 | 基板 |
| --- | --- | --- | --- |
| 6-1 | [ダイオードの電圧電流特性](06-electronics/01-diode-characteristic.md) | 必須 | BB |
| 6-2 | [トランジスタの静特性 — I_C-V_CE と h_FE](06-electronics/02-transistor-characteristics.md) | 必須 | BB |
| 6-3 | [エミッタ接地増幅 — 電圧増幅度とバイアス](06-electronics/03-common-emitter-amp.md) | 必須 | BB |
| 6-4 | [OP アンプの反転・非反転増幅 — 仮想短絡](06-electronics/04-opamp-amplifiers.md) | 必須 | BB |
| 6-5 | [FET の伝達特性 — V_GS と I_D](06-electronics/05-fet-transfer.md) | 入門 | BB |
| 6-6 | [ツェナーダイオードの定電圧](06-electronics/06-zener-regulator.md) | 入門 | BB |
| 6-7 | [トランジスタのスイッチ — 飽和と遮断](06-electronics/07-transistor-switch.md) | 入門 | BB |
| 6-8 | [エミッタフォロア — 入出力インピーダンス](06-electronics/08-emitter-follower.md) | 入門 | BB |
| 6-9 | [負帰還 — 増幅度と帯域の交換](06-electronics/09-negative-feedback.md) | 入門 | BB |
| 6-10 | [デシベル — 増幅度と減衰を dB で](06-electronics/10-decibel.md) | 中級 | BB |
| 6-11 | [差動増幅と同相除去](06-electronics/11-differential-amp.md) | 中級 | BB |
| 6-15 | [OP アンプの加算・積分・微分](06-electronics/15-opamp-sum-integrate-differentiate.md) | 中級 | BB |
| 6-16 | [半導体の温度特性 — ダイオードの順電圧は約 −2 mV/°C](06-electronics/16-diode-temperature.md) | 中級 | BB |

## 第 7 章 理論 — 電気計測

| # | 題 | 段 | 基板 |
| --- | --- | --- | --- |
| 7-1 | [分流器 — 電流計の測定範囲を広げる](07-measurement/01-ammeter-shunt.md) | 必須 | BB |
| 7-2 | [倍率器 — 電圧計の測定範囲を広げる](07-measurement/02-voltmeter-multiplier.md) | 必須 | BB |
| 7-3 | [電圧計と電流計のつなぎ方で誤差が変わる (電圧計が先 / 電流計が先)](07-measurement/03-ammeter-voltmeter-position.md) | 必須 | BB |
| 7-4 | [誤差率と補正率 — 1 % の抵抗を測って計算する](07-measurement/04-error-correction-rate.md) | 必須 | BB |
| 7-5 | [電力計の結線 — 単相の電力を測る](07-measurement/05-wattmeter-connection.md) | 入門 | BB |
| 7-6 | [整流形の計器 — 平均値を測って実効値を表示する (波形率 1.11)](07-measurement/06-rectifier-meter.md) | 入門 | BB |
| 7-7 | [計器用変流器 (CT) — 二次を開放しない理由](07-measurement/07-current-transformer.md) | 入門 | BB |
| 7-8 | [交流ブリッジで C と L を測る](07-measurement/08-ac-bridge.md) | 入門 | BB |
| 7-9 | [電位差計法 — 電流を流さずに電圧を測る](07-measurement/09-potentiometer-method.md) | 中級 | BB |
| 7-10 | [低い抵抗の測定 — 4 端子法](07-measurement/10-four-terminal.md) | 中級 | BB |
| 7-13 | [電力量計の原理 — 電力を時間で積算する](07-measurement/13-energy-meter.md) | 中級 | — |
| 7-14 | [零位法と偏位法](07-measurement/14-null-deflection.md) | 中級 | BB |
| 7-16 | [ディジタル計器の分解能と確度 — 桁と ±digit](07-measurement/16-digital-meter-accuracy.md) | 中級 | — |

## 第 8 章 機械 — 変圧器

| # | 題 | 段 | 基板 |
| --- | --- | --- | --- |
| 8-1 | [巻数比と電圧比・電流比](08-transformers/01-turns-ratio.md) | 必須 | BB |
| 8-2 | [無負荷試験 — 励磁電流と鉄損](08-transformers/02-no-load-test.md) | 必須 | BB |
| 8-3 | [短絡試験 — 銅損とインピーダンス電圧](08-transformers/03-short-circuit-test.md) | 必須 | BB |
| 8-4 | [効率 — 負荷を変えて最大効率 (鉄損 = 銅損)](08-transformers/04-efficiency.md) | 入門 | BB |
| 8-5 | [電圧変動率 — 負荷をつなぐと二次電圧が下がる](08-transformers/05-voltage-regulation.md) | 入門 | BB |
| 8-6 | [極性試験 — 減極性と加極性](08-transformers/06-polarity-test.md) | 入門 | BB |
| 8-7 | [単巻変圧器 — 分路巻線と直列巻線](08-transformers/07-autotransformer.md) | 中級 | BB |
| 8-8 | [並行運転 — 巻数比がずれると循環電流](08-transformers/08-parallel-operation.md) | 中級 | BB |
| 8-9 | [三相の結線 — Y-Δ で位相が 30° ずれる](08-transformers/09-y-delta.md) | 中級 | BB |
| 8-10 | [励磁突入電流と鉄心の飽和](08-transformers/10-inrush-current.md) | 中級 | BB |
| 8-11 | [計器用変成器の比誤差 — 負担を変える](08-transformers/11-ct-ratio-error.md) | 中級 | BB |
| 8-12 | [等価回路を組む — 8-2・8-3 の値から一次換算](08-transformers/12-equivalent-circuit.md) | 中級 | — |

## 第 9 章 機械 — 回転機

| # | 題 | 段 | 基板 |
| --- | --- | --- | --- |
| 9-1 | [直流モータの逆起電力 — 回転数に比例する](09-rotating-machines/01-back-emf.md) | 必須 | BB |
| 9-2 | [直流モータを発電機に — 回す速さと起電力](09-rotating-machines/02-motor-as-generator.md) | 必須 | BB |
| 9-3 | [アラゴの円板 — 回る磁石にアルミ円板がついて回る (誘導機の原理)](09-rotating-machines/03-arago-disk.md) | 必須 | — |
| 9-4 | [直流モータの速度制御 — 電圧 (PWM) で速さが変わる](09-rotating-machines/04-pwm-speed-control.md) | 入門 | BB |
| 9-5 | [トルクと電流 — 負荷を掛けると電流が増える](09-rotating-machines/05-torque-current.md) | 入門 | BB |
| 9-6 | [同期速度 — BLDC を三相で回して N = 120 f / p](09-rotating-machines/06-synchronous-speed.md) | 入門 | BB |
| 9-7 | [ステッピングモータ — パルスの数と回転角](09-rotating-machines/07-stepper-motor.md) | 入門 | BB |
| 9-8 | [すべり — 回転磁界の中のアルミ缶は磁界より遅く回る](09-rotating-machines/08-slip.md) | 中級 | — |
| 9-9 | [直流発電機の外部特性 — 負荷で端子電圧が下がる](09-rotating-machines/09-dc-generator-external.md) | 中級 | BB |
| 9-10 | [発電ブレーキ — モータの端子を抵抗で閉じると早く止まる](09-rotating-machines/10-dynamic-braking.md) | 中級 | BB |
| 9-12 | [同期発電機の負荷特性 — 同期インピーダンス](09-rotating-machines/12-synchronous-impedance.md) | 中級 | BB |
| 9-13 | [ブラシレスモータの転流 — ホール素子で相を切り替える](09-rotating-machines/13-bldc-hall-commutation.md) | 中級 | BB |
| 9-14 | [モータの効率 — 入力電力とおもりを持ち上げる仕事](09-rotating-machines/14-motor-efficiency.md) | 中級 | — |
| 9-15 | [サーボ機構 — 位置のフィードバック](09-rotating-machines/15-servo-feedback.md) | 中級 | BB |
| 9-16 | [始動電流 — モータを入れた瞬間の電流](09-rotating-machines/16-starting-current.md) | 中級 | BB |

## 第 10 章 機械 — パワーエレクトロニクス

| # | 題 | 段 | 基板 |
| --- | --- | --- | --- |
| 10-1 | [単相の半波整流と全波整流 — 平均値は 0.45 V と 0.9 V](10-power-electronics/01-rectifiers.md) | 必須 | BB |
| 10-2 | [平滑コンデンサとリップル](10-power-electronics/02-smoothing-ripple.md) | 必須 | BB |
| 10-3 | [降圧チョッパ — 出力電圧 = デューティ比 × 入力](10-power-electronics/03-buck-chopper.md) | 必須 | BB |
| 10-4 | [昇圧チョッパ — 出力電圧 = 入力 / (1 − デューティ比)](10-power-electronics/04-boost-chopper.md) | 入門 | BB |
| 10-5 | [サイリスタの位相制御 — 点弧角で平均電圧 (低圧 AC)](10-power-electronics/05-thyristor-phase-control.md) | 入門 | BB |
| 10-6 | [単相インバータ — H ブリッジで直流から交流](10-power-electronics/06-single-phase-inverter.md) | 入門 | BB |
| 10-7 | [三相全波整流 — 6 パルスとリップル](10-power-electronics/07-three-phase-bridge.md) | 中級 | BB |
| 10-8 | [PWM インバータ — 正弦波 PWM と LC フィルタ](10-power-electronics/08-sine-pwm-inverter.md) | 中級 | BB |
| 10-10 | [還流ダイオード — 誘導負荷の電流が途切れない](10-power-electronics/10-freewheel-diode.md) | 中級 | BB |
| 10-11 | [昇降圧チョッパ — 出力の極性が反転する](10-power-electronics/11-buck-boost.md) | 中級 | BB |
| 10-12 | [スイッチング損失 — MOSFET の発熱と周波数](10-power-electronics/12-switching-loss.md) | 中級 | BB |
| 10-13 | [VVVF — 周波数と電圧を一緒に変えて BLDC を回す](10-power-electronics/13-vvvf.md) | 中級 | BB |
| 10-14 | [整流回路の力率 — 電流の歪みで力率が下がる](10-power-electronics/14-rectifier-power-factor.md) | 中級 | BB |

## 第 11 章 機械 — 照明・電熱・電気化学・制御・情報

| # | 題 | 段 | 基板 |
| --- | --- | --- | --- |
| 11-1 | [照度の逆二乗則 — LED からの距離とフォトダイオードの電流](11-applications/01-inverse-square-law.md) | 必須 | BB |
| 11-2 | [オン・オフ制御 — 温度を一定に保つ (サーミスタ + 比較器 + ヒータ)](11-applications/02-on-off-control.md) | 必須 | BB |
| 11-3 | [一次遅れ系のステップ応答 — RC で模す](11-applications/03-first-order-step.md) | 入門 | BB |
| 11-4 | [ボード線図 — 折れ点で −3 dB、−20 dB/dec](11-applications/04-bode-plot.md) | 入門 | BB |
| 11-5 | [論理回路 — AND・OR・NOT と真理値表](11-applications/05-logic-gates.md) | 入門 | BB |
| 11-6 | [電気分解 — 流した電荷と発生した気体の量 (ファラデーの法則)](11-applications/06-electrolysis.md) | 中級 | — |
| 11-7 | [電池の起電力と内部抵抗 — ボルタ電池・ダニエル電池](11-applications/07-cell-emf.md) | 中級 | — |
| 11-8 | [ペルチェ素子 — 電流の向きで冷える側が入れ替わる](11-applications/08-peltier.md) | 中級 | — |
| 11-9 | [電熱 — セメント抵抗でアルミ塊を温め、電力量と温度上昇 (比熱)](11-applications/09-joule-heating.md) | 中級 | — |
| 11-10 | [PID 制御 — モータの速さを一定に (Pico)](11-applications/10-pid-motor.md) | 中級 | BB |
| 11-12 | [シーケンス制御 — リレーの自己保持回路](11-applications/12-self-holding.md) | 中級 | BB |
| 11-14 | [A-D 変換 — 分解能と量子化誤差](11-applications/14-adc-quantization.md) | 中級 | BB |

## 第 12 章 電力 — 発電・送配電・蓄電

| # | 題 | 段 | 基板 |
| --- | --- | --- | --- |
| 12-1 | [太陽電池の I-V 特性と最大電力点](12-power-systems/01-solar-iv-curve.md) | 必須 | BB |
| 12-2 | [送電線のモデル — R と L の線路で電圧降下と電力損失](12-power-systems/02-transmission-line-model.md) | 必須 | BB |
| 12-3 | [力率と送電損失 — 同じ電力を運ぶ電流が力率で変わる](12-power-systems/03-power-factor-line-loss.md) | 入門 | BB |
| 12-4 | [単相 3 線式 — 中性線が切れると電圧が偏る](12-power-systems/04-single-phase-three-wire.md) | 入門 | BB |
| 12-5 | [フェランチ効果 — 軽負荷で受電端の電圧が上がる (π 形のモデル)](12-power-systems/05-ferranti-effect.md) | 中級 | BB |
| 12-6 | [調相 — 受電端のコンデンサで電圧を保つ](12-power-systems/06-phase-modifying-capacitor.md) | 中級 | BB |
| 12-7 | [短絡電流と % インピーダンス](12-power-systems/07-short-circuit-percent-impedance.md) | 中級 | BB |
| 12-8 | [過電流継電器 — 設定を超えると遮断する (比較器 + リレー)](12-power-systems/08-overcurrent-relay.md) | 中級 | BB |
| 12-9 | [地絡と零相電流 — 零相変流器で漏れを見つける](12-power-systems/09-zero-phase-ct.md) | 中級 | — |
| 12-10 | [風力・水力の模型 — 小さな発電機の回転と出力](12-power-systems/10-wind-hydro-generator.md) | 中級 | — |
| 12-11 | [蓄電池の充放電と効率 — 蓄電所の小さな模型](12-power-systems/11-battery-efficiency.md) | 中級 | BB |

## 第 13 章 法規 — 保安と施設管理

| # | 題 | 段 | 基板 |
| --- | --- | --- | --- |
| 13-1 | [接地の効果 — 漏電した機器に触れたときの電圧 (抵抗のモデル、5 V)](13-regulations/01-grounding-effect.md) | 必須 | BB |
| 13-2 | [漏電遮断器の原理 — 往きと帰りの電流の差](13-regulations/02-earth-leakage-breaker.md) | 入門 | BB |
| 13-3 | [絶縁抵抗の測定の原理 — 高い抵抗を µA で](13-regulations/03-insulation-resistance.md) | 中級 | BB |
| 13-4 | [接地抵抗の測定の原理 — 電位降下法 (水槽の模型、AD の低い交流)](13-regulations/04-earth-resistance.md) | 中級 | — |
| 13-5 | [電線の太さ — 電圧降下と発熱 (許容電流の考え方)](13-regulations/05-wire-size-heating.md) | 中級 | BB |

<!-- toc:end -->

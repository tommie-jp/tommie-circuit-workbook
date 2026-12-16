# Glossary and style for the English edition

The Japanese text is the source. The English text is a translation of it: when a fact is wrong, fix the Japanese
file and translate it again. Read this file, `.claude/skills/workbook-writing/SKILL.md` and the `README.md`
section "単位の書き方" before translating. Add a term here the first time you need it.

## Structure of an exercise

Same file name and same order as the Japanese file (`en/<book>/<chapter>/<name>.md`). The front matter keeps every
key of the Japanese file (`book`, `chapter`, `id`, `tier`, `source`, `board`, `tools`, `device`, `era`) with the
same values. Only `title` is English. Add `ja: <hash>` (see "Staleness").
The first heading is `# <id> <title>`.

A page directly under a book (`01-circuits/README.md`, `01-circuits/rules.md`) and a side note (`<NN>-<name>/README.md`) are
not exercises and have no front matter in Japanese. Their English copies have only `title` and `ja`, and the first heading is
`# <title>`. The contents between `<!-- toc:start -->` and `<!-- toc:end -->` are written by `npm run toc`, not by hand, and do not
count for `ja`. The English names of books and chapters are in `scripts/books-en.mjs`; a planned exercise that is not written
yet takes its English title from `title_en` in `plan.yaml`.

| Japanese section | English section |
| --- | --- |
| 説明 | Overview |
| 回路図 | Schematic |
| 実体配線図 | Wiring diagram |
| 部品 | Parts |
| 部品表 | Parts list |
| 計器の設定 | Instrument settings |
| 掃引の設定 | Sweep settings |
| 見るべき値 | Values to check |
| 見るべき値 (シミュレーションを実行して得た値) | Values to check (values obtained by running the simulation) |
| 出典 | Sources |
| LTspice での確かめ | Verification with LTspice |
| LTspice での確かめ (対象外) | Verification with LTspice (not applicable) |
| シミュレーションでの確かめ | Verification by simulation |
| シミュレーションでの確かめ (対象外を含む) | Verification by simulation (including items out of scope) |
| プログラムでの確かめ | Verification with the program |
| エミュレータ (picoemu) での確かめ | Verification with the emulator (picoemu) |
| この実験で確かめる式 | Equations checked in this experiment |
| Logic に見えるはずの画面 | Expected Logic screen |
| 画面に見えるはずのもの | What the screen should show |
| 計器の画面 | Instrument screen |
| オシロで見る | Viewing on the oscilloscope |
| 論理図 | Logic diagram |
| ブロック図 | Block diagram |
| 状態遷移図 | State diagram |
| 流れの図 | Flow diagram |
| 動かす | Run it |
| 動かす — PC のシミュレーション | Run it — simulation on a PC |
| 手順 | Procedure |
| 決めたこと | Decisions |
| テストベンチ | Testbench |
| シミュレーションの波形 | Simulated waveforms |
| FPGA に載せるとき | Putting it on the FPGA |
| 合成と配置配線 | Synthesis and place-and-route |
| Pico 2 のプログラム | Pico 2 program |
| Pico 2 のピンの割り当て | Pico 2 pin assignment |
| ブレッドボードの限度の確認 | Checking the limits of the breadboard |
| 確かめていないこと | What has not been checked |
| この題で確かめること | What this exercise checks |
| 詳しく — <話題> | In detail — <topic> |
| 動作 | How it works |
| 市販品 | Commercial products |
| 同調回路だけを VNA で見る | Looking at the tuned circuit alone with the VNA |
| プログラムでの確かめ (対象外) | Verification with the program (not applicable) |
| 見るべき値 (実行結果) | Values to check (results of the run) |
| シミュレーションでの確かめ (対象外) | Verification by simulation (not applicable) |
| 動かす (シミュレーション) | Run it (simulation) |
| 読めること | What the results show |
| ねらい | Aim |

Folded `<details>` summaries: 図の元 (<fence> フェンス) = "Figure source (<fence> fence)", 結果の表 = "Results table", 配線の細かいこと = "Wiring details".

Alerts keep their kind (`> [!WARNING]`, `> [!NOTE]`). "実機で動かしていない" is "not yet tested on hardware".

## Words

| Japanese | English | Note |
| --- | --- | --- |
| 必須 / 入門 / 中級 / 発展 | Essential / Introductory / Intermediate / Advanced | the four tiers (発展 = Advanced: entries that also need a program toolchain, and the extra projects in 05-etc) |
| おまけ | side note | a page beside an entry (`<NN>-<name>/README.md`) for reading that the entry does not need. Not an entry: not in the contents or the progress table |
| 冊 / 章 / 題 | book / chapter / exercise | |
| 基板 (総称) | board | generic. Name the real thing when you can |
| ブレッドボード | breadboard | |
| ユニバーサル基板 | perfboard | |
| 銅張り基板 | copper-clad board | |
| FPGA ボード | FPGA board | |
| ピン (部品の足) | pin | never "leg" or "lead" for a part's terminal |
| 端子 | terminal | |
| 回路図 | schematic | |
| 実体配線図 | wiring diagram | |
| 寸法図 | dimension drawing | copper-clad board drawings |
| 信号発生器 (AD3 の Wavegen、NanoVNA の出力) | signal generator | an instrument. Keep "Wavegen" for the WaveForms tool |
| 発振回路 | oscillator circuit | a circuit that oscillates |
| 発振器 (部品) | oscillator | a component, e.g. a crystal oscillator |
| 計器 | instrument | |
| ひずみ / 歪み率 | distortion / distortion factor | |
| センサー | sensor | |
| 時定数 | time constant | |
| 実効値 | RMS value | `V<sub>rms</sub>` |
| 波高値 / ピーク値 / 振幅 (peak) | peak value / amplitude | `V<sub>p</sub>`. Peak-to-peak is `Vpp` |
| 計算値 | calculated value | |
| 見積り | estimate | a value that was not verified |
| 目安 | rough guide | a typical value, not a guarantee |
| 仮定 | assumption | |
| 実測 | measured | |
| 理想 | ideal | |
| 未確認 | not verified | |
| 出典 | source | |
| 借りた回路 | borrowed circuit | |
| 負荷 | load | |
| 入力 / 出力 | input / output | |
| 帯域 | bandwidth | |
| 周波数 | frequency | |
| 直流 / 交流 | DC / AC | |
| 電源 | power supply | "+5 V rail" for a rail |
| 接地 / GND | ground / GND | draw it as GND in figures |
| 部品表 | parts list | |
| 手持ちの部品 | parts you have | |
| 順方向 / 逆方向 | forward / reverse direction | |
| 順方向電圧 | forward voltage (V<sub>F</sub>) | |
| 逆耐圧 | reverse breakdown voltage | |
| アノード / カソード | anode / cathode | |
| 発光ダイオード | light-emitting diode (LED) | |
| テスター | multimeter | |
| 直流電圧レンジ / 電流レンジ | DC voltage range / current range | |
| 合成抵抗 | combined resistance | |
| 直列 / 並列 | series / parallel | |
| 分圧 | voltage divider | |
| 直列抵抗 | series resistor | |
| ジャンパ線 | jumper wire | |
| 単 3 電池 | AA battery | |
| 電源レール (ブレッドボード) | power rail | "top + rail", "GND rail" |
| 電源の箱 (図の機器) | power supply box | the label in the figure is "Analog Discovery 3 (Supplies)" |
| 整流 / 保護の回路 | rectifier / protection circuits | |
| 発振器 (0-6 の計器) | signal generator | as in the instrument list |
| ロール表示 | roll mode | |
| 共通 (端子) | common | |
| 1 回路 2 接点 | 1 pole, 2 throw (SPDT) | |
| 帯のある側 (ダイオード) | striped side | the cathode end |
| 電源装置 | bench power supply | 01-circuits chapter 13 |
| ブレッドボード中央の溝 | center gap ("the gap", "across the gap") | not "trench" |
| 電源 1 系統 (AD3 の Supplies の 1 つ) | supply channel | not "rail". "rail" is only a power rail of the breadboard |
| テスターの棒 / リード線 | lead (meter lead, clip lead) | a part's terminal is a pin, never a lead |
| ヘッダの並び 03 (Tang Nano) | header position 03; `IO75 (position 03)` | the order counted from the end of the header, not printed on the board. Never "pin 3": pin numbers are the FPGA's |
| IC のピン番号 (10・12 章、ブレッドボード図) | PIN N | uppercase, as in the Japanese. Pico 2 pins are `pin N` |
| 触れる板 (金属板、2-4) | touch plate | |
| 弛張発振 | relaxation oscillation | |
| 突入電流 | inrush current | |
| 帰還 / 負帰還 / 正帰還 | feedback / negative feedback / positive feedback | |
| 開ループ利得 | open-loop gain | |
| 入力バイアス電流 | input bias current | |
| 仮想接地 | virtual ground | |
| 比較器 / ヒステリシス | comparator / hysteresis | |
| ツェナー電圧 / シリーズレギュレータ | zener voltage / series regulator | |
| リップル / ドロップアウト | ripple / dropout | |
| 逆起電力 / フライバック電圧 | back EMF / flyback voltage | |
| 1 次 / 2 次 / 巻数比 | primary / secondary / turns ratio | |
| 差動対 / テール抵抗 | differential pair / tail resistor | |
| 動作点 / バイアス | operating point / bias | |
| ダーリントン接続 | Darlington connection | |
| 搬送波 / 側波 / 変調指数 | carrier / sidebands / modulation index | |
| 禁止入力 / 負論理 | forbidden input / active low | |
| 方形波 / ボード線図 | square wave / Bode plot | |
| 遮断周波数 / 利得 | cutoff frequency / gain | |
| 電験三種 (冊の名) | Denken Level 3 | |
| 電流を見る抵抗 / 検出抵抗 / シャント抵抗 | current-sense resistor / shunt resistor | |
| 半固定抵抗 | trimmer potentiometer (trimmer) | "trimmer" after the first use |
| プルアップ / プルダウン | pull-up / pull-down | |
| オープンコレクタ / オープンドレイン / ワイヤード AND | open collector / open drain / wired AND | |
| デューティ比 | duty cycle | |
| デカップリング / パスコン | decoupling / bypass capacitor | |
| 積層セラミックコンデンサ | multilayer ceramic capacitor | |
| 振る舞いのモデル (LTspice) | behavioral model | |
| 起電力 | EMF | |
| 開放電圧 / 短絡電流 | open-circuit voltage / short-circuit current | |
| テブナンの等価回路 | Thévenin equivalent | with the accent |
| コンプライアンス電圧 | compliance voltage | |
| オン抵抗 / ボディダイオード | on-resistance / body diode | |
| ハイサイド / ローサイド | high side / low side | |
| 熱暴走 / 放熱器 / 接合部の温度 | thermal runaway / heat sink / junction temperature | |
| 保持電流 / ラッチ電流 | holding current / latching current | thyristors and triacs |
| チャタリング / チャタリング除去 | contact bounce / debouncing | |
| 直交 (I/Q) | quadrature | |
| 局部発振 / 中間周波 / イメージ周波数 | local oscillator (LO) / intermediate frequency (IF) / image frequency | |
| ミキサー / 変換利得 | mixer / conversion gain | |
| 包絡線検波 / スロープ検波 / 超再生検波 | envelope detection / slope detection / superregenerative detection | |
| 選択度 / バーアンテナ / 中波 | selectivity / bar antenna / medium wave (MW) | |
| 技適 | Giteki (technical conformity certification) | |
| 微弱無線局 | very-low-power radio station | |
| A 級 / B 級 / AB 級 / クロスオーバー歪 | class A / class B / class AB / crossover distortion | |
| ミラー効果 | Miller effect | |
| 安定化電源 / CV / CC | regulated supply / CV / CC | the instrument is still "bench power supply" |
| 負荷変動 / リモートセンス | load regulation / remote sense | |
| 電子負荷 / 被試験物 | electronic load / device under test (DUT) | |
| 関数発生器 (ファンクションジェネレータ) | function generator | |
| みの虫クリップ | alligator clip | |
| 被覆線 | insulated wire | |
| 変換基板 / DIP 化基板 | breakout board | |
| タクトスイッチ | tactile switch | |
| 回路の教科書 / NanoVNA の教科書 | the circuits book / the NanoVNA book | "4-20 of the circuits book" |
| 位相余裕 / ループ利得 | phase margin / loop gain | |
| 電源電圧変動除去比 / 同相信号除去比 | PSRR / CMRR | |
| 入力換算雑音 / 等価雑音帯域幅 | input-referred noise / equivalent noise bandwidth (ENBW) | |
| 自己共振周波数 | self-resonant frequency (SRF) | |
| 寄生容量 / 浮遊容量 | parasitic capacitance / stray capacitance | |
| 窓関数 / 分解能帯域幅 / ビン | window function / resolution bandwidth (RBW) / bin | |
| 伝搬遅延 / スキュー | propagation delay / skew | |
| セットアップ時間 / ホールド時間 | setup time / hold time | |
| 行き過ぎ / 揺れ | overshoot / ringing | |
| 一点接地 | single-point grounding | |
| 端子台 | terminal block | |
| 治具 / スルー / 端面 SMA | fixture / thru / edge-mount SMA | |
| 基準面 / ポート延長 / 電気長 | reference plane / port extension / electrical length | |
| 速度係数 / 短縮率 | velocity factor | |
| 特性インピーダンス / (実効) 比誘電率 | characteristic impedance / (effective) relative permittivity | |
| 群遅延 / 挿入損失 / リターンロス | group delay / insertion loss / return loss | |
| 反射係数 | reflection coefficient Γ (gamma) | |
| スミスチャートの外周 | rim | |
| 凹の腕 (治具) | recessed arms | |
| L 形整合 | L network | |
| 校正標準 / 自作校正キット | calibration standard / homemade calibration kit | |
| 励磁インダクタンス / 漏れインダクタンス | magnetizing inductance / leakage inductance | |
| 給電点 / 放射抵抗 / 放射効率 | feed point / radiation resistance / radiation efficiency | |
| バラン / 平衡 / 不平衡 | balun / balanced / unbalanced | |
| 島 (銅張り基板) / ベタ | island / ground plane | |
| 〃 (表の同上) | (same) | |
| 状態機械 / 状態遷移図 / ムーア型 / ミーリー型 | state machine (FSM) / state diagram / Moore machine / Mealy machine | 06-fpga |
| ひげ (ハザード) / 静的ハザード | glitch (hazard) / static hazard | |
| 跳ね (チャタリング) | bounce | same as contact bounce |
| 替え玉 (PC 用の模型) | stand-in | |
| 仮の目盛 | provisional scale | a time axis drawn with an assumed clock |
| 刻み (タイマー・ボーレート) | tick | |
| 退役した命令 (リタイア) | retired instructions | |
| ブロック RAM / 分散 RAM | block RAM / distributed RAM | |
| 桁上げの鎖 | carry chain | |
| 分周器 / 分周カウンタ | clock divider / divider counter | |
| リセットの同期化 / クロックをまたぐ | reset synchronization / crossing clocks (CDC) | |
| 回帰試験 / 参照モデル / 反例 | regression test / reference model / counterexample | |
| 有界モデル検査 / 即時・並行アサーション | bounded model checking / immediate, concurrent assertion | |
| 最長系列 / 擬似乱数 | maximal-length sequence / pseudo-random numbers | |
| 4 値 / 2 値 (シミュレータ) | four-state / two-state | |
| ダイナミック点灯 / 7 セグ | multiplexing / 7-segment display (7-seg in a figure title) | |
| フレームエラー / 再 START / 生成多項式 | framing error / repeated START / generator polynomial | |
| フロントポーチ / バックポーチ / ドットクロック | front porch / back porch / dot clock | |
| 「NNN 台」の番地 | the NNN range | no bare `s` |
| 局発 / BFO / プロダクト検波 / ゼロビート | local oscillator (LO) / BFO (beat frequency oscillator) / product detection / zero beat | 05-etc |
| 再生式 / ポリバリコン / リンク巻線 / バンドスプレッド | regenerative receiver / polyvaricon / link winding / bandspread | |
| 負荷時の Q / 無負荷 Q / 形状比 / 動容量 | loaded Q / unloaded Q / shape factor / motional capacitance | |
| カウンターポイズ / ダミーロード / 熱い側・冷たい側 | counterpoise / dummy load / hot side, cold side | |
| 正時パルス / 時報 / 予報音・正報音 / 窓判定 | on-the-hour pulse / time signal / warning tone, main tone / window check | |
| 実効高 / 実効透磁率 / 反磁界係数 / 天蓋 | effective height / effective permeability / demagnetizing factor / top hat | |
| 差動対 / カレントミラー / 変換コンダクタンス / 擬似応答 | differential pair / current mirror / conversion transconductance / spurious response | |
| 電波法 / 無線設備規則 / 総合通信局 / 擬似空中線回路 | Radio Act / Regulations for Radio Equipment / Regional Bureau of Telecommunications / dummy antenna circuit | |
| CPU もどき / 解読表 / 飛び先 / 語 | CPU-like circuit / decoding table / jump address / word | 05-etc |
| 集合抵抗 / 4 連 DIP スイッチ | resistor network / 4-position DIP switch | |
| データ保持電圧 / ブレーク・ビフォア・メイク | data retention voltage / break before make | |
| 学習ボード / 組み立て | learning board / assembly | |
| (裏付き) コプレーナ線路 / 開放端の延び | (grounded) coplanar waveguide (CPW, CPWG) / open-end extension | |
| 分配器 / アイソレーション / 誘電正接 | divider / isolation / loss tangent | |
| リード品 / チップ品 / N 枚め | leaded / chip / sheet N | |
| 帯域外領域 / スプリアス領域 / 不要発射 / 参照帯域幅 | out-of-band domain / spurious domain / unwanted emissions / reference bandwidth | |

Instruments and tools keep their names: Analog Discovery 3 (AD3), WaveForms (menu names Scope, Wavegen, Supplies,
Logic, Spectrum, Network, Patterns, Protocol), LiteVNA64, NanoVNA, tinySA Ultra, LTspice, Pico 2, Pico SDK,
MicroPython, Verilator, Yosys, nextpnr.

## Decisions made while translating

- Cross references to other exercises keep their number: "(0-4)" stays "(0-4)"; add "see" only when the sentence needs it
  ("see 0-4"). A chapter reference "(第 N 章)" is "(Chapter N)".
- The front matter `source` value is copied as it is (`自作`). The Sources section says "Original work."
- Table column headings for parts lists: Symbol / Part / Value.
- Figure `title:` length: a `circuit` title is at most 60 characters (the fence refuses more). A `scope` title is cut
  off with "…" past about 45 characters and a `breadboard` title past about 65. Do not put a `:` in a `title:` (YAML).
  Use a comma or a dash instead. `npm run en:check` runs each fence's own `check`, which finds these.

- Table headings for check tables: Measure / What it shows / Result / Match. Cells start with a lowercase letter; the
  result word at the start of a cell (`Agrees`) is capitalized. `50 %` has a space.
- Section and table headings use sentence case ("Parts list", not "Parts List").
- Do not write `1s` / `2s` / `0s` for digits (en-check reads them as seconds): use "ones place", "twos place", "zeros and ones".
- Title limits are by width, not only by count: a `scope`, `spectrum`, `vna`, `graph` or `copper` title is cut with "…" past
  about 55 characters, a `breadboard` title on a half board past about 50, a `logic` title past about 48, and `notes:` past about 55–60. Shorten the title and render the figure to check.
- Inside a figure `title:` and `- text:` annotation do not use a colon followed by a space, `=` or `;` — YAML breaks (the annotation
  disappears from the figure) or the fence's own check refuses it. Use a comma or a dash.
- Cross-book references: write the book name ("10-3 of the Analog Discovery book").
- Wikipedia links: the link text ends in "(Wikipedia)" for en.wikipedia.org and "(Wikipedia, Japanese)" for ja.wikipedia.org.
  A link to a Japanese side note ends in "(in Japanese)".
- Do not write a decade or a plural of a number with a bare `s` (`1960s`, `555s`): en-check reads it as seconds.
  Spell decades out ("the nineteen-sixties"), write ranges as "3000 to 3999" and plurals as "555 ICs".
- A unit written after "peak" (`20 V peak`) is refused: use `20 V<sub>p</sub>`. A product name that contains a unit without a
  space (`5V ready`) goes in inline code in the link text.
- Inside a `circuit` title the fence refuses U+2212 and the en dash: write `-5 V` and "Cockcroft-Walton" there (the prose keeps `−` and `–`).
- Check tables of "Values to check" (測る所 / 期待する値 / 分かること): Measure / Expected value / What it shows.
  LTspice results tables: Item / Value in the text / LTspice / Result (or Verdict, as the file already has).
- Code is copied byte for byte. The one exception is a Japanese string inside code (a `print` label): en-check refuses
  Japanese in a fence, so translate the string and nothing else. The Japanese file stays the source for `npm run pico:test`.
- IC pin numbers: in prose `pin N`. Keep `PIN N` only where the Japanese chapter writes it in a breadboard figure (chapters 10 and 12).
- Measured or calculated data for a figure (`data:` → `.csv`, `.s1p`, `.s2p`): every fence refuses `/` and `..` in `data:`, so copy the
  Japanese file under the same name into the English chapter folder, and keep the `data:` line as in the Japanese fence
  (only a legend word such as 計算 → "calculated" is translated). The rows of numbers must stay identical to the Japanese file.
  In a `.csv` / `.txt` copy the `#` lines and the column heading line may be translated, and must be when the heading is
  Japanese: a `graph` fence matches a column to a line by its name and unit, and shows the heading in the legend
  ("周波数 (Hz),FIR と保持 (dB)" → "Frequency (Hz),FIR and hold (dB)"). `.s1p` / `.s2p` copies stay byte for byte.
  en-check compares them that way.
- Inside a `circuit` title the fence also refuses `±`, `×` and Greek letters such as `τ`: write "plus/minus 5 V", "times", "time constant".
- Japanese reading notes for units and letters ("(キロオーム)", "µ はマイクロ") are dropped. A Greek letter used as a symbol still gets its name once.
- A fence name in Japanese (a device pin such as 端) is translated (`end`) everywhere it appears in that fence, because en-check refuses Japanese in a fence.
- `expect:` `match:` in a `vna` fence is matched against the fence's own notice, which stays Japanese in the English figure. Use the
  ASCII part of that notice (`S21 LOGMAG`, `S11 R`, `1.5 GHz`) and translate `why:`. en-check does not see a `match:` that hits
  nothing: run `npx vna-fence check <file>` to be sure it still hits.
- `参考:` is "See also:". Results table headings: 図の読み値 = "Figure reading", 本文の数字 = "Value in the text", 判定 = "Verdict", 合う = "Agrees".
- A hand-drawn SVG with Japanese text gets an English copy in the English chapter folder. A photo is not copied: point to the Japanese one by a relative path.
- Links to Japanese government and club pages (laws, the ministry, JARD, JARL) end in "(in Japanese)".
- Side notes (`<NN>-<name>/README.md`) are translated: link to the English one.
  A link to a Japanese page elsewhere (docs.github.com/ja, MDN in Japanese, a Japanese document in another repository) also ends in "(in Japanese)".
- The battery box label in a breadboard figure (単3×3 4.5V) is `Batt 4.5V (3xAA)` — not wider than the Japanese label.
- The first line of a command block that names where to type it: `# bash on WSL2`, `# PowerShell on Windows`,
  `# PowerShell on Windows (run as administrator)`.
- When a `logic`, `scope` or `breadboard` title has to be shortened, drop a sub-clause only if the prose already says it
  (or put it in the sentence under the figure). "(assumed)" stands for "drawn with an assumed clock, not measured".
- Exercise titles in the front matter are in sentence case, like the section headings.

## Style

- American spelling (analyzer, color, meter).
- Short declarative sentences in the present tense. Procedures are numbered imperative steps ("Connect CH1 to ...").
- Say who measures what: "CH1 reads ..." rather than "it is seen that ...".
- A Greek letter used as a **symbol** gets its name once, at its first appearance in a document:
  "reflection coefficient Γ (gamma)". Units (Ω, µ) do not.
- Do not translate part numbers, pin names, net names, file names, command lines or code. Translate comments.
- Japanese punctuation becomes ASCII. A range written with 〜 becomes an en dash (`0–3 MHz`) or "to".
- Figure titles start with `Fig. N` (the Japanese `図N`). The prose says "Fig. 3". Keep each title short enough for
  the figure (a `circuit` title is at most 60 characters).
- Do not add facts. If the English reads better with one more sentence, the Japanese file gets the sentence first.

## Units (same rules as the Japanese text)

One space between the number and the unit (`10 kΩ`, `100 kHz`, `5 V`, `25 °C`, `−30 dBm`). Micro is `µ` (U+00B5):
`µs`, `µF`. Peak-to-peak is `Vpp`, peak is `V<sub>p</sub>`, RMS is `V<sub>rms</sub>`. The minus sign is `−` (U+2212).
A `spectrum` figure uses dBm (`unit: dBm`). Values inside a fence follow the fence's own spelling (`10kHz`).
`npm run en:check` checks these.

## Figures

The fence itself does not change: parts, values, addresses, wires, `board:`, `device:` stay as in the Japanese file.
Translate `title:`, annotation text and other human-readable strings. The figure rules of the drawing skills
(`readable-schematic`, `breadboard-wiring`, `perfboard-wiring`, `copper-board`, `instrument-screen`,
`readable-graph`) still apply: after translating, render the figure to an image and look at it. English strings
are often longer than Japanese ones, so check that labels do not overlap or run off the figure.
To look at the SVGs as PNG, use headless Chrome (`google-chrome --headless --screenshot`). ImageMagick draws `circuit` figures
blank (they use `currentColor`) and misplaces breadboard part icons; replace `currentColor` with `#000` in a copy if you must use it.
In a figure with `sheets:` the fence writes "Title: name (sheet N)". Give each sheet a short English `name:` without spaces or dots
(`board1`, `receiver`) and use the same names in `links:`. Keep the joined title within about 58 characters on a 7x5cm perfboard.
Keep `type: device` labels about as wide as the Japanese ones when wires have fixed routes: the label sets the width of the box.

The first line of a fence (`# Schematic (tommie-fence circuit fence)`) and the image line under it are written
by `npm run figures`, not by hand.

| Fence | Label | Image alt |
| --- | --- | --- |
| `circuit` | Schematic | Schematic |
| `breadboard` | Breadboard wiring diagram | Breadboard wiring diagram |
| `perfboard` | Perfboard wiring diagram | Perfboard wiring diagram |
| `copper` | Copper-clad board dimension drawing | Copper-clad board dimension drawing |
| `vna` | NanoVNA screen | NanoVNA screen |
| `scope` | Oscilloscope screen | Oscilloscope screen |
| `spectrum` | Spectrum analyzer screen | Spectrum analyzer screen |
| `graph` | Graph | Graph |
| `logic` | Logic analyzer screen | Logic analyzer screen |
| `plantuml` | (no label line) | Block diagram |

## Staleness

`ja: <hash>` in the front matter is the git blob hash of the Japanese file the translation was made from
(`git hash-object <file>`, taken with the review marks `seen:` / `reviewed:` removed from the front matter: they track the
Japanese file's progress, not the translation). `npm run en:check` warns when the Japanese file has changed since. A warning does not
fail the check. `npm run i18n:stale` lists the stale and the missing translations.

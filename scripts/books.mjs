/**
 * 冊と章の表。**ディレクトリ名・目次・front matter の検査がここを見る。**
 *
 * 冊のディレクトリも章のディレクトリも `NN-slug` (2 桁の番号 + 英語の短い名前)。
 * front matter には番号を書かず、冊は `book: <slug>`、章は `chapter: <番号>` で書く。
 * 章を足すときはここに 1 行足す (ディレクトリは題を置いたときに作る)。
 *
 * `columns` は目次の表に出す front matter の欄。冊ごとに意味のある欄だけ出す。
 */

/** `NN-slug`。冊と章のディレクトリ名。 */
function numbered(number, slug) {
  return `${String(number).padStart(2, '0')}-${slug}`;
}

/**
 * 段。入れ子で、必須 ⊂ 入門 ⊂ 中級 ⊂ 発展。発展 (300) は、中級の回路の知識に加えて
 * プログラムの道具一式 (Pico SDK・FPGA の合成・複数の計器の組み合わせ) が前提になる題と、番外の工作。
 */
export const TIERS = /** @type {const} */ ([50, 100, 200, 300]);

/** 段の呼び名。目次と本文で同じ字を使う。 */
export const TIER_NAMES = { 50: '必須', 100: '入門', 200: '中級', 300: '発展' };

export const BOOKS = [
  {
    number: 1,
    slug: 'circuits',
    title: '回路の教科書',
    summary: '直流の基本から実用回路まで。回路図と実体配線図を並べて組む',
    columns: ['era', 'board'],
    chapters: [
      [0, 'measure', '測定と道具'],
      [1, 'basics', '基本 — 直流と受動部品'],
      [2, 'transistors', 'トランジスタ — BJT と FET'],
      [3, 'oscillators', '発振とタイマー'],
      [4, 'opamps', 'OP アンプ'],
      [5, 'power-supplies', '電源'],
      [6, 'transformers', 'トランスとコイル'],
      [7, 'power', 'パワー'],
      [8, 'sensors', 'センサー'],
      [9, 'rf', 'RF — ラジオと送信'],
      [10, 'logic', 'ロジック'],
      [11, 'microcontrollers', 'マイコンと現代の定番'],
      [12, 'projects', '実用回路 — 作品'],
      [13, 'bench-supply', '電源装置 — 定電圧・定電流の使い方'],
      [14, 'iq', 'I/Q と直接変換 — 90° の 2 本で受ける'],
    ],
  },
  {
    number: 2,
    slug: 'analog-discovery',
    title: 'Analog Discovery の教科書',
    summary: 'Analog Discovery 3 と WaveForms で DC〜10 MHz を測る',
    columns: ['board', 'device'],
    chapters: [
      [0, 'tools', '道具と安全'],
      [1, 'waveforms', 'WaveForms の基本'],
      [2, 'oscilloscope', 'オシロスコープ'],
      [3, 'wavegen', '波形発生器'],
      [4, 'spectrum', 'FFT とスペクトラム'],
      [5, 'network', 'ネットワークアナライザ'],
      [6, 'impedance', 'インピーダンス測定'],
      [7, 'logic', 'ロジックとプロトコル'],
      [8, 'breadboard-limits', 'ブレッドボードの限界と perfboard'],
      [9, 'amplifiers', 'アンプの特性'],
      [10, 'power-noise', '電源と雑音'],
      [11, 'automation', '自動化'],
    ],
  },
  {
    number: 3,
    slug: 'nanovna',
    title: 'NanoVNA と tinySA の教科書',
    summary: 'LiteVNA64 で 50 kHz〜6.3 GHz を測る (NanoVNA-H4 / V2 は比較用)。治具・部品・フィルタ・アンテナ・GHz 帯。第 11 章でスペクトラムアナライザ (tinySA など)',
    columns: ['device', 'board'],
    chapters: [
      [0, 'tools', '道具と安全'],
      [1, 'calibration', '校正'],
      [2, 'display', '画面と PC ソフト'],
      [3, 'fixtures', '治具'],
      [4, 'components', '部品の周波数特性'],
      [5, 'transmission-lines', '伝送線路'],
      [6, 'filters', 'フィルタ'],
      [7, 'antennas', 'アンテナ'],
      [8, 'amplifiers', 'アンプと能動回路の S パラメータ'],
      [9, 'ghz', 'GHz 帯の作法'],
      [10, 'automation', '自動化'],
      [11, 'spectrum-analyzer', 'スペクトラムアナライザ — tinySA と同じ種類の計器'],
      [12, 'smith-chart', 'Smith チャート — 読み方から整合まで'],
    ],
  },
  {
    number: 4,
    slug: 'denken',
    title: '電験三種の教科書',
    summary: '理論・機械・電力・法規の範囲を、低い電圧の実験で測って式を確かめる',
    columns: ['board'],
    // 章の名前の頭は試験の科目。科目合格で 1 科目だけ読む人が目次で境を見つけられるように
    chapters: [
      [0, 'tools', '道具と安全'],
      [1, 'dc-circuits', '理論 — 直流回路'],
      [2, 'electromagnetism', '理論 — 静電気と電磁気'],
      [3, 'ac-circuits', '理論 — 交流回路'],
      [4, 'three-phase', '理論 — 三相交流'],
      [5, 'transients', '理論 — 過渡現象'],
      [6, 'electronics', '理論 — 電子回路'],
      [7, 'measurement', '理論 — 電気計測'],
      [8, 'transformers', '機械 — 変圧器'],
      [9, 'rotating-machines', '機械 — 回転機'],
      [10, 'power-electronics', '機械 — パワーエレクトロニクス'],
      [11, 'applications', '機械 — 照明・電熱・電気化学・制御・情報'],
      [12, 'power-systems', '電力 — 発電・送配電・蓄電'],
      [13, 'regulations', '法規 — 保安と施設管理'],
    ],
  },
  {
    number: 5,
    slug: 'etc',
    title: '番外の工作',
    summary: '4 冊の部品を組み合わせて作る工作。CPU もどき、中波ラジオの時報で動く時計、2SC1815 のミキサー、デュアルゲート FET ミキサー、ディスクリート部品と Raspberry Pi Pico 2 で作る 10BASE-T、アマチュア無線の 7 MHz の CW 受信機',
    columns: ['board'],
    chapters: [
      [1, 'cpu', 'CPU もどき'],
      [2, 'radio-clock', '中波ラジオの時報で動く時計'],
      [3, 'mixer-2sc1815', '2SC1815 のミキサー'],
      [4, 'mixer-dual-gate-fet', 'デュアルゲート FET ミキサー (参考)'],
      [5, 'ethernet-10base-t', '10BASE-T のイーサネット'],
      [6, 'ham-receiver', 'アマチュア無線の自作 ① 7 MHz の CW 受信機'],
      [7, 'ham-transmitter', 'アマチュア無線の自作 ② 7 MHz の CW 送信機'],
      [8, 'ham-antenna-transceiver', 'アマチュア無線の自作 ③ アンテナと仕上げ'],
    ],
  },
  {
    number: 6,
    slug: 'fpga',
    title: 'FPGA の教科書',
    summary: '1 本の Verilog をブラウザ・Raspberry Pi Pico 2 (Soft-FPGA)・実物の FPGA で動かし、Analog Discovery 3 の Logic で測って比べる',
    columns: ['board', 'device'],
    chapters: [
      [0, 'tools', '道具と準備'],
      [1, 'combinational', '組み合わせ回路を Verilog で書く'],
      [2, 'sequential', '順序回路'],
      [3, 'simulation', 'シミュレーションと検証'],
      [4, 'soft-fpga-web', 'Soft-FPGA ブラウザ編'],
      [5, 'soft-fpga-pico', 'Soft-FPGA Pico 2 編'],
      [6, 'state-machines', '状態機械'],
      [7, 'serial', '通信 (UART・SPI・I2C)'],
      [8, 'fpga-board', '実物の FPGA'],
      [9, 'timing', 'タイミング'],
      [10, 'memory-arithmetic', 'メモリと演算'],
      [11, 'cpu', 'CPU を作る'],
      [12, 'projects', '作品'],
      [13, 'linux', 'Linux を起こす — RISC-V の RTL を PC とブラウザで回す'],
      [14, 'unix-v6', 'UNIX V6 を起こす — PDP-11 の RTL をブラウザと PC で回す'],
      [15, 'tang-nano', 'Tang Nano のボードの部品を使う — 9K の PSRAM・20K の SDRAM・液晶・TF カード'],
      [16, 'ethernet-10base-t', '10BASE-T を FPGA で — 番外 第 5 章の回路を Tang Nano 20K に移し、UDP まで回路で'],
    ],
  },
].map((book) => ({
  ...book,
  dir: numbered(book.number, book.slug),
  chapters: book.chapters.map(([number, slug, title]) => ({
    number,
    slug,
    title,
    dir: numbered(number, slug),
  })),
}));

export const findBook = (dir) => BOOKS.find((book) => book.dir === dir) ?? null;

export const findChapter = (book, dir) => book.chapters.find((chapter) => chapter.dir === dir) ?? null;

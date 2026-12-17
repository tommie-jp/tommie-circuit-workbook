---
book: fpga
chapter: 7
id: 7-11
title: テキストのプロトコルを解く — RUP
tier: 200
source: reversi-uart-protocol (RUP) ドラフト v0.2
board: BB
device: PICO
hwtest: 2026-12-17
---

# 7-11 テキストのプロトコルを解く — RUP

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は Verilator の lint を通し、PC のシミュレーションで
> 14 通りの行を送って応答を確かめた。Pico 2 への書き込みと、AD3 での測定はしていない。
> 「見るべき値」はシミュレーションの値と計算値。

7-7 のエコーバックは、受けた字をそのまま返した。この題では受けた字を**行として読み、意味を解いて**応答を返す。
読むのは RUP ([reversi-uart-protocol](https://github.com/tommie-jp/reversi-uart-protocol)。自作の CPU と PC が
UART でリバーシを指すための、人が読める字のプロトコル) のうち、次の行だけ。12-2 で PC と対戦させるときの入口になる。

| 受ける行 | 意味 | 返す行 |
| --- | --- | --- |
| `PI` CR LF | 生きているか (ping) | `+PI` CR LF |
| `VE` CR LF | プロトコルの版 | `+VE02` CR LF |
| `MOd3` CR LF | 相手が d3 に置いた | なし (座標を覚える) |
| `SB` `SW` `PA` `EB` `EW` `ED` CR LF | 先手・後手・パス・終局の知らせ | なし |
| `BO` + 64 字 CR LF | 盤面 | なし (この題では読み捨てる) |
| CR LF だけ (空行) | 端末で Enter を押しただけ | なし |
| 決まりに合わない行 | | `-` + 2 桁の番号 CR LF |

決まりに合わない行の番号は RUP の表に従う: `-04` 座標の誤り (`MOz9`)、`-02` 小文字のコマンド (`pi`)、
`-03` CR LF でない改行 (`PI` LF)、`-01` 知らないコマンド、`-00` そのほか (ここでは長すぎる行)。
もう 1 つ、**行の途中で 100 ms 字が来なければ、次の LF まで読み飛ばす** (RUP の字の間のタイムアウト)。

速さは RUP の挙げる 9600 bps ではなく、7-1〜7-7 と同じ **4800 bps** にする。Soft-FPGA の 13 µs (マイクロ秒) のクロックでは、
7-2 の受信 (16 倍で刻む) が 4800 bps までしか読めないため (7-6・7-17)。RUP は「CPU が安定して動く速さを選んでよい」としている。

回路と配線は 7-7 と同じ (Pico 2 の GP14 が受信、GP15 が送信、AD3 の DIO0・DIO1)。前の題と同じ基板をそのまま使い、
Verilog だけを替える題なので、回路図と実体配線図は 7-7 を見る。

## 行を解く 2 つの部分

1. **行を集める**: LF が来るまで、CR より前の字の数 `n` (5 で頭打ち) と頭の 4 字 `c0`〜`c3` を覚える。CR が来たか (`cr`)、CR の後に LF 以外が来たか (`bad_eol`) も覚える
2. **LF で判定する**: 覚えた物から応答を 1 つ選ぶ (組み合わせ回路の `verdict`)。応答は 1 字ずつ 7-1 の送信へ渡す

判定は上から順に当てはめる。順が大事で、たとえば `pi` は「知らないコマンド」より先に「小文字」で引っかける。

```verilog
    always @* begin
        verdict = R_NONE;
        mo_ok   = 1'b0;
        if (!cr || bad_eol)                                  verdict = R_E03;   // LF だけ・CR の後に別の字
        else if (n == 3'd0)                                  verdict = R_NONE;  // 空行
        else if (n == 3'd1)                                  verdict = R_E01;   // 1 字だけ
        else if (is_cmd(c0, c1, "BO"))                       verdict = R_NONE;  // 盤面は読み捨てる
        else if (n == 3'd5)                                  verdict = R_E00;   // 長すぎる
        else if (n >= 3'd2 && (is_low(c0) || is_low(c1)) && ...)  verdict = R_E02;   // 小文字
        else if (n == 3'd2 && is_cmd(c0, c1, "PI"))          verdict = R_PI;
        else if (n == 3'd2 && is_cmd(c0, c1, "VE"))          verdict = R_VE;
        ...
        else if (is_cmd(c0, c1, "MO")) begin
            if (n == 3'd4 && c2 >= "a" && c2 <= "h" && c3 >= "1" && c3 <= "8") mo_ok = 1'b1;
            else                                             verdict = R_E04;
        end else                                             verdict = R_E01;   // 知らないコマンド
    end
```

- Verilog の `"PI"` は 16 ビットの数 (0x5049)。`{c0, c1} == "PI"` で 2 字をまとめて比べられる
- **行を全部は覚えない。** RUP の最長の行は `BO` の 68 字だが、この題で意味を読むのは頭の 4 字までなので、4 字 + 字の数だけを持つ。
  `BO` は字の数に関わらず読み捨てる。1 行を全部持つなら RAM (10-2) か 7-10 の FIFO が要る
- 応答の字は関数 `rchar(応答の番号, 何字目)` が返す。`+VE02` CR LF なら 0 字目が `+`、6 字目が LF、7 字目で 0 (終わり)

全体は `sim/11-rup.v` (約 150 行)。応答を送っている途中で次の行が終わったら、応答を 1 つだけ待たせる (`pend`)。
Verilator の lint は `-Wall -Wno-DECLFILENAME` で警告 0 件 (`rup_top` を最上位、7-1・7-2 の 2 本を足して)。

### Pico 2 のピンの割り当て

7-7 の表と同じ (`rxd` GP14、`txd` GP15、`smp` GP16、`led` GP25)。`led` は正しい `MO` を受けると点き、エラーを返すと消える。
`mo_col`・`mo_row` (座標) はシミュレーションで見るための出力で、ピンには出さない。

## 動かす — PC のシミュレーション

テストベンチ (`sim/11-rup-tb.v`) は端末の代わりに行を 4800 bps で送り、返った字を 1 行ずつ書き出す。
行と行の間は 100 ビット (20.8 ms) あける。100 ms のタイムアウトは、`P` を送って 150 ms 待ってから `I` CR LF を送って確かめる。

```bash
# WSL2 の bash
verilator --binary --timing --top-module tb_rup 11-rup-tb.v 11-rup.v 01-uart-tx.v 02-uart-rx.v
./obj_dir/Vtb_rup | grep -v edge
```

```text
送る: PI\r\n
    応答: +PI\r\n
送る: VE\r\n
    応答: +VE02\r\n
送る: MOd3\r\n
    mo_col = 3 (d)、mo_row = 2 (3)、led = 1
送る: MOz9\r\n
    応答: -04\r\n
送る: pi\r\n
    応答: -02\r\n
送る: PI\n
    応答: -03\r\n
送る: AA\r\n
    応答: -01\r\n
送る: \r\n (空行)
送る: SB\r\n
送る: PIPI\r\n
    応答: -01\r\n
送る: PINGO\r\n
    応答: -00\r\n
送る: BO + 64 字 + \r\n
送る: P、150 ms 待って I\r\n
送る: PI\r\n
    応答: +PI\r\n
```

(Verilator 5.042 で実行。`edge` の行は最初の `PI` の変わり目で、図1 の元。)

- 空行・`SB`・`BO`・`MOd3` には何も返さない。`MOd3` で座標が列 3 (d)・行 2 (3 の行。0 から数える) に入った
- `P` と `I` の間が 150 ms あくと、`I` CR LF は読み捨てられて何も返らない (`-01` にならない)。その次の `PI` には `+PI` が返る
- `PIPI` は 4 字の知らないコマンドとして `-01`、5 字以上の `PINGO` は長すぎる行として `-00` にした。RUP はどちらも番号を決めていないので、この題の決め

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Protocol | UART。TX = DIO0、RX = DIO1、4800 bps、8 ビット、パリティなし、ストップ 1。Send で `PI` と CR LF (0x0D 0x0A) を送る。CR LF の入れ方は WaveForms の版で違うので、Logic の読み下しに 0x0D 0x0A が出るかで確かめる。Receive に `+PI` が出る。操作の手順は Digilent の「Using the Protocol Analyzer」 |
| Logic | DIO0 (送る行)・DIO1 (応答) を Enable し、UART の読み下しを 2 つ足す (4800 bps、8N1)。GND を共通にする (0-4) |
| 時間軸 | 2 ms/div (10 目盛で 20 ms。送る 4 字と応答の 5 字が入る)。標本化 1 MS/s |
| トリガ | DIO0 の立ち下がり (`P` のスタートビット) |

端末 (Tera Term など) で試すときは、改行の送り方を CR+LF にする (RUP の決まり)。CR だけ・LF だけだと `-03` が返る。

## Logic に見えるはずの画面

シミュレーションの最初の `PI` CR LF と、その応答の変わり目を写した。`P` のスタートビットの立ち下がりを 0 s とした。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/07-serial/logic/11-rup.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図1 PI と CR LF を送ると、LF を受けた直後から +PI と CR LF が返る
device: ad3
time: 2ms/div
start: -1ms
sample: 1MHz
signals:
  RXD: dio0 edges -1ms=1 0s=0 1040us=1 1248us=0 1456us=1 1664us=0 1872us=1 2080us=0 2288us=1 2496us=0 2912us=1 3120us=0 3536us=1 3744us=0 3952us=1 4160us=0 4368us=1 4576us=0 4784us=1 5200us=0 6032us=1 6240us=0 6656us=1 6864us=0 7072us=1 7280us=0 8112us=1
  TXD: dio1 edges -1ms=1 8287.5us=0 8495.5us=1 8911.5us=0 9119.5us=1 9327.5us=0 9535.5us=1 9743.5us=0 10159.5us=1 10393.5us=0 11433.5us=1 11641.5us=0 11849.5us=1 12057.5us=0 12265.5us=1 12499.5us=0 12707.5us=1 12915.5us=0 13331.5us=1 13539.5us=0 13955.5us=1 14163.5us=0 14371.5us=1 14605.5us=0 14813.5us=1 15021.5us=0 15229.5us=1 15645.5us=0 16477.5us=1 16711.5us=0 17127.5us=1 17335.5us=0 17543.5us=1 17751.5us=0 18583.5us=1
decode:
  IN: uart RXD baud 4808 8N1 hex
  OUT: uart TXD baud 4808 8N1 hex
cursors: [6344us, 8391.5us]
trigger: RXD falling at 0s
```

</details>

- 読み下しは 16 進で出した。図の読み下しの速さは 4808 bps (1 ビット 208 µs) にした。テストベンチの送り手も Pico 2 の送信も 1 ビット 208 µs (16 クロック) で、4800 bps (208.3 µs) で読むと、字の間をあけない送り手の 2 字目の頭を取り違えるため。IN は 0x50 (`P`)・0x49 (`I`)・0x0D (CR)・0x0A (LF)、OUT は 0x2B (`+`)・0x50・0x49・0x0D・0x0A
- X1 (6344 µs) は LF のスタートビットの真ん中、X2 (8391.5 µs) は応答の `+` のスタートビットの真ん中。ΔX の 2047.5 µs が
  「LF の頭から応答の頭まで」で、7-7 のエコーバックの遅れと同じ。受信 (7-2) は LF のストップビットの真ん中 (8216 µs) で字を確定し、
  71.5 µs 後に応答のスタートビットが始まる
- 応答の字は 2106 µs ごとに始まり、受けた字 (2080 µs ごと) より 26 µs 長い。7-1 の送信のすき間 (2 クロック) の分 (7-10 の計算と同じ)

## 見るべき値

シミュレーションの値と計算値。実機では測っていない。

| 見る所 | シミュレーション・計算値 | 実機 (測って書く) |
| --- | --- | --- |
| `PI` に対する応答 | `+PI` CR LF | |
| `VE` に対する応答 | `+VE02` CR LF | |
| `MOd3`・`SB`・空行・`BO`… | 応答なし | |
| `MOz9`・`pi`・`PI` LF・`AA` | `-04`・`-02`・`-03`・`-01` | |
| LF の頭から応答の頭まで (ΔX) | 2047.5 µs | |
| LF のストップビットの真ん中から応答のスタートビットの頭まで | 71.5 µs | |
| `PI` CR LF を送り始めてから応答が終わるまで | 18.79 ms (応答の最後のストップビットの終わり) | |
| 行の途中で 150 ms 止めたとき | 何も返らない (読み捨て) | |

12-2 では、この行の読み方に盤面と着手を足して PC と対戦させる。

## シミュレーションでの確かめ

Verilator 5.042 で、`sim/11-rup.v` と `sim/11-rup-tb.v` を、7-1 の `sim/01-uart-tx.v` と 7-2 の `sim/02-uart-rx.v` と合わせて走らせた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`、`rup_top`) | 警告 0 件 | 0 件 | 合った |
| 14 通りの行の応答 | 上の出力 | 同じ | 合った |
| `MOd3` の座標 | 列 3・行 2、`led` = 1 | 同じ | 合った |
| 図1 の変わり目 | `edge` の行の時刻 | 同じ時刻・同じ値 | 合った |

実機の Pico 2 と AD3、端末ソフトとの組は確かめていない。

## 出典

行の決まり (CR LF、大文字 2 字のコマンド、`+` と `-` の応答、応答の番号、100 ms のタイムアウト、`BO` の 64 字) は
[reversi-uart-protocol](https://github.com/tommie-jp/reversi-uart-protocol) の仕様 (ドラフト v0.2) による。文は写さず、この題で使う所だけを書き直した。
受信と送信は 7-1・7-2 の `uart_tx.v`・`uart_rx.v`。AD3 の Protocol の使い方は Digilent の
「Using the Protocol Analyzer」。

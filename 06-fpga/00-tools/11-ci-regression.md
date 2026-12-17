---
book: fpga
chapter: 0
id: 0-11
title: CI で回帰を回す — GitHub Actions で Verilator の試験
tier: 200
source: 自作
board: —
device: SIM
hwtest: 2026-12-17
---

# 0-11 CI で回帰を回す — GitHub Actions で Verilator の試験

回路を直すたびに、前に通った試験を全部回し直すことを**回帰試験**と呼ぶ。手で回すと、急いでいる日ほど忘れる。
**CI** (継続的インテグレーション) は、GitHub に push するたびに、決めた試験を別の PC で自動で回し、落ちたら知らせる仕組みだ。
GitHub では GitHub Actions がその役をする。

この題では、1-7 の 4 ビットの加算器に、lint と全数の試験を 1 本のスクリプトにまとめ、GitHub Actions の設定を書く。
手元で、わざと入れた間違いが試験で落ちることと、CI と同じ Ubuntu 24.04 の Verilator で通ることを確かめる。

この題は組まない題で、実体配線図と Analog Discovery 3 は付けない。PC の中だけで動かす (`device: SIM`)。
波形ではなく試験の合否を見る題なので、ロジックアナライザの画面の図も付けない。

## 説明

- 試験は **終了コード** で合否を言う。0 なら合格、0 以外なら不合格。CI はこれだけを見る (画面の字は読まない)
- 0-7 の lint は警告があると終了コード 1、3-3 の自分で合否を言うテストベンチは食い違いがあると 1 を返す。この 2 つを順に呼べば、そのまま CI の試験になる
- GitHub Actions の設定は、リポジトリの `.github/workflows/` に置く YAML のファイル。「いつ (push のたび)」「どこで (Ubuntu の PC)」「何を (コマンド)」を書く
- CI の PC は毎回まっさらで、道具も毎回入れる。手元と**道具の版が違う**ことがある。手元で通っても CI で落ちることがあるのは、このためだ
- 試験は手元でも同じコマンドで回せるようにしておく。CI だけで動く手順にすると、落ちたときに手元で再現できない

## リポジトリの形

```text
rtl/adder4.v              回路
tb/tb_adder4.cpp          全数の試験 (食い違いがあれば終了コード 1)
tests/run-tests.sh        lint と試験を順に回すスクリプト
.github/workflows/verilog.yml   GitHub Actions の設定
```

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/00-tools/plantuml/11-ci-regression.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "git push" as P #FFF8E1
rectangle "GitHub Actions\nUbuntu 24.04 の PC を借りる" as A #E8F0FE
rectangle "apt で\nVerilator を入れる" as I #E8F0FE
rectangle "tests/run-tests.sh\nlint → 組み立て → 全数" as T #E8F0FE
rectangle "終了コード 0\n緑のチェック" as OK #E6F4EA
rectangle "終了コード 0 以外\n赤のバツ (メールで知らせる)" as NG #FDECEA

P --> A
A --> I
I --> T
T --> OK
T --> NG
@enduml
```

</details>

## Verilog

回路は 1-7 のリップル加算器を、1 ファイルに収まる形に書き直したもの。

```verilog
// adder4.v  CI で試す回路。1-7 の 4 ビットのリップル加算器を 1 ファイルにまとめたもの
module adder4 (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       cout
);
    wire [4:0] c /* verilator split_var */;   // 桁上げ。split_var は 1 ビットずつ別の線として扱わせる
    assign c[0] = cin;
    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : g_fa
            assign sum[i]  = a[i] ^ b[i] ^ c[i];
            assign c[i+1]  = (a[i] & b[i]) | (c[i] & (a[i] ^ b[i]));
        end
    endgenerate
    assign cout = c[4];
endmodule
```

`/* verilator split_var */` は、最初は書いていなかった。CI の Verilator で落ちて足したもので、理由は下の「版の違いで落ちる」に書く。

## テストベンチと試験のスクリプト

テストベンチは a・b・cin の全部 (512 通り) を C++ の `a + b + cin` と比べ、最初の食い違いと件数を出す。

```cpp
// tb_adder4.cpp  (抜粋) 食い違いがあれば終了コード 1
        int want = top.a + top.b + top.cin;
        int got = (top.cout << 4) | top.sum;
        if (got != want) {
            if (bad == 0)
                std::printf("NG: a=%x b=%x cin=%d -> %02x (want %02x)\n", top.a, top.b, top.cin, got, want);
            bad++;
        }
    }
    std::printf("adder4: 512 通り中 %d 件が食い違い\n", bad);
    return bad == 0 ? 0 : 1;
```

```sh
#!/bin/sh
# run-tests.sh  lint と試験を順に回す。どれか 1 つでも落ちたら、0 以外の終了コードで止まる
set -eu
verilator --version
verilator --lint-only -Wall rtl/adder4.v
mkdir -p build
verilator -Wall --cc --exe --build -j 2 --Mdir build/obj rtl/adder4.v "$PWD/tb/tb_adder4.cpp"
./build/obj/Vadder4
echo "all tests passed"
```

- `set -e` で、途中のコマンドが 1 つでも 0 以外を返すと、そこで止まってその終了コードで終わる。lint で落ちれば試験まで進まない
- `verilator --version` を最初に出すのは、CI の記録に版を残すため。落ちたとき、手元の版と比べられる
- テストベンチの `.cpp` を `"$PWD/tb/..."` と絶対の場所で渡しているのも、版の違いのため (下)

## GitHub Actions の設定

```yaml
# .github/workflows/verilog.yml  push と pull request のたびに lint と試験を回す
name: verilog
on:
  push:
  pull_request:
jobs:
  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v7
      - name: 道具を入れる
        run: sudo apt-get update && sudo apt-get install -y --no-install-recommends verilator
      - name: lint と試験
        run: sh tests/run-tests.sh
```

- `on:` が「いつ」。push と pull request のたびに回る
- `runs-on:` が「どこで」。`ubuntu-latest` と書くと、GitHub が中身の版を上げた日に結果が変わることがあるので、版を名指しした
- `actions/checkout` はリポジトリの中身を CI の PC に取ってくる部品。版はこの本のリポジトリの CI と同じ v7 にそろえた
- コンパイラ (`g++`) と `make` は、GitHub の Ubuntu の PC に初めから入っている物を使う (仮定。入っていなければ `apt-get install` に足す)
- 結果は GitHub のリポジトリの Actions のタブに出る。落ちると、push した人にメールが届く

## 動かす

### 手元で回す

```bash
# WSL2 の bash
sh tests/run-tests.sh
echo $?
```

手元 (Verilator 5.042) では、最後の 2 行は次のとおりで、終了コードは 0 だった。

```text
adder4: 512 通り中 0 件が食い違い
all tests passed
```

### わざと間違えて、試験が落ちるのを見る

桁上げの式の `(c[i] & (a[i] ^ b[i]))` を `(c[i] & a[i])` に書き換えた。lint は文法と書き方しか見ないので、この間違いは素通りする。

```text
NG: a=0 b=1 cin=1 -> 00 (want 02)
adder4: 512 通り中 187 件が食い違い
```

終了コードは 1 だった。CI ならここで赤のバツが付く。`b = 1`・`cin = 1` で、伝搬の条件 (`a ^ b`) を落としたので、桁上げが消えた。

### 版の違いで落ちる

CI と同じ版で回すため、Docker の `ubuntu:24.04` に apt で Verilator を入れて (`verilator` `g++` `make`) スクリプトを回した。入ったのは 5.020 だった。
`split_var` を書く前の `adder4.v` は、手元の 5.042 では通ったのに、5.020 では lint で落ちた。

```text
Verilator 5.020 2024-01-01 rev (Debian 5.020-1)
%Warning-UNOPTFLAT: rtl/adder4.v:9:16: Signal unoptimizable: Circular combinational logic: 'adder4.c'
%Error: Exiting due to 1 warning(s)
```

- `c` の 5 ビットを 1 本の束として見ると、`c[1]` を作るのに `c[0]` を使い、`c[2]` を作るのに `c[1]` を使うので、束が自分自身から作られている (輪がある) ように見える。
  実際は 1 ビットずつ下から決まるので輪は無い。古い版は束のまま見て警告した
- `/* verilator split_var */` を足すと、ビットごとの別の線として扱われ、5.020 でも 5.042 でも警告が消えた
- もう 1 つ、5.020 では `tb/tb_adder4.cpp` と相対の場所で渡すと `No rule to make target 'tb/tb_adder4.cpp'` で組み立てに失敗した。`"$PWD/tb/tb_adder4.cpp"` と絶対の場所にして通った

直した後は、5.020 でも `adder4: 512 通り中 0 件が食い違い` と `all tests passed` が出て、終了コードは 0 だった。
版をそろえたいときは、CI でも 0-2 の Docker のコンテナ (Verilator をソースから入れた物) を使う手がある。

## 見るべき値

| 回した所 | Verilator | 回路 | 終了コード | 出た物 |
| --- | --- | --- | --- | --- |
| 手元 | 5.042 | 正しい | 0 | 0 件、`all tests passed` |
| 手元 | 5.042 | 桁上げの式を壊した | 1 | 512 通り中 187 件 |
| Docker の Ubuntu 24.04 | 5.020 | `split_var` の無い版 | 1 | `UNOPTFLAT` |
| Docker の Ubuntu 24.04 | 5.020 | 正しい (`split_var` あり) | 0 | 0 件、`all tests passed` |
| GitHub Actions | 5.020 のはず | 正しい | 測って書く | 測って書く (この題では push していない) |

- 試験を足すときは、`run-tests.sh` に 1 行足すだけでよい。CI の設定は変えない
- CI の緑は「書いた試験が通った」という意味で、回路が正しいことの証明ではない。試していない入力の間違いは見つからない (全数を試せる回路は全数で試す。3-4)

## シミュレーションでの確かめ

回路は `sim/11-ci-regression.v`、テストベンチは `sim/11-ci-regression-tb.cpp`、スクリプトは `sim/11-ci-regression.sh` に置いた。
本文のリポジトリの形 (`rtl/` `tb/` `tests/`) に写して回した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| 手元 5.042 | 終了コード 0、0 件 | 同じ | 合った |
| 壊した回路 | 終了コード 1、187 件、最初は a=0 b=1 cin=1 | 同じ (lint は通った) | 合った |
| Docker の `ubuntu:24.04` の apt の版 | 5.020 | `Version: 5.020-1` | 合った |
| 5.020 で `split_var` なし | `UNOPTFLAT` で落ちる | 同じ | 合った |
| 5.020 で `.cpp` を相対で渡す | `No rule to make target` | 同じ | 合った |
| 5.020 で直した版 | 終了コード 0、0 件 | 同じ | 合った |
| `verilog.yml` | YAML として読める | `yaml` (Node) で読めた | 合った |

確かめていないもの。

- GitHub Actions で実際に回すこと (push していない)。runner の Ubuntu 24.04 の apt が Docker の `ubuntu:24.04` と同じ 5.020 を入れるかも、回して確かめる

## 出典

自作。GitHub Actions の書き方は [GitHub Actions のドキュメント](https://docs.github.com/ja/actions)、
リポジトリを取ってくる部品は [actions/checkout](https://github.com/actions/checkout)。
`UNOPTFLAT` と `split_var` は [Verilator のマニュアル](https://veripool.org/guide/latest/) による。

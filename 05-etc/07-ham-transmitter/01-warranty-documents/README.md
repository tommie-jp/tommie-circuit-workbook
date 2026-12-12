# おまけ: 7-1 の保証の申込みに要る書類の例

[7-1 送信の前に — 免許・保証認定・スプリアスの決まりと、ダミーロードで実験する約束](../01-rules.md) のおまけ。題ではないので、目次と進み具合の表には出ない。

JARD の[手続きのガイド](https://www.jard.or.jp/warranty/kihondata/guidance_01.pdf) (2025-09-30 版) と
[リストに無い送信機の扱いの資料](https://www.jard.or.jp/warranty/kihondata/Handling%20of%20custom-built%20or%20non-listed%20transmitters.pdf)から、
自作の送信機 1 台を書面で申し込むときの例をまとめた。様式と料金は変わるので、申し込む前に [JARD の基本保証の頁](https://www.jard.or.jp/warranty/kihon/index.html)で確かめる。

| 書類 | 中身 | 出す先 |
| --- | --- | --- |
| ① 保証願書 | JARD の様式。保証料を振り込んだ証しを所定の位置に貼る | JARD |
| ② 無線局免許 (変更) 申請書 | 総合通信局へ出す書類。開局なら申請手数料の収入印紙を貼る | JARD から総合通信局へ送られる |
| ③ 無線局事項書及び工事設計書 | 同上。送信機ごとに、電波の型式・周波数・定格出力などを書く | 同上 |
| ④ 返信用の封筒 | 住所と氏名を書き、切手を貼る (免許の記載が変わらない変更では要らない) | JARD |
| ⑤ 送信機系統図 | **自作機で所定の様式のほかに要る物**。余白に「平成17年12月に施行された新スプリアス規格により設計・製造したもの」と書く | JARD |
| ⑥ スプリアスの測定の資料 | 系統図に疑義が生じたときに求められることがある。ガイドは、自作機・キット・外国製では多くの場合に測定を要し、**測定時の画面の画像**を出してもらっていると書く | JARD |

- **自作機**は「自分で設計し、製作した送信機」。人の設計した部品を組み立てた物は**キット**の区分で、系統図は製造者か販売者の出した物に限られ、
  画面の画像 (主な 1 波の帯域外領域とスプリアス領域) が要る
- ⑥ の資料は、ガイドが旧規格のメーカー製機器について書く例では、**帯域外領域とスプリアス領域のそれぞれ 1 波ぶん**の画面の写真に、
  **測定器の名前・測定日・測定者の氏名**を添える。測定器が 1 年以内に較正されているかは書かなくてよい、とある。
  [7-9](../09-spurious-practice.md) の図2 (帯域外領域) と図3 (スプリアス領域) に当たる画面と、記録の表がこれに当たる
- 保証料は基本料 5,500 円 (税込、送信機 1 台を含む)、2 台めから 1 台 1,100 円。**2027-01-05 以降の申込みは 11,000 円と 2,200 円**
  ([改定の告知](https://www.jard.or.jp/warranty/kihondata/20261208_Increase_in_guarantee_fees.pdf)、2026-12-08 付)。
  ほかに、国へ納める申請手数料と電波利用料が要る (JARD の口座には振り込まない)
- 電子申請でも申し込めるが、2026-12-09 に見た時は保守のため受付を止めていて、書面だけだった
- 保証できるのは定格出力 200 W 以下 (50 MHz 帯以下)。この章の 0.3 W は範囲の内

送信機系統図は、発振から出力までの段を箱で並べ、段ごとに働き・使う石・周波数を書いたブロック図。7-5 (計画) の 2 石の送信機なら、次のような形になる
(石と値は計画の物で、7-5 を書くときに確かめ直す。電源の電圧も書く)。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/07-ham-transmitter/01-warranty-documents/plantuml/README.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "水晶発振\n2SC1815\n7.030 MHz" as OSC #E8F0FE
rectangle "電力増幅 (終段)\n2N3866\n7.030 MHz、0.3 W" as PA #FDECEA
rectangle "ローパスフィルタ\n5 素子" as LPF #E6F4EA
rectangle "空中線" as ANT #FFFFFF
rectangle "電鍵\n(A1A)" as KEY #FFF8E1

OSC --> PA
PA --> LPF
LPF --> ANT
KEY --> OSC
@enduml
```

</details>

tinySA Ultra で測った画面で JARD の保証を受けたという報告は、ネットに複数ある
([QRP Labs の QMX を測った動画](https://www.youtube.com/watch?v=uQbrSesYH48) (2024-05 に保証)、[UV-K1 を測って変更申請まで進めた記事](https://www.jh4vaj.com/archives/52738))。
JARD が公式に認めた計器の一覧ではなく個人の報告なので、迷えば申し込む前に JARD に聞く。

保証を使わない申請 (技適の機種だけの局など) は、総務省の電波利用 電子申請・届出システムで行う。2025-01-06 に作り直され、以前の「Lite」は 1 つのシステムにまとめられた
([総務省の報道資料](https://www.soumu.go.jp/menu_news/s-news/01kiban11_02000067.html))。

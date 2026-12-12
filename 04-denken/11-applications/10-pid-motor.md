---
book: denken
chapter: 11
id: 11-10
title: PID 制御 — モータの速さを一定に (Pico)
tier: 200
source: 自作
board: BB
---

# 11-10 PID 制御 — モータの速さを一定に (Pico)

9-4 では PWM のデューティ比 D を決めればモータの速さが決まった。けれども軸に負荷が掛かると、同じ D でも速さは落ちる。
**フィードバック制御**は、速さを測って目標との差 (偏差) から D を決め直し続ける。Raspberry Pi Pico 2 で 20 ms ごとに
モータの逆起電力から回転数を読み、比例 (P)・積分 (I)・微分 (D) の 3 つの動作で D を決める。
P だけでは目標に届かずに残る差 (定常偏差) が、I を足すと消えることを確かめる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| e = N_ref − N | 偏差。目標の回転数 N_ref (3000 rpm) と測った回転数 N の差 |
| D = K_P e + K_I ∫ e dt + K_D de/dt | PID の操作量 (デューティ比)。この題は K_D = 0 (PI) から始める |
| N = E / K_e、E = V_s − V_drain (PWM を止めている間) | 逆起電力 E から回転数 (9-1・9-2。K_e = 0.67 mV/rpm) |
| P だけのとき: N = N_ref × K K_P / (1 + K K_P) − (無負荷の分) | 定常偏差が残る。K = 0.9 V_s / K_e ≒ 6045 rpm (D = 1 あたり) |
| I を足すと: 定常で e = 0 | 偏差がある限り ∫ e dt が増え続けるので、e = 0 でしか落ち着かない |

モータは 9-1・9-2・9-4 と同じ小型の DC モータ (R_a ≒ 3 Ω (オーム)、無負荷電流 15 mA)。回転の速さの応答は時定数 50 ms の一次遅れ (11-3) と仮定した。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/11-applications/circuit/10-pid-motor.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 Pico 2 でモータの速さを PID 制御する
style:
  standard: jis
  pitch: 1.2
parts:
  U1: pico2 3,6
  G1: ground 5,3.2 r270
  VB: vcc 7,2 4.5V
  R5: resistor 7,2 7,5.5 10k
  R6: resistor 7,5.5 7,8 10k
  G2: ground 7,8
  R3: resistor 9.5,5.5 9.5,7.5 10k
  R4: resistor 9.5,7.5 9.5,9.5 10k
  G3: ground 9.5,9.5
  D1: schottky 11,5.5 11,2 1N5819
  M1: motor 13.5,2 13.5,5.5
  Q1: nmos-e 13.5,7.5 IRLZ44N
  G4: ground 13.5,9.5
  RG: resistor 9.5,11 11.5,11 470
  RGS: resistor 11.5,11 11.5,12.5 10k
  G5: ground 11.5,12.5
  B1: battery 15.5,3 15.5,6 4.5
  G6: ground 15.5,6
wires:
  - 7,2 -- 11,2 -- 13.5,2 -- 15.5,2 -- 15.5,3
  - U1.GP27 -| 7,5.5
  - U1.GND38 -| 5,3.2
  - 13.5,5.5 -- Q1.D
  - 13.5,5.5 -- 11,5.5 -- 9.5,5.5
  - U1.GP26 -| 4.6,10
  - 4.6,10 -- 8.3,10 -- 8.3,7.5 -- 9.5,7.5
  - U1.GP15 -| 1,11
  - 1,11 -- 9.5,11
  - 11.5,11 |- Q1.G
  - Q1.S -- 13.5,9.5
notes:
  - text 12.3,5.1 blue: CH2
  - text 4,12.3 blue: CH1 は GP14 (19 番)
```

</details>

- 右半分は 9-4 と同じドライバ。Q1 (IRLZ44N) を GP15 の PWM (20 kHz、3.3 V) で入り切りし、D1 (1N5819) が巻線の電流を還流させる。電源は単 3 電池 3 本 (4.5 V)
- R3・R4 (10 kΩ ずつ) でドレインの電圧を半分にして GP26 (ADC0) へ、R5・R6 で電池の電圧を半分にして GP27 (ADC1) へ。
  PWM を止めた間はモータが発電機として回り、ドレインは V_s − E になる。E = V_s − V_drain
- GP14 は「測っている間」に H にする目印。CH1 で見る。CH2 は Q1 のドレイン
- Pico 2 は USB から給電し、GND を電池の − とつなぐ

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/11-applications/breadboard/10-pid-motor.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む (Pico 2 は USB から、モータは電池 3 本から)
board: full
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  R5: resistor a3 +t3 10k
  R6: resistor c3 c1 10k
  R3: resistor c27 c34 10k
  R4: resistor a27 -t27 10k
  RG: resistor i36 i44 470
  RGS: resistor g44 g42 10k
  Q1: transistor/to220 f44(G) f45(D) f46(S) IRLZ44N cap=right:2,0
  D1: schottky i48(A) i52(K) 1N5819
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3 (Scope)
    pins: [1+, 1-, 2+, 2-]
  MOT:
    type: device
    at: bottom
    label: DCモータ
    pins: ["-", "+"]
  BAT:
    type: device
    at: bottom
    label: 電池 3本 4.5V
    pins: ["+", "-"]
wires:
  - b13 -- b3 white
  - a1 -- -t1 black
  - a7 -- -t7 black
  - b14 -- b27 yellow
  - d34 -- d48 white
  - j24 -- j36 orange
  - j42 -- -b42 black
  - j46 -- -b46 black
  - h45 -- h48 green
  - g48 -- e48 green
  - j52 -- +b52 red
  - MOT.- -- j48 green
  - MOT.+ -- h52 red
  - BAT.+ -- +b58 red
  - BAT.- -- -b59 black
  - +t62 -- +b62 red
  - -t63 -- -b63 black
  - AD.1+ -- j23 blue
  - AD.1- -- -b26 black
  - AD.2+ -- j45 green
  - AD.2- -- -b47 black
```

</details>

- Pico 2 を h5 に置く。上の列に GP27 (13 列)・GP26 (14 列)・GND (7 列)、下の列に GP14 (23 列)・GP15 (24 列) が出る
- 1〜3 列が電池の電圧の分圧 (R5 は上の + レール = 4.5 V から 3 列へ、R6 は 3 列から 1 列へ、1 列を GND)。白い線で GP27 へ
- 27 列がドレインの分圧の中点 (R3 は 34 列から。34 列は白い線で 48 列のドレインへ。R4 は − レールへ)。黄色の線で GP26 へ
- GP15 (24 列) から橙の線で RG (36〜44 列) を通って Q1 のゲート (44 列)。RGS (42〜44 列) はゲートを GND へ
- ドレイン (45 列) から緑の線で 48 列へ。48 列に D1 のアノード、モータの −、溝をまたいで上へ渡る緑の線 (白い線で R3 へ)。D1 のカソードとモータの + は 52 列で + レールへ
- 下の + レールに電池の +、− レールに電池の −。両側のレールは右端でつなぐ。CH1 (1+) は GP14 (23 列)、CH2 (2+) はドレイン (45 列)

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | USB から給電 |
| B1 | 単 3 電池 3 本 | 4.5 V (モータの側。9-4 と同じ) |
| M1 | 小型 DC モータ | 9-1・9-2 で K_e を測ったもの |
| Q1 | N チャネル MOSFET | IRLZ44N (3.3 V のゲートで入る) |
| D1 | ショットキーダイオード | 1N5819 |
| RG・RGS | 抵抗 | 470 Ω・10 kΩ |
| R3〜R6 | 抵抗 | 10 kΩ × 4 (分圧 1/2) |

ADC の入力 (約 100 kΩ) が分圧の下の抵抗に並列に入るので、読みは 2〜5 % 低くなる。2 つの分圧で同じ割合なので E にもそのまま掛かる。
テスターで止めた直後の E を測り、プログラムの `KE` を合わせて校正する。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Scope | CH1 = GP14 (1 V/div、Offset +0.5 div)、CH2 = ドレイン (2 V/div、Offset −4 div)。Time base 2 ms/div |
| Trigger | CH1 の立ち上がり 1.65 V、Position を左へ 4 目盛 |
| カーソル | X1 = 0.5 ms、X2 = 1.5 ms (止めている間の CH2 が V_s − E) |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/11-applications/scope/10-pid-motor.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 3000 rpm に保っているとき — 20 ms ごとに 2 ms 止めて逆起電力を読む (計算値)
time: 2ms/div
trigger: ch1 rising 1.65V at -4div
ch1: {wave: pulse 50Hz 1.65V offset 1.65V duty 10%, range: 1V/div, position: 0.5div}
ch2: {wave: "= (1 - ch1 / 3.3V) * 4.5V * step(sin(2 * pi * 20kHz * t)) + ch1 / 3.3V * 2.49V", range: 2V/div, position: -4div}
cursors: [0.5ms, 1.5ms]
measure: [vmax, vmin]
notes:
  - band 0 2ms
  - text below: 青い帯の 2 ms は PWM を止めて逆起電力を読む時間 (CH1 の GP14 が H)
  - text ch2 1ms 2.49V: 4.5 V − E
```

</details>

## Pico 2 のプログラム

C/C++ (Pico SDK) が第 1、MicroPython が第 2 (同じ動き)。20 ms ごとに、電池の電圧を読んでから PWM を 2 ms 止めてドレインを読み、E から回転数を出して PI で D を決め直す。
D が 0〜1 の外に出たら、積分を戻して止める (積分のし過ぎを防ぐ。アンチワインドアップ)。0.5 s ごとに回転数と D を USB シリアルへ出す。
`KI` を 0 にすると P だけの制御になる。書き込み方は回路の教科書の 11-1。

### C/C++ (Pico SDK)

```c
#include <stdio.h>
#include "pico/stdlib.h"
#include "hardware/pwm.h"
#include "hardware/adc.h"

#define PIN_PWM 15
#define PIN_FLAG 14             // 測っている間 H (CH1 で見る)
#define WRAP 7499               // 150 MHz / 7500 = 20 kHz
#define T_LOOP_US 20000         // 制御の周期 20 ms
#define T_OFF_US 2000           // 逆起電力を読むために止める時間
#define KE 0.00067f             // V/rpm (9-1・9-2 で測った値に合わせる)
#define TARGET_RPM 3000.0f
#define KP 0.0002f              // 1/rpm
#define KI 0.004f               // 1/(rpm·s)。0 にすると P だけ
#define KD 0.0f                 // 1/(rpm/s)

static float read_v(uint input) {          // 分圧 1/2 を戻した電圧
    adc_select_input(input);
    return adc_read() * 3.3f / 4096 * 2;
}

static void wait_until_us(uint64_t t) {
    while (time_us_64() < t) {
        tight_loop_contents();
    }
}

int main(void) {
    stdio_init_all();
    gpio_init(PIN_FLAG);
    gpio_set_dir(PIN_FLAG, GPIO_OUT);
    gpio_set_function(PIN_PWM, GPIO_FUNC_PWM);
    uint slice = pwm_gpio_to_slice_num(PIN_PWM);
    uint chan = pwm_gpio_to_channel(PIN_PWM);
    pwm_set_clkdiv(slice, 1.0f);           // 150 MHz をそのまま数える
    pwm_set_wrap(slice, WRAP);
    pwm_set_chan_level(slice, chan, 0);
    pwm_set_enabled(slice, true);
    adc_init();
    adc_gpio_init(26);                     // ADC0 = ドレイン / 2
    adc_gpio_init(27);                     // ADC1 = 電池 / 2

    const float dt = T_LOOP_US * 1e-6f;
    float integ = 0, prev_e = 0;
    uint64_t t = time_us_64();
    for (uint32_t n = 0;; n++) {
        float vs = read_v(1);                   // 電池の電圧
        pwm_set_chan_level(slice, chan, 0);     // 止めて
        gpio_put(PIN_FLAG, 1);
        wait_until_us(t + T_OFF_US);            // 巻線の電流が消えるのを待つ
        float vd = read_v(0);                   // ドレイン = Vs − E
        gpio_put(PIN_FLAG, 0);
        float rpm = (vs - vd) / KE;             // E = Vs − Vdrain
        float e = TARGET_RPM - rpm;
        integ += e * dt;
        float duty = KP * e + KI * integ + KD * (e - prev_e) / dt;
        prev_e = e;
        if (duty > 1.0f || duty < 0.0f) {       // アンチワインドアップ
            integ -= e * dt;
            duty = duty > 1.0f ? 1.0f : 0.0f;
        }
        pwm_set_chan_level(slice, chan, (uint16_t)(duty * (WRAP + 1)));
        if (n % 25 == 0) {
            printf("t %.2f rpm %.0f duty %.3f\n", n * dt, rpm, duty);
        }
        t += T_LOOP_US;
        wait_until_us(t);
    }
}
```

`CMakeLists.txt` は回路の教科書の 11-1 と同じ形で、`target_link_libraries` に `hardware_pwm` と `hardware_adc` を足す。

### MicroPython

```python
from machine import Pin, PWM, ADC
from time import ticks_us, ticks_add, ticks_diff, sleep_us

KE = 0.00067          # V/rpm
TARGET_RPM = 3000.0
KP, KI, KD = 0.0002, 0.004, 0.0
T_LOOP_US, T_OFF_US = 20000, 2000
DT = T_LOOP_US * 1e-6

pwm = PWM(Pin(15), freq=20000, duty_u16=0)
flag = Pin(14, Pin.OUT)
adc_d, adc_s = ADC(26), ADC(27)


def wait_until(t):
    wait = ticks_diff(t, ticks_us())
    if wait > 0:
        sleep_us(wait)


def volts(adc):
    return adc.read_u16() * 3.3 / 65536 * 2


integ = prev_e = 0.0
t = ticks_us()
n = 0
while True:
    vs = volts(adc_s)
    pwm.duty_u16(0)
    flag.value(1)
    wait_until(ticks_add(t, T_OFF_US))
    vd = volts(adc_d)
    flag.value(0)
    rpm = (vs - vd) / KE
    e = TARGET_RPM - rpm
    integ += e * DT
    duty = KP * e + KI * integ + KD * (e - prev_e) / DT
    prev_e = e
    if duty > 1 or duty < 0:
        integ -= e * DT
        duty = 1.0 if duty > 1 else 0.0
    pwm.duty_u16(int(duty * 65535))
    if n % 25 == 0:
        print("t %.2f rpm %.0f duty %.3f" % (n * DT, rpm, duty))
    n += 1
    t = ticks_add(t, T_LOOP_US)
    wait_until(t)
```

**実機では動かしていない。** K_P・K_I は、時定数 50 ms と仮定したモデルで決めた値。実物のモータで行き過ぎや振動が出たら K_P を下げ、
戻りが遅ければ K_I を上げる。

## 見るべき値

計算値 (下の LTspice のモデル)。目標 3000 rpm、2 s で軸を指で軽く押さえる (負荷の電流 +0.1 A とした)。

| 制御 | 押さえる前の回転数 | D | 押さえた後の回転数 | D | 分かること |
| --- | --- | --- | --- | --- | --- |
| P だけ (K_I = 0) | 約 1610 rpm | 0.28 | 約 1410 rpm | 0.32 | 目標に届かない (定常偏差 1390 rpm)。負荷で更に下がる |
| PI (K_I = 0.004) | 3000 rpm | 0.51 | 3000 rpm | 0.58 | 偏差が消える。負荷が掛かると D を自分で増やして戻す |

| PI の立ち上がり | 0.1 s | 0.2 s |
| --- | --- | --- |
| 回転数 | 約 2720 rpm | 約 2970 rpm |

分かること:

- **P 動作だけでは偏差が残る。** D を作るのが偏差そのものなので、D を 0 でない値に保つには偏差が要る。K_P を上げると偏差は減るが、行き過ぎて振動しやすくなる
- **I 動作は偏差を時間で積み上げる。** 小さな偏差でも残っている限り D が増え続けるので、落ち着くのは偏差 0 のときだけ。負荷が変わっても目標に戻る
- **D 動作 (微分) は偏差の変わる速さに応じて先回りする。** 行き過ぎを抑えるが、測った回転数の揺れ (雑音) を大きくするので、この題は 0 にした。K_D を 0.00001 ほど入れて違いを見る
- 測るために 20 ms のうち 2 ms 止めるので、平均の電圧は 0.9 × D × V_s。この 10 % の目減りも、I 動作が D を増やして埋め合わせる
- 読むのは止めた 2 ms の終わりの速さ。止めている間にモータは少し遅くなる (時定数 50 ms なら 4 %) ので、平均の速さは目標より 4 % ほど速い。ずれが困るなら、止める時間を短くするか、目標を割り引く
- 電動機の速度制御・電気炉の温度制御・発電機の電圧調整 (AVR) は、どれもこの形のフィードバック制御

## LTspice での確かめ

`sim/10-pid-motor.cir` で、回転数を電圧 (1 V = 1000 rpm) に置き換えたモデルを過渡解析した。モータは時定数 50 ms の一次遅れ (仮定)、
平均の電圧は 0.9 D V_s、制御は 20 ms ごとではなく連続の PI で近似した。K_I = 0 と 0.004 の 2 通り。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| P だけ: 押さえる前 / 後の回転数 | 約 1610 / 1410 rpm | 1611 / 1409 rpm | 合う |
| P だけ: D | 0.28 / 0.32 | 0.278 / 0.318 | 合う |
| PI: 押さえる前 / 後の回転数 | 3000 / 3000 rpm | 3000 / 3000 rpm | 合う |
| PI: D | 0.51 / 0.58 | 0.507 / 0.581 | 合う |
| PI: 0.1 s・0.2 s の回転数 | 約 2720・2970 rpm | 2718・2973 rpm | 合う |

</details>

20 ms ごとに測る (標本化する) 制御を同じ値で計算すると、P だけで 1626 rpm、PI の D は 0.498 で、連続の近似と 1〜2 % 違う。

## プログラムでの確かめ

本文のプログラムを PC で動かし、モータを時定数 50 ms の一次遅れのモデルに置き換えて (2 s に負荷 +0.1 A)、本文の表と同じ量を突き合わせた
(C: Pico SDK のモック、MicroPython: `machine` のスタブ)。**実機では動かしていない。**

| 見た物 | 結果 |
| --- | --- |
| PWM と ADC の設定 | GP15 が 20 kHz (150 MHz ÷ 7500)、GP26・GP27 を ADC に |
| 測る時間 | GP14 が H の間 2 ms (C で 1999 µs) |
| 1.9 s に読んだ速さ / D | 3000 rpm / 0.517 (C)。MicroPython も 3000 ± 30 rpm |
| 負荷の後 2.9 s に読んだ速さ | 2999 rpm (C)。MicroPython も 3000 ± 30 rpm |

見ていない物: 実物のモータの時定数と K_e、ADC の雑音、巻線の電流が 2 ms で消えるか (L / R_a ≒ 0.7 ms の目安)、USB シリアルの表示。

## 出典

自作。

参考: [PID制御 (Wikipedia)](https://ja.wikipedia.org/wiki/PID制御)

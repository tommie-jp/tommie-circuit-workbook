"""16-5 の ARP と ping への返事: PC とルータの役の波形を RXD に入れ、送信の波形を PC で読み下して、一から組み立てた返事と比べる"""
import importlib.util
import os
from collections import namedtuple

import hw as hw_parts
import hw_eth as eth
import hw_wave as wave

ID = "16-5"
SIM = "06-fpga/16-ethernet-10base-t/sim"
VERILOG = ["tests/fpga-hw/rtl/16-05.v", "tests/fpga-hw/rtl/hw-pin.v", "tests/fpga-hw/rtl/hw-wave.v",
           f"{SIM}/05-arp-ping-eth-reply.v", f"{SIM}/03-rx-manchester-eth-rx.v", f"{SIM}/02-tx-frame-eth-tx.v",
           f"{SIM}/01-link-pulse-pll60-20k.v",
           "06-fpga/07-serial/sim/01-uart-tx.v", "06-fpga/07-serial/sim/02-uart-rx.v"]
CST = ["tests/fpga-hw/rtl/16-05.cst"]
FREQ = 60                   # 一番速いクロック。全部のクロックに掛かる
# わざと壊す: 検査和に 0x0800 を足したとき、あふれた 1 を足し戻さない。本文の ping ではあふれないので、見つからない
BREAK = (VERILOG[3], "cksum_add[15:0] + {15'd0, cksum_add[16]}", "cksum_add[15:0]")
STIM_BITS = 4
SIGNALS = [("tx_p", 1), ("tx_m", 1), ("pin_p", 1), ("pin_m", 1), ("pin_busy", 1), ("rx_active", 1), ("replied", 1), ("rxd", 1)]
ECHO = {"rxd": 0}           # probe に写した stim と、stim の中の一番下のビット。治具の故障を見分ける
DEPTH = 16384               # 273 us。ping の 1 往復が 148 us。rtl/16-05.v の AW と同じ
RUNS = 2                    # 1 つの場面を再生する回数
IDLE = 60                   # 初めの休み
GAP = 700                   # 2 個続けて送るときの間。9.6 us より少し長い
REPLY_GAP = (eth.MIN_GAP, 650)      # 受け終わりから返事まで。本文は 10.05 us (603 クロック)


def load_frames():
    """題の sim/ にある、フレームを一から組み立てる部品"""
    path = os.path.join(hw_parts.ROOT, SIM, "05-arp-ping-frames.py")
    spec = importlib.util.spec_from_file_location("arp_ping_frames", path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


frames = load_frames()


def ping(kind, data, seq):
    src, dst = (frames.PC_IP, frames.MY_IP) if kind == 8 else (frames.MY_IP, frames.PC_IP)
    macs = (frames.MY_MAC, frames.PC_MAC) if kind == 8 else (frames.PC_MAC, frames.MY_MAC)
    return frames.ethernet(*macs, 0x0800, frames.ipv4(1, src, dst, frames.icmp_echo(kind, data, seq=seq)))


def icmp_checksum(frame):
    return int.from_bytes(frame[36:38], "big")


def find_carry_seq():
    """検査和が 0xF800 以上になり、0x0800 を足すとあふれる番号"""
    return next(seq for seq in range(0x10000) if icmp_checksum(ping(8, frames.PING_DATA, seq)) >= 0xF800)


CARRY_SEQ = find_carry_seq()
CARRY_PING = ping(8, frames.PING_DATA, CARRY_SEQ)

# stim は RXD の波形、ends は送った各フレームの終わりのクロック。返事が来るのは最後のフレームだけ
Scenario = namedtuple("Scenario", "name stim ends reply")


def scenario(name, sent, reply):
    """sent は (フレーム, 相手のクロックの速さ, FCS が正しいか) の列"""
    stim, ends = [0] * IDLE, []
    for body, speed, is_good in sent:
        stim += eth.frame_wave(body, speed, is_good)
        ends.append(len(stim))
        stim += [0] * GAP
    return Scenario(name, stim, ends, reply)


OTHER_MAC = bytes.fromhex("020000000003")        # 題の MAC と最後の 1 ビットだけ違う
PING, PONG = frames.FRAMES["ping"], frames.REPLIES["ping"]
SCENARIOS = [
    scenario("FCS の壊れた ping のあとに、検査和があふれる ping", [(PING, 1.0, False), (CARRY_PING, 1.0, True)],
             ping(0, frames.PING_DATA, CARRY_SEQ)),
    scenario("よその IP の ARP のあとに、自分の IP の ARP",
             [(frames.FRAMES["other"], 1.0, True), (frames.FRAMES["arp"], 1.0, True)], frames.REPLIES["arp"]),
    scenario("よその MAC 宛ての ping のあとに、本文の ping", [(OTHER_MAC + PING[6:], 1.0, True), (PING, 1.0, True)], PONG),
    scenario("本文の ping。相手のクロックが 1 % 速い", [(PING, 1.01, True)], PONG),
    scenario("本文の ping。相手のクロックが 1 % 遅い", [(PING, 0.99, True)], PONG),
]
STIM = SCENARIOS[0].stim    # test_hw_wave.py がボード無しで回す場面。BREAK はここで見つかる


def judge(hw, scene, rows):
    """本文の決まりから書いた確かめ。iverilog の結果は使わない"""
    found, pulses = eth.read_tx([(r["tx_p"], r["tx_m"]) for r in rows])
    hw.equal(f"{scene.name}: 返事の数と、リセットの直後のリンクパルスの数", (len(found), pulses), (1, 1))
    if len(found) != 1:
        return
    got = found[0]
    hw.equal(f"{scene.name}: 返事 ({len(scene.reply)} バイトと FCS)", got.raw and got.raw.hex(), eth.with_fcs(scene.reply).hex())
    gap = got.start - scene.ends[-1]
    hw.equal(f"{scene.name}: 受け終わりから返事まで {REPLY_GAP[0]}〜{REPLY_GAP[1]} クロック ({gap})",
             REPLY_GAP[0] <= gap <= REPLY_GAP[1], True)


def check(hw):
    wave.switch(hw)
    run_no = 1
    for scene in SCENARIOS:
        golden = wave.simulate(VERILOG, scene.stim, STIM_BITS, wave.width(SIGNALS), DEPTH)
        wave.check_known(golden)
        wave.load(hw, wave.load_text(scene.stim, STIM_BITS, DEPTH))
        for _ in range(RUNS):
            probes = wave.play(hw, run_no, len(scene.stim), wave.width(SIGNALS), DEPTH)
            wave.compare(hw, f"{scene.name}: {run_no} 回め、{DEPTH} クロックの波形", run_no, probes, golden,
                         scene.stim, SIGNALS, ECHO, eth.CLK_HZ)
            judge(hw, scene, wave.to_fields(probes, SIGNALS))
            run_no += 1

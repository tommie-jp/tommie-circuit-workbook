#!/usr/bin/env python3
"""乱数で RV32I の小さなプログラムを作り、枠の RAM に入れる .hex を書く (11-14・11-15)。
  python3 14-rv-rand.py --isa rv4 --seed 1 -o rand.hex     ADDI・LBU・SW・BEQ だけ
  python3 14-rv-rand.py --isa rv8 --seed 1 -o rand.hex     LUI・JAL・JALR・BNE も混ぜる
機械語はこの中で組み立てる (GCC を使わない)。形は RISC-V の仕様書の RV32I の章の命令の表による。
プログラムは 0 番地から: x1〜x31 を乱数で決める 31 命令、乱数の本体 BODY 命令、止まる合図の SW。
データは 0x400〜0x7FF (乱数)。SW はここへ語の境で書く。分岐とジャンプは前 (先の番地) へだけ飛ぶので、必ず終わる。
"""
import argparse
import random

BODY = 150
DATA_LO, DATA_HI = 0x400, 0x800


def r_i(op, f3, rd, rs1, imm):
    return ((imm & 0xFFF) << 20) | (rs1 << 15) | (f3 << 12) | (rd << 7) | op


def r_s(op, f3, rs1, rs2, imm):
    imm &= 0xFFF
    return ((imm >> 5) << 25) | (rs2 << 20) | (rs1 << 15) | (f3 << 12) | ((imm & 0x1F) << 7) | op


def r_b(op, f3, rs1, rs2, off):
    off &= 0x1FFF
    return (((off >> 12) & 1) << 31) | (((off >> 5) & 0x3F) << 25) | (rs2 << 20) | (rs1 << 15) \
        | (f3 << 12) | (((off >> 1) & 0xF) << 8) | (((off >> 11) & 1) << 7) | op


def r_j(op, rd, off):
    off &= 0x1FFFFF
    return (((off >> 20) & 1) << 31) | (((off >> 1) & 0x3FF) << 21) | (((off >> 11) & 1) << 20) \
        | (((off >> 12) & 0xFF) << 12) | (rd << 7) | op


def addi(rd, rs1, imm): return r_i(0x13, 0, rd, rs1, imm)
def lbu(rd, rs1, imm):  return r_i(0x03, 4, rd, rs1, imm)
def jalr(rd, rs1, imm): return r_i(0x67, 0, rd, rs1, imm)
def sw(rs2, rs1, imm):  return r_s(0x23, 2, rs1, rs2, imm)
def beq(rs1, rs2, off): return r_b(0x63, 0, rs1, rs2, off)
def bne(rs1, rs2, off): return r_b(0x63, 1, rs1, rs2, off)
def lui(rd, imm20):     return ((imm20 & 0xFFFFF) << 12) | (rd << 7) | 0x37
def jal(rd, off):       return r_j(0x6F, rd, off)


def make(isa, seed):
    rnd = random.Random(seed)
    reg = lambda: rnd.randrange(32)
    code = [addi(n, 0, rnd.randrange(-2048, 2048)) for n in range(1, 32)]
    end = len(code) + BODY                       # 本体の次の語 (止まる合図の SW)
    targets = set()                              # 分岐とジャンプの飛び先 (JALR の対の 2 つめに飛び込ませない)
    kinds = ['addi'] * 4 + ['lbu0', 'lbur', 'sw', 'beq', 'beq']
    if isa == 'rv8':
        kinds += ['lui', 'lui', 'jal', 'jalr', 'bne', 'bne']
    while len(code) < end:
        here = len(code)
        room = end - here                        # 残りの語数
        k = rnd.choice(kinds)
        if k == 'addi':
            code.append(addi(reg(), reg(), rnd.randrange(-2048, 2048)))
        elif k == 'lbu0':                        # データの所から読む
            code.append(lbu(reg(), 0, rnd.randrange(DATA_LO, DATA_HI)))
        elif k == 'lbur':                        # どこからでも読む (何も無い番地は 0 が返る)
            code.append(lbu(reg(), reg(), rnd.randrange(-2048, 2048)))
        elif k == 'sw':
            code.append(sw(reg(), 0, rnd.randrange(DATA_LO, DATA_HI, 4)))
        elif k in ('beq', 'bne'):
            a = reg()
            b = a if rnd.random() < 0.5 else reg()
            skip = rnd.randrange(1, min(4, room) + 1)
            targets.add(here + skip)
            code.append((beq if k == 'beq' else bne)(a, b, 4 * skip))
        elif k == 'lui':
            code.append(lui(reg(), rnd.randrange(1 << 20)))
        elif k == 'jal':
            skip = rnd.randrange(1, min(4, room) + 1)
            targets.add(here + skip)
            code.append(jal(reg(), 4 * skip))
        elif k == 'jalr' and room >= 2 and here + 1 not in targets:          # 飛び先の番地を ADDI で作ってから飛ぶ。下の 1 ビットは捨てられる
            t = rnd.randrange(1, 32)
            skip = rnd.randrange(1, min(4, room - 1) + 1)
            targets.add(here + 1 + skip)
            target = 4 * (here + 1 + skip)
            imm = rnd.randrange(-64, 64)
            code.append(addi(t, 0, target - imm + rnd.randrange(2)))
            code.append(jalr(reg(), t, imm))
    code.append(sw(0, 0, -4))                    # 止まる合図
    code.append(beq(0, 0, 0))
    mem = code + [0] * (DATA_LO // 4 - len(code))
    mem += [rnd.getrandbits(32) for _ in range((DATA_HI - DATA_LO) // 4)]
    return mem


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('--isa', choices=['rv4', 'rv8'], default='rv4')
    ap.add_argument('--seed', type=int, default=1)
    ap.add_argument('-o', '--out', required=True)
    args = ap.parse_args()
    with open(args.out, 'w') as f:
        for w in make(args.isa, args.seed):
            f.write('%08x\n' % w)

"""第 1 章: 組み合わせ回路。入力が 10 ビットまでなら全部の組、それより多ければでたらめな 1023 組を入れる"""
from hw_table import case

SIM = "06-fpga/01-combinational/sim/"
AB = [("a", 4), ("b", 4)]
ABC = [*AB, ("cin", 1)]

CASES = [
    case("1-1", [SIM + "01-assign-gates.v"], [("a", 1), ("b", 1)], [("y_and", 1), ("y_or", 1), ("y_not", 1)],
         "gates u (.a(a), .b(b), .y_and(y_and), .y_or(y_or), .y_not(y_not));", (0, "a & b", "a ~^ b")),
    case("1-2", [SIM + "02-module-port.v"], [("a", 1), ("b", 1), ("c", 1)], [("y", 1)],
         "parity3 u (.a(a), .b(b), .c(c), .y(y));", (0, ".b(c), .y(y)", ".b(b), .y(y)")),
    case("1-3", [SIM + "03-bit-vectors.v"], [("a", 2), ("b", 2)], [("cat", 4), ("low", 2), ("msb", 1)],
         "bits u (.a(a), .b(b), .cat(cat), .low(low), .msb(msb));", (0, "{a, b}", "{b, a}")),
    case("1-4", [SIM + "04-multiplexer.v"], [("sel", 1), *AB], [("y", 4)],
         "mux2 u (.sel(sel), .a(a), .b(b), .y(y));", (0, "sel ? b : a", "sel ? a : b")),
    case("1-5", [SIM + "05-case-decoder.v"], [("a", 2)], [("y", 4)],
         "decoder2to4 u (.a(a), .y(y));", (0, "4'b0100", "4'b0110")),
    case("1-6", [SIM + "06-adders.v"], [("a", 1), ("b", 1), ("cin", 1)], [("sum", 1), ("cout", 1), ("hsum", 1), ("hcarry", 1)],
         """full_adder u (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));
            half_adder h (.a(a), .b(b), .sum(hsum), .carry(hcarry));""", (0, "c1 | c2", "c1")),
    case("1-7", [SIM + "07-adder4.v"], ABC, [("sum", 4), ("cout", 1), ("same", 1)],
         "adder4_cmp u (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout), .same(same));", (0, "c1 | c2", "c1")),
    case("1-8", [SIM + "08-seg7-decoder.v"], [("d", 4)], [("seg", 7), ("same", 1)],
         "seg7_cmp u (.d(d), .seg(seg), .same(same));", (0, "7'b1111001", "7'b1101001")),
    case("1-9", [SIM + "09-comparator.v"], AB, [("eq", 1), ("gt", 1), ("lt", 1), ("same", 1)],
         "cmp4_cmp u (.a(a), .b(b), .eq(eq), .gt(gt), .lt(lt), .same(same));", (0, "g[3] | (e[3] & g[2])", "g[3] | g[2]")),
    case("1-10", [SIM + "10-priority-encoder.v"], [("req", 4)], [("code", 2), ("valid", 1), ("same", 1)],
         "pri_cmp u (.req(req), .code(code), .valid(valid), .same(same));", (0, "(~req[2] & req[1])", "req[1]")),
    case("1-11", [SIM + "11-signed.v"], AB,
         [("lt_u", 1), ("lt_s", 1), ("ext_zero", 8), ("ext_sign", 8), ("neg", 4), ("lsr", 4), ("asr", 4), ("same", 1)],
         """signed_demo u (.a(a), .b(b), .lt_u(lt_u), .lt_s(lt_s), .ext_zero(ext_zero), .ext_sign(ext_sign),
                           .neg(neg), .lsr(lsr), .asr(asr), .same(same));""", (0, "sa < sb", "a < b")),
    case("1-12", [SIM + "12-parameter-generate.v"], [("a", 8), ("b", 8), ("cin", 1)],
         [("sum8", 8), ("cout8", 1), ("sum4", 4), ("cout4", 1), ("same4", 1), ("same8", 1)],
         """adder_param_cmp u (.a(a), .b(b), .cin(cin), .sum8(sum8), .cout8(cout8), .sum4(sum4), .cout4(cout4),
                               .same4(same4), .same8(same8));""", (0, "c1 | c2", "c1")),
    case("1-13", [SIM + "13-latch-if.v"], [("en", 1), ("d", 4)], [("q_bad", 4), ("q_fix", 4)],
         # en と d は FF で受けて渡す (2-3 と同じ理由)。en が下がるクロックだけは d を動かさない。
         # 一緒に動かすと、シミュレーションは古い d を、実機のラッチは新しい d をつかんだ (2026-12-17、手元の 20K)
         """reg en_q; reg [3:0] d_q;
            always @(posedge clk) begin en_q <= en; if (en | ~en_q) d_q <= d; end
            latch_cmp u (.en(en_q), .d(d_q), .q_bad(q_bad), .q_fix(q_fix));""", (0, "else    q = 4'd0;", ""), rates={"en": 0.4}),
    case("1-14", [SIM + "14-barrel-shifter.v"], [("din", 8), ("sh", 3)], [("shl", 8), ("rol", 8), ("same", 1)],
         "barrel_cmp u (.din(din), .sh(sh), .shl(shl), .rol(rol), .same(same));", (0, "{s1[5:0],  s1[7:6]}", "{s1[5:0],  2'b00}"),
         depth=4096),
    case("1-15", [SIM + "15-carry-lookahead.v"], [("a", 16), ("b", 16), ("cin", 1)], [("sum", 16), ("cout", 1), ("same", 1)],
         "adder16_cmp u (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout), .same(same));",
         (0, "assign c[2] = gg[1] | (pg[1] & gg[0])", "assign c[2] = gg[1]")),
    case("1-17", [SIM + "17-tristate-inout.v"], [("oe0", 1), ("a0", 1), ("oe1", 1), ("a1", 1)], [("bus", 1)],
         # 2 つを同時に出す組と、どちらも出さない組は、シミュレーションでも決まらない。入れない
         "tri_bus u (.oe0(oe0 & ~oe1), .a0(a0), .oe1(oe1 | ~oe0), .a1(a1), .bus(bus));", (0, "oe1 ? a1", "oe1 ? a0")),
    case("1-18", [SIM + "18-function-localparam.v"], [("v", 8)],
         [("seg_hi", 7), ("seg_lo", 7), ("same_seg", 1), ("code8", 3), ("valid8", 1), ("same_pri4", 1)],
         """fn_cmp u (.v(v), .seg_hi(seg_hi), .seg_lo(seg_lo), .same_seg(same_seg), .code8(code8), .valid8(valid8),
                      .same_pri4(same_pri4));""", (0, "seg7 = SA | SB | SC;", "seg7 = SA | SB;")),
]

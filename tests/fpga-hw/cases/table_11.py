"""第 11 章: CPU。プログラムを走らせて、途中の番地と出力を 1 クロックずつ比べる"""
import subprocess
import sys

from hw_table import case, hold, hw, write_generated

SIM = "06-fpga/11-cpu/sim/"
CLR = ("clr", 1)
RARE = {"clr": 0.005}
UART_TX = "06-fpga/07-serial/sim/01-uart-tx.v"      # 11-12 の uart_tx と同じ物
# TD4 の仲間はリセットが非同期なので、FF で受けてから渡す (2-3 と同じ理由)
RESET = "reg hold_n; always @(posedge clk) hold_n <= ~(rst | clr);"


def assemble(isa, source):
    """11-6 のアセンブラで機械語を作る。返すのは、リポジトリの根からの名前"""
    made = subprocess.run([sys.executable, "-I", "-B", SIM + "06-asm.py", "--isa", isa, f"{SIM}{source}.s"],
                          cwd=hw.ROOT, check=True, capture_output=True, text=True, timeout=30).stdout
    return write_generated(f"{isa}-{source}.hex", made)


def eight_bit(module, extra=""):
    """cpu8・cpu8i とメモリ。走るとメモリが書き変わるので、load の 256 クロックで中身を入れ直してから始める"""
    return f"""reg [7:0] rom [0:255], mem [0:255]; initial $readmemh("prog.hex", rom);
        reg [7:0] at; wire [7:0] addr, wdata; wire we;
        always @(posedge clk) begin
            at <= load ? at + 8'd1 : 8'd0;
            if (load | we) mem[load ? at : addr] <= load ? rom[at] : wdata;
        end
        {module} u (.clk(clk), .rst(rst | load), .addr(addr), .rdata(mem[addr]), .wdata(wdata), .we(we), .in_port(in),
            .out_port(out), .out_stb(stb), .halted(halted), .pc_out(pc), .state_out(st){extra});"""


CPU8 = [("out", 8), ("stb", 1), ("halted", 1), ("pc", 8), ("st", 2)]
LOAD = hold(256, load=1)
RISCV = """rv_frame #(.MEM_WORDS(1024), .HEX("prog.hex"), .CLK_HZ(800), .BAUD(100)) u (.clk(clk), .rst(rst | clr), .txd(txd),
    .pin(pin), .halt(halt), .exit_code(code), .trap(trap), .bad_addr(bad));"""
RISCV_OUT = [("txd", 1), ("pin", 8), ("halt", 1), ("code", 8), ("trap", 1), ("bad", 1)]
# yosys は使わない既定の引数でも一度組み立てるので、既定の名前の .hex も置く
HELLO, SUM = {"hello.hex": SIM + "13-hello.hex"}, {"05-td4x-sum.hex": SIM + "05-td4x-sum.hex"}
QUIET = ("pin", "code", "trap", "bad")                 # このプログラムでは動かないのが正しい


CASES = [
    case("11-2", [SIM + "02-td4-trace.v"], [CLR], [("count", 8), ("a", 4), ("b", 4), ("op", 8), ("c", 1)],
         RESET + "counter u (.clk(clk), .rst(~hold_n), .count(count), .o_a(a), .o_b(b), .o_op(op), .o_c(c));",
         (0, "(opc[0] || c_n)", "(opc[0] || !c_n)"), rates=RARE),
    case("11-3", [SIM + "03-td4-timer.v"], [CLR], [("pc", 4), ("op", 8), ("out", 4), ("alu", 4)],
         RESET + "TD4 u (.clock(clk), .reset_n(hold_n), .in_port(4'd0), .pc_out(pc), .op(op), .out_port(out), .alu_data(alu));",
         (0, "8'b1011_0011; // OUT 0011", "8'b1011_0111; // OUT 0111"), rates={"clr": 0.0}, rows=hold(3) + hold(1, clr=1), depth=4096),
    # ROM の代わりに、でたらめな命令を毎クロック渡す
    case("11-4", [SIM + "04-td4-xrom.v"], [("op", 8), ("in", 4), CLR], [("pc", 4), ("out", 4)],
         RESET + "td4_xrom u (.clock(clk), .reset_n(hold_n), .in_port(in), .op(op), .pc_out(pc), .out_port(out));",
         (0, "cflag <= ~nextcflag;", "cflag <= nextcflag;"), rates=RARE, depth=4096),
    case("11-5", [SIM + "05-td4x.v"], [("op", 8), ("in", 4), CLR], [("pc", 4), ("out", 4), ("fc", 1), ("fz", 1)],
         RESET + "td4x u (.clock(clk), .reset_n(hold_n), .in_port(in), .op(op), .pc_out(pc), .out_port(out), .flag_c(fc), .flag_z(fz));",
         (0, "y = ~reg_b; cin = 1'b1;", "y = ~reg_b; cin = 1'b0;"), rates=RARE, depth=4096, data=SUM),
    case("11-10", [SIM + "10-cpu8i.v"], [("load", 1), ("irq", 1), ("in", 8)], [*CPU8, ("iack", 1), ("ie", 1)],
         eight_bit("cpu8i", ", .irq(irq), .iack(iack), .ie_out(ie)"),
         (0, "ez    <= z;", "ez    <= ~z;"), rows=LOAD, rates={"load": 0.0, "irq": 0.2}, depth=4096, data={"prog.hex": assemble("cpu8i", "10-main")}),
    case("11-11", [SIM + "11-cpu8.v"], [("load", 1), ("in", 8)], CPU8, eight_bit("cpu8"),
         (0, "r = {acc[0], 1'b0, acc[7:1]};", "r = {acc[0], acc[0], acc[7:1]};"), rows=LOAD, rates={"load": 0.0}, depth=2048, data={"prog.hex": assemble("cpu8", "11-ops")}),
    case("11-14", [SIM + "14-rv4-cpu.v", SIM + "13-rv-frame.v", UART_TX], [CLR], RISCV_OUT, RISCV,
         (0, "pc + (take ? imm_b", "pc + (is_beq ? imm_b"), rates={"clr": 0.0}, rows=hold(40) + hold(2, clr=1), depth=4096, steady=QUIET,
         data={"prog.hex": SIM + "14-ops.hex", **HELLO}),
    case("11-15", [SIM + "15-rv8-cpu.v", SIM + "13-rv-frame.v", UART_TX], [CLR], RISCV_OUT, RISCV,
         (0, "is_bne && (a != b)", "is_bne && (a == b)"), rates={"clr": 0.0}, rows=hold(40) + hold(2, clr=1), depth=4096, steady=QUIET,
         data={"prog.hex": SIM + "13-hello.hex", **HELLO}),
]

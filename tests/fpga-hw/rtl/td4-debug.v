// TD4 (11-1) のデバッグ回路。クロック・リセット・ROM を外から握り、レジスタには書く口を足す。
//   止める・1 命令進める: TD4 は 1 命令が 1 クロックなので、cpu_clk を出す数で決まる
//   レジスタに書く      : 止めている間に、書く値を渡して 1 クロック進める (REGS)。そのクロックだけ ALU の代わりに渡した値を取り込む
// 番地と欄の並びは td4.py と同じにする

// 11-1 の td4_core に書く口を足した物。部品 (td4_decode から td4_cflag まで) は 11-1 のまま使い、つなぎ方だけが違う。
// dbg_we が 0 なら td4_core と同じ。1 なら、そのクロックで全部のレジスタに dbg_d = {桁上げ, PC, A, B, OUT} を取り込む
module td4_core_dbg (
    input  wire        clk,
    input  wire        reset_n,
    input  wire [3:0]  in_port,
    output wire [3:0]  rom_addr,
    input  wire [7:0]  rom_data,
    output wire [3:0]  out_port,
    output wire [3:0]  reg_a,
    output wire [3:0]  reg_b,
    output wire        c_n,
    input  wire        dbg_we,
    input  wire [16:0] dbg_d
);
    wire [1:0] sel;
    wire       load_a_n, load_b_n, load_out_n, load_pc_n;
    wire [3:0] alu_in, alu_out;
    wire       carry;

    td4_decode u_dec (.opc(rom_data[7:4]), .c_n(c_n), .sel(sel),
                      .load_a_n(load_a_n), .load_b_n(load_b_n),
                      .load_out_n(load_out_n), .load_pc_n(load_pc_n));
    td4_sel4   u_sel (.sel(sel), .a(reg_a), .b(reg_b), .in_port(in_port), .y(alu_in));
    td4_add4   u_add (.x(alu_in), .im(rom_data[3:0]), .s(alu_out), .carry(carry));
    // 書く口: dbg_we の間は、どのレジスタも load を 0 にして渡した値を取り込む (PC は 1 を足さない)
    td4_reg4   u_a   (.clk(clk), .reset_n(reset_n), .load_n(load_a_n   & ~dbg_we), .d(dbg_we ? dbg_d[11:8]  : alu_out), .q(reg_a));
    td4_reg4   u_b   (.clk(clk), .reset_n(reset_n), .load_n(load_b_n   & ~dbg_we), .d(dbg_we ? dbg_d[7:4]   : alu_out), .q(reg_b));
    td4_reg4   u_out (.clk(clk), .reset_n(reset_n), .load_n(load_out_n & ~dbg_we), .d(dbg_we ? dbg_d[3:0]   : alu_out), .q(out_port));
    td4_pc     u_pc  (.clk(clk), .reset_n(reset_n), .load_n(load_pc_n  & ~dbg_we), .d(dbg_we ? dbg_d[15:12] : alu_out), .q(rom_addr));
    td4_cflag  u_c   (.clk(clk), .reset_n(reset_n), .carry(dbg_we ? dbg_d[16] : carry), .c_n(c_n));
endmodule

module td4_debug #(
    parameter [31:0] HALF  = 2_700_000,         // 走るときの cpu_clk の半周期 (クロック)。27 MHz で 5 Hz
    parameter [31:0] BUILD = 32'd0
) (
    input        clk, btn,                      // btn は 1 でリセット
    input  [3:0] in_pins,
    output [3:0] out_port,
    output       cpu_clk
);
    localparam [31:0] MIN_HALF  = 32'd4;        // 止めて 1 命令ずつ進めるときは、いつもこの速さ
    localparam [63:0] ID        = "td4dbg";
    localparam [6:0]  A_BUILD = 7'd0, A_ID0 = 7'd1, A_ID1 = 7'd2, A_STATE = 7'd3, A_CYCLES = 7'd4, A_CTRL = 7'd5,
                      A_STEP = 7'd6, A_REGS = 7'd7, A_BREAK = 7'd8, A_HALF = 7'd9, A_INPUT = 7'd10, A_PROG = 7'd16;

    // --- JTAG の口 ---
    wire [6:0]  addr;
    wire        we;
    wire [31:0] wdata;
    reg  [31:0] rdata;
    hw_jtag_bus u_bus (.clk(clk), .addr(addr), .we(we), .wdata(wdata), .rdata(rdata));

    // --- CPU ---
    reg          cpu_raw, cpu_rst, wr;          // wr: 渡した値 wr_d をレジスタに書いている
    reg  [16:0]  wr_d;                          // {桁上げ, PC, A, B, OUT}。STATE の下 17 ビットと同じ並び
    reg  [127:0] prog;                          // 16 番地 × 8 ビット。0 番地が一番下
    reg  [4:0]   in_sel;                        // {JTAG の値を使うか, 値}
    reg  [3:0]   pins_q, pins;
    wire [3:0]   pc, a, b;
    wire         c_n;
    wire [7:0]   op      = prog[8*pc +: 8];
    wire [3:0]   in_port = in_sel[4] ? in_sel[3:0] : pins;
    BUFG u_bufg (.I(cpu_raw), .O(cpu_clk));
    td4_core_dbg u_cpu (.clk(cpu_clk), .reset_n(~cpu_rst), .in_port(in_port), .rom_addr(pc), .rom_data(op),
                        .out_port(out_port), .reg_a(a), .reg_b(b), .c_n(c_n), .dbg_we(wr), .dbg_d(wr_d));

    // --- 実行の制御 ---
    reg         run, skip, at_break;            // skip: 最初の 1 命令はブレークポイントを見ない (止まった所から進むため)
    reg  [15:0] left, breaks, rst_left;         // breaks は 1 番地 1 ビット
    reg  [31:0] half, t, cycles;
    reg  [1:0]  btn_q;
    wire        idle    = !cpu_raw && (t == 32'd0);
    wire        want    = run || (left != 16'd0) || wr;
    wire        halted  = idle && !want && !cpu_rst && (rst_left == 16'd0);
    wire        ctrl    = we && (addr == A_CTRL);
    wire [31:0] span    = (run ? half : MIN_HALF) - 32'd1;
    initial begin
        cpu_raw = 1'b0; cpu_rst = 1'b1; wr = 1'b0; wr_d = 17'd0; in_sel = 5'd0; pins_q = 4'd0; pins = 4'd0;
        prog = {96'd0, 8'hF0, 8'h90, 8'h40, 8'h01};   // 11-1 のプログラム: A を 1 ずつ増やして OUT に出す
        run = 1'b1; skip = 1'b0; at_break = 1'b0; left = 16'd0; breaks = 16'd0; rst_left = 16'd8;
        half = HALF; t = 32'd0; cycles = 32'd0; btn_q = 2'd0;
    end

    always @(posedge clk) begin
        btn_q  <= {btn_q[0], btn};
        pins_q <= in_pins;
        pins   <= pins_q;

        // cpu_clk を 1 周期ずつ出す。上がる前に、次に実行する番地がブレークポイントかを見る
        if (t != 32'd0) t <= t - 32'd1;
        else if (cpu_raw) begin
            cpu_raw <= 1'b0; wr <= 1'b0; t <= span;
        end else if (want && !cpu_rst) begin
            if (!wr && breaks[pc] && !skip) begin
                run <= 1'b0; left <= 16'd0; at_break <= 1'b1;
            end else begin
                cpu_raw <= 1'b1; t <= span;
                if (!wr) begin
                    skip <= 1'b0; cycles <= cycles + 32'd1;
                    if (left != 16'd0) left <= left - 16'd1;
                end
            end
        end

        // リセットは cpu_clk が止まってから 8 クロック
        if (rst_left != 16'd0 && idle) begin
            cpu_rst <= 1'b1; rst_left <= rst_left - 16'd1; cycles <= 32'd0;
        end else if (rst_left == 16'd0) cpu_rst <= 1'b0;
        if (btn_q[1]) rst_left <= 16'd8;

        // CTRL: ビット 0 = 停止、1 = 再開、2 = リセット (止まった状態で)。ほかは、止まっている間だけ書ける
        if (ctrl && (wdata[0] || wdata[2])) begin
            run <= 1'b0; left <= 16'd0; at_break <= 1'b0;
            if (t >= MIN_HALF) t <= MIN_HALF - 32'd1;       // 遅いクロックの終わりを待たない
            if (wdata[2]) rst_left <= 16'd8;
        end
        if (ctrl && wdata[1] && halted) begin run <= 1'b1; skip <= 1'b1; at_break <= 1'b0; end
        if (we && halted) begin
            if (addr == A_STEP)   begin left <= wdata[15:0]; skip <= 1'b1; at_break <= 1'b0; end
            if (addr == A_REGS)   begin wr <= 1'b1; wr_d <= wdata[16:0]; at_break <= 1'b0; end
            if (addr[6:4] == A_PROG[6:4]) prog[8*addr[3:0] +: 8] <= wdata[7:0];
        end
        if (we && addr == A_BREAK) breaks <= wdata[15:0];
        if (we && addr == A_HALF)  half   <= (wdata < MIN_HALF) ? MIN_HALF : wdata;
        if (we && addr == A_INPUT) in_sel <= wdata[4:0];
    end

    always @(*) begin
        case (addr)
            A_BUILD:  rdata = BUILD;
            A_ID0:    rdata = ID[63:32];
            A_ID1:    rdata = ID[31:0];
            // レジスタは全部 1 語に入るので、走っている間に読んでも別々の時刻の値は混ざらない
            A_STATE:  rdata = {op, in_port, 1'b0, at_break, halted, ~c_n, pc, a, b, out_port};
            A_CYCLES: rdata = cycles;
            A_BREAK:  rdata = {16'd0, breaks};
            A_HALF:   rdata = half;
            A_INPUT:  rdata = {27'd0, in_sel};
            default:  rdata = (addr[6:4] == A_PROG[6:4]) ? {24'd0, prog[8*addr[3:0] +: 8]} : 32'd0;
        endcase
    end
endmodule

// 8-22 と同じ端子の最上位。制約ファイルは 8-22 の物をそのまま使う。DIP スイッチが無くても動く (プルアップで IN は 0)
module hw_top #(parameter [31:0] HALF = 2_700_000) (
    input        clk, btn,
    input  [3:0] sw_n,
    output [3:0] led_n, out,
    output       td4_clk
);
    td4_debug #(.HALF(HALF), .BUILD(`HW_BUILD)) u_dbg (
        .clk(clk), .btn(btn), .in_pins(~sw_n), .out_port(out), .cpu_clk(td4_clk));
    assign led_n = ~out;
endmodule

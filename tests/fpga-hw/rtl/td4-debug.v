// TD4 (11-1 の td4_core) のデバッグ回路。td4_core は変えず、クロック・リセット・ROM の 3 つを外から握る。
//   止める・1 命令進める: TD4 は 1 命令が 1 クロックなので、cpu_clk を出す数で決まる
//   レジスタに書く      : 止めている間に、ROM の代わりに命令を 1 つ渡して 1 クロック進める (INJECT)
// 番地と欄の並びは td4dbg.py と同じにする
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
                      A_STEP = 7'd6, A_INJECT = 7'd7, A_BREAK = 7'd8, A_HALF = 7'd9, A_INPUT = 7'd10, A_PROG = 7'd16;

    // --- JTAG の口 ---
    wire [6:0]  addr;
    wire        we;
    wire [31:0] wdata;
    reg  [31:0] rdata;
    hw_jtag_bus u_bus (.clk(clk), .addr(addr), .we(we), .wdata(wdata), .rdata(rdata));

    // --- CPU ---
    reg          cpu_raw, cpu_rst, inj;         // inj: 渡した命令 inj_op を実行している
    reg  [7:0]   inj_op;
    reg  [127:0] prog;                          // 16 番地 × 8 ビット。0 番地が一番下
    reg  [4:0]   in_sel;                        // {JTAG の値を使うか, 値}
    reg  [3:0]   pins_q, pins;
    wire [3:0]   pc, a, b;
    wire         c_n;
    wire [7:0]   op      = prog[8*pc +: 8];
    wire [3:0]   in_port = in_sel[4] ? in_sel[3:0] : pins;
    BUFG u_bufg (.I(cpu_raw), .O(cpu_clk));
    td4_core u_cpu (.clk(cpu_clk), .reset_n(~cpu_rst), .in_port(in_port), .rom_addr(pc), .rom_data(inj ? inj_op : op),
                    .out_port(out_port), .reg_a(a), .reg_b(b), .c_n(c_n));

    // --- 実行の制御 ---
    reg         run, skip, at_break;            // skip: 最初の 1 命令はブレークポイントを見ない (止まった所から進むため)
    reg  [15:0] left, breaks, rst_left;         // breaks は 1 番地 1 ビット
    reg  [31:0] half, t, cycles;
    reg  [1:0]  btn_q;
    wire        idle    = !cpu_raw && (t == 32'd0);
    wire        want    = run || (left != 16'd0) || inj;
    wire        halted  = idle && !want && !cpu_rst && (rst_left == 16'd0);
    wire        ctrl    = we && (addr == A_CTRL);
    wire [31:0] span    = (run ? half : MIN_HALF) - 32'd1;
    initial begin
        cpu_raw = 1'b0; cpu_rst = 1'b1; inj = 1'b0; inj_op = 8'd0; in_sel = 5'd0; pins_q = 4'd0; pins = 4'd0;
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
            cpu_raw <= 1'b0; inj <= 1'b0; t <= span;
        end else if (want && !cpu_rst) begin
            if (!inj && breaks[pc] && !skip) begin
                run <= 1'b0; left <= 16'd0; at_break <= 1'b1;
            end else begin
                cpu_raw <= 1'b1; t <= span;
                if (!inj) begin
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
            if (addr == A_INJECT) begin inj <= 1'b1; inj_op <= wdata[7:0]; at_break <= 1'b0; end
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

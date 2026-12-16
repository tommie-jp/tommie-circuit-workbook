// 10-4 の 2 つの掛け算を波形の治具につなぐ。probe の並びは cases/10-04.py の SIGNALS (下のビットから) と同じ
module wave_dut (input clk, rst, input [19:0] stim, output [51:0] probe);
    wire [7:0]  b     = stim[7:0];
    wire [7:0]  a     = stim[15:8];
    wire        start = stim[16];
    wire [15:0] p_seq, p_op;
    wire        busy, done;
    mul8_seq u_seq (.clk(clk), .rst(rst), .start(start), .a(a), .b(b), .p(p_seq), .busy(busy), .done(done));
    mul8_op  u_op  (.a(a), .b(b), .p(p_op));
    assign probe = {1'b0, stim[16:0], done, busy, p_op, p_seq};
endmodule

// 波形の記録に入らない全 65 536 通りを、電源を入れた直後に 1 回だけ掛ける (約 24 ms)。
// 合否は言わない。積を a = 0・b = 0 から順に、sum1 += 積、sum2 += sum1 と足した数を出し、PC が計算した数と比べる
// (順番が入れ替わると sum2 が変わる)
module mul_sweep (
    input             clk,
    output reg [31:0] count,                  // 済んだ掛け算の数
    output reg [31:0] op1, op2, seq1, seq2,
    output reg [31:0] differ                  // 2 つの回路の積が違った組の数。和と違い、打ち消し合わない
);
    reg [3:0]  por;
    reg [15:0] ab;                            // {a, b}
    reg        start, is_running;
    initial por = 4'd0;
    wire rst = !por[3];
    always @(posedge clk) if (rst) por <= por + 4'd1;

    wire [15:0] p_seq, p_op;
    wire        done;
    mul8_seq u_seq (.clk(clk), .rst(rst), .start(start), .a(ab[15:8]), .b(ab[7:0]), .p(p_seq), .busy(), .done(done));
    mul8_op  u_op  (.a(ab[15:8]), .b(ab[7:0]), .p(p_op));

    always @(posedge clk)
        if (rst) begin
            ab <= 16'd0; start <= 1'b0; is_running <= 1'b0; count <= 32'd0;
            op1 <= 32'd0; op2 <= 32'd0; seq1 <= 32'd0; seq2 <= 32'd0; differ <= 32'd0;
        end else begin
            start <= 1'b0;
            if (!is_running && !count[16]) begin
                start <= 1'b1; is_running <= 1'b1;
            end else if (done) begin
                op1  <= op1 + p_op;   op2  <= op2 + op1 + p_op;
                seq1 <= seq1 + p_seq; seq2 <= seq2 + seq1 + p_seq;
                if (p_op != p_seq) differ <= differ + 32'd1;
                ab <= ab + 16'd1; count <= count + 32'd1; is_running <= 1'b0;
            end
        end
endmodule

module hw_top (input clk, rxd, output txd);
    wire dut_rst, wave_txd;
    wire [20-1:0] stim;
    wire [52-1:0] probe;
    wave_dut u_dut (.clk(clk), .rst(dut_rst), .stim(stim), .probe(probe));
    hw_wave #(.SW(20), .PW(52)) u_wave (.clk(clk), .rxd(rxd), .txd(wave_txd), .dut_rst(dut_rst), .stim(stim), .probe(probe));

    // 名乗りの行に全数の結果も載せる。PC から 1 字届いたら、行の切れ目で治具の txd につなぎ替える
    // (hw_handover と同じ。送るのは治具だけで量が決まっているので、線を切る仕掛けは要らない)
    wire [31:0] count, op1, op2, seq1, seq2, differ;
    wire        rep_txd, rep_busy;
    mul_sweep u_sweep (.clk(clk), .count(count), .op1(op1), .op2(op2), .seq1(seq1), .seq2(seq2), .differ(differ));
    hw_report #(.ID_LEN(4), .ID("10-4"), .N(7),
                .NAMES({"  differ", "    seq2", "    seq1", "     op2", "     op1", "   count", "   build"})) u_rep (
        .clk(clk), .values({differ, seq2, seq1, op2, op1, count, `HW_BUILD}), .txd(rep_txd), .busy(rep_busy));
    reg [1:0] rx;
    reg       handed;
    initial begin rx = 2'b11; handed = 1'b0; end
    always @(posedge clk) begin
        rx <= {rx[0], rxd};
        if (!rx[1] && !rep_busy) handed <= 1'b1;
    end
    assign txd = handed ? wave_txd : rep_txd;
endmodule

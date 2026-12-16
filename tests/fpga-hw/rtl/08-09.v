// 8-9 の 20K の最上位 (top_btn_seg_20k) に、跳ねるボタンの代わりを FPGA の中で作って入れ、7 セグの線を数える。
// 題の回路は 27 MHz・20 ms のまま。ピンの btn_n は使わず、seg はピンにも出す (7 セグをつないであれば数字も進む)
module hw_top (
    input        clk, rst, btn_n,
    output [6:0] seg,
    output       txd
);
    localparam integer UNIT = 2_700;            // 0.1 ms
    localparam integer PRESSES = 16;            // 0 から F を通って 0 に戻るまで
    localparam [3:0] S_HOLD = 4'd5, S_LAST = 4'd10;

    // 1 回の押し: 跳ねながら押す → 50 ms 押す → 跳ねながら離す → 50 ms → 19 ms だけの押し (数えないはず) → 50 ms
    reg  [3:0] step;
    reg        level;
    reg  [9:0] len;                             // 0.1 ms 単位
    always @(*)
        case (step)
            4'd0:    begin level = 1'b1; len = 10'd500; end      // 最初の 1 回だけ
            4'd1:    begin level = 1'b0; len = 10'd7;   end
            4'd2:    begin level = 1'b1; len = 10'd6;   end
            4'd3:    begin level = 1'b0; len = 10'd5;   end
            4'd4:    begin level = 1'b1; len = 10'd9;   end
            S_HOLD:  begin level = 1'b0; len = 10'd500; end
            4'd6:    begin level = 1'b1; len = 10'd6;   end
            4'd7:    begin level = 1'b0; len = 10'd7;   end
            4'd8:    begin level = 1'b1; len = 10'd500; end
            4'd9:    begin level = 1'b0; len = 10'd190; end
            default: begin level = 1'b1; len = 10'd500; end      // S_LAST
        endcase

    reg [11:0] sub;
    reg [9:0]  cnt;
    reg [31:0] presses;
    reg        btn;                             // 題に入れるボタン (押すと 0)
    wire       done     = (presses == PRESSES);
    wire       unit_end = (sub == UNIT - 1);
    wire       step_end = unit_end && (cnt == len - 1'b1);
    initial begin step = 4'd0; sub = 12'd0; cnt = 10'd0; presses = 32'd0; btn = 1'b1; end
    always @(posedge clk) begin
        btn <= done ? 1'b1 : level;
        if (!done) begin
            sub <= unit_end ? 12'd0 : sub + 1'b1;
            if (unit_end) cnt <= step_end ? 10'd0 : cnt + 1'b1;
            if (step_end) begin
                step <= (step == S_LAST) ? 4'd1 : step + 1'b1;
                if (step == S_LAST) presses <= presses + 1'b1;
            end
        end
    end

    top_btn_seg_20k u_dut (.clk(clk), .rst(1'b0), .btn_n(btn), .seg(seg));

    // 数字が変わった回数、押したままになってから変わるまでのクロック数、押すたびの seg
    reg [6:0]   prev, first;
    reg [31:0]  changes, held, lat_min, lat_max;
    reg [127:0] log;                            // 1 回めが一番下の 8 ビット
    initial begin
        prev = 7'd0; first = 7'd0; changes = 32'd0; held = 32'd0; lat_min = 32'hffffffff; lat_max = 32'd0; log = 128'd0;
    end
    wire holding = (step == S_HOLD);
    always @(posedge clk) begin
        prev <= seg;
        held <= holding ? held + 1'b1 : 32'd0;
        if (step == 4'd0) first <= seg;         // 1 度も押していないときの表示
        else if (prev != seg) begin
            changes <= changes + 1'b1;
            // held は btn が 0 になったクロックで 1。押したまま以外で変われば 0 になる
            if (held < lat_min) lat_min <= held;
            if (held > lat_max) lat_max <= held;
        end
        if (holding && step_end) log <= {1'b0, seg, log[127:8]};
    end

    hw_report #(.ID_LEN(3), .ID("8-9"), .N(10), .NAMES({
        "    log3", "    log2", "    log1", "    log0", "  latmax", "  latmin", "   first", " changes", " presses", "   build"})) u_rep (
        .clk(clk), .values({log, lat_max, lat_min, {25'd0, first}, changes, presses, `HW_BUILD}), .txd(txd), .busy());

    wire unused = rst ^ btn_n;
endmodule

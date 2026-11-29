// tb_gray_counter.v — 2-14
module tb_gray_counter;
    reg        clk;
    reg        rst;
    wire [3:0] bin;
    wire [3:0] gray;
    wire [3:0] back;
    reg  [3:0] pb, pg;
    integer    n, k, m;
    integer    tog_b, tog_g, max_b, max_g, bad;
    integer    mix_b, mix_g, worst_b, worst_g;
    reg  [3:0] wb_from, wg_from;

    gray_counter #(.W(4)) u (.clk(clk), .rst(rst), .bin(bin), .gray(gray));
    gray2bin     #(.W(4)) v (.g(gray), .b(back));

    initial clk = 0;
    always #5 clk = ~clk;    // 立ち上がりは 5, 15, 25, ... us

    // 1 のビットの数。$countones は Icarus Verilog 12 で Verilator と数が食い違ったので、自分で数える
    function integer ones4(input [3:0] x);
        integer j;
        begin
            ones4 = 0;
            for (j = 0; j < 4; j = j + 1) if (x[j]) ones4 = ones4 + 1;
        end
    endfunction

    // 変わるビットのうち、どれが古い値でどれが新しい値かが混ざって読まれたとき、
    // 読める値が何通りあるか (変わる k ビットなら 2^k 通り)
    function integer mixes(input [3:0] a, input [3:0] c);
        integer j;
        reg [15:0] got;
        reg [3:0]  v;
        begin
            got = 16'd0;
            for (j = 0; j < 16; j = j + 1) begin
                v = (a & ~(j[3:0] & (a ^ c))) | (c & (j[3:0] & (a ^ c)));
                got[v] = 1'b1;
            end
            mixes = 0;
            for (j = 0; j < 16; j = j + 1) if (got[j]) mixes = mixes + 1;
        end
    endfunction

    initial begin
        $dumpfile("gray_counter.vcd");
        $dumpvars(0, tb_gray_counter);
        rst = 1;
        tog_b = 0; tog_g = 0; max_b = 0; max_g = 0; bad = 0;
        worst_b = 0; worst_g = 0; wb_from = 0; wg_from = 0;
        #12 rst = 0;                    // 12 us: 立ち上がり (15) の前に放す
        pb = bin; pg = gray;
        for (n = 0; n < 16; n = n + 1) begin
            @(posedge clk); #1;
            k = ones4(bin ^ pb);  tog_b = tog_b + k;  if (k > max_b) max_b = k;
            m = ones4(gray ^ pg); tog_g = tog_g + m;  if (m > max_g) max_g = m;
            if (back !== bin) bad = bad + 1;
            mix_b = mixes(pb, bin);  if (mix_b > worst_b) begin worst_b = mix_b; wb_from = pb; end
            mix_g = mixes(pg, gray); if (mix_g > worst_g) begin worst_g = mix_g; wg_from = pg; end
            $display("bin=%b gray=%b  changed bits: bin %0d gray %0d", bin, gray, k, m);
            pb = bin; pg = gray;
        end
        $display("16 steps: bin toggles=%0d (max %0d per step), gray toggles=%0d (max %0d per step)",
                 tog_b, max_b, tog_g, max_g);
        $display("gray2bin mismatches=%0d", bad);
        $display("mixed read: bin up to %0d values (from %b), gray up to %0d values (from %b)",
                 worst_b, wb_from, worst_g, wg_from);
        $finish;
    end
endmodule

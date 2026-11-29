// tb_race.v  3 つのシフトレジスタに同じ d を入れる (3-12)
// +tbrace を付けると、d を立ち上がりと同じ時刻に = で変える (テストベンチのレース)
// +tbnb を付けると、d を立ち上がりと同じ時刻に <= で変える (レースにならない)
`timescale 1ns/1ps
module tb_race;
    reg  clk;
    reg  d;
    wire a1, a2, b1, b2, c1, c2;
    reg  [7:0] pat = 8'b0110_1001;      // 立ち上がりごとに下のビットから入れる
    integer i;
    reg  tbrace, tbnb;

    shift_blk     u_blk (.clk(clk), .d(d), .q1(a1), .q2(a2));
    shift_blk_rev u_rev (.clk(clk), .d(d), .q1(b1), .q2(b2));
    shift_nb      u_nb  (.clk(clk), .d(d), .q1(c1), .q2(c2));

    initial if ($test$plusargs("vcd")) begin
        $dumpfile("race.vcd");
        $dumpvars(0, tb_race);
    end

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        tbrace = $test$plusargs("tbrace");
        tbnb   = $test$plusargs("tbnb");
        d = 1'b0;
        for (i = 0; i < 8; i = i + 1) begin
            if (tbnb) begin
                @(posedge clk) d <= pat[i];     // 立ち上がりで <= (回路と同じ決まりで変える)
            end else if (tbrace) begin
                @(posedge clk) d = pat[i];      // 立ち上がりで = (レース)
            end else begin
                @(negedge clk) d = pat[i];      // 立ち下がりで = (安全)
            end
        end
        @(posedge clk);
        #2 $finish;
    end

    // 立ち上がりの 1 ns あとに表示する (同じ時刻の順番に巻き込まれない)
    always @(posedge clk) begin
        #1;
        $display("%2d ns d=%b  blk q1q2=%b%b  rev q1q2=%b%b  nb q1q2=%b%b",
                 $time, d, a1, a2, b1, b2, c1, c2);
    end
endmodule

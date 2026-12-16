`timescale 1ns / 1ps
// 実機の代わり。標準入力の 1 行 (16 進の {番地, 値}) ごとに JTAG で 1 回やり取りし、答えを標準出力へ返す。
// hw_jtag.py の OpenOCD の側と同じ約束なので、CLI (td4dbg.py --sim) も試験もそのまま動く
module tb_td4;
    reg  clk = 1'b0;
    wire [3:0] led_n, out;
    always #18.5185 clk = ~clk;
    hw_top #(.HALF(8)) u (.clk(clk), .btn(1'b0), .sw_n(4'b1010), .led_n(led_n), .out(out), .td4_clk());
    reg [39:0] ask, got;
    integer    n;
    initial begin
        #2000 n = $fscanf(32'h8000_0000, "%h", ask);
        while (n == 1) begin
            u.u_dbg.u_bus.u_jtag.scan(1'b1, 40, ask, got);
            u.u_dbg.u_bus.u_jtag.scan(1'b0, 40, 40'd0, got);
            $display("REG %h", got);
            $fflush;
            n = $fscanf(32'h8000_0000, "%h", ask);
        end
        $finish(0);
    end
endmodule

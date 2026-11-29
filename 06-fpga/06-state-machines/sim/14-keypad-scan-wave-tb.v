// 図3 の表を作る: キー 5 (R1・C1) を 10〜50 ms に跳ねなしで押し、1 ms ごとに書き出す
module tb_wave;
    reg clk = 1'b0, rst = 1'b1, k5 = 1'b0;
    wire [3:0] row_n, code, col_n;
    wire pressed, valid;
    keypad_scan dut (.clk(clk), .rst(rst), .col_n(col_n), .row_n(row_n), .code(code), .pressed(pressed), .valid(valid));
    assign col_n = {2'b11, !(k5 && !row_n[1]), 1'b1};
    integer ms;
    initial begin
        #1 clk = 1'b1; #1 clk = 1'b0; rst = 1'b0;
        for (ms = 0; ms < 80; ms = ms + 1) begin
            k5 = (ms >= 10 && ms < 50);
            #1;
            $display("%0d row_n=%b col_n=%b pressed=%b valid=%b code=%0d", ms, row_n, col_n, pressed, valid, code);
            clk = 1'b1; #1 clk = 1'b0;
        end
        $finish;
    end
endmodule

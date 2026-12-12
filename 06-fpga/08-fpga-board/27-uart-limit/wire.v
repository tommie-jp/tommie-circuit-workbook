// 8-27 のおまけの試験: txd = rxd の線 1 本。FPGA の中に何も無くても、エコーの字が落ちるかを見る
module top (input clk, input btn, input rxd, output txd, output err_n);
    assign txd = rxd;
    assign err_n = rxd;
endmodule

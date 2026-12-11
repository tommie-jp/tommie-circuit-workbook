// Tang Nano 20K で 8-7 のカウンタを回す最上位。8-7 の top_count.v と違うのはボタンの向きとピンの番号だけ
module top_count (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    input  rst,        // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output q3,         // 73 番ピン (ヘッダの 1 番)。27 MHz / 16 = 1.6875 MHz
    output q4          // 74 番ピン (ヘッダの 2 番)。27 MHz / 32 = 0.84375 MHz
);
    /* verilator lint_off UNUSEDSIGNAL */    // 外に出すのは 3 ビットめと 4 ビットめだけ
    wire [7:0] count;
    /* verilator lint_on UNUSEDSIGNAL */

    counter #(.W(8)) u (.clk(clk), .rst(rst), .count(count));

    assign q3 = count[3];
    assign q4 = count[4];
endmodule

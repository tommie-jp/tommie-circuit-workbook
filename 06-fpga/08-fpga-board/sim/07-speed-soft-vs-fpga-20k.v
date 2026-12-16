// Tang Nano 20K で 8-7 のカウンタを回す最上位。8-7 の top_count.v と違うのはボタンの向きとピンの番号だけ
module top_count (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    input  rst,        // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output q3,         // 73 番ピン (ヘッダの並び 01)。27 MHz / 16 = 1.6875 MHz
    output q4          // 74 番ピン (ヘッダの並び 02)。27 MHz / 32 = 0.84375 MHz
);
    // 書き込んだ直後の 8 クロックは、S1 を押さなくてもリセットする (2-18)
    reg [3:0] por;
    initial por = 4'd0;
    always @(posedge clk) if (!por[3]) por <= por + 1'b1;
    wire rst_i = rst || !por[3];

    /* verilator lint_off UNUSEDSIGNAL */    // 外に出すのは 3 ビットめと 4 ビットめだけ
    wire [7:0] count;
    /* verilator lint_on UNUSEDSIGNAL */

    counter #(.W(8)) u (.clk(clk), .rst(rst_i), .count(count));

    assign q3 = count[3];
    assign q4 = count[4];
endmodule

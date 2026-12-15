// Tang Nano 20K の最上位。MS5351 の出力 CLK1 (11 番ピン) の周波数を、27 MHz の水晶を基準に 1 秒ごとに数え、
// ボードの USB シリアルへ 10 進 10 桁で送る
module top #(
    parameter GATE = 27_000_000
) (
    input  clk,                        // 4 番ピン。ボードの 27 MHz (基準)
    input  rst,                        // 88 番ピン。ボタン S1 (押すと 1)
    input  clk_x,                      // 11 番ピン。MS5351 の CLK1 (測る側)
    output txd,                        // 69 番ピン。FPGA → PC (ボードの USB シリアル)
    output led_n                       // 15 番ピン。ボードの LED (0 で点く)。報告のたびに反転
);
    // 書き込んだ直後の 8 クロックは、S1 を押さなくてもリセットする (無いと実機では 1 行も出なかった)
    reg [3:0] por;
    initial por = 4'd0;
    always @(posedge clk) if (!por[3]) por <= por + 1'b1;
    wire rst_i = rst || !por[3];

    wire [31:0] value;
    wire        valid, busy;
    reg         led;

    fcount #(.GATE(GATE)) u_cnt (.clk(clk), .rst(rst_i), .clk_x(clk_x), .value(value), .valid(valid));
    dec_tx u_dec (.clk(clk), .rst(rst_i), .value(value), .start(valid), .txd(txd), .busy(busy));

    always @(posedge clk)
        if (rst_i)        led <= 1'b0;
        else if (valid) led <= ~led;
    assign led_n = ~led;

    wire unused = busy;
endmodule

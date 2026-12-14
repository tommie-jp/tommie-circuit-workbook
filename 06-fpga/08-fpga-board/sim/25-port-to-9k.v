// Tang Nano 9K に載せる最上位。2-7 の blink をそのまま入れる。20K の top.v (8-25 の図1) と違うのはボタンの向きとピンの番号だけ
module top (
    input  clk,        // 52 番ピン。ボードの 27 MHz
    input  rst_n,      // 4 番ピン。ボードの押しボタン S1 (押すと 0)
    output led_n       // 10 番ピン。ボードの LED (0 で点く)
);
    wire led;

    blink #(.CLK_HZ(27_000_000), .BLINK_HZ(1)) u (.clk(clk), .rst(~rst_n), .led(led));

    assign led_n = ~led;
endmodule

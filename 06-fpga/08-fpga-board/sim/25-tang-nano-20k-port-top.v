// Tang Nano 20K に載せる最上位。2-7 の blink をそのまま入れる。8-4 (9K) と違うのはボタンの向きだけ
module top (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    input  rst,        // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output led_n       // 15 番ピン。ボードの LED (0 で点く)
);
    wire led;

    blink #(.CLK_HZ(27_000_000), .BLINK_HZ(1)) u (.clk(clk), .rst(rst), .led(led));

    assign led_n = ~led;
endmodule

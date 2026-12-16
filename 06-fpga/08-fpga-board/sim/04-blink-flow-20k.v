// Tang Nano 20K で 8-4 の点滅を動かす最上位。8-4 の top.v と違うのはボタンの向きとピンの番号だけ
module top (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    input  rst,        // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output led_n,      // 15 番ピン。ボードの LED (0 で点く)
    output blink_out   // 73 番ピン (ヘッダの並び 01)。ブレッドボードへ出して AD3 で測る
);
    wire led;

    blink #(.CLK_HZ(27_000_000), .BLINK_HZ(1)) u (.clk(clk), .rst(rst), .led(led));

    assign led_n     = ~led;
    assign blink_out = led;
endmodule

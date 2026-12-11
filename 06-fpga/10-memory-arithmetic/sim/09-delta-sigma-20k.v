// top_ds20k.v  Tang Nano 20K に載せる最上位。20K の押しボタン S1 は押すと 1 なので、反転して dsdac の rst_n へ入れる
module top_ds20k (
    input  clk,       // 4 番ピン。ボードの 27 MHz
    input  rst,       // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output out_rc,    // ヘッダ 21 番 (IO52)。RC へ
    output out_la,    // ヘッダ 1 番 (IO73)。Logic の DIO0 へ
    output sync       // ヘッダ 2 番 (IO74)。Logic の DIO1 へ
);
    dsdac u (.clk(clk), .rst_n(~rst), .out_rc(out_rc), .out_la(out_la), .sync(sync));
endmodule

// Tang Nano 9K に載せる最上位。ボードの TF カードのブロック 0 を読んで PC へ送る
module top (
    input  clk,        // 52 番ピン。ボードの 27 MHz
    input  rst_n,      // 4 番ピン。ボードの押しボタン (押すと 0)。離すと読み直す
    input  tf_miso,    // 39 番ピン。カード → FPGA (DAT0)
    output tf_sclk,    // 36 番ピン
    output tf_cs_n,    // 38 番ピン (DAT3)
    output tf_mosi,    // 37 番ピン。FPGA → カード (CMD)
    output txd,        // 17 番ピン。FPGA → PC (ボードの USB シリアル)
    output fin_n,      // 10 番ピン。ボードの LED (0 で点く)。読み終えたら点く
    output err_n       // 11 番ピン。ボードの LED (0 で点く)。カードが期待と違う答えをしたら点く
);
    // 電源を入れた直後の 15 クロックと、ボタンを押している間をリセットにする (12-4 と同じ形)
    reg [3:0] por;
    initial por = 4'd0;        // FPGA は書き込んだ直後にこの初期値から始まる (2-18)
    always @(posedge clk)
        if (por != 4'd15) por <= por + 4'd1;
    wire rst = (por != 4'd15) || !rst_n;

    wire fin, err;
    sd_read u (
        .clk(clk), .rst(rst), .miso(tf_miso), .sck(tf_sclk), .mosi(tf_mosi),
        .cs_n(tf_cs_n), .txd(txd), .fin(fin), .err(err));

    assign fin_n = ~fin;
    assign err_n = ~err;
endmodule

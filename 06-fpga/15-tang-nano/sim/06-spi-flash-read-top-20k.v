// Tang Nano 20K に載せる最上位。ボードの SPI フラッシュの ID と、0x100000 番地からの 16 バイトを PC へ送る
// 9K の top と違うのは、ボタンの向き (押すと 1) とピンの番号 (制約ファイル) だけ。flash_read は同じ
module top_20k (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    input  btn,        // 88 番ピン。ボードの押しボタン S1 (押すと 1)。離すと読み直す
    input  flash_miso, // 62 番ピン。フラッシュ → FPGA
    output flash_clk,  // 59 番ピン
    output flash_cs_n, // 60 番ピン
    output flash_mosi, // 61 番ピン。FPGA → フラッシュ
    output txd,        // 69 番ピン。FPGA → PC (ボードの USB シリアル)
    output fin_n       // 15 番ピン。ボードの LED (0 で点く)。送り終えたら点く
);
    // 電源を入れた直後の 15 クロックと、ボタンを押している間をリセットにする (12-4 と同じ形)
    reg [3:0] por;
    initial por = 4'd0;        // FPGA は書き込んだ直後にこの初期値から始まる (2-18)
    always @(posedge clk)
        if (por != 4'd15) por <= por + 4'd1;
    wire rst = (por != 4'd15) || btn;

    wire fin;
    flash_read u (
        .clk(clk), .rst(rst), .miso(flash_miso), .sck(flash_clk), .mosi(flash_mosi),
        .cs_n(flash_cs_n), .txd(txd), .fin(fin));

    assign fin_n = ~fin;
endmodule

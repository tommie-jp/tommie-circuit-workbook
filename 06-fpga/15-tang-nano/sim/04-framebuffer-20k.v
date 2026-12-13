// 15-4 の top_fb を Tang Nano 20K に載せる包み。20K のボタンは押すと 1 なので、反転して rst_n に渡す (8-25)。
// 20K の HDMI の受け口のピンは本物の差動 (True LVDS) のピンなので、top_fb の ELVDS_OBUF を TLVDS_OBUF に替えてから使う (8-19・15-8):
//   sed 's/ELVDS_OBUF/TLVDS_OBUF/g' 04-framebuffer-top.v > 04-framebuffer-top-tlvds.v
// fb_core・fb_ram・初めの絵 (04-framebuffer-image.hex) は 9K と同じ物を使う。絵は FPGA の中のブロック RAM に置くので、外のメモリの違い (9K の PSRAM・20K の SDRAM) は関係しない
module top20k (
    input        clk,          // 4 番ピン。ボードの 27 MHz
    input        btn,          // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output       tmds_clk_p,   // 33・34 番ピン (HDMI の受け口へ。ボードの上で配線済み)
    output       tmds_clk_n,
    output [2:0] tmds_d_p,     // 35・36 / 37・38 / 39・40 番ピン
    output [2:0] tmds_d_n
);
    top_fb u (.clk(clk), .rst_n(~btn), .tmds_clk_p(tmds_clk_p), .tmds_clk_n(tmds_clk_n),
              .tmds_d_p(tmds_d_p), .tmds_d_n(tmds_d_n));
endmodule

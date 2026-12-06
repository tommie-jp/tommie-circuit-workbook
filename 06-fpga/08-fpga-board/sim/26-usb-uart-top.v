// Tang Nano 9K に載せる最上位。7-7 の echo_top を、27 MHz と 115 200 bps の値で入れる
module top (
    input  clk,        // 52 番ピン。ボードの 27 MHz
    input  rst_n,      // 4 番ピン。ボードの押しボタン (押すと 0)
    input  rxd,        // 18 番ピン。PC → FPGA (ボードの USB シリアル)
    output txd,        // 17 番ピン。FPGA → PC
    output err_n,      // 10 番ピン。ボードの LED (0 で点く)。取りこぼしかフレームエラーで点いたまま
    output rxd_mon,    // 38 番ピン (IO38)。rxd の写し。ブレッドボードへ出して AD3 で読む
    output txd_mon     // 37 番ピン (IO37)。txd の写し
);
    wire err;
    wire smp;          // 受信が線を読んだ時刻 (7-2)。この題では使わない

    echo_top #(.CLK_HZ(27_000_000), .BAUD(115_200)) u (
        .clk(clk), .rst(~rst_n), .rxd(rxd), .txd(txd), .smp(smp), .err(err));

    assign err_n   = ~err;
    assign rxd_mon = rxd;
    assign txd_mon = txd;

    wire unused = smp;
endmodule

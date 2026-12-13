// 7-7 の echo_top を、27 MHz と 115 200 bps の値で入れる最上位 (9K と 20K で同じ。ピンは制約ファイルで決める)
module top (
    input  clk,        // ボードの 27 MHz (20K は 4 番、9K は 52 番ピン)
    input  rst_n,      // 0 でリセット (20K は包みでボタンを反転して渡す)
    input  rxd,        // PC → FPGA (ボードの USB シリアル。20K は 70 番、9K は 18 番ピン)
    output txd,        // FPGA → PC (20K は 69 番、9K は 17 番ピン)
    output err_n,      // ボードの LED (0 で点く。20K は 15 番、9K は 10 番ピン)。取りこぼしかフレームエラーで点いたまま
    output rxd_mon,    // rxd の写し (20K は IO73、9K は IO38)。ブレッドボードへ出して AD3 で読む
    output txd_mon     // txd の写し (20K は IO74、9K は IO37)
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

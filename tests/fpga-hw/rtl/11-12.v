// 11-12 の Apple-1 (65C02・RAM・ROM・PIA の代わりの UART) を、ボードの USB シリアル (BL616) につなぐ。
// 題の top と同じく、書き込んだ直後の 15 クロックをリセットにする。ボタンはつながない。
// PC が 1 字送るまでは名乗りの行を送り、そのあとは Apple-1 の txd を外へ出す (hw_handover)。
// Apple-1 は名乗りの間も動いていて、リセットの後の `\` は PC に届かない。PC は ESC を送って `\` を出させる
module hw_top (input clk, rxd, output txd);
    reg [3:0] por;
    reg       rst;
    initial begin por = 4'd0; rst = 1'b1; end
    always @(posedge clk) begin
        if (por != 4'hf) por <= por + 4'd1;
        rst <= (por != 4'hf);
    end

    wire apple_txd;
    apple1_fpga #(.ROM_HEX("rom.hex")) u (
        .clk(clk), .rst(rst), .rxd(rxd), .txd(apple_txd), .kbd_stb(), .dsp_stb(), .sync());
    // 字の数の上限は外す (BASIC の行で 4,096 字を超えることがある)。0 が続いたら切るのは残す
    hw_handover #(.ID_LEN(5), .ID("11-12"), .BUILD(`HW_BUILD), .LIMIT(17'h10000)) u_id (
        .clk(clk), .rxd(rxd), .dut_txd(apple_txd), .txd(txd));
endmodule

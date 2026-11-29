// tb_top.v  Tang Nano 9K の最上位 (top) を 27 MHz で回す試験台 (11-17)
// uart_tx のピンから字を読み戻し、pin0 の反転の時刻をクロックで数える。rst_n は初めの 40 クロックだけ 0 (ボタンを押した形)
`timescale 1ns/1ps
module tb_top;
    localparam integer DIV = 234;                // 27 MHz ÷ 115 200 bps (四捨五入)
    reg  clk = 0, rst_n = 0;
    wire uart_tx, pin0, dbg_trap;
    top dut (.clk(clk), .rst_n(rst_n), .uart_tx(uart_tx), .pin0(pin0), .dbg_trap(dbg_trap));
    always #18.5185 clk = ~clk;

    integer clocks, nchar, phase, nb, first_start, last_start, npins, i;
    integer pin_clk [0:7];
    reg [7:0] text [0:63];
    reg [7:0] sh;
    reg       rx_busy, txd_d, pin_d;
    always @(posedge clk) begin
        clocks = clocks + 1;                     // rst_n を離してからのクロック数は clocks - 40
        if (dut.rst !== 1'b0) txd_d = 1;
        else if (!rx_busy) begin
            if (txd_d && !uart_tx) begin
                rx_busy = 1; nb = 0; phase = DIV + DIV / 2 - 1;
                if (first_start < 0) first_start = clocks;
                last_start = clocks;
            end
        end else if (phase != 0) phase = phase - 1;
        else if (nb < 8) begin sh[nb] = uart_tx; nb = nb + 1; phase = DIV - 1; end
        else begin if (nchar < 64) begin text[nchar] = sh; nchar = nchar + 1; end rx_busy = 0; end
        txd_d = uart_tx;
        if (dut.rst === 1'b0) begin              // 中のリセットが解けてから見る
            if (pin0 != pin_d && npins < 8) begin pin_clk[npins] = clocks; npins = npins + 1; end
            pin_d = pin0;
        end
    end

    initial begin
        clocks = 0; nchar = 0; npins = 0; first_start = -1; last_start = -1; rx_busy = 0; txd_d = 1; pin_d = 0;
        if ($test$plusargs("vcd")) begin $dumpfile("top.vcd"); $dumpvars(1, tb_top); end
        repeat (40) @(posedge clk);
        #1 rst_n = 1;
        while (npins < 5 && clocks < 400000) @(posedge clk);
        $write("UART: \"");
        for (i = 0; i < nchar; i = i + 1) if (text[i] == 8'h0A) $write("\\n"); else $write("%c", text[i]);
        $display("\" (%0d 字)", nchar);
        $display("rst_n を離してから最初のスタートビットまで %0d クロック、最後の字のスタートビットまで %0d クロック",
                 first_start - 41, last_start - 41);
        for (i = 1; i < npins; i = i + 1)
            $display("pin0 の %0d 回めの反転: 前の反転から %0d クロック", i + 1, pin_clk[i] - pin_clk[i-1]);
        $display("rst_n を離してから pin0 の最初の反転まで %0d クロック", pin_clk[0] - 41);
        $display("pin0 の周期 %0d クロック = %0.3f us、%0.2f Hz。trap = %0d",
                 pin_clk[2] - pin_clk[0], (pin_clk[2] - pin_clk[0]) / 27.0, 27.0e6 / (pin_clk[2] - pin_clk[0]), dbg_trap);
        if (nchar == 15 && text[0] == "H" && text[14] == 8'h0A && npins == 5 && pin_clk[1] - pin_clk[0] == 15019
            && pin_clk[4] - pin_clk[3] == 15019 && dbg_trap === 1'b0) $display("PASS");
        else $display("FAIL");
        $finish;
    end
endmodule

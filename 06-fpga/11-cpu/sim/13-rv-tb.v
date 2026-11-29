// tb_rv.v  枠 (rv_frame) の試験台 (11-13〜11-15)。+hex= の機械語を走らせ、TXD のピンから字を読み戻す
//   +hex=<名前>    RAM の初めの中身 (1 行に 1 語)
//   +trace=<名前>  終えた命令を <名前>.ret に、データの読み書きを <名前>.bus に 1 行ずつ書く (CPU どうしの突き合わせ用)
//   +max=<数>      打ち切るクロック数 (既定 200000)
//   +vcd=<名前>    波形を残す
//   +quiet         まとめの 1 行だけ出す
//   +pins=<数>     出力ピンの 0 番が <数> 回変わったら終える。変わったクロックと命令の数を出す (11-16)
// 終えた命令の印は CPU ごとに置き場が違う。PicoRV32 は RISCV_FORMAL を定義すると出る rvfi_* を使う
`timescale 1ns/1ps
`ifdef RV_PICO
  `define RET_V  dut.cpu.u.rvfi_valid
  `define RET_PC dut.cpu.u.rvfi_pc_rdata
  `define RET_I  dut.cpu.u.rvfi_insn
  `define RET_RD dut.cpu.u.rvfi_rd_addr
  `define RET_WD dut.cpu.u.rvfi_rd_wdata
`else
  `define RET_V  dut.cpu.ret_valid
  `define RET_PC dut.cpu.ret_pc
  `define RET_I  dut.cpu.ret_insn
  `define RET_RD dut.cpu.ret_rd
  `define RET_WD dut.cpu.ret_wdata
`endif
module tb_rv;
    localparam integer CLK_HZ = 27_000_000;      // Tang Nano 9K の水晶と同じ (11-17)
    localparam integer BAUD   = 115_200;
    localparam integer DIV    = (CLK_HZ + BAUD / 2) / BAUD;   // 1 ビット 234 クロック

    reg        clk = 0;
    reg        rst = 1;
    wire       txd, halt, trap, bad_addr;
    wire [7:0] pin, exit_code;
    rv_frame #(.HEX("none.hex"), .CLK_HZ(CLK_HZ), .BAUD(BAUD)) dut (
        .clk(clk), .rst(rst), .txd(txd), .pin(pin), .halt(halt), .exit_code(exit_code),
        .trap(trap), .bad_addr(bad_addr));

    always #18.5185 clk = ~clk;                  // 27 MHz (周期 37.037 ns)

    integer clocks, maxclk, ninsn, uart_wait, fret, fbus, i, endclk;
    integer npins, maxpins, pin_clk [0:15], pin_ins [0:15];
    reg     pin_d;
    integer clk2;
    integer n_addi, n_lbu, n_sw, n_beq, n_bne, n_lui, n_jal, n_jalr, n_other;
    reg [8*256-1:0] name;
    reg        tracing, quiet;

    // TXD を読み戻す。立ち下がりから 1.5 ビット後に最初のビット、あとは 1 ビットごと
    reg  [7:0] text [0:255];
    integer    nchar, phase, nb, first_start, nfe;
    reg        rx_busy, txd_d;
    reg  [7:0] sh;
    always @(posedge clk) if (!rst) begin
        clocks = clocks + 1;                     // リセットを解いてからのクロック数
        if ((halt || trap) && endclk < 0) endclk = clocks;   // 止まったクロック
        if (!rx_busy) begin
            if (txd_d && !txd) begin
                rx_busy = 1; nb = 0; phase = DIV + DIV / 2 - 1;
                if (first_start < 0) first_start = clocks;
            end
        end else if (phase != 0) phase = phase - 1;
        else if (nb < 8) begin sh[nb] = txd; nb = nb + 1; phase = DIV - 1; end
        else begin
            if (!txd) nfe = nfe + 1;             // ストップビットが 0 ならフレーミングの誤り
            if (nchar < 256) begin text[nchar] = sh; nchar = nchar + 1; end
            rx_busy = 0;
        end
        txd_d = txd;
    end

    // 命令と読み書きを数える
    wire [6:0] opc = `RET_I & 32'h7F;
    wire [2:0] f3  = (`RET_I >> 12) & 32'h7;
    // 命令は、halt か trap が 1 になった後に終わる 1 つ (止まる合図を書いた SW) までを数える
    reg stopped;
    always @(posedge clk) if (!rst) begin
        clk2 = clk2 + 1;                                     // clocks と同じ数 (別の always なので自前で数える)
        if (pin[0] != pin_d && npins < 16) begin             // 出力ピンの 0 番が変わった
            pin_clk[npins] = clk2; pin_ins[npins] = ninsn; npins = npins + 1;
        end
        pin_d = pin[0];
        if (!halt && !trap && dut.mem_valid && !dut.mem_ready && dut.is_uart && dut.wr && dut.tx_busy) uart_wait = uart_wait + 1;
        if (`RET_V && !stopped) begin
            ninsn = ninsn + 1;
            if (halt || trap) stopped = 1;
            if      (opc == 7'h13 && f3 == 3'd0) n_addi = n_addi + 1;
            else if (opc == 7'h03 && f3 == 3'd4) n_lbu  = n_lbu + 1;
            else if (opc == 7'h23 && f3 == 3'd2) n_sw   = n_sw + 1;
            else if (opc == 7'h63 && f3 == 3'd0) n_beq  = n_beq + 1;
            else if (opc == 7'h63 && f3 == 3'd1) n_bne  = n_bne + 1;
            else if (opc == 7'h37)               n_lui  = n_lui + 1;
            else if (opc == 7'h6F)               n_jal  = n_jal + 1;
            else if (opc == 7'h67 && f3 == 3'd0) n_jalr = n_jalr + 1;
            else                                 n_other = n_other + 1;
            if (tracing) $fdisplay(fret, "%08x %08x %0d %08x", `RET_PC, `RET_I, `RET_RD, `RET_WD);
        end
        if (tracing && dut.mem_valid && dut.mem_ready && !dut.mem_instr) begin
            if (dut.wr) $fdisplay(fbus, "W %08x %b %08x", dut.mem_addr, dut.mem_wstrb, dut.mem_wdata);
            else        $fdisplay(fbus, "R %08x %08x", dut.mem_addr, dut.mem_rdata);
        end
    end

    initial begin
        clocks = 0; ninsn = 0; uart_wait = 0; nchar = 0; nfe = 0; first_start = -1;
        rx_busy = 0; txd_d = 1; tracing = 0; stopped = 0; endclk = -1; npins = 0; pin_d = 0; clk2 = 0;
        if (!$value$plusargs("pins=%d", maxpins)) maxpins = 0;
        n_addi = 0; n_lbu = 0; n_sw = 0; n_beq = 0; n_bne = 0; n_lui = 0; n_jal = 0; n_jalr = 0; n_other = 0;
        quiet = $test$plusargs("quiet");
        if (!$value$plusargs("max=%d", maxclk)) maxclk = 200000;
        if ($value$plusargs("trace=%s", name)) begin
            fret = $fopen({name, ".ret"}, "w");
            fbus = $fopen({name, ".bus"}, "w");
            tracing = 1;
        end
        if ($value$plusargs("vcd=%s", name)) begin
            $dumpfile(name);
            $dumpvars(0, tb_rv);
        end
        repeat (4) @(posedge clk);
        #1 rst = 0;
        while (!halt && !trap && clocks < maxclk && !(maxpins > 0 && npins >= maxpins)) @(posedge clk);
        i = clocks;
        while ((rx_busy || dut.tx_busy) && clocks < i + 20 * DIV) @(posedge clk);   // 最後の字を送り切るまで待つ
        repeat (4) @(posedge clk);
        if (!quiet) begin
            $write("UART: \"");
            for (i = 0; i < nchar; i = i + 1)
                if (text[i] == 8'h0A) $write("\\n"); else $write("%c", text[i]);
            $display("\" (%0d 字、フレーミングの誤り %0d)", nchar, nfe);
            $display("命令 %0d 個: ADDI %0d LBU %0d SW %0d BEQ %0d BNE %0d LUI %0d JAL %0d JALR %0d ほか %0d",
                     ninsn, n_addi, n_lbu, n_sw, n_beq, n_bne, n_lui, n_jal, n_jalr, n_other);
            $display("最初のスタートビット: %0d クロックめ。UART を待ったのは %0d クロック", first_start, uart_wait);
        end
        for (i = 1; i < npins; i = i + 1)
            $display("ピン 0 の %0d 回めの反転: %0d クロックめ。前の反転から %0d クロック、%0d 命令",
                     i + 1, pin_clk[i], pin_clk[i] - pin_clk[i-1], pin_ins[i] - pin_ins[i-1]);
        if (maxpins > 0 && npins >= maxpins) $display("ピン 0 が %0d 回変わったので終えた (%0d クロック)", npins, clocks);
        else if (halt) $display("halt: exit_code = %0d、%0d 命令、%0d クロック (待ちを除くと %0d)、trap = %0d、bad_addr = %0d",
                           exit_code, ninsn, endclk, endclk - uart_wait, trap, bad_addr);
        else if (trap) $display("trap: 実行できない命令で止まった。%0d 命令、%0d クロック、pc = %08x", ninsn, endclk, `RET_PC);
        else $display("打ち切り: %0d クロックで止まらなかった", clocks);
        if (tracing) begin
            $fdisplay(fret, "halt %0d trap %0d exit %0d", halt, trap, exit_code);
            $fclose(fret); $fclose(fbus);
        end
        $finish;
    end
endmodule

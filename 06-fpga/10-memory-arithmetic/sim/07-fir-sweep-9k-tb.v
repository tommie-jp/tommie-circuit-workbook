// tb_fir_sweep_9k.v  07-fir-sweep-tb.v の fir_top を 9K の包み fir_top_9k (rst_n は押すと 0) に替えた物。ほかは同じ
//   入力: 1.65 V を中心に振幅 1 V の正弦 (AD3 の W1 と同じ設定)。MCP3008 の VREF は 3.3 V
//   出力: dac を R-2R が 3.3 V × dac ÷ 256 の電圧にすると見て、27 MHz の毎クロックで
//         入力と同じ周波数の成分 (DFT の 1 点) を取る。AD3 の Network Analyzer が出す量と同じ
//   結果は画面と 07-fir-sweep.csv (横軸 Hz、縦軸 dB) に出す
`timescale 1ns/1ps
module tb_fir_sweep_9k;
    reg        clk = 0;
    reg        rst = 1;
    wire       cs_n, sclk, din;
    reg        dout = 0;
    wire [7:0] dac;

    fir_top_9k u (.clk(clk), .rst_n(~rst), .adc_cs_n(cs_n), .adc_sclk(sclk),
               .adc_din(din), .adc_dout(dout), .dac(dac));

    localparam real FCLK = 27.0e6;
    localparam real PI   = 3.14159265358979;
    localparam real VREF = 3.3;
    localparam real VMID = 1.65;
    localparam real AMP  = 1.0;

    always #18.518518 clk = ~clk;              // 27 MHz

    real    t = 0.0;                           // 今の時刻 (s)。立ち上がりごとに 1/27 MHz 進める
    real    f = 1000.0;                        // 入力の周波数 (Hz)
    always @(posedge clk) t = t + 1.0 / FCLK;

    // ---- MCP3008 の模型 (SPI Mode 0。CS が下がってから CLK の立ち上がりを数える) ----
    //   13 回目の立ち下がりで標本を固める。14 回目の立ち上がりの前は null (0)、
    //   その後の立ち下がりごとに B9, B8, ..., B0 を出す
    integer n = 0;                             // CS が下がってからの立ち上がりの数
    integer code = 0;                          // 固めた 10 ビットの値
    real    vin;
    reg [23:0] cmd = 0;                        // DIN で受けた 24 ビット
    integer    bad_cmd = 0, frames = 0;
    always @(negedge cs_n) n = 0;
    always @(posedge sclk) if (!cs_n) begin
        n = n + 1;
        cmd = {cmd[22:0], din};
    end
    always @(posedge cs_n) if (n > 0) begin    // 1 標本を読み終えたら、送られた命令を確かめる (リセットの間の 1 は数えない)
        frames = frames + 1;
        if (n != 24 || cmd != 24'h01_F0_00) bad_cmd = bad_cmd + 1;
    end
    always @(negedge sclk) begin
        if (!cs_n) begin
            if (n == 13) begin
                vin  = VMID + AMP * $sin(2.0 * PI * f * t);
                code = $rtoi(vin / VREF * 1024.0);
                if (code > 1023) code = 1023;
                if (code < 0)    code = 0;
                dout = 1'b0;                   // null ビット
            end else if (n >= 14 && n <= 23) begin
                dout = code[23 - n];           // 14 回目の後に B9、23 回目の後に B0
            end else begin
                dout = 1'b0;
            end
        end
    end

    // ---- 周波数を変えて、DAC の出力の f の成分を取る ----
    real    re, im, vout, ampl, gain_db;
    integer k, i, ncyc, nclk, fd;
    real    fs_list [0:22];

    initial begin
        fs_list[0]  = 100;   fs_list[1]  = 200;   fs_list[2]  = 500;   fs_list[3]  = 1000;
        fs_list[4]  = 2000;  fs_list[5]  = 3000;  fs_list[6]  = 4000;  fs_list[7]  = 5000;
        fs_list[8]  = 6000;  fs_list[9]  = 7000;  fs_list[10] = 8000;  fs_list[11] = 9000;
        fs_list[12] = 10000; fs_list[13] = 11000; fs_list[14] = 12000; fs_list[15] = 13000;
        fs_list[16] = 14000; fs_list[17] = 15000; fs_list[18] = 16000; fs_list[19] = 17000;
        fs_list[20] = 18000; fs_list[21] = 19000; fs_list[22] = 19500;

        fd = $fopen("07-fir-sweep.csv", "w");
        $fdisplay(fd, "# 07-fir-sweep-tb.v が書いた。MCP3008 の模型 → fir_top → R-2R (理想) の f の成分");
        $fdisplay(fd, "周波数 (Hz),FIR と保持 (dB)");

        repeat (4) @(posedge clk);
        rst = 0;
        for (k = 0; k < 23; k = k + 1) begin
            f = fs_list[k];
            repeat (13500) @(posedge clk);                     // 0.5 ms 待って、前の周波数の名残を流す
            ncyc = $rtoi(f * 0.01) + 1;                        // 10 ms 以上で、周期の整数倍だけ取る
            nclk = $rtoi(ncyc / f * FCLK);
            re = 0.0; im = 0.0;
            for (i = 0; i < nclk; i = i + 1) begin
                @(posedge clk); #1;
                vout = VREF * dac / 256.0;
                re = re + vout * $cos(2.0 * PI * f * t);
                im = im + vout * $sin(2.0 * PI * f * t);
            end
            ampl    = 2.0 * $sqrt(re * re + im * im) / nclk;   // f の成分の振幅 (V)
            gain_db = 20.0 * $log10(ampl / AMP);
            $display("f = %7.0f Hz  出力の振幅 = %6.4f V  利得 = %7.2f dB", f, ampl, gain_db);
            $fdisplay(fd, "%0.0f,%0.2f", f, gain_db);
        end
        $fclose(fd);
        if (bad_cmd == 0) $display("PASS: %0d 標本とも CLK 24 回・命令 0x01 0xF0 0x00 (CH7)", frames);
        else              $display("FAIL: 命令が違う標本 %0d / %0d", bad_cmd, frames);
        $finish;
    end
endmodule

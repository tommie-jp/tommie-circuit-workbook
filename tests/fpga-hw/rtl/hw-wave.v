// 実機テストの波形の治具。PC から受けたパターンを 1 クロック 1 語で再生し、同じクロックで見たい信号を記録して返す。
// 合否はここで決めない。受けた数と CRC と記録だけを送り、PC の hw_wave.py が照合する。
// 字は全部 ASCII。0x00 を流し続けるとボードの USB シリアル (BL616) が黙るので、生のバイトは送らない。
//   PC → FPGA: 'L' と 16 進の語 (上の桁から) と 'E' = パターンを入れる。'G' = リセットして再生し、記録を返す
//   FPGA → PC: 'L' <語の数 4 桁> <受けた 16 進の字の CRC 4 桁> <行の CRC 4 桁> '\n'
//              'D' <何回めか 4 桁> <語の数 4 桁> <記録 2^AW 語> <行の CRC 4 桁> '\n'
// 記録の 1 語は {クロックの番号の下 8 ビット, probe}。語 n は、stim が n 番の語だった (最後の) クロックの終わりの値。
// CRC は CRC-16/CCITT-FALSE (0x1021、初めは 0xFFFF)
module hw_wave #(
    parameter SW     = 8,                // 再生するビット数 (4 の倍数)
    parameter PW     = 16,               // 記録するビット数 (4 の倍数)
    parameter AW     = 10,               // 2^AW クロック
    parameter EVERY  = 1,                // 何クロックに 1 語進めて 1 語記録するか。1 より大きいと、間のクロックは記録に残らない
    parameter CLK_HZ = 27_000_000,
    parameter BAUD   = 115_200
) (
    input               clk,
    input               rxd,
    output              txd,
    output reg          dut_rst,         // 再生の前の 8 クロックだけ 1
    output reg [SW-1:0] stim,            // パターンが尽きたら最後の語のまま
    input      [PW-1:0] probe
);
    localparam DW = 8 + PW;
    localparam [7:0] LAST_NIB_S = SW / 4 - 1, LAST_NIB_D = DW / 4 - 1;

    function [15:0] crc16(input [15:0] crc, input [7:0] c);
        integer i;
        begin
            crc16 = crc ^ {c, 8'h00};
            for (i = 0; i < 8; i = i + 1) crc16 = crc16[15] ? {crc16[14:0], 1'b0} ^ 16'h1021 : {crc16[14:0], 1'b0};
        end
    endfunction
    function [7:0] hex(input [3:0] n);
        hex = (n < 4'd10) ? 8'h30 + n : 8'h57 + n;
    endfunction

    reg [3:0] por;
    initial por = 4'd0;
    wire rst = !por[3];
    always @(posedge clk) if (rst) por <= por + 1'b1;

    wire [7:0] rx;
    wire       rx_valid;
    uart_rx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_rx (
        .clk(clk), .rst(rst), .rxd(rxd), .data(rx), .valid(rx_valid), .frame_err(), .sample());

    localparam [1:0] R_IDLE = 2'd0, R_RST = 2'd1, R_RUN = 2'd2;
    reg [1:0] run;
    reg       sending;

    // ---- パターンを受ける
    reg [SW-1:0] pat [0:(1 << AW) - 1];
    reg [SW-1:0] word;
    reg [7:0]    nib;
    reg [AW:0]   count;                  // 受けた語の数
    reg [15:0]   rx_crc;
    reg          is_loading;
    wire is_digit = (rx >= "0" && rx <= "9");
    wire is_hex   = is_digit || (rx >= "a" && rx <= "f");
    wire [3:0] digit = is_digit ? rx[3:0] : rx[3:0] + 4'd9;
    wire [SW-1:0] next_word = (word << 4) | digit;
    wire do_digit = rx_valid && is_loading && is_hex;
    wire do_write = do_digit && nib == LAST_NIB_S && !count[AW];
    wire do_ack   = rx_valid && is_loading && rx == "E";
    wire do_go    = rx_valid && !is_loading && rx == "G" && run == R_IDLE && !sending && count != 0;
    always @(posedge clk) begin
        if (do_write) pat[count[AW-1:0]] <= next_word;
        if (rst) begin
            is_loading <= 1'b0; nib <= 8'd0; count <= 0; rx_crc <= 16'hFFFF; word <= 0;
        end else if (rx_valid && rx == "L" && run == R_IDLE && !sending) begin
            is_loading <= 1'b1; nib <= 8'd0; count <= 0; rx_crc <= 16'hFFFF;
        end else if (do_ack)
            is_loading <= 1'b0;
        else if (do_digit) begin
            rx_crc <= crc16(rx_crc, rx);
            word   <= next_word;
            nib    <= (nib == LAST_NIB_S) ? 8'd0 : nib + 8'd1;
            if (do_write) count <= count + 1'b1;
        end
    end

    // ---- 再生と記録。stim は 1 クロック先の語を読んでおく
    reg [DW-1:0] rec [0:(1 << AW) - 1];
    reg [AW-1:0] cyc;
    reg [31:0]   sub;                    // 語の中のクロック
    wire         step = (sub == EVERY - 1);
    reg [15:0]   run_no;
    wire [AW:0]   ahead = {1'b0, cyc} + 1'b1;
    wire [AW-1:0] pa    = (run != R_RUN) ? {AW{1'b0}} : (ahead < count) ? ahead[AW-1:0] : count[AW-1:0] - 1'b1;
    wire [7:0]    stamp = cyc;
    wire          run_end = (run == R_RUN) && (&cyc) && step;
    always @(posedge clk) begin
        if (run != R_RUN || step) stim <= pat[pa];
        sub <= (run != R_RUN || step) ? 32'd0 : sub + 32'd1;
        if (run == R_RUN && step) rec[cyc] <= {stamp, probe};
        if (rst) begin
            run <= R_IDLE; cyc <= 0; run_no <= 16'd0; dut_rst <= 1'b1;
        end else case (run)
            R_IDLE: if (do_go) begin run <= R_RST; cyc <= 0; dut_rst <= 1'b1; run_no <= run_no + 16'd1; end
            R_RST:  begin
                cyc <= cyc + 1'b1;
                if (cyc == 7) begin run <= R_RUN; cyc <= 0; dut_rst <= 1'b0; end
            end
            default: begin
                if (step) cyc <= cyc + 1'b1;
                if (run_end) run <= R_IDLE;
            end
        endcase
    end

    // ---- 行を送る
    localparam [2:0] T_LETTER = 3'd0, T_HEAD = 3'd1, T_REC = 3'd2, T_CRC = 3'd3, T_END = 3'd4;
    reg [2:0]    part;
    reg          is_rec, start;
    reg [7:0]    pos, data;
    reg [AW-1:0] ra;
    reg [DW-1:0] rd;
    reg [31:0]   head;
    reg [15:0]   tx_crc;
    wire         tx_busy;
    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_tx (
        .clk(clk), .rst(rst), .data(data), .start(start), .txd(txd), .busy(tx_busy));
    always @(posedge clk) rd <= rec[ra];         // 1 字送る間 (10 ビット) に読み終わる

    reg [7:0] c;
    always @(*)
        case (part)
            T_LETTER: c = is_rec ? "D" : "L";
            T_HEAD:   c = hex(head[31 - 4*pos[2:0] -: 4]);
            T_REC:    c = hex(rd[DW - 1 - 4*pos -: 4]);
            T_CRC:    c = hex(tx_crc[15 - 4*pos[1:0] -: 4]);
            default:  c = 8'h0A;
        endcase

    wire [15:0] count16 = count;
    always @(posedge clk)
        if (rst) begin
            sending <= 1'b0; start <= 1'b0; part <= T_LETTER; pos <= 8'd0; ra <= 0; is_rec <= 1'b0;
            head <= 32'd0; tx_crc <= 16'hFFFF; data <= 8'h0A;
        end else begin
            start <= 1'b0;
            if (!sending) begin
                part <= T_LETTER; pos <= 8'd0; ra <= 0; tx_crc <= 16'hFFFF; is_rec <= run_end;
                head <= run_end ? {run_no, count16} : {count16, rx_crc};
                sending <= do_ack || run_end;
            end else if (!tx_busy && !start) begin
                data  <= c;
                start <= 1'b1;
                pos   <= pos + 8'd1;
                if (part != T_CRC) tx_crc <= crc16(tx_crc, c);
                case (part)
                    T_LETTER: begin part <= T_HEAD; pos <= 8'd0; end
                    T_HEAD:   if (pos == 8'd7) begin part <= is_rec ? T_REC : T_CRC; pos <= 8'd0; end
                    T_REC:    if (pos == LAST_NIB_D) begin
                        pos <= 8'd0; ra <= ra + 1'b1;
                        if (&ra) part <= T_CRC;
                    end
                    T_CRC:    if (pos == 8'd3) part <= T_END;
                    default:  sending <= 1'b0;
                endcase
            end
        end
endmodule

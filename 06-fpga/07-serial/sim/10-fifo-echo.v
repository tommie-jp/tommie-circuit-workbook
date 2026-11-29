// 8 ビット幅 × DEPTH 語の FIFO (10-3 の fifo4x4 を幅と深さで広げた物)。dout は先頭の語を常に見せる
module fifo8 #(
    parameter AW = 4                  // 番地のビット数。DEPTH = 2^AW 語
) (
    input            clk,
    input            rst,
    input            push,            // 1 のとき、立ち上がりで din を入れる (full なら無視)
    input      [7:0] din,
    input            pop,             // 1 のとき、立ち上がりで先頭を捨てる (empty なら無視)
    output     [7:0] dout,
    output           full,
    output           empty,
    output   [AW:0]  count            // 入っている語の数 (0〜DEPTH)
);
    reg [7:0]  mem [0:(1 << AW) - 1];
    reg [AW:0] wptr, rptr;            // 下位 AW ビットが番地、最上位は「何周したか」

    assign empty = (wptr == rptr);
    assign full  = (wptr[AW-1:0] == rptr[AW-1:0]) && (wptr[AW] != rptr[AW]);
    assign count = wptr - rptr;
    assign dout  = mem[rptr[AW-1:0]];

    always @(posedge clk)
        if (rst) begin
            wptr <= {(AW + 1){1'b0}};
            rptr <= {(AW + 1){1'b0}};
        end else begin
            if (push && !full) begin
                mem[wptr[AW-1:0]] <= din;
                wptr <= wptr + 1'b1;
            end
            if (pop && !empty) rptr <= rptr + 1'b1;
        end
endmodule

// エコーバックの受信と送信の間に FIFO を挟む。Pico 2 に載せる最上位 (ピンは 7-7 と同じ)
module echo_fifo_top #(
    parameter CLK_HZ = 76_923,
    parameter BAUD   = 4800,
    parameter AW     = 4              // FIFO は 16 字
) (
    input        clk,
    input        rst,
    input        rxd,                 // GP14
    output       txd,                 // GP15
    output       smp,                 // GP16 受信が線を読んだ直後だけ 1 (7-2 の sample)
    output       err,                 // GP25 FIFO があふれたかフレームエラーがあれば 1 のまま
    output [AW:0] level               // FIFO に入っている字の数 (シミュレーションで見るだけ。ピンに出さない)
);
    wire [7:0] rdata, fdata;
    wire       valid, frame_err, full, empty, tx_busy;
    reg        tx_start, err_r;
    reg  [7:0] tx_data;

    uart_rx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_rx (
        .clk(clk), .rst(rst), .rxd(rxd),
        .data(rdata), .valid(valid), .frame_err(frame_err), .sample(smp));

    // 送信が空いていて FIFO に字があれば、先頭を tx_data に写し、同じクロックで FIFO から捨てる
    wire take = !empty && !tx_busy && !tx_start;

    fifo8 #(.AW(AW)) u_fifo (
        .clk(clk), .rst(rst), .push(valid), .din(rdata), .pop(take),
        .dout(fdata), .full(full), .empty(empty), .count(level));

    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_tx (
        .clk(clk), .rst(rst), .data(tx_data), .start(tx_start), .txd(txd), .busy(tx_busy));

    always @(posedge clk)
        if (rst) begin
            tx_start <= 1'b0;
            tx_data  <= 8'h00;
            err_r    <= 1'b0;
        end else begin
            tx_start <= take;
            if (take) tx_data <= fdata;                         // 捨てる前の先頭を写す
            if ((valid && full) || frame_err) err_r <= 1'b1;   // 満杯で受けた字は捨てる
        end

    assign err = err_r;
endmodule

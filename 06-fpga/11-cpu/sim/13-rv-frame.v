// rv_frame.v  RV32I の CPU を差す枠 (11-13)。番地で RAM・出力ピン・UART の送信・止まる合図に分ける
//   0x0000_0000〜  RAM (MEM_WORDS 語。プログラムもデータもスタックもここ)
//   0xFFFF_FFF4    出力ピン 8 本。1 を書いたビットが反転する (11-16 から使う)
//   0xFFFF_FFF8    UART の送信。書いた下 8 ビットを 1 字送る。前の字を送っている間は ready を返さず、CPU を待たせる
//   0xFFFF_FFFC    止まる合図。書くと halt = 1、書いた下 8 ビットが exit_code
// CPU は rv_cpu という名前のモジュール。どのファイルの rv_cpu を一緒に読ませるかで CPU が替わる
// バスの約束: CPU が mem_valid を 1 にして待つ。枠が mem_ready を 1 クロックだけ 1 にしたら、その読み書きは終わり
module rv_frame #(
    parameter integer MEM_WORDS = 1024,          // 4 KB
    /* verilator lint_off UNUSEDPARAM */         // RV_RAM_INIT のときは HEX を使わない
    parameter         HEX       = "hello.hex",   // RAM の初めの中身 (1 行に 1 語、16 進 8 桁)
    /* verilator lint_on UNUSEDPARAM */
    parameter integer CLK_HZ    = 27_000_000,
    parameter integer BAUD      = 115_200
) (
    input  wire       clk,
    input  wire       rst,        // 同期リセット (1 でリセット)
    output wire       txd,
    output reg  [7:0] pin,
    output reg        halt,
    output reg  [7:0] exit_code,
    output wire       trap,       // CPU が実行できない命令に当たって止まった
    output reg        bad_addr    // 何も無い番地を読み書きした
);
    localparam integer AW = $clog2(MEM_WORDS);

    /* verilator lint_off UNUSEDSIGNAL */        // mem_instr と番地の下 2 ビットは、枠では使わない
    wire        mem_valid, mem_instr;
    wire [31:0] mem_addr;
    /* verilator lint_on UNUSEDSIGNAL */
    reg         mem_ready;
    wire [31:0] mem_wdata;
    wire [3:0]  mem_wstrb;
    wire [31:0] mem_rdata;

    rv_cpu cpu (.clk(clk), .resetn(!rst), .mem_valid(mem_valid), .mem_instr(mem_instr),
                .mem_ready(mem_ready), .mem_addr(mem_addr), .mem_wdata(mem_wdata),
                .mem_wstrb(mem_wstrb), .mem_rdata(mem_rdata), .trap(trap));

    // 番地を分ける
    wire is_ram  = (mem_addr[31:AW+2] == {(30-AW){1'b0}});
    wire is_io   = (mem_addr[31:4] == 28'hFFFF_FFF);
    wire is_pin  = is_io && (mem_addr[3:2] == 2'b01);
    wire is_uart = is_io && (mem_addr[3:2] == 2'b10);
    wire is_halt = is_io && (mem_addr[3:2] == 2'b11);
    wire req     = mem_valid && !mem_ready;      // 新しい読み書きが来ている
    wire wr      = (mem_wstrb != 4'b0000);

    // RAM: 番地を入れた次のクロックに読んだ値が出る (FPGA のブロック RAM と同じ形)。書きはバイトごと
    reg [31:0] ram [0:MEM_WORDS-1];
    reg [31:0] ram_q;
    wire [AW-1:0] widx = mem_addr[AW+1:2];
`ifdef RV_RAM_INIT
    // ファイルの無い所 (Pico 2 の Soft-FPGA) では、中身を initial の代入の並びで持つ (5-26。11-16 で使う)
    initial begin
`include "ram_init.vh"
    end
`else
`ifndef SYNTHESIS
    reg [8*256-1:0] fname;
`endif
    initial begin
`ifndef SYNTHESIS
        if ($value$plusargs("hex=%s", fname)) $readmemh(fname, ram);
        else
`endif
        $readmemh(HEX, ram);
    end
`endif
    always @(posedge clk)
        if (req && is_ram) begin
            ram_q <= ram[widx];
            if (mem_wstrb[0]) ram[widx][7:0]   <= mem_wdata[7:0];
            if (mem_wstrb[1]) ram[widx][15:8]  <= mem_wdata[15:8];
            if (mem_wstrb[2]) ram[widx][23:16] <= mem_wdata[23:16];
            if (mem_wstrb[3]) ram[widx][31:24] <= mem_wdata[31:24];
        end

    // UART の送信 (7-1 の uart_tx)
    reg        tx_start;
    reg  [7:0] tx_data;
    wire       tx_busy;
    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_tx (
        .clk(clk), .rst(rst), .data(tx_data), .start(tx_start), .txd(txd), .busy(tx_busy));

    // ready を返す。RAM と止まる合図と出力ピンは次のクロック、UART の書きは送信が空くまで待たせる
    reg sel_ram;
    always @(posedge clk) begin
        mem_ready <= 1'b0;
        tx_start  <= 1'b0;
        if (rst) begin
            pin <= 8'd0; halt <= 1'b0; exit_code <= 8'd0; bad_addr <= 1'b0;
            sel_ram <= 1'b0; tx_data <= 8'd0;
        end else if (req) begin
            sel_ram <= is_ram;
            if (is_uart && wr) begin
                if (!tx_busy) begin
                    tx_data   <= mem_wdata[7:0];
                    tx_start  <= 1'b1;
                    mem_ready <= 1'b1;
                end
            end else begin
                mem_ready <= 1'b1;
                if (is_pin  && wr) pin <= pin ^ mem_wdata[7:0];
                if (is_halt && wr) begin halt <= 1'b1; exit_code <= mem_wdata[7:0]; end
                if (!is_ram && !is_io) bad_addr <= 1'b1;
            end
        end
    end

    // 読んだ値: RAM はそのまま。I/O は UART の番地だけ「送っている間 1」、ほかは 0
    reg [31:0] io_q;
    always @(posedge clk)
        if (req) io_q <= is_uart ? {31'd0, tx_busy} : (is_pin ? {24'd0, pin} : 32'd0);
    assign mem_rdata = sel_ram ? ram_q : io_q;
endmodule

// top.v  11-13 の枠 (rv_frame) と PicoRV32 を Tang Nano 9K に載せる最上位 (11-17)。27 MHz でそのまま回す
// リセットは電源を入れた直後の 15 クロックと、ボードの S1 (押すと 0) を押している間
module top (
    input  wire clk,        // 52 番ピン。ボードの 27 MHz
    input  wire rst_n,      // 4 番ピン。ボードの S1
    output wire uart_tx,    // USB シリアルの RXD へ (115 200 bps)
    output wire pin0,       // 出力ピンの 0 番。blink が 3004 命令ごとに反転する
    output wire dbg_trap    // CPU が実行できない命令で止まったら 1
);
    reg [3:0] por;
    initial por = 4'd0;
    always @(posedge clk)
        if (por != 4'hf) por <= por + 4'd1;

    reg [1:0] rst_sync;                    // ボタンは 2 段で受ける (9-2)
    reg       rst;                         // リセットはフリップフロップから出す (11-12)
    initial rst = 1'b1;
    always @(posedge clk) begin
        rst_sync <= {rst_sync[0], rst_n};
        rst      <= (por != 4'hf) || !rst_sync[1];
    end

    wire [7:0] pin;
    /* verilator lint_off PINCONNECTEMPTY */
    rv_frame #(.MEM_WORDS(1024), .HEX("blink.hex"), .CLK_HZ(27_000_000), .BAUD(115_200)) u (
        .clk(clk), .rst(rst), .txd(uart_tx), .pin(pin), .halt(), .exit_code(),
        .trap(dbg_trap), .bad_addr());
    /* verilator lint_on PINCONNECTEMPTY */
    assign pin0 = pin[0];

    /* verilator lint_off UNUSEDSIGNAL */
    wire [6:0] unused = pin[7:1];
    /* verilator lint_on UNUSEDSIGNAL */
endmodule

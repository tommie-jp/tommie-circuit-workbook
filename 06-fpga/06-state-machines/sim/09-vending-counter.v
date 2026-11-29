// soft-fpga の 01-counter に差し替える用。ポートは元の counter と同じ (clk, rst, count[7:0])。
// 32 クロックで一回りする決まった投入の列を自動販売機に入れ、出力を count に並べる
module counter (
    input        clk,
    input        rst,
    output [7:0] count
);
    reg  [4:0] phase;
    reg        c10, c50, c100, cancel;

    always @(posedge clk)
        if (rst) phase <= 5'd0;
        else     phase <= phase + 5'd1;

    // 100 + 10 + 50 = 160 円 (おつり 10 円)、100 + 100 = 200 円 (おつり 50 円)、50 円を入れて返却
    always @(*) begin
        {c10, c50, c100, cancel} = 4'b0000;
        case (phase)
            5'd2, 5'd12, 5'd14: c100   = 1'b1;
            5'd4:               c10    = 1'b1;
            5'd6, 5'd22:        c50    = 1'b1;
            5'd24:              cancel = 1'b1;
            default: ;
        endcase
    end

    wire       accept, vend, out50, out10;
    wire [4:0] amount;
    wire [1:0] state;
    wire       unused = &{1'b0, accept, state};   // 画面に出さない出力 (lint に使わないと伝える)

    vending u_vm (.clk(clk), .rst(rst), .c10(c10), .c50(c50), .c100(c100), .cancel(cancel),
                  .accept(accept), .vend(vend), .out50(out50), .out10(out10),
                  .amount(amount), .state(state));

    // b0 = 商品, b1 = 50 円, b2 = 10 円, b7:b3 = 金額 (10 円単位)
    assign count = {amount, out10, out50, vend};
endmodule

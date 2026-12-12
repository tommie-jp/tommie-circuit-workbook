// 8-27 のおまけの試験: serialboot の形。DIV2/2 クロックで 1 ビット。FRAME 字受けるごとに、その合計の下 8 ビットを 1 字返す
// 線が 50 ms 休んだら数え直す (字が落ちても次の区切りでそろう)
module top #(parameter DIV2 = 54, parameter FRAME = 251) (input clk, input btn, input rxd, output reg txd, output err_n);
    reg [7:0] por = 0; always @(posedge clk) if (!por[7]) por <= por + 1;
    wire rst = !por[7] | btn;
    reg [1:0] rs; wire r = rs[1];
    reg [16:0] rc; reg [3:0] rb; reg [7:0] rsh; reg rbusy;
    reg [8:0] n; reg [7:0] sum; reg [20:0] idle; reg ack; reg [7:0] ackv; reg ferr;
    always @(posedge clk) if (rst) begin rs <= 2'b11; rbusy <= 0; rc <= 0; rb <= 0; n <= 0; sum <= 0; idle <= 0; ack <= 0; ackv <= 0; ferr <= 0; end else begin
        rs <= {rs[0], rxd}; ack <= 0;
        if (rbusy || !r) idle <= 0;
        else if (idle == 1_350_000) begin n <= 0; sum <= 0; end
        else idle <= idle + 1;
        if (!rbusy) begin if (!r) begin rbusy <= 1; rc <= DIV2/2; rb <= 0; end end
        else if (rc >= 2) rc <= rc - 2;
        else begin
            rc <= rc + DIV2 - 2;
            if (rb == 0) begin if (r) rbusy <= 0; end
            else if (rb <= 8) rsh <= {r, rsh[7:1]};
            else begin
                rbusy <= 0;
                if (!r) ferr <= 1;
                else if (n == FRAME - 1) begin ack <= 1; ackv <= sum + rsh; n <= 0; sum <= 0; end
                else begin n <= n + 1; sum <= sum + rsh; end
            end
            rb <= rb + 1;
        end
    end
    reg [16:0] tc; reg [3:0] tb; reg [9:0] tsh; reg tbusy;
    always @(posedge clk) if (rst) begin txd <= 1; tbusy <= 0; tc <= 0; tb <= 0; tsh <= 10'h3ff; end else begin
        if (!tbusy) begin if (ack) begin tsh <= {1'b1, ackv, 1'b0}; tbusy <= 1; tb <= 0; tc <= 0; end end
        else if (tc >= 2) tc <= tc - 2;
        else begin txd <= tsh[0]; tsh <= {1'b1, tsh[9:1]}; tc <= tc + DIV2 - 2; if (tb == 10) tbusy <= 0; tb <= tb + 1; end
    end
    assign err_n = ~ferr;
endmodule

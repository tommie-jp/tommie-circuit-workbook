// hc595_model.v  74HC595 のモデル (SER・SRCLK・RCLK・QH'・QA〜QH だけ)。合成しない
// 窓と遅れは SN74HC595 のデータシートの VCC = 2 V の欄 (−40〜85 °C) の値。3.3 V の値は載っていないので、遅いほうの 2 V で見積もる
`timescale 1ns/1ps
module hc595_model #(
    parameter real TSU = 125.0,   // SER before SRCLK↑ (ns)
    parameter real TPD = 200.0    // SRCLK → QH' (ns)
) (
    input  wire       ser,
    input  wire       srclk,
    input  wire       rclk,
    output reg        qh_n,       // QH'
    output reg  [7:0] q           // q[7] = QH (最初に送ったビット)、q[0] = QA (最後に送ったビット)
);
    reg  [7:0] sr;
    real t_ser = -1000.0;
    integer n_viol = 0;

    initial begin
        sr = 0; q = 0; qh_n = 0;
    end

    always @(ser) t_ser = $realtime;

    always @(posedge srclk) begin
        if ($realtime - t_ser < TSU) begin
            n_viol = n_viol + 1;
            sr = {sr[6:0], 1'bx};                     // 窓を破った: 何を取り込んだか分からない
        end else begin
            sr = {sr[6:0], ser};
        end
        #(TPD) qh_n = sr[7];
    end

    always @(posedge rclk) q = sr;
endmodule

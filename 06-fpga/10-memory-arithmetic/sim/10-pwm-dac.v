// pwmdac.v  PWM の DAC。10-9 の dsdac と同じピン・同じ 3 MHz の刻み・同じ 1 kHz の正弦で、
//   ΔΣ の代わりに PWM を出す。BITS ビットの PWM の 1 周期は 2^BITS 刻み (8 ビットで 11.72 kHz、6 ビットで 46.88 kHz)
module pwmdac #(
    parameter        BITS = 8,          // PWM の分解能 (1〜8)
    parameter [23:0] FTW  = 24'd5592    // 999.93 Hz (10-9 と同じ)
) (
    input      clk,                     // 52 番ピン。27 MHz
    input      rst_n,                   // 4 番ピン
    output reg out_rc,                  // IO69。RC へ
    output reg out_la,                  // IO68。同じビットを Logic へ
    output     sync                     // IO57
);
    reg [3:0]      div;
    wire           ce = (div == 4'd0);  // 3 MHz の刻み
    reg [23:0]     phase;
    reg [7:0]      sine [0:255];
    reg [BITS-1:0] cnt;                 // PWM の周期を数える
    reg [BITS-1:0] duty;                // この周期の 1 の刻みの数

    initial $readmemh("sine256.hex", sine);

    always @(posedge clk)
        if (!rst_n) begin
            div <= 4'd0; phase <= 24'd0; cnt <= {BITS{1'b0}}; duty <= {BITS{1'b0}};
            out_rc <= 1'b0; out_la <= 1'b0;
        end else begin
            div <= (div == 4'd8) ? 4'd0 : div + 4'd1;
            if (ce) begin
                phase <= phase + FTW;
                cnt   <= cnt + 1'b1;
                if (cnt == {BITS{1'b1}})                        // 周期の終わりで、次の周期の幅を決める
                    duty <= sine[phase[23:16]][7 -: BITS];      // 表の値の上 BITS ビット
                out_rc <= (cnt < duty);                         // 周期の頭から duty 刻みだけ 1
                out_la <= (cnt < duty);
            end
        end

    assign sync = ~phase[23];
endmodule

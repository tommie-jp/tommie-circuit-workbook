// dsdac.v  1 ビットの ΔΣ (デルタシグマ) DAC。27 MHz を 9 で割った 3 MHz ごとに 1 ビットを出す
//   入力は DDS (10-8) の 256 語の正弦の表 (1 kHz)。出力 out_rc を RC で均すと、表の値 ÷ 256 × 3.3 V の電圧になる
module dsdac #(
    parameter [23:0] FTW = 24'd5592     // 3 MHz で 2^24 を 1 周: 5592 × 3 MHz ÷ 2^24 = 999.93 Hz
) (
    input      clk,                     // 52 番ピン。27 MHz
    input      rst_n,                   // 4 番ピン。押しボタン (押すと 0)
    output reg out_rc,                  // IO69。ΔΣ の 1 ビット。RC へ
    output reg out_la,                  // IO68。同じビットを Logic へ
    output     sync                     // IO57。正弦の位相の前半だけ 1
);
    reg [3:0]  div;                     // 0〜8 を数え、0 のクロックで 1 歩進める (3 MHz のクロックイネーブル。2-5)
    wire       ce = (div == 4'd0);
    reg [23:0] phase;
    reg [7:0]  sine [0:255];
    reg [7:0]  x;                       // いまの入力 (0〜255)
    reg [7:0]  acc;                     // ΔΣ の積分器 (足し残し)
    wire [8:0] sum = {1'b0, acc} + {1'b0, x};

    initial $readmemh("sine256.hex", sine);

    // 書き込んだ直後の値。リセット (S1) を押さなくてもここから始まる (2-18)
    initial begin
        div = 4'd0; phase = 24'd0; x = 8'd128; acc = 8'd0;
        out_rc = 1'b0; out_la = 1'b0;
    end

    always @(posedge clk)
        if (!rst_n) begin
            div <= 4'd0; phase <= 24'd0; x <= 8'd128; acc <= 8'd0;
            out_rc <= 1'b0; out_la <= 1'b0;
        end else begin
            div <= (div == 4'd8) ? 4'd0 : div + 4'd1;
            if (ce) begin
                phase  <= phase + FTW;
                x      <= sine[phase[23:16]];   // 上位 8 ビットで表を引く
                acc    <= sum[7:0];             // 256 を超えた分を出し、残りを持ち越す
                out_rc <= sum[8];               // 超えたら 1
                out_la <= sum[8];
            end
        end

    assign sync = ~phase[23];
endmodule

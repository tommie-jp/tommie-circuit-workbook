// 8-13 の分周の回路に、12-6 のロジックアナライザ (la) を足す。la の 8 本の入力は、ピンではなく FPGA の中の信号につなぐ
module top_ila (
    input        clk,        // 52 番ピン。ボードの 27 MHz
    input        rst_n,      // 4 番ピン。ボードの押しボタン (押すと 0)
    output       out_3m,     // 38 番ピン。27 MHz ÷ 9   (8-13 と同じ)
    output       out_1m,     // 37 番ピン。27 MHz ÷ 27
    output       out_100k,   // 36 番ピン。27 MHz ÷ 270
    input        rxd,        // 18 番ピン。PC → FPGA (ボードの USB シリアル)
    output       txd,        // 17 番ピン。FPGA → PC
    output [1:0] led_n       // 10・11 番ピン。トリガ待ちと送信中 (0 で点く)
);
    // ---- 見られる側の回路 (8-13 のまま)
    wire rst = ~rst_n;
    clkdiv #(.N(9))   d3m   (.clk(clk), .rst(rst), .out(out_3m));
    clkdiv #(.N(27))  d1m   (.clk(clk), .rst(rst), .out(out_1m));
    clkdiv #(.N(270)) d100k (.clk(clk), .rst(rst), .out(out_100k));

    // ---- la のリセット: 電源を入れた直後の 15 クロック (12-6 と同じ)
    reg [3:0] por;
    initial por = 4'd0;
    always @(posedge clk)
        if (por != 4'hf) por <= por + 4'd1;
    wire la_rst = (por != 4'hf);

    // ---- ピンに出ていない信号を 2 つ作って見る
    reg       out_3m_d;
    reg [3:0] tick;          // 1 クロックに 1 つ進む。読んだ値の間隔がクロック何個かを数える物差し
    always @(posedge clk)
        if (la_rst) begin
            out_3m_d <= 1'b0;
            tick     <= 4'd0;
        end else begin
            out_3m_d <= out_3m;
            tick     <= tick + 4'd1;
        end
    wire p3 = out_3m & ~out_3m_d;     // out_3m の立ち上がりのあと 1 クロックだけ 1 (幅 37 ns)

    // ---- ロジックアナライザ (12-6 の la をそのまま使う)
    wire [7:0] probe = {tick, p3, out_100k, out_1m, out_3m};   // ch7..ch0
    wire waiting, sending;
    la u_la (.clk(clk), .rst(la_rst), .din(probe), .rxd(rxd), .txd(txd),
             .waiting(waiting), .sending(sending));

    assign led_n = ~{sending, waiting};
endmodule

// 74HC595 を真似る SPI のスレーブ (モード 0、MSB 先)。Pico 2 に載せる最上位。
// SCK・MOSI・CS はクロックと関係なく変わるので、3 本とも 2 段の FF で受けてから端を見る。
//   SCK の立ち上がり : シフトレジスタ sh を 1 段送り、いちばん下へ MOSI を入れる (74HC595 の SRCLK)
//   CS  の立ち上がり : sh を出力 q (QA〜QH) へ写す (74HC595 の RCLK)
//   MISO            : sh の最上段 (74HC595 の QH')
// 74HC595 と同じく、CS が 1 の間も SCK が来ればシフトする
module spi_slave595 (
    input        clk,
    input        rst,
    input        sck,        // GP3
    input        mosi,       // GP5
    input        cs_n,       // GP4
    output       miso,       // GP2  QH'
    output [7:0] q           // GP6〜GP9 に QA〜QD (q[0]〜q[3])
);
    reg [2:0] s1, s2;        // 2 段の同期 {cs_n, mosi, sck}
    reg       sck_d, cs_d;   // 1 クロック前の値 (端を見るため)
    reg [7:0] sh;
    reg [7:0] q_r;

    wire sck_s  = s2[0];
    wire mosi_s = s2[1];
    wire cs_s   = s2[2];

    assign miso = sh[7];
    assign q    = q_r;

    always @(posedge clk)
        if (rst) begin
            s1    <= 3'b100;
            s2    <= 3'b100;
            sck_d <= 1'b0;
            cs_d  <= 1'b1;
            sh    <= 8'h00;
            q_r   <= 8'h00;
        end else begin
            s1    <= {cs_n, mosi, sck};
            s2    <= s1;
            sck_d <= sck_s;
            cs_d  <= cs_s;
            if (sck_s && !sck_d) sh  <= {sh[6:0], mosi_s};   // SCK の立ち上がり
            if (cs_s && !cs_d)   q_r <= sh;                  // CS の立ち上がり
        end
endmodule

// 2 つめのクロック (rclk) の側の再生と記録。hw_wave (clk の側) は変えずに横に足す。
// hw_wave の再生 (PC からの 'G') を、奇数回めと偶数回めで使い分ける。
//   奇数回め: 試験をしない。前の回に rclk の側で貯めた記録を readout に 1 クロック 1 語で出し (hw_wave が記録して PC へ送る)、
//             同時に、rclk の側のパターン rpat_in を控える (だから 1 回めは控えるだけ)
//   偶数回め: 試験。active が 1 の間、clk の側は hw_wave の stim、rclk の側は rstim で回路を動かす
// 記録のメモリは、貯め終わって止まってから clk で読む。動いている間に 2 つのクロックをまたぐのは、
// active (1 ビット) と、グレイコードにした相手のクロックの番号だけ。
// readout の行 n は、rclk の側の記録の n-1 番 {番号の下 8 ビット, clk の番号 (グレイ 12 ビット), rprobe}
module hw_rclk_side #(
    parameter RS = 1,                    // rclk の側で再生するビット数
    parameter RP = 10                    // rclk の側で記録するビット数
) (
    input                clk,
    input                dut_rst,        // hw_wave の dut_rst
    input      [RS-1:0]  rpat_in,        // hw_wave の stim の一部
    output               is_test,        // 偶数回めなら 1
    output               active,         // 試験の行だけ 1。clk の側の入力はこれで止める
    output reg [10:0]    rnow,           // clk から見た rclk の番号 (グレイ、2 段で受けた物)
    output reg [RP+19:0] readout,
    input                rclk,
    output reg [RS-1:0]  rstim,
    output               running,        // 記録の 1024 クロックだけ 1。rclk の側の入力はこれで止める
    input      [RP-1:0]  rprobe
);
    reg [RS-1:0]  rpat [0:1023];
    reg [RP+19:0] rrec [0:1023];

    reg [10:0] rcyc, rgray;              // rclk の番号と、そのグレイ (rclk の側で動く)

    // ---- clk の側
    reg [4:0]  por;                      // 書き込んだ直後は dut_rst がまだ決まっていない
    reg        prev, test_r, act_r;
    reg [10:0] row, rg1;
    reg [11:0] wcyc, wgray;              // 行 n では wcyc = n。記録が終わっても 4095 まで数える
    initial begin
        por = 0; prev = 1'b1; test_r = 1'b0; act_r = 1'b0; row = 0; rg1 = 0; rnow = 0; wcyc = 0; wgray = 0;
    end
    assign is_test = test_r;
    assign active  = test_r && !dut_rst;
    wire [11:0] wcyc_next = !active ? 12'd0 : (&wcyc) ? wcyc : wcyc + 12'd1;
    always @(posedge clk) begin
        if (!por[4]) por <= por + 5'd1;
        prev <= !por[4] || dut_rst;
        if (por[4] && dut_rst && !prev) test_r <= !test_r;
        row <= dut_rst ? 11'd0 : row[10] ? row : row + 11'd1;
        if (!test_r && !dut_rst && !row[10]) rpat[row[9:0]] <= rpat_in;
        readout <= rrec[row[9:0]];
        act_r <= active;
        wcyc  <= wcyc_next;
        wgray <= wcyc_next ^ (wcyc_next >> 1);
        {rnow, rg1} <= {rg1, rgray};
    end

    // ---- rclk の側
    reg [1:0]  go;
    reg [11:0] wg1, wg2;
    initial begin go = 0; rcyc = 0; rgray = 0; wg1 = 0; wg2 = 0; rstim = 0; end
    assign running = go[1] && !rcyc[10];
    wire [10:0] rcyc_next = !go[1] ? 11'd0 : rcyc[10] ? rcyc : rcyc + 11'd1;
    always @(posedge rclk) begin
        go    <= {go[0], act_r};
        rcyc  <= rcyc_next;
        rgray <= rcyc_next ^ (rcyc_next >> 1);
        {wg2, wg1} <= {wg1, wgray};
        rstim <= rpat[rcyc_next[9:0]];
        if (running) rrec[rcyc[9:0]] <= {rcyc[7:0], wg2, rprobe};
    end
endmodule

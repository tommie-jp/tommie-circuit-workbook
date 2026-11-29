`timescale 1ns/1ps
// async_fifo.v  書くクロック (wclk) と読むクロック (rclk) が別の FIFO。深さ 8、幅 8 ビット
// 書く位置と読む位置をグレイコードにして、相手のクロックで 2 段で受ける。
module async_fifo #(
    parameter DW = 8,                  // データの幅
    parameter AW = 3                   // 番地の幅 (深さ 2^AW = 8)
) (
    input  wire          wclk,
    input  wire          winc,         // 1 で書く (満杯なら無視)
    input  wire [DW-1:0] wdata,
    output wire          wfull,
    input  wire          rclk,
    input  wire          rinc,         // 1 で読み進める (空なら無視)
    output wire [DW-1:0] rdata,
    output wire          rempty
);
    reg [DW-1:0] mem [0:(1 << AW) - 1];

    // 位置は番地より 1 ビット広い (一周したかどうかを最上位で見分ける)
    reg [AW:0] wbin, wgray, rbin, rgray;
    reg [AW:0] wq1_rgray, wq2_rgray;   // 読む位置を、書く側で 2 段で受ける
    reg [AW:0] rq1_wgray, rq2_wgray;   // 書く位置を、読む側で 2 段で受ける

    initial begin
        wbin = 0; wgray = 0; rbin = 0; rgray = 0;
        wq1_rgray = 0; wq2_rgray = 0; rq1_wgray = 0; rq2_wgray = 0;
    end

    // 書く側
    wire [AW:0] wbin_next  = wbin + {{AW{1'b0}}, winc & ~wfull};
    wire [AW:0] wgray_next = (wbin_next >> 1) ^ wbin_next;          // 2 進 → グレイ
    always @(posedge wclk) begin
        if (winc && !wfull) mem[wbin[AW-1:0]] <= wdata;
        wbin  <= wbin_next;
        wgray <= wgray_next;
        {wq2_rgray, wq1_rgray} <= {wq1_rgray, rgray};               // またぐのはグレイの位置だけ
    end
    // 満杯: 書く位置が、読む位置のちょうど一周先 (グレイでは上の 2 ビットが逆、残りが同じ)
    assign wfull = (wgray == {~wq2_rgray[AW:AW-1], wq2_rgray[AW-2:0]});

    // 読む側
    wire [AW:0] rbin_next  = rbin + {{AW{1'b0}}, rinc & ~rempty};
    wire [AW:0] rgray_next = (rbin_next >> 1) ^ rbin_next;
    always @(posedge rclk) begin
        rbin  <= rbin_next;
        rgray <= rgray_next;
        {rq2_wgray, rq1_wgray} <= {rq1_wgray, wgray};
    end
    // 空: 読む位置が書く位置に追いついた
    assign rempty = (rgray == rq2_wgray);
    assign rdata  = mem[rbin[AW-1:0]];
endmodule

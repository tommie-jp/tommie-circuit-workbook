// 実機テストの JTAG の窓口。題の UART には触らない。
//   IR 0x43 (ER2): {番地, 書く値} の 40 ビットを送る。番地の一番上のビットが 1 なら書く。
//                  読むだけなら 8 ビットの番地だけでよい (後から入ったビットが上に来るので、番地の所に収まる)
//   IR 0x42 (ER1): {番地, 値} の 40 ビットを読む。番地が付くので、前の値を読み違えない。書いたときは、書いた後の値
`ifdef YOSYS
(* blackbox *) module GW_JTAG (
    input  tck_pad_i, tms_pad_i, tdi_pad_i, tdo_er1_i, tdo_er2_i,
    output tdo_pad_o, tck_o, tdi_o, test_logic_reset_o, run_test_idle_er1_o, run_test_idle_er2_o,
           shift_dr_capture_dr_o, pause_dr_o, update_dr_o, enable_er1_o, enable_er2_o);
endmodule
`endif

// 番地つきの読み書き。rdata は番地 addr の値を組み合わせ回路で返す
module hw_jtag_bus (
    input             clk,
    output     [6:0]  addr,
    output            we,                       // 1 クロックだけ 1
    output     [31:0] wdata,
    input      [31:0] rdata
);
    wire tck_raw, tck, tdi_o, sc_o, upd_o, en1_o, en2_o, tdo1;
    // JTAG のピンは専用なので、つながずに置く (つなぐと入出力バッファが付いて配置できない)
    (* keep *) GW_JTAG u_jtag (
        .tck_pad_i(), .tms_pad_i(), .tdi_pad_i(), .tdo_pad_o(),
        .tck_o(tck_raw), .tdi_o(tdi_o), .shift_dr_capture_dr_o(sc_o), .update_dr_o(upd_o),
        .enable_er1_o(en1_o), .enable_er2_o(en2_o), .tdo_er1_i(tdo1), .tdo_er2_i(1'b0));

    // tck は BUFG に載せ、入力は立ち下がりで受ける。どちらかを欠くと、配置によってビットが化けた
    // (nextpnr の報告では合格。2026-12-16 に実機で確認)
    BUFG u_bufg (.I(tck_raw), .O(tck));
    reg tdi, sc, upd, en1, en2, scd;
    initial {tdi, sc, upd, en1, en2, scd} = 6'd0;
    always @(negedge tck) {tdi, sc, upd, en1, en2} <= {tdi_o, sc_o, upd_o, en1_o, en2_o};

    reg [39:0] ask_sr, ask_q;                   // {番地, 書く値}
    reg        ask;                             // 番地が来るたびに裏返る
    reg [39:0] data_sr, snap;
    initial begin ask_sr = 40'd0; ask_q = 40'd0; ask = 1'b0; data_sr = 40'd0; snap = 40'd0; end
    // sc は Capture-DR と Shift-DR の間 1。最初の 1 ビットは、控える前に直に出す。tdi は 1 クロック遅れて来る
    assign tdo1 = (sc_o && !scd) ? snap[0] : data_sr[0];
    always @(posedge tck) begin
        scd <= sc;
        if (en1 && sc && !scd) data_sr <= {1'b0, snap[39:1]};
        else if (en1 && scd)   data_sr <= {1'b0, data_sr[39:1]};
        if (en2 && scd)        ask_sr  <= {tdi, ask_sr[39:1]};
        if (en2 && upd)        begin ask_q <= ask_sr; ask <= !ask; end
    end

    // 27 MHz の側。ask が裏返ったときには ask_q はもう動かない。書いた値が落ち着いてから控える。
    // PC が次に読むまでに、JTAG は 10 クロック以上かかる
    reg [4:0] sync;
    initial sync = 5'd0;
    assign addr  = ask_q[38:32];
    assign wdata = ask_q[31:0];
    assign we    = (sync[2] != sync[1]) && ask_q[39];
    always @(posedge clk) begin
        sync <= {sync[3:0], ask};
        if (sync[4] != sync[3]) snap <= {ask_q[39:32], rdata};
    end
endmodule

// 読むだけの窓口。番地 0 は build、1・2 は id (8 字)、3 から values (0 番が一番下の 32 ビット)
module hw_jtag #(
    parameter        N     = 1,
    parameter [63:0] ID    = "0-0",
    parameter [31:0] BUILD = 32'd0
) (
    input            clk,
    input [32*N-1:0] values
);
    wire [6:0] addr;
    wire [32*(N+3)-1:0] all = {values, ID[31:0], ID[63:32], BUILD};
    hw_jtag_bus u_bus (.clk(clk), .addr(addr), .we(), .wdata(), .rdata((addr < N + 3) ? all[32*addr +: 32] : 32'd0));
endmodule

// UART の線の見張り。立ち下がりの回数と、一番短い 0 の幅 (クロック) を測る。
// 壊れた回路が字を流し続けると、ボードの USB シリアル (BL616) が黙ることがあるので、
// 立ち下がりが LIMIT 回を超えるか、0 が LOW_MAX クロック続いたら、out を 1 に戻して切る
module hw_line #(
    parameter LIMIT   = 4096,
    parameter LOW_MAX = 27_000                  // 1 ms。115 200 bps の 1 字は 0.087 ms
) (
    input             clk,
    input             in,
    output            out,
    output reg [31:0] falls,
    output reg [31:0] min_low,
    output reg        cut
);
    reg [2:0]  s;
    reg [31:0] low;
    initial begin s = 3'b111; low = 32'd0; falls = 32'd0; min_low = 32'hffffffff; cut = 1'b0; end
    always @(posedge clk) begin
        s <= {s[1:0], in};
        if (s[2] && !s[1]) falls <= falls + 32'd1;
        low <= s[1] ? 32'd0 : low + 32'd1;
        if (!s[2] && s[1] && low < min_low) min_low <= low;
        if (falls == LIMIT || low == LOW_MAX) cut <= 1'b1;
    end
    assign out = in | cut;
endmodule

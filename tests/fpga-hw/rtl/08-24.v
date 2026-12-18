// 8-24 の ROM。題の rom256 (既定で LUT になる) と、本文の表の 2 行め (`rom_style = "block"` を付けてブロック RAM に入る) を並べ、
// 27 MHz で 0 番地から 255 番地を回し続けて、どちらも rom.hex の中身 (i × 7 + 3 の下位 8 ビット) が読めるかを数える。
//   f_lut・f_blk: 書き込んだ直後の 1 周めに読んだ 0・1・2・255 番地 (上の桁から 1 バイトずつ)。初期値が書き込みのときから入っているか
//   loops: 読んだ周の数。e_lut・e_blk: 期待と違った読みの数 (書き込みの後の全部)

// rom256 の写しに、本文の属性を付けた物 (題の 11-block-ram-rom.v は変えない)
module rom256_block (
    input            clk,
    input      [7:0] addr,
    output reg [7:0] dout
);
    (* rom_style = "block" *) reg [7:0] mem [0:255];

    initial $readmemh("rom.hex", mem);

    always @(posedge clk) dout <= mem[addr];
endmodule

module hw_top (
    input  clk,        // 4 番ピン
    output txd         // 69 番ピン
);
    reg [7:0] addr = 8'd0;
    always @(posedge clk) addr <= addr + 8'd1;

    wire [7:0] d_lut, d_blk;
    rom256       u_lut (.clk(clk), .addr(addr), .dout(d_lut));
    rom256_block u_blk (.clk(clk), .addr(addr), .dout(d_blk));

    // dout は 1 クロック遅れて出る。read は今の dout の番地。最初のクロックの後から比べる
    reg [7:0] read = 8'd0;
    reg       valid = 1'b0;
    always @(posedge clk) begin
        read  <= addr;
        valid <= 1'b1;
    end
    wire [7:0] want = read * 8'd7 + 8'd3;

    reg        first = 1'b1;               // 1 周めの間 1
    reg [31:0] f_lut = 32'd0, f_blk = 32'd0;
    reg [31:0] loops = 32'd0, e_lut = 32'd0, e_blk = 32'd0;
    always @(posedge clk) if (valid) begin
        if (d_lut != want) e_lut <= e_lut + 32'd1;
        if (d_blk != want) e_blk <= e_blk + 32'd1;
        if (read == 8'd255) begin
            loops <= loops + 32'd1;
            first <= 1'b0;
        end
        if (first) begin
            case (read)
                8'd0:   begin f_lut[31:24] <= d_lut; f_blk[31:24] <= d_blk; end
                8'd1:   begin f_lut[23:16] <= d_lut; f_blk[23:16] <= d_blk; end
                8'd2:   begin f_lut[15:8]  <= d_lut; f_blk[15:8]  <= d_blk; end
                8'd255: begin f_lut[7:0]   <= d_lut; f_blk[7:0]   <= d_blk; end
                default: ;
            endcase
        end
    end

    hw_report #(.ID_LEN(4), .ID("8-24"), .N(6), .NAMES({
        "   f_lut", "   f_blk", "   loops", "   e_lut", "   e_blk", "   build"})) u_rep (
        .clk(clk), .values({f_lut, f_blk, loops, e_lut, e_blk, `HW_BUILD}), .txd(txd), .busy());
endmodule

// Apicula の HIL で試していない RAM の使い方を、書いて読み返して確かめる簡易の試験 (cases/ip-ram.py)。
//   分散 RAM: 16 語 × 8 ビット、書くのはクロックで、読むのはすぐ。Yosys の gowin は RAM16SDP4 に置く (HIL に試験が無い)
//   BSRAM:    512 語 × 32 ビット、書く口と読む口が別で、読むのもクロック。周を 1 つおきに、4 バイトのうち 1 バイトだけを書く
//             (バイトごとの書き込み。上流は SDPX9B の byte enable が一部の置き場所で失敗するとして、bsram-sdp を外している。#647)
// どちらも、全部の番地に書いてから全部を読んで比べる周を繰り返す。書く値は番地と周ごとに変える。
// 1 周は書き N クロック + 読み N + 1 クロック (クロックで読む口は値が 1 クロック遅れて出るので 1 クロック足す。すぐ読む口も同じ長さにそろえる)
//   lpass・bpass: 読み終えた周の数。lerr・berr: 期待と違った読みの数
//   bfpass・bfaddr・bfgot・bfwant: BSRAM で最初に違った読みの周・番地・読んだ値・期待の値 (違いが無ければ 0)
module ram_check #(
    parameter integer AW    = 4,                  // 番地の幅
    parameter integer DW    = 8,                  // 語の幅
    parameter         IS_SYNC = 0,                // 1 なら読むのもクロック (BSRAM)、0 ならすぐ (分散 RAM)
    parameter         IS_BYTES = 0                // 1 なら、奇数の周は 1 バイトだけ書く (DW は 8 の倍数)
) (
    input             clk,
    output reg [31:0] passes, errors,
    output reg [31:0] first_pass, first_addr, first_got, first_want    // 最初に違った読み
);
    localparam integer N     = 1 << AW;
    localparam integer LANES = DW / 8;
    reg [DW-1:0] mem [0:N-1];

    reg [31:0]   seed, old_seed;                  // 周ごとに変える 32 ビットの LFSR と、最後に全部を書いた周の値
    reg          is_read;                         // 0 = 書く半分、1 = 読む半分
    reg [AW:0]   addr;                            // 読む半分は N まで数える (最後の 1 クロックは遅れて出る値を比べるだけ)
    initial begin
        seed = 32'h1234_5678; old_seed = 32'h0; is_read = 1'b0; addr = {(AW + 1){1'b0}}; passes = 32'd0; errors = 32'd0;
        first_pass = 32'd0; first_addr = 32'd0; first_got = 32'd0; first_want = 32'd0;
    end

    // 番地 a に書く値。番地のビットを入れて番地ごとに違う値にし、seed で周ごとに全部のビットを動かす
    function [DW-1:0] pattern(input [31:0] s, input [AW-1:0] a);
        pattern = s[DW-1:0] ^ {(DW + AW - 1) / AW {a}};
    endfunction

    // 書くバイト。偶数の周は全部、奇数の周は 1 バイト (周ごとに 0・1・2・3 バイト目と回す)
    wire             is_partial = IS_BYTES && passes[0];
    wire [LANES-1:0] lanes      = is_partial ? ({{(LANES - 1){1'b0}}, 1'b1} << (passes[2:1] % LANES)) : {LANES{1'b1}};
    // 読んだときの期待値。1 バイトだけ書いた周は、ほかのバイトに前の周 (全部を書いた周) の値が残る
    function [DW-1:0] wanted(input [AW-1:0] a);
        integer k;
        reg [DW-1:0] now, old;
        begin
            now = pattern(seed, a);
            old = pattern(old_seed, a);
            for (k = 0; k < LANES; k = k + 1)
                wanted[8*k +: 8] = lanes[k] ? now[8*k +: 8] : old[8*k +: 8];
        end
    endfunction

    wire [AW-1:0] a  = addr[AW-1:0];
    wire          we = !is_read;
    // 読む口の番地。書く半分の間は書く番地の裏返しにして、書く口と別の信号にする。
    // 同じ信号のままだと、Yosys が 2 つの口を 1 つにまとめ、1 口の RAM (SPX9) に置いてしまう (2026-12-22 に見た)
    wire [AW-1:0] ra = is_read ? a : ~a;
    wire [DW-1:0] wd = pattern(seed, a);
    integer l;
    always @(posedge clk)
        if (we)
            for (l = 0; l < LANES; l = l + 1)
                if (lanes[l]) mem[a][8*l +: 8] <= wd[8*l +: 8];

    // クロックで読む口は前のクロックの番地の値が q に出るので、番地と「比べるか」も 1 クロック控える。
    // すぐ読む口は、そのクロックの番地の値をそのまま比べる
    reg  [DW-1:0] q;
    reg  [AW-1:0] prev;
    reg           is_valid;
    initial begin q = {DW{1'b0}}; prev = {AW{1'b0}}; is_valid = 1'b0; end
    always @(posedge clk) begin
        q        <= mem[ra];
        prev     <= ra;
        is_valid <= is_read && (addr != N);
    end
    wire [DW-1:0] got     = IS_SYNC ? q : mem[ra];
    wire [AW-1:0] got_a   = IS_SYNC ? prev : ra;
    wire          is_used = IS_SYNC ? is_valid : (is_read && (addr != N));

    always @(posedge clk) begin
        if (is_used && got != wanted(got_a)) begin
            errors <= errors + 32'd1;
            if (errors == 32'd0) begin
                first_pass <= passes;
                first_addr <= got_a;
                first_got  <= got;
                first_want <= wanted(got_a);
            end
        end
        if (!is_read) begin
            addr <= (addr == N - 1) ? {(AW + 1){1'b0}} : addr + 1'b1;
            if (addr == N - 1) is_read <= 1'b1;
        end else if (addr == N) begin
            addr    <= {(AW + 1){1'b0}};
            is_read <= 1'b0;
            passes  <= passes + 32'd1;
            if (!is_partial) old_seed <= seed;     // 次の 1 バイトの周で、ほかのバイトに残っている値
            seed    <= {seed[30:0], seed[31] ^ seed[21] ^ seed[1] ^ seed[0]};
        end else
            addr <= addr + 1'b1;
    end
endmodule

module hw_top (
    input  clk,        // 4 番ピン
    output txd         // 69 番ピン
);
    wire [31:0] lpass, lerr, bpass, berr, bfpass, bfaddr, bfgot, bfwant;
    ram_check #(.AW(4), .DW(8),  .IS_SYNC(0), .IS_BYTES(0)) u_lut  (.clk(clk), .passes(lpass), .errors(lerr),
        .first_pass(), .first_addr(), .first_got(), .first_want());
    ram_check #(.AW(9), .DW(32), .IS_SYNC(1), .IS_BYTES(1)) u_bram (.clk(clk), .passes(bpass), .errors(berr),
        .first_pass(bfpass), .first_addr(bfaddr), .first_got(bfgot), .first_want(bfwant));

    hw_report #(.ID_LEN(6), .ID("ip-ram"), .N(9), .NAMES({
        "   lpass", "    lerr", "   bpass", "    berr", "  bfpass", "  bfaddr", "   bfgot", "  bfwant", "   build"})) u_rep (
        .clk(clk), .values({lpass, lerr, bpass, berr, bfpass, bfaddr, bfgot, bfwant, `HW_BUILD}), .txd(txd), .busy());
endmodule

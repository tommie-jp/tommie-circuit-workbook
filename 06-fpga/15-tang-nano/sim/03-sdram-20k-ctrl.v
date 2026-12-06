// SDR SDRAM の小さなコントローラ。1 回の読み書きは 1 語 (32 ビット)。CAS レイテンシ 2、バースト 1。
// 命令は clk の立ち上がりで出す。SDRAM へ送るクロックは最上位で clk を反転した物にするので、
// SDRAM は命令の真ん中 (clk の立ち下がり) で読む
module sdram_ctrl #(
    parameter integer T_INIT   = 8192,   // 電源を入れてからの待ち (クロック数)。27 MHz で 303 µs (200 µs 以上)
    parameter integer REF_CLKS = 400,    // リフレッシュの間隔 (クロック数)。27 MHz で 14.8 µs (15.625 µs 以下)
    parameter integer RD_LAT   = 2       // READ を出してからデータを取るまでのクロック数
) (
    input             clk,
    input             rst,
    // 使う側
    input             req,       // 1 にして待つ。ack が 1 になったクロックで下ろす
    input             we,        // 1 = 書く、0 = 読む
    input      [20:0] addr,      // {バンク 2, 行 11, 列 8}。1 語 32 ビットで 2 097 152 語
    input      [31:0] wdata,
    output reg [31:0] rdata,
    output reg        ack,       // 終わったクロックだけ 1
    output            ready,     // 初期化が済んだ
    // SDRAM
    output            cke,
    output reg [3:0]  cmd,       // {cs_n, ras_n, cas_n, we_n}
    output reg [1:0]  ba,
    output reg [10:0] a,
    output     [3:0]  dqm,
    output reg [31:0] dq_o,
    output reg        dq_oe,
    input      [31:0] dq_i
);
    localparam [3:0] C_NOP = 4'b0111, C_PRE = 4'b0010, C_REF = 4'b0001, C_MODE = 4'b0000,
                     C_ACT = 4'b0011, C_READ = 4'b0101, C_WRITE = 4'b0100;
    // モードレジスタ: バースト 1 (A2-A0 = 000)、順番どおり (A3 = 0)、CAS レイテンシ 2 (A6-A4 = 010)
    localparam [10:0] MODE = 11'b000_0010_0000;

    localparam [3:0] S_WAIT = 4'd0, S_PRE = 4'd1, S_REF = 4'd2, S_MODE = 4'd3, S_IDLE = 4'd4,
                     S_ACT = 4'd5, S_RW = 4'd6, S_RDWAIT = 4'd7, S_GAP = 4'd8;

    localparam integer IW = $clog2(T_INIT);
    localparam integer RW = $clog2(REF_CLKS);

    reg [3:0]    state;
    reg [3:0]    next;       // S_GAP のあとに行く状態
    reg [2:0]    gap;        // S_GAP で NOP を出す残りのクロック数
    reg [IW-1:0] icnt;       // 電源を入れてからの待ち
    reg [3:0]    nref;       // 初期化のリフレッシュの残り
    reg [RW-1:0] rcnt;       // リフレッシュの間隔
    reg          ref_due;    // リフレッシュの番が来た
    reg          init_done;

    assign cke   = 1'b1;
    assign dqm   = 4'b0000;
    assign ready = init_done;

    wire rtick = (rcnt == REF_CLKS[RW-1:0] - 1'b1);

    always @(posedge clk)
        if (rst) begin
            state <= S_WAIT; next <= S_WAIT; gap <= 3'd0;
            icnt <= {IW{1'b0}}; nref <= 4'd8; rcnt <= {RW{1'b0}};
            ref_due <= 1'b0; init_done <= 1'b0;
            cmd <= C_NOP; ba <= 2'b00; a <= 11'd0;
            dq_o <= 32'd0; dq_oe <= 1'b0; rdata <= 32'd0; ack <= 1'b0;
        end else begin
            cmd   <= C_NOP;          // 何も言わなければ NOP
            dq_oe <= 1'b0;
            ack   <= 1'b0;

            rcnt <= rtick ? {RW{1'b0}} : rcnt + 1'b1;
            if (rtick) ref_due <= 1'b1;

            case (state)
                S_WAIT:                              // 1. 電源を入れてから 200 µs 以上、NOP のまま待つ
                    if (icnt == T_INIT[IW-1:0] - 1'b1) state <= S_PRE;
                    else icnt <= icnt + 1'b1;
                S_PRE: begin                         // 2. 全部のバンクをプリチャージ (A10 = 1)
                    cmd <= C_PRE; a <= 11'b100_0000_0000;
                    gap <= 3'd1; next <= S_REF; state <= S_GAP;
                end
                S_REF: begin                         // 3. リフレッシュ。初期化では 8 回、そのあとは番が来るたびに 1 回
                    cmd <= C_REF; ref_due <= 1'b0;
                    rcnt <= {RW{1'b0}};          // 間隔はここから数え直す
                    gap <= 3'd2; state <= S_GAP;
                    if (init_done) next <= S_IDLE;
                    else begin
                        nref <= nref - 4'd1;
                        next <= (nref == 4'd1) ? S_MODE : S_REF;
                    end
                end
                S_MODE: begin                        // 4. モードレジスタに書く
                    cmd <= C_MODE; ba <= 2'b00; a <= MODE;
                    gap <= 3'd2; next <= S_IDLE; state <= S_GAP;
                    init_done <= 1'b1;
                end
                S_IDLE:
                    if (ref_due) state <= S_REF;
                    else if (req && !ack) state <= S_ACT;
                S_ACT: begin                         // 行を開く
                    cmd <= C_ACT; ba <= addr[20:19]; a <= addr[18:8];
                    gap <= 3'd1; next <= S_RW; state <= S_GAP;
                end
                S_RW: begin                          // 列を言って読むか書く。A10 = 1 で、終わったら自動でプリチャージ
                    ba <= addr[20:19]; a <= {3'b100, addr[7:0]};
                    if (we) begin
                        cmd <= C_WRITE; dq_o <= wdata; dq_oe <= 1'b1;
                        ack <= 1'b1;
                        gap <= 3'd3; next <= S_IDLE; state <= S_GAP;
                    end else begin
                        cmd <= C_READ;
                        gap <= RD_LAT[2:0] - 3'd1; next <= S_RDWAIT; state <= S_GAP;
                    end
                end
                S_RDWAIT: begin                      // READ を出した RD_LAT クロックあと。ここでデータを取る
                    rdata <= dq_i; ack <= 1'b1;
                    gap <= 3'd1; next <= S_IDLE; state <= S_GAP;
                end
                default:                             // S_GAP: NOP を gap クロック出す
                    if (gap == 3'd1) state <= next;
                    else gap <= gap - 3'd1;
            endcase
        end
endmodule

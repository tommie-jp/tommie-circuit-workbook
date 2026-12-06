// HyperRAM 形の PSRAM の小さなコントローラ。1 回の読み書きは 1 語 (16 ビット)。片方の石だけを使う。
// CK は clk の 4 分の 1 (27 MHz なら 6.75 MHz)。データは CK の変わり目の 1 クロック前に替えるので、
// 両方の変わり目で送る DDR を、ふつうのフリップフロップだけで作れる (ODDR・IDDR・PLL を使わない)
module psram_ctrl #(
    parameter integer T_INIT = 8192,     // リセットを離してからの待ち (クロック数)。27 MHz で 303 µs (150 µs 以上)
    parameter [15:0]  CR0    = 16'h8FEF, // 設定レジスタ 0 に書く値: レイテンシ 3 クロック、いつも 2 倍
    parameter integer LAT    = 6         // 命令と番地のあと、データまでの CK の数 (3 クロックの 2 倍)
) (
    input             clk,
    input             rst,
    // 使う側
    input             req,       // 1 にして待つ。ack が 1 になったクロックで下ろす
    input             we,        // 1 = 書く、0 = 読む
    input      [20:0] addr,      // 語 (16 ビット) の番地。1 個の石で 2 097 152 語
    input      [15:0] wdata,
    output reg [15:0] rdata,
    output reg        ack,       // 終わったクロックだけ 1
    output            ready,     // 初期化が済んだ
    output reg        rwds_ok,   // 読んだとき、RWDS がデータと一緒に 1 → 0 と動いた
    // PSRAM (1 個ぶん)
    output reg        ck,
    output reg        ck_n,
    output reg        cs_n,
    output reg        reset_n,
    output reg [7:0]  dq_o,
    output reg        dq_oe,
    input      [7:0]  dq_i,
    output reg        rwds_o,
    output reg        rwds_oe,
    input             rwds_i
);
    localparam [2:0] S_RESET = 3'd0, S_WAIT = 3'd1, S_IDLE = 3'd2, S_RUN = 3'd3, S_END = 3'd4;
    localparam [1:0] K_CFG = 2'd0, K_WRITE = 2'd1, K_READ = 2'd2;

    localparam integer IW = $clog2(T_INIT);

    // データを載せる CK の番号 (1 から数える)。命令と番地は 1〜3、設定の値は 4、読み書きのデータは 3 + LAT
    localparam [4:0] N_DATA = 5'd3 + LAT[4:0];

    reg [2:0]    state;
    reg [1:0]    kind;       // 何をしているか
    reg [IW-1:0] icnt;
    reg          init_done;
    reg [1:0]    q;          // CK の 1 周期の中の 4 つの刻み
    reg [4:0]    n;          // 何番めの CK か (0 は CS# を下げたあとの準備)
    reg [47:0]   ca;         // 命令と番地の 6 バイト
    reg [15:0]   wd;
    reg [7:0]    hi;         // 読んだ上のバイト
    reg          rwds_hi;    // 上のバイトのときの RWDS

    assign ready = init_done;

    wire [4:0] last = (kind == K_CFG) ? 5'd4 : N_DATA;   // 最後の CK の番号

    always @(posedge clk)
        if (rst) begin
            state <= S_RESET; kind <= K_CFG; icnt <= {IW{1'b0}}; init_done <= 1'b0;
            q <= 2'd0; n <= 5'd0; ca <= 48'd0; wd <= 16'd0; hi <= 8'd0; rwds_hi <= 1'b0;
            ck <= 1'b0; ck_n <= 1'b1; cs_n <= 1'b1; reset_n <= 1'b0;
            dq_o <= 8'd0; dq_oe <= 1'b0; rwds_o <= 1'b0; rwds_oe <= 1'b0;
            rdata <= 16'd0; ack <= 1'b0; rwds_ok <= 1'b0;
        end else begin
            ack <= 1'b0;
            case (state)
                S_RESET:                             // 1. RESET# を 16 クロック下げてから離す
                    if (icnt == 15) begin
                        reset_n <= 1'b1; icnt <= {IW{1'b0}}; state <= S_WAIT;
                    end else icnt <= icnt + 1'b1;
                S_WAIT:                              // 2. 150 µs 以上待ち、設定レジスタ 0 に書く
                    if (icnt == T_INIT[IW-1:0] - 1'b1) begin
                        kind <= K_CFG;
                        ca   <= 48'h6000_0100_0000;
                        wd   <= CR0;
                        cs_n <= 1'b0; q <= 2'd0; n <= 5'd0; state <= S_RUN;
                    end else icnt <= icnt + 1'b1;
                S_IDLE:
                    if (req && !ack) begin           // 3. 読み書き。命令と番地の 48 ビットを作って CS# を下げる
                        kind <= we ? K_WRITE : K_READ;
                        ca   <= {!we, 1'b0, 1'b1, 11'd0, addr[20:3], 13'd0, addr[2:0]};
                        wd   <= wdata;
                        cs_n <= 1'b0; q <= 2'd0; n <= 5'd0; state <= S_RUN;
                    end
                S_RUN: begin
                    q <= q + 2'd1;
                    case (q)
                        2'd0: begin                  // 前半のバイトを載せる (CK は 0)
                            if (n >= 5'd1 && n <= 5'd3) begin
                                dq_o <= ca[47:40]; dq_oe <= 1'b1;
                            end else if (n == last && kind != K_READ) begin
                                dq_o <= wd[15:8]; dq_oe <= 1'b1;
                            end else
                                dq_oe <= 1'b0;
                            // 書くときは、データの 1 つ前の CK から RWDS を 0 にして出す (0 = この語を書く)
                            rwds_oe <= (kind == K_WRITE && n >= N_DATA - 5'd1);
                            rwds_o  <= 1'b0;
                        end
                        2'd1:                        // CK を上げる。PSRAM は前半のバイトを読む
                            if (n >= 5'd1 && n <= last) begin
                                ck <= 1'b1; ck_n <= 1'b0;
                            end
                        2'd2: begin                  // 後半のバイトを載せる
                            if (n >= 5'd1 && n <= 5'd3) begin
                                dq_o <= ca[39:32]; ca <= {ca[31:0], 16'd0};
                            end else if (n == last && kind != K_READ)
                                dq_o <= wd[7:0];
                            // 読むとき: CK の立ち上がりで出た上のバイトを取る
                            if (kind == K_READ && n == N_DATA) begin
                                hi <= dq_i; rwds_hi <= rwds_i;
                            end
                        end
                        default: begin               // CK を下げる。PSRAM は後半のバイトを読む
                            ck <= 1'b0; ck_n <= 1'b1;
                            if (n == last) state <= S_END;
                            n <= n + 5'd1;
                        end
                    endcase
                end
                default: begin                       // S_END: CK が下がった 1 クロックあとに CS# を上げる
                    q <= q + 2'd1;
                    if (q == 2'd0) begin
                        // 読むとき: CK の立ち下がりで出た下のバイトを取る
                        if (kind == K_READ) begin
                            rdata   <= {hi, dq_i};
                            rwds_ok <= rwds_hi && !rwds_i;
                        end
                        cs_n <= 1'b1; dq_oe <= 1'b0; rwds_oe <= 1'b0;
                    end
                    if (q == 2'd3) begin             // CS# を上げて 3 クロック置く
                        if (kind == K_CFG) init_done <= 1'b1;
                        else ack <= 1'b1;
                        state <= S_IDLE;
                    end
                end
            endcase
        end
endmodule

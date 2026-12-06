`timescale 1ns / 1ps
// 試験のための SDR SDRAM のモデル (512K 語 × 4 バンク × 32 ビット、CAS レイテンシ 2、バースト 1 だけ)。
// 命令を読んで配列を読み書きし、初期化の順と時間の決まりを自分で調べて、破ったら数える。
// 時間の値は、同じ構成の一般の品 (Winbond W9864G2JH の -7) の表から取った
module sdram_model (
    input         clk,
    input         cke,
    input         cs_n, ras_n, cas_n, we_n,
    input  [1:0]  ba,
    input  [10:0] a,
    input  [3:0]  dqm,
    inout  [31:0] dq
);
    localparam real T_PAUSE = 200_000.0;  // 電源を入れてから最初の命令まで (ns)
    localparam real T_RP    = 20.0;       // プリチャージ → 次の命令
    localparam real T_RC    = 65.0;       // リフレッシュ・ACTIVE → 次のリフレッシュ・ACTIVE
    localparam real T_RCD   = 20.0;       // ACTIVE → READ・WRITE
    localparam real T_RAS   = 45.0;       // ACTIVE → プリチャージ
    localparam real T_REF   = 15_625.0;   // リフレッシュの間隔 (64 ms ÷ 4096)
    localparam real T_AC    = 6.0;        // クロック → データが出る
    localparam real T_OH    = 3.0;        // 次のクロックのあともデータを保つ時間

    reg [31:0] mem [0:2097151];

    integer  violations = 0;
    integer  n_ref = 0, n_read = 0, n_write = 0;
    reg      seen_pre = 1'b0, seen_mode = 1'b0;
    integer  init_ref = 0;
    reg      row_open [0:3];
    reg [10:0] row [0:3];
    realtime t_act [0:3];
    realtime t_pre_done [0:3];    // このバンクのプリチャージが済む時刻
    realtime t_rc = 0;            // 最後のリフレッシュ・ACTIVE
    realtime t_ref = 0;           // 最後のリフレッシュ
    realtime t_cmd_ok = 0;        // モードレジスタのあと、次の命令を出してよい時刻
    realtime period = 0, t_edge = 0;
    realtime max_ref_gap = 0;

    reg [31:0] dq_out;
    reg        dq_en = 1'b0;
    assign dq = dq_en ? dq_out : 32'bz;

    wire [3:0] cmd = {cs_n, ras_n, cas_n, we_n};
    localparam [3:0] C_NOP = 4'b0111, C_PRE = 4'b0010, C_REF = 4'b0001, C_MODE = 4'b0000,
                     C_ACT = 4'b0011, C_READ = 4'b0101, C_WRITE = 4'b0100;

    task automatic bad(input string what);
        begin
            violations = violations + 1;
            if (violations <= 10) $display("  モデル: 決まりを破った %0t ps: %0s", $time, what);
        end
    endtask

    integer i;
    initial for (i = 0; i < 4; i = i + 1) begin
        row_open[i] = 1'b0; row[i] = 11'd0; t_act[i] = 0; t_pre_done[i] = 0;
    end

    // 読み出しの段: READ を読んだクロックの 1 つあとのクロックから T_AC 後に出し、その次のクロックの T_OH 後に離す
    reg        rd_p1 = 1'b0, rd_p2 = 1'b0;
    reg [31:0] rd_d1, rd_d2;
    reg [20:0] wa;

    always @(posedge clk) if (cke) begin
        period = $realtime - t_edge;
        t_edge = $realtime;

        // CAS レイテンシ 2 の出力
        rd_p2 <= rd_p1; rd_d2 <= rd_d1; rd_p1 <= 1'b0;
        if (rd_p1) begin
            dq_out <= #(T_AC) rd_d1;
            dq_en  <= #(T_AC) 1'b1;
        end
        if (rd_p2 && !rd_p1) dq_en <= #(T_OH) 1'b0;

        if (cmd != C_NOP && !cs_n) begin
            if ($realtime < T_PAUSE) bad("200 us の待ちの前に命令");
            if ($realtime < t_cmd_ok) bad("MODE のあと 2 クロック待っていない");
        end

        case (cmd)
            C_PRE: begin
                if (!a[10]) bad("この試験は全バンクのプリチャージだけ");
                for (i = 0; i < 4; i = i + 1) begin
                    if (row_open[i] && $realtime - t_act[i] < T_RAS) bad("tRAS");
                    row_open[i] = 1'b0;
                    t_pre_done[i] = $realtime + T_RP;
                end
                seen_pre = 1'b1;
            end
            C_REF: begin
                if (!seen_pre) bad("プリチャージの前にリフレッシュ");
                for (i = 0; i < 4; i = i + 1) begin
                    if (row_open[i]) bad("行を開いたままリフレッシュ");
                    if ($realtime < t_pre_done[i]) bad("tRP (リフレッシュ)");
                end
                if ($realtime - t_rc < T_RC) bad("tRC (リフレッシュ)");
                if (seen_mode) begin
                    if ($realtime - t_ref > T_REF) bad("リフレッシュの間隔が 15.625 us を超えた");
                    if ($realtime - t_ref > max_ref_gap) max_ref_gap = $realtime - t_ref;
                end else
                    init_ref = init_ref + 1;
                t_rc = $realtime; t_ref = $realtime;
                n_ref = n_ref + 1;
            end
            C_MODE: begin
                if (!seen_pre) bad("プリチャージの前に MODE");
                if (a != 11'b000_0010_0000) bad("MODE がバースト 1・CAS 2 でない");
                if ($realtime - t_rc < T_RC) bad("tRC (MODE)");
                seen_mode = 1'b1;
                t_cmd_ok = $realtime + 2.0 * period - 0.01;
            end
            C_ACT: begin
                if (!seen_mode) bad("MODE の前に ACTIVE");
                if (init_ref < 8) bad("初期化のリフレッシュが 8 回ない");
                if (row_open[ba]) bad("開いているバンクに ACTIVE");
                if ($realtime < t_pre_done[ba]) bad("tRP (ACTIVE)");
                if ($realtime - t_rc < T_RC) bad("tRC (ACTIVE)");
                row_open[ba] = 1'b1; row[ba] = a; t_act[ba] = $realtime; t_rc = $realtime;
            end
            C_READ: begin
                if (!row_open[ba]) bad("行を開かずに READ");
                if ($realtime - t_act[ba] < T_RCD) bad("tRCD (READ)");
                if (!a[10]) bad("この試験は自動プリチャージつきだけ");
                rd_p1 <= 1'b1;
                rd_d1 <= mem[{ba, row[ba], a[7:0]}];
                // 自動プリチャージ: CAS 2・バースト 1 では READ の 1 クロックあとに始まる
                row_open[ba] = 1'b0;
                t_pre_done[ba] = $realtime + period + T_RP;
                if ($realtime + period - t_act[ba] < T_RAS) bad("tRAS (READ)");
                n_read = n_read + 1;
            end
            C_WRITE: begin
                if (!row_open[ba]) bad("行を開かずに WRITE");
                if ($realtime - t_act[ba] < T_RCD) bad("tRCD (WRITE)");
                if (!a[10]) bad("この試験は自動プリチャージつきだけ");
                if (dqm != 4'b0000) bad("この試験は DQM = 0 だけ");
                if (^dq === 1'bx) bad("WRITE のデータが不定");
                wa = {ba, row[ba], a[7:0]};
                mem[wa] = dq;
                // 自動プリチャージ: 書いてから 2 クロック (tWR) あとに始まる
                row_open[ba] = 1'b0;
                t_pre_done[ba] = $realtime + 2.0 * period + T_RP;
                n_write = n_write + 1;
            end
            default: ;
        endcase
    end
endmodule

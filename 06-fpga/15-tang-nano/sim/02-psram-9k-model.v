`timescale 1ns / 1ps
// 試験のための HyperRAM 形の PSRAM のモデル (1 個ぶん。8 ビット DDR、2 097 152 語 × 16 ビット)。
// 命令と番地の 6 バイトを CK の両方の変わり目で読み、設定レジスタ 0・書き込み・読み出しを真似る。
// 電源を入れた直後のレイテンシは 6 クロックの 2 倍 (コントローラの値と違えてある。設定を書かないと合わない)。
// 時間の決まりは HyperRAM の一般の資料 (Infineon S27KS0642 の 166 MHz の列) から取った
module psram_model (
    input        ck,
    input        ck_n,
    input        cs_n,
    input        reset_n,
    inout  [7:0] dq,
    inout        rwds
);
    localparam real T_VCS  = 150_000.0;   // RESET# を離してから最初の CS# まで (ns)
    localparam real T_CSS  = 3.0;         // CS# を下げてから最初の CK の立ち上がりまで
    localparam real T_CSHI = 6.0;         // CS# を上げている時間
    localparam real T_CSM  = 4_000.0;     // CS# を下げていられる時間 (4 µs)
    localparam real T_IS   = 0.6;         // CK の変わり目の前にデータを決めておく時間
    localparam real T_IH   = 0.6;         // CK の変わり目のあともデータを保つ時間
    localparam real T_CKD  = 5.5;         // CK の変わり目からデータが出るまで

    reg [15:0] mem [0:2097151];
    reg [15:0] cr0 = 16'h8F1F;            // レイテンシ 6 クロック (0001)、いつも 2 倍 (ビット 3)

    integer  violations = 0;
    integer  n_read = 0, n_write = 0, n_cfg = 0;
    realtime t_reset = 0, t_cs_fall = 0, t_cs_rise = 0, t_dq = 0, t_edge = 0;

    integer    nedge;                     // CS# を下げてからの CK の変わり目の数
    reg [47:0] ca;
    reg [20:0] wadr;
    reg [7:0]  hi;
    reg        hi_mask;

    reg [7:0] dq_out;
    reg       dq_en = 1'b0;
    reg       rwds_out = 1'b0;
    reg       rwds_en = 1'b0;
    assign dq   = dq_en ? dq_out : 8'bz;
    assign rwds = rwds_en ? rwds_out : 1'bz;

    task automatic bad(input string what);
        begin
            violations = violations + 1;
            if (violations <= 10) $display("  モデル: 決まりを破った %0t ps: %0s", $time, what);
        end
    endtask

    // レイテンシの CK の数: 設定の 4 ビットから。ビット 3 が 1 なら 2 倍
    function integer latency(input [15:0] cr);
        integer base;
        begin
            case (cr[7:4])
                4'b0000: base = 5;
                4'b0001: base = 6;
                4'b0010: base = 7;
                4'b1110: base = 3;
                4'b1111: base = 4;
                default: base = 0;
            endcase
            latency = cr[3] ? 2 * base : base;
        end
    endfunction

    integer i;
    initial for (i = 0; i < 2097152; i = i + 1) mem[i] = 16'hFFFF;

    always @(posedge reset_n) t_reset = $realtime;
    always @(negedge reset_n) begin
        cr0 = 16'h8F1F; dq_en = 1'b0; rwds_en = 1'b0;
    end
    always @(dq) t_dq = $realtime;

    always @(negedge cs_n) begin
        if (!reset_n) bad("RESET# が 0 の間に CS#");
        if ($realtime - t_reset < T_VCS) bad("RESET# を離して 150 us たつ前に CS#");
        if ($realtime - t_cs_rise < T_CSHI) bad("tCSHI");
        if (ck !== 1'b0 || ck_n !== 1'b1) bad("CK が 0 でないときに CS# を下げた");
        t_cs_fall = $realtime;
        nedge = 0;
        // 命令と番地の間、RWDS で「レイテンシは 2 倍」を知らせる
        rwds_out <= #(T_CKD) cr0[3];
        rwds_en  <= #(T_CKD) 1'b1;
    end

    always @(posedge cs_n) begin
        if ($realtime - t_cs_fall > T_CSM) bad("CS# を 4 us より長く下げた");
        if (ck !== 1'b0) bad("CK が 1 のまま CS# を上げた");
        t_cs_rise = $realtime;
        dq_en   <= #(T_CKD) 1'b0;
        rwds_en <= #(T_CKD) 1'b0;
    end

    wire is_read = ca[47];
    wire is_reg  = ca[46];
    integer lat, first;

    // CK の変わり目ごと (立ち上がりは奇数番め、立ち下がりは偶数番め)
    always @(ck) if (!cs_n && reset_n) begin
        nedge = nedge + 1;
        if (nedge == 1 && $realtime - t_cs_fall < T_CSS) bad("tCSS");
        #0.1 if (ck_n !== ~ck) bad("CK# が CK の逆でない");
        t_edge = $realtime - 0.1;

        lat   = latency(cr0);
        first = 2 * (3 + lat) - 1;            // データの最初の変わり目 (3 + レイテンシ 番めの CK の立ち上がり)

        if (nedge <= 6) begin
            if (^dq === 1'bx) bad("命令と番地が不定");
            if (t_edge - t_dq < T_IS) bad("tIS (命令と番地)");
            ca = {ca[39:0], dq};
            // 6 バイト読んだら RWDS を離す (書き込みと設定)。読み出しでは 0 にして持つ
            if (nedge == 6) begin
                if (ca[47]) rwds_out <= #(T_CKD) 1'b0;
                else        rwds_en  <= #(T_CKD) 1'b0;
                wadr = {ca[33:16], ca[2:0]};
            end
        end else if (!is_read && is_reg) begin
            // 設定レジスタへの書き込み: レイテンシなしで 2 バイト
            if (t_edge - t_dq < T_IS) bad("tIS (設定)");
            if (nedge == 7) hi = dq;
            if (nedge == 8) begin
                if (ca == 48'h6000_0100_0000) begin
                    cr0 = {hi, dq};
                    if (latency(cr0) == 0) bad("レイテンシの値が決まっていない物");
                    n_cfg = n_cfg + 1;
                end else bad("知らないレジスタ");
            end
        end else if (!is_read) begin
            // 書き込み
            if (nedge >= first) begin
                if (^dq === 1'bx) bad("書くデータが不定");
                if (rwds === 1'bz || rwds === 1'bx) bad("書くとき RWDS が決まっていない");
                if (t_edge - t_dq < T_IS) bad("tIS (データ)");
                if (ck) begin
                    hi = dq; hi_mask = rwds;
                end else begin
                    if (!hi_mask)  mem[wadr][15:8] = hi;
                    if (rwds === 1'b0) mem[wadr][7:0] = dq;
                    wadr = wadr + 21'd1;
                    n_write = n_write + 1;
                end
            end
        end else if (!is_reg) begin
            // 読み出し: 変わり目の T_CKD あとに出す。RWDS も一緒に動く
            if (nedge >= first) begin
                if (ck) begin
                    dq_out   <= #(T_CKD) mem[wadr][15:8];
                    dq_en    <= #(T_CKD) 1'b1;
                    rwds_out <= #(T_CKD) 1'b1;
                end else begin
                    dq_out   <= #(T_CKD) mem[wadr][7:0];
                    rwds_out <= #(T_CKD) 1'b0;
                    wadr = wadr + 21'd1;
                    n_read = n_read + 1;
                end
            end
        end else
            bad("この試験はレジスタを読まない");
    end

    // データを保つ時間: CK の変わり目から T_IH たつ前にホストが線を替えていないか (ホストが出している間だけ)
    always @(dq) if (!cs_n && !dq_en && $realtime - t_edge < T_IH && $realtime > t_edge && nedge > 0) bad("tIH");
endmodule

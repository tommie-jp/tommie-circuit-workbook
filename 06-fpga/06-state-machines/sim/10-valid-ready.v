// valid / ready で 1 語ずつ受け渡すパイプラインの段を 3 通り。
// どれも in 側で受け、out 側へ 1 クロック以上遅れて出す。受け渡しは valid && ready のクロック

// (1) 素直な 1 段: 空のときだけ受ける。満杯と空を行き来するので 2 クロックに 1 語
module pipe_half #(parameter W = 8) (
    input              clk, rst,
    input              in_valid,
    output             in_ready,
    input      [W-1:0] in_data,
    output             out_valid,
    input              out_ready,
    output     [W-1:0] out_data
);
    reg         full;
    reg [W-1:0] q;
    assign in_ready  = !full;
    assign out_valid = full;
    assign out_data  = q;
    always @(posedge clk)
        if (rst) full <= 1'b0;
        else if (full) begin
            if (out_ready) full <= 1'b0;            // 渡した
        end else if (in_valid) begin
            full <= 1'b1;                           // 受けた
            q    <= in_data;
        end
endmodule

// (2) 渡すクロックに受けもする: in_ready が out_ready を組み合わせ回路で通す。毎クロック 1 語
module pipe_full #(parameter W = 8) (
    input              clk, rst,
    input              in_valid,
    output             in_ready,
    input      [W-1:0] in_data,
    output             out_valid,
    input              out_ready,
    output     [W-1:0] out_data
);
    reg         full;
    reg [W-1:0] q;
    assign in_ready  = !full || out_ready;          // 出ていく所なら受けてよい
    assign out_valid = full;
    assign out_data  = q;
    always @(posedge clk)
        if (rst) full <= 1'b0;
        else if (in_valid && in_ready) begin
            full <= 1'b1;
            q    <= in_data;
        end else if (out_ready)
            full <= 1'b0;
endmodule

// (3) スキッドバッファ: 予備のレジスタを 1 つ持ち、in_ready をフリップフロップから出す。毎クロック 1 語
module pipe_skid #(parameter W = 8) (
    input              clk, rst,
    input              in_valid,
    output             in_ready,
    input      [W-1:0] in_data,
    output             out_valid,
    input              out_ready,
    output     [W-1:0] out_data
);
    reg         mv, sv;                              // 本のレジスタと予備のレジスタが埋まっているか
    reg [W-1:0] md, sd;
    assign in_ready  = !sv;                          // 予備が空なら受ける (レジスタの出力だけで決まる)
    assign out_valid = mv;
    assign out_data  = md;
    always @(posedge clk)
        if (rst) begin
            mv <= 1'b0;
            sv <= 1'b0;
        end else if (!mv || out_ready) begin         // 本のレジスタが空くか、渡す
            if (sv) begin
                md <= sd;  mv <= 1'b1;  sv <= 1'b0;  // 予備を先に出す
            end else begin
                md <= in_data;  mv <= in_valid;
            end
        end else if (in_valid && in_ready) begin     // 先が止まった: 来た 1 語を予備に逃がす
            sd <= in_data;  sv <= 1'b1;
        end
endmodule

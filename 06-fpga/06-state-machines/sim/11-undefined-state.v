// 5 つの状態を 3 ビットに入れた状態機械を 3 通りに書く。
// 赤で待ち、go で 青 → 青 → 黄 → 赤 と一回りして待ちに戻る (信号機の一回りを短くした物)

// (1) default で S0 に戻す
module cycle5 (
    input  clk, rst, go,
    output red, yellow, green
);
    localparam [2:0] S0 = 3'd0, S1 = 3'd1, S2 = 3'd2, S3 = 3'd3, S4 = 3'd4;
    reg [2:0] st, next;
    always @(posedge clk)
        if (rst) st <= S0;
        else     st <= next;
    always @(*) begin
        next = st;
        case (st)
            S0: if (go) next = S1;
            S1: next = S2;
            S2: next = S3;
            S3: next = S4;
            S4: next = S0;
            default: next = S0;          // 5・6・7 から戻る
        endcase
    end
    assign red    = (st == S0) || (st == S4);
    assign green  = (st == S1) || (st == S2);
    assign yellow = (st == S3);
endmodule

// (2) default でその場に留まる (書き方の誤り)
module cycle5_stay (
    input  clk, rst, go,
    output red, yellow, green
);
    localparam [2:0] S0 = 3'd0, S1 = 3'd1, S2 = 3'd2, S3 = 3'd3, S4 = 3'd4;
    reg [2:0] st, next;
    always @(posedge clk)
        if (rst) st <= S0;
        else     st <= next;
    always @(*) begin
        next = st;
        case (st)
            S0: if (go) next = S1;
            S1: next = S2;
            S2: next = S3;
            S3: next = S4;
            S4: next = S0;
            default: ;                   // next = st のまま。5・6・7 から出られない
        endcase
    end
    assign red    = (st == S0) || (st == S4);
    assign green  = (st == S1) || (st == S2);
    assign yellow = (st == S3);
endmodule

// (3) (1) と同じ。合成の道具に状態の符号を変えさせない印を付けた
module cycle5_keep (
    input  clk, rst, go,
    output red, yellow, green
);
    localparam [2:0] S0 = 3'd0, S1 = 3'd1, S2 = 3'd2, S3 = 3'd3, S4 = 3'd4;
    (* fsm_encoding = "none" *) reg [2:0] st;
    reg [2:0] next;
    always @(posedge clk)
        if (rst) st <= S0;
        else     st <= next;
    always @(*) begin
        next = st;
        case (st)
            S0: if (go) next = S1;
            S1: next = S2;
            S2: next = S3;
            S3: next = S4;
            S4: next = S0;
            default: next = S0;
        endcase
    end
    assign red    = (st == S0) || (st == S4);
    assign green  = (st == S1) || (st == S2);
    assign yellow = (st == S3);
endmodule

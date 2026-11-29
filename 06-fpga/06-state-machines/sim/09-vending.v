// 自動販売機 (150 円の 1 品)。10・50・100 円を受け、150 円に達したら 1 本出し、
// おつりを 50 円と 10 円で 1 クロックに 1 枚ずつ返す。金額は 10 円単位で持つ
module vending (
    input        clk,
    input        rst,
    input        c10,          // 10 円が入った (1 クロックのパルス)
    input        c50,          // 50 円
    input        c100,         // 100 円
    input        cancel,       // 返却ボタン
    output       accept,       // 1 = 投入口が開いている
    output       vend,         // 1 = 商品を 1 本出す (1 クロック)
    output       out50,        // 1 = 50 円を 1 枚返す
    output       out10,        // 1 = 10 円を 1 枚返す
    output [4:0] amount,       // 入っている金額 (10 円単位、0〜24)
    output [1:0] state
);
    localparam [4:0] PRICE = 5'd15;                 // 150 円
    localparam [1:0] COLLECT = 2'd0,                // お金を受ける
                     VEND    = 2'd1,                // 1 本出す
                     CHANGE  = 2'd2;                // おつりを返す

    reg [1:0] st, next;
    reg [4:0] amt, amt_next;

    wire [4:0] coin = (c10 ? 5'd1 : 5'd0) + (c50 ? 5'd5 : 5'd0) + (c100 ? 5'd10 : 5'd0);

    always @(posedge clk)
        if (rst) begin st <= COLLECT; amt <= 5'd0; end
        else     begin st <= next;    amt <= amt_next; end

    always @(*) begin
        next = st;
        amt_next = amt;
        case (st)
            COLLECT:
                if (amt >= PRICE)  next = VEND;            // 足りた
                else if (cancel)   next = CHANGE;          // 全部返す
                else               amt_next = amt + coin;
            VEND: begin
                amt_next = amt - PRICE;
                next = CHANGE;
            end
            CHANGE:
                if (amt >= 5'd5)      amt_next = amt - 5'd5;
                else if (amt != 5'd0) amt_next = amt - 5'd1;
                else                  next = COLLECT;
            default: begin next = COLLECT; amt_next = 5'd0; end
        endcase
    end

    assign accept = (st == COLLECT) && (amt < PRICE);
    assign vend   = (st == VEND);
    assign out50  = (st == CHANGE) && (amt >= 5'd5);
    assign out10  = (st == CHANGE) && (amt <  5'd5) && (amt != 5'd0);
    assign amount = amt;
    assign state  = st;
endmodule

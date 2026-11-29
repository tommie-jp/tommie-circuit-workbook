// gcd8.v の間違い: a == b のとき引かずに入れ替え続ける (3-13)
// start を 1 クロック 1 にすると計算を始め、終わると done を 1 クロック 1 にして y に答えを出す
module gcd8 (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       start,
    input  wire [7:0] a_in,
    input  wire [7:0] b_in,
    output reg        busy,
    output reg        done,
    output reg  [7:0] y
);
    reg [7:0] a;
    reg [7:0] b;

    always @(posedge clk) begin
        if (!rst_n) begin
            busy <= 1'b0;
            done <= 1'b0;
            y    <= 8'd0;
            a    <= 8'd0;
            b    <= 8'd0;
        end else begin
            done <= 1'b0;
            if (start && !busy) begin
                a    <= a_in;
                b    <= b_in;
                busy <= 1'b1;
            end else if (busy) begin
                if (b == 8'd0) begin          // 終わり。答えは a
                    y    <= a;
                    done <= 1'b1;
                    busy <= 1'b0;
                end else if (a > b) begin     // 間違い: >= のつもりが >
                    a <= a - b;
                end else begin                // a < b なら入れ替える
                    a <= b;
                    b <= a;
                end
            end
        end
    end
endmodule

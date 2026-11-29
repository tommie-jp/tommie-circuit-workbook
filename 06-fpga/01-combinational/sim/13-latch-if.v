// latch_bad.v  else の無い if。en が 0 の間、q は前の値を覚える (ラッチになる)
module latch_bad (
    input  wire       en,
    input  wire [3:0] d,
    output reg  [3:0] q
);
    always @(*) begin
        if (en) q = d;
    end
endmodule

// latch_two.v  else はあるが、else の側で b を書き忘れた (b だけがラッチになる)
module latch_two (
    input  wire       sel,
    input  wire [3:0] x,
    input  wire [3:0] y,
    output reg  [3:0] a,
    output reg  [3:0] b
);
    always @(*) begin
        if (sel) begin
            a = x;
            b = y;
        end else begin
            a = y;
        end
    end
endmodule

// latch_fix.v  else で 0 を入れる。どの経路でも q が決まるので、組み合わせ回路 (AND) になる
module latch_fix (
    input  wire       en,
    input  wire [3:0] d,
    output reg  [3:0] q
);
    always @(*) begin
        if (en) q = d;
        else    q = 4'd0;
    end
endmodule

// latch_cmp.v  同じ en と d を latch_bad と latch_fix に入れて並べる
module latch_cmp (
    input  wire       en,
    input  wire [3:0] d,
    output wire [3:0] q_bad,
    output wire [3:0] q_fix
);
    latch_bad u_bad (.en(en), .d(d), .q(q_bad));
    latch_fix u_fix (.en(en), .d(d), .q(q_fix));
endmodule

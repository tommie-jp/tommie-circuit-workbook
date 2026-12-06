// メモリの試験 (16 ビット): N 語に番地から作った値を書き、全部書き終えてから読み戻して比べる。
// i 番めの番地は i × STEP (21 ビットで折り返す)。STEP が奇数なら番地は重ならない
module mem_test16 #(
    parameter integer N_LOG2 = 21,          // 試す語数 = 2 の N_LOG2 乗。21 で 1 個の石の全部 (2 097 152 語)
    parameter [20:0]  STEP   = 21'd1
) (
    input             clk,
    input             rst,
    input             ready,
    output reg        req,
    output reg        we,
    output reg [20:0] addr,
    output     [15:0] wdata,
    input      [15:0] rdata,
    input             rd_ok,     // 読んだとき RWDS が正しく動いた
    input             ack,
    output reg        done,      // 試験が終わった
    output reg        fail,      // 1 語でも違った
    output reg [21:0] errors     // 違った語の数 (あふれたら止める)
);
    localparam [1:0] S_WRITE = 2'd0, S_READ = 2'd1, S_DONE = 2'd2;

    reg [1:0]  state;
    reg [21:0] i;                // 何語めか

    // 番地から作る値: 番地の下 16 ビットに、上 5 ビットと 0x5A5 を重ねて裏返す
    function [15:0] pattern(input [20:0] ad);
        pattern = ad[15:0] ^ {ad[20:16], 11'h5A5};
    endfunction

    assign wdata = pattern(addr);

    wire last = (i == (22'd1 << N_LOG2) - 22'd1);

    always @(posedge clk)
        if (rst) begin
            state <= S_WRITE; i <= 22'd0; addr <= 21'd0;
            req <= 1'b0; we <= 1'b1; done <= 1'b0; fail <= 1'b0; errors <= 22'd0;
        end else
            case (state)
                S_WRITE, S_READ:
                    if (ack) begin
                        req <= 1'b0;
                        if (state == S_READ && (rdata != pattern(addr) || !rd_ok)) begin
                            fail <= 1'b1;
                            if (!errors[21]) errors <= errors + 22'd1;
                        end
                        addr <= last ? 21'd0 : addr + STEP;
                        i    <= last ? 22'd0 : i + 22'd1;
                        if (last) begin
                            we    <= 1'b0;
                            state <= (state == S_WRITE) ? S_READ : S_DONE;
                        end
                    end else if (ready && !req)
                        req <= 1'b1;
                default: begin
                    req  <= 1'b0;
                    done <= 1'b1;
                end
            endcase
endmodule

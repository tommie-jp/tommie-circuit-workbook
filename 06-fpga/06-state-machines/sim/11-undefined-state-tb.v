// 状態のレジスタに、定義していない符号を 1 つずつ押し込み、正しい符号に戻るまでのクロックを数える。
// 合成した 2 つ (cycle5_syn・cycle5_keep_syn) は 11-undefined-state-syn.ys で作ったゲートの Verilog
module tb_undef;
    reg clk = 1'b0, rst = 1'b1, go = 1'b1;
    wire [2:0] l0, l1, l2, l3;              // {red, yellow, green}
    cycle5          d0 (.clk(clk), .rst(rst), .go(go), .red(l0[2]), .yellow(l0[1]), .green(l0[0]));
    cycle5_stay     d1 (.clk(clk), .rst(rst), .go(go), .red(l1[2]), .yellow(l1[1]), .green(l1[0]));
    cycle5_syn      d2 (.clk(clk), .rst(rst), .go(go), .red(l2[2]), .yellow(l2[1]), .green(l2[0]));
    cycle5_keep_syn d3 (.clk(clk), .rst(rst), .go(go), .red(l3[2]), .yellow(l3[1]), .green(l3[0]));

    localparam LIMIT = 50;                  // これだけ待って戻らなければ「戻らない」
    integer g, which, code, ncode, k, illegal, one, later, never, worst, dark;

    // 今の状態が定義した符号か。合成した cycle5 はワンホット (5 ビットのどれか 1 つだけ 1)
    function legal(input integer w);
        case (w)
            0: legal = d0.st <= 3'd4;
            1: legal = d1.st <= 3'd4;
            2: legal = $countones(d2.st) == 1;
            default: legal = d3.st <= 3'd4;
        endcase
    endfunction

    task poke(input integer w, input integer c);
        case (w)
            0: d0.st = c;
            1: d1.st = c;
            2: d2.st = c;
            default: d3.st = c;
        endcase
    endtask

    function [2:0] lamps(input integer w);
        case (w)
            0: lamps = l0;  1: lamps = l1;  2: lamps = l2;  default: lamps = l3;
        endcase
    endfunction

    always #5 clk = ~clk;

    initial begin
      for (g = 1; g >= 0; g = g - 1) begin
        go = g;                             // 1: go を押し続ける、0: 押さない
        $display("go = %0d", g);
        for (which = 0; which < 4; which = which + 1) begin
            ncode = (which == 2) ? 32 : 8;
            illegal = 0; one = 0; later = 0; never = 0; worst = 0; dark = 0;
            for (code = 0; code < ncode; code = code + 1) begin
                rst = 1'b1;
                @(posedge clk); #1 rst = 1'b0;
                poke(which, code);
                #1;
                if (!legal(which)) begin
                    illegal = illegal + 1;
                    if (lamps(which) == 3'b000) dark = dark + 1;      // 灯が全部消えている
                    k = 0;
                    while (!legal(which) && k < LIMIT) begin
                        @(posedge clk); #1 k = k + 1;
                    end
                    if (k >= LIMIT)  never = never + 1;
                    else if (k == 1) one = one + 1;
                    else begin later = later + 1; if (k > worst) worst = k; end
                end
            end
            $display("%-16s codes %2d, undefined %2d (all lamps off %2d): back in 1 clock %2d, later %2d (max %0d), never %2d",
                     which == 0 ? "cycle5" : which == 1 ? "cycle5_stay" : which == 2 ? "cycle5_syn" : "cycle5_keep_syn",
                     ncode, illegal, dark, one, later, worst, never);
        end
      end
        $finish;
    end
endmodule

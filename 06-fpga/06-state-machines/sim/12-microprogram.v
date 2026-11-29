// ROM で作る状態機械を 2 つ。
// (1) seq_rom: 6-4 の 1011 の検出 (ムーア型) を、番地 {状態, 入力} → {次の状態, 次の出力} の表 1 枚にした
// (2) mul_uctl: 6-8 の掛け算の制御器を、マイクロ命令の列とマイクロプログラムカウンタにした

module seq_rom (
    input        clk,
    input        rst,
    input        din,
    output reg   detect,
    output [2:0] state
);
    reg [3:0] rom [0:15];            // 語 = {次の状態 (3 ビット), 次の状態での detect}
    reg [2:0] st;

    initial begin                    // 番地 = {今の状態, din}
        rom[ 0] = 4'h0;  rom[ 1] = 4'h2;   // S0: 0 → S0, 1 → S1
        rom[ 2] = 4'h4;  rom[ 3] = 4'h2;   // S1: 0 → S2, 1 → S1
        rom[ 4] = 4'h0;  rom[ 5] = 4'h6;   // S2: 0 → S0, 1 → S3
        rom[ 6] = 4'h4;  rom[ 7] = 4'h9;   // S3: 0 → S2, 1 → S4 (detect = 1)
        rom[ 8] = 4'h4;  rom[ 9] = 4'h2;   // S4: 0 → S2, 1 → S1
        rom[10] = 4'h0;  rom[11] = 4'h0;   // 5・6・7 は使わない。S0 へ戻す
        rom[12] = 4'h0;  rom[13] = 4'h0;
        rom[14] = 4'h0;  rom[15] = 4'h0;
    end

    wire [3:0] word = rom[{st, din}];

    always @(posedge clk)
        if (rst) begin st <= 3'd0;       detect <= 1'b0;    end
        else     begin st <= word[3:1];  detect <= word[0]; end

    assign state = st;
endmodule

module mul_uctl (
    input      clk,
    input      rst,
    input      start,
    input      zero,
    output     ld,
    output     add,
    output     done
);
    // マイクロ命令 = {ld, add, done, 分かれ方 (2 ビット), 飛び先 (3 ビット)}
    localparam [1:0] NEXT  = 2'd0,   // 次の番地へ
                     JUMP  = 2'd1,   // 飛び先へ
                     WAIT  = 2'd2,   // start が 0 なら飛び先へ、1 なら次へ
                     IFZ   = 2'd3;   // zero が 1 なら飛び先へ、0 なら次へ

    reg [7:0] urom [0:7];
    reg [2:0] upc;                   // マイクロプログラムカウンタ

    initial begin                    // ld add done | 分かれ方 | 飛び先
        urom[0] = 8'b000_10_000;     // IDLE: WAIT。start が 0 なら 0 に留まる
        urom[1] = 8'b100_00_000;     // LOAD: ld。NEXT
        urom[2] = 8'b000_11_100;     // TEST: IFZ。残りが 0 なら 4 (DONE) へ
        urom[3] = 8'b010_01_010;     // ADD:  add。JUMP で 2 (TEST) へ
        urom[4] = 8'b001_01_000;     // DONE: done。JUMP で 0 (IDLE) へ
        urom[5] = 8'b000_01_000;     // 5・6・7 は使わない。0 へ
        urom[6] = 8'b000_01_000;
        urom[7] = 8'b000_01_000;
    end

    wire [7:0] ui   = urom[upc];
    wire [1:0] how  = ui[4:3];
    wire [2:0] dest = ui[2:0];
    reg        take;                 // 飛ぶか

    always @(*)
        case (how)
            NEXT:    take = 1'b0;
            JUMP:    take = 1'b1;
            WAIT:    take = !start;
            IFZ:     take = zero;
        endcase

    always @(posedge clk)
        if (rst) upc <= 3'd0;
        else     upc <= take ? dest : upc + 3'd1;

    assign ld   = ui[7];
    assign add  = ui[6];
    assign done = ui[5];
endmodule

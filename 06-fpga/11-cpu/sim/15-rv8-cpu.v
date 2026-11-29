// rv_cpu.v (自作 8 命令版)  ADDI・LBU・SW・BEQ に LUI・JAL・JALR・BNE を足した RV32I (11-15)。口は 11-14 と同じ
// 1 命令は 取り出し (S_FETCH) → 実行 (S_EXEC) → メモリの読み書き (S_MEM、LBU と SW だけ) の順に進む
// ほかの命令に当たったら S_TRAP で止まり、trap を 1 にする
module rv_cpu (
    input  wire        clk,
    input  wire        resetn,     // 0 でリセット (PC = 0)
    output wire        mem_valid,
    output wire        mem_instr,
    input  wire        mem_ready,
    output wire [31:0] mem_addr,
    output wire [31:0] mem_wdata,
    output wire [3:0]  mem_wstrb,
    input  wire [31:0] mem_rdata,
    output wire        trap
);
    localparam [1:0] S_FETCH = 2'd0, S_EXEC = 2'd1, S_MEM = 2'd2, S_TRAP = 2'd3;

    reg [1:0]  state;
    reg [31:0] pc, ir, addr;
    reg [31:0] regs [0:31];        // x0〜x31。x0 は読むといつも 0 (書かない)

    // 命令を切り分ける。opcode は下の 7 ビット、funct3 は 14〜12 ビット
    wire [6:0] opcode = ir[6:0];
    wire [2:0] funct3 = ir[14:12];
    wire [4:0] rd     = ir[11:7];
    wire [4:0] rs1    = ir[19:15];
    wire [4:0] rs2    = ir[24:20];
    wire is_addi = (opcode == 7'b0010011) && (funct3 == 3'b000);
    wire is_lbu  = (opcode == 7'b0000011) && (funct3 == 3'b100);
    wire is_sw   = (opcode == 7'b0100011) && (funct3 == 3'b010);
    wire is_beq  = (opcode == 7'b1100011) && (funct3 == 3'b000);
    wire is_bne  = (opcode == 7'b1100011) && (funct3 == 3'b001);   // ここから 4 つが足した命令
    wire is_lui  = (opcode == 7'b0110111);
    wire is_jal  = (opcode == 7'b1101111);
    wire is_jalr = (opcode == 7'b1100111) && (funct3 == 3'b000);

    // 即値。どの形も、命令の最上位のビット (ir[31]) が符号
    wire [31:0] imm_i = {{20{ir[31]}}, ir[31:20]};                               // ADDI・LBU・JALR
    wire [31:0] imm_s = {{20{ir[31]}}, ir[31:25], ir[11:7]};                     // SW
    wire [31:0] imm_b = {{19{ir[31]}}, ir[31], ir[7], ir[30:25], ir[11:8], 1'b0}; // BEQ・BNE
    wire [31:0] imm_u = {ir[31:12], 12'd0};                                      // LUI (上の 20 ビット)
    wire [31:0] imm_j = {{11{ir[31]}}, ir[31], ir[19:12], ir[20], ir[30:21], 1'b0}; // JAL

    wire [31:0] a   = (rs1 == 5'd0) ? 32'd0 : regs[rs1];
    wire [31:0] b   = (rs2 == 5'd0) ? 32'd0 : regs[rs2];
    wire [31:0] sum = a + (is_sw ? imm_s : imm_i);       // ADDI の結果。LBU と SW では番地、JALR では飛び先
    wire        take   = (is_beq && (a == b)) || (is_bne && (a != b));
    wire [31:0] pc_4   = pc + 32'd4;                     // 次の命令。JAL と JALR は、これを戻り先として rd に書く
    wire [31:0] pc_rel = pc + (is_jal ? imm_j : imm_b);  // PC からの差で飛ぶ先
    wire [31:0] pc_nxt = is_jalr ? {sum[31:1], 1'b0}     // JALR: レジスタ + 即値。最下位のビットは 0 にする
                       : (is_jal || take) ? pc_rel : pc_4;
    // 実行のクロックでレジスタに書く命令と、その値
    wire        wr_exec = is_addi || is_lui || is_jal || is_jalr;
    wire [31:0] wd_exec = is_addi ? sum : is_lui ? imm_u : pc_4;

    assign mem_valid = (state == S_FETCH) || (state == S_MEM);
    assign mem_instr = (state == S_FETCH);
    assign mem_addr  = (state == S_FETCH) ? pc : {addr[31:2], 2'b00};   // 読み書きは語の単位
    assign mem_wdata = b;
    assign mem_wstrb = (state == S_MEM && is_sw) ? 4'b1111 : 4'b0000;
    assign trap      = (state == S_TRAP);

    // LBU: 読んだ語から、番地の下 2 ビットで 1 バイトを選ぶ (下の番地が下の桁 = リトルエンディアン)
    wire [31:0] lbu_val = {24'd0, mem_rdata[{addr[1:0], 3'b000} +: 8]};

    // 終えた命令の記録 (試験台が PicoRV32 の rvfi_* と突き合わせる)
    /* verilator lint_off UNUSEDSIGNAL */
    reg        ret_valid;
    reg [31:0] ret_pc, ret_insn, ret_wdata;
    reg [4:0]  ret_rd;
    /* verilator lint_on UNUSEDSIGNAL */

    always @(posedge clk) begin
        ret_valid <= 1'b0;
        if (!resetn) begin
            state <= S_FETCH; pc <= 32'd0; ir <= 32'd0; addr <= 32'd0;
            ret_pc <= 32'd0; ret_insn <= 32'd0; ret_rd <= 5'd0; ret_wdata <= 32'd0;
        end else case (state)
            S_FETCH: if (mem_ready) begin ir <= mem_rdata; state <= S_EXEC; end
            S_EXEC: begin
                ret_pc <= pc; ret_insn <= ir; ret_rd <= 5'd0; ret_wdata <= 32'd0;
                if (wr_exec) begin
                    if (rd != 5'd0) begin regs[rd] <= wd_exec; ret_rd <= rd; ret_wdata <= wd_exec; end
                    pc <= pc_nxt; state <= S_FETCH; ret_valid <= 1'b1;
                end else if (is_beq || is_bne) begin
                    pc <= pc_nxt; state <= S_FETCH; ret_valid <= 1'b1;
                end else if (is_lbu || (is_sw && sum[1:0] == 2'b00)) begin
                    addr <= sum; state <= S_MEM;
                end else begin
                    state <= S_TRAP; ret_valid <= 1'b1;      // 知らない命令、語の境に無い SW
                end
            end
            S_MEM: if (mem_ready) begin
                if (is_lbu && rd != 5'd0) begin regs[rd] <= lbu_val; ret_rd <= rd; ret_wdata <= lbu_val; end
                pc <= pc_nxt; state <= S_FETCH; ret_valid <= 1'b1;
            end
            default: ;                                       // S_TRAP: リセットまで止まる
        endcase
    end
endmodule

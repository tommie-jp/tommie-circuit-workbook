// エンベロープ (音量の時間変化)。標本ごと (tick) に 1 回動く。音量 level は 0〜65 535 (65 535 で波をそのまま出す)。
//   - trig が 1 の標本で立ち上がり (ATTACK) に入る。音量は 0 に戻さず、今の値から上げる (鳴っている音を切らない)
//   - 立ち上がり: 毎標本 atk を足し、65 535 に届いたら減衰 (DECAY) へ
//   - 減衰: 毎標本 (level - sus) の 1/2^dec を引く。sus へ指数で近づく。時定数は 2^dec 標本
//   - gate が 0 になったら離した後 (RELEASE): 毎標本 level の 1/2^rel を引き、0 へ指数で近づく
// 引数 (atk・dec・sus・rel) はポートにして、曲ごと・音色ごとに替えられるようにしてある
//
// env_step は 1 標本ぶんの計算だけ (状態を持たない)。8-35 は 1 つの env_step を声部の数だけ順に使い回す (時分割)
module env_step (
    input      [1:0]  st,              // 今の段 (0 = RELEASE、1 = ATTACK、2 = DECAY)
    input      [15:0] level,           // 今の音量
    input             trig,            // 音の鳴り始め
    input             gate,            // 1 の間は鳴らしている
    input      [15:0] atk,             // 立ち上がりで毎標本足す量
    input      [3:0]  dec,             // 減衰の時定数 2^dec 標本
    input      [15:0] sus,             // 減衰が近づく値 (保持の音量)
    input      [3:0]  rel,             // 離した後の時定数 2^rel 標本
    output reg [1:0]  st_n,            // 次の標本の段
    output reg [15:0] level_n          // 次の標本の音量
);
    localparam [1:0] RELEASE = 2'd0, ATTACK = 2'd1, DECAY = 2'd2;
    wire [16:0] up    = {1'b0, level} + {1'b0, atk};
    wire [15:0] above = (level > sus) ? level - sus : 16'd0;
    wire [15:0] fall  = level >> rel;

    always @* begin
        st_n = st; level_n = level;
        if (trig)
            st_n = ATTACK;
        else case (st)
            ATTACK:
                if (!gate) st_n = RELEASE;
                else if (up[16]) begin level_n = 16'hFFFF; st_n = DECAY; end
                else level_n = up[15:0];
            DECAY:
                if (!gate) st_n = RELEASE;
                else level_n = level - (above >> dec);
            default:                           // RELEASE。1/2^rel が 0 になったら 1 ずつ引いて 0 で止める
                if (fall != 16'd0) level_n = level - fall;
                else if (level != 16'd0) level_n = level - 16'd1;
        endcase
    end
endmodule

// 1 声部ぶんのエンベロープ (8-32〜8-34)。env_step に、段と音量のレジスタを付けた物
module envelope (
    input             clk,
    input             clr,             // 1 の間、音量を 0 にして止める (S2)
    input             tick,            // 1 標本に 1 回
    input             trig,
    input             gate,
    input      [15:0] atk,
    input      [3:0]  dec,
    input      [15:0] sus,
    input      [3:0]  rel,
    output reg [15:0] level
);
    reg  [1:0]  st;
    wire [1:0]  st_n;
    wire [15:0] level_n;
    initial begin st = 2'd0; level = 16'd0; end

    env_step u_step (.st(st), .level(level), .trig(trig), .gate(gate),
                     .atk(atk), .dec(dec), .sus(sus), .rel(rel), .st_n(st_n), .level_n(level_n));

    always @(posedge clk) begin
        if (clr) begin
            st <= 2'd0; level <= 16'd0;
        end else if (tick) begin
            st <= st_n; level <= level_n;
        end
    end
endmodule

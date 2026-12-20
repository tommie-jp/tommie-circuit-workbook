// エンベロープ (音量の時間変化)。標本ごと (tick) に 1 回動く。音量 level は 0〜65 535 (65 535 で波をそのまま出す)。
//   - trig が 1 の標本で立ち上がり (ATTACK) に入る。音量は 0 に戻さず、今の値から上げる (鳴っている音を切らない)
//   - 立ち上がり: 毎標本 atk を足し、65 535 に届いたら減衰 (DECAY) へ
//   - 減衰: 毎標本 (level - sus) の 1/2^dec を引く。sus へ指数で近づく。時定数は 2^dec 標本
//   - gate が 0 になったら離した後 (RELEASE): 毎標本 level の 1/2^rel を引き、0 へ指数で近づく
//   - 音量は下に 16 ビットの小数を足した 32 ビットで計算する。16 ビットのままだと、(level - sus) が 2^dec より小さくなった所で
//     引く量が 0 になり、減衰が止まる (dec = 15・sus = 0 なら -6 dB で止まる)。小数があれば、差が 0.5 LSB を切るまで減る
// 引数 (atk・dec・sus・rel) はポートにして、曲ごと・音色ごとに替えられるようにしてある
//
// env_step は 1 標本ぶんの計算だけ (状態を持たない)。8-36 は 1 つの env_step を声部の数だけ順に使い回す (時分割)
module env_step (
    input      [1:0]  st,              // 今の段 (0 = RELEASE、1 = ATTACK、2 = DECAY)
    input      [31:0] level,           // 今の音量 (上 16 ビットが整数、下 16 ビットが小数)
    input             trig,            // 音の鳴り始め
    input             gate,            // 1 の間は鳴らしている
    input      [15:0] atk,             // 立ち上がりで毎標本足す量
    input      [3:0]  dec,             // 減衰の時定数 2^dec 標本
    input      [15:0] sus,             // 減衰が近づく値 (保持の音量)
    input      [3:0]  rel,             // 離した後の時定数 2^rel 標本
    output reg [1:0]  st_n,            // 次の標本の段
    output reg [31:0] level_n          // 次の標本の音量
);
    localparam [1:0] RELEASE = 2'd0, ATTACK = 2'd1, DECAY = 2'd2;
    wire [32:0] up    = {1'b0, level} + {1'b0, atk, 16'd0};
    wire [31:0] above = (level > {sus, 16'd0}) ? level - {sus, 16'd0} : 32'd0;
    wire [31:0] fall  = level >> rel;

    always @* begin
        st_n = st; level_n = level;
        if (trig)
            st_n = ATTACK;
        else case (st)
            ATTACK:
                if (!gate) st_n = RELEASE;
                else if (up[32]) begin level_n = 32'hFFFF_0000; st_n = DECAY; end
                else level_n = up[31:0];
            DECAY:
                if (!gate) st_n = RELEASE;
                else level_n = level - (above >> dec);
            default:                           // RELEASE。level >> rel が 0 になったら (ごく小さい音量) 0 にする
                level_n = (fall != 32'd0) ? level - fall : 32'd0;
        endcase
    end
endmodule

// 1 声部ぶんのエンベロープ (8-33〜8-35)。env_step に、段と音量のレジスタを付けた物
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
    output     [15:0] level            // 音量の整数の部分
);
    reg  [1:0]  st;
    reg  [31:0] lv;                    // 小数つきの音量
    wire [1:0]  st_n;
    wire [31:0] level_n;
    initial begin st = 2'd0; lv = 32'd0; end

    env_step u_step (.st(st), .level(lv), .trig(trig), .gate(gate),
                     .atk(atk), .dec(dec), .sus(sus), .rel(rel), .st_n(st_n), .level_n(level_n));

    always @(posedge clk) begin
        if (clr) begin
            st <= 2'd0; lv <= 32'd0;
        end else if (tick) begin
            st <= st_n; lv <= level_n;
        end
    end
    assign level = lv[31:16];
endmodule

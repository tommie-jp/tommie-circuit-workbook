// エンベロープ (音量の時間変化)。標本ごと (tick) に 1 回動く。音量 level は 0〜65 535 (65 535 で波をそのまま出す)。
//   - trig が 1 の標本で立ち上がり (ATTACK) に入る。音量は 0 に戻さず、今の値から上げる (鳴っている音を切らない)
//   - 立ち上がり: 毎標本 atk を足し、65 535 に届いたら減衰 (DECAY) へ
//   - 減衰: 毎標本 (level - sus) の 1/2^dec を引く。sus へ指数で近づく。時定数は 2^dec 標本
//   - gate が 0 になったら離した後 (RELEASE): 毎標本 level の 1/2^rel を引き、0 へ指数で近づく
// 引数 (atk・dec・sus・rel) はポートにして、曲ごと・音色ごとに替えられるようにしてある (8-36)
module envelope (
    input             clk,
    input             clr,             // 1 の間、音量を 0 にして止める (S2)
    input             tick,            // 1 標本に 1 回
    input             trig,            // 音の鳴り始め
    input             gate,            // 1 の間は鳴らしている
    input      [15:0] atk,             // 立ち上がりで毎標本足す量
    input      [3:0]  dec,             // 減衰の時定数 2^dec 標本
    input      [15:0] sus,             // 減衰が近づく値 (保持の音量)
    input      [3:0]  rel,             // 離した後の時定数 2^rel 標本
    output reg [15:0] level
);
    localparam [1:0] RELEASE = 2'd0, ATTACK = 2'd1, DECAY = 2'd2;
    reg [1:0] st;
    initial begin st = RELEASE; level = 16'd0; end

    wire [16:0] up    = {1'b0, level} + {1'b0, atk};
    wire [15:0] above = (level > sus) ? level - sus : 16'd0;
    wire [15:0] fall  = level >> rel;

    always @(posedge clk) begin
        if (clr) begin
            st <= RELEASE; level <= 16'd0;
        end else if (tick) begin
            if (trig)
                st <= ATTACK;
            else case (st)
                ATTACK:
                    if (!gate) st <= RELEASE;
                    else if (up[16]) begin level <= 16'hFFFF; st <= DECAY; end
                    else level <= up[15:0];
                DECAY:
                    if (!gate) st <= RELEASE;
                    else level <= level - (above >> dec);
                default:                           // RELEASE。1/2^rel が 0 になったら 1 ずつ引いて 0 で止める
                    if (fall != 16'd0) level <= level - fall;
                    else if (level != 16'd0) level <= level - 16'd1;
            endcase
        end
    end
endmodule

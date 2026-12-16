`timescale 1ns / 1ps
// シミュレーション用の GW_JTAG と BUFG。実機で見た並びに合わせた (tdi が 1 クロック遅れる。sc が Capture と Shift を兼ねる)
module GW_JTAG (
    input  tck_pad_i, tms_pad_i, tdi_pad_i, tdo_er1_i, tdo_er2_i,
    output tdo_pad_o, output reg tck_o, tdi_o, output test_logic_reset_o, run_test_idle_er1_o, run_test_idle_er2_o,
    output reg shift_dr_capture_dr_o, output pause_dr_o, output reg update_dr_o, enable_er1_o, enable_er2_o);
    initial {tck_o, tdi_o, shift_dr_capture_dr_o, update_dr_o, enable_er1_o, enable_er2_o} = 6'd0;
    task scan(input is_er2, input integer bits, input [39:0] send, output [39:0] got);
        integer i;
        begin
            got = 40'd0;
            enable_er1_o = !is_er2; enable_er2_o = is_er2;
            for (i = 0; i < bits + 6; i = i + 1) begin
                #83 tck_o = 1'b1;
                #1  shift_dr_capture_dr_o = (i < bits);
                    tdi_o = (i >= 1 && i <= bits) ? send[i - 1] : 1'b0;
                    update_dr_o = (i == bits + 2);
                #82 tck_o = 1'b0;
                #1  if (i < bits) got[i] = is_er2 ? tdo_er2_i : tdo_er1_i;
            end
        end
    endtask
endmodule
module BUFG (input I, output O);
    assign O = I;
endmodule

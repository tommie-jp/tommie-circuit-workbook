create_clock -period 37.037 -name clk_a [get_nets {pll.clock_in}]
create_clock -period 98.765 -name clk_b [get_nets {clk_b}]
set_false_path -from [get_nets {u_tog.tog_a}] -to [get_nets {u_tog.s_b[0]}]

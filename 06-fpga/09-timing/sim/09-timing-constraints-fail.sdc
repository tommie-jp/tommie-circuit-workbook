create_clock -period 2.5 -name clk_a [get_nets {pll.clock_in}]
create_clock -period 98.765 -name clk_b [get_nets {clk_b}]

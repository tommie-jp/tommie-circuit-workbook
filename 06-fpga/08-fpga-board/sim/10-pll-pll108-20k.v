// Tang Nano 20K (GW2AR-18 C8/I7) 用。gowin_pll -d "GW2AR-18 C8/I7" -i 27 -o 108 -f pll108.v -m pll108 の出力 (9K と違うのは ODIV_SEL と VCO だけ)
module pll108(
        input  clock_in,
        output clock_out,
        output locked
    );

    rPLL #(
        .FCLKIN("27.0"),
        .IDIV_SEL(0), // -> PFD = 27.0 MHz (range: 3-500 MHz)
        .FBDIV_SEL(3), // -> CLKOUT = 108.0 MHz (range: 3.90625-625 MHz)
        .ODIV_SEL(8) // -> VCO = 864.0 MHz (range: 500-1250 MHz)
    ) pll (.CLKOUTP(), .CLKOUTD(), .CLKOUTD3(), .RESET(1'b0), .RESET_P(1'b0), .CLKFB(1'b0), .FBDSEL(6'b0), .IDSEL(6'b0), .ODSEL(6'b0), .PSDA(4'b0), .DUTYDA(4'b0), .FDLY(4'b0),
        .CLKIN(clock_in), // 27.0 MHz
        .CLKOUT(clock_out), // 108.0 MHz
        .LOCK(locked)
    );

endmodule

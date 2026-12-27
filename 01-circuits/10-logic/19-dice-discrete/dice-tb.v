// 10-19 のおまけの図1 (74HC の電子サイコロ) をゲートの単位で書いたテストベンチ。時間の単位は us。
`timescale 1us/1ns
module dff(input d,clk,pre_n,clr_n, output reg q, output qn);  // 74HC74 (20 ns)
  assign qn=~q; initial q=0;
  always @(posedge clk or negedge pre_n or negedge clr_n)
    if(!clr_n) q<=#0.02 0; else if(!pre_n) q<=#0.02 1; else q<=#0.02 d;
endmodule
module tb;
  parameter real R26=47e3; parameter real VTH=2.5;
  parameter real P1=50000, P2=450000, W=80000, TEND=720000;
  // 発振: R2 C1 ln3 の半周期 (理想しきい値)
  reg osc=0; real half; initial begin half=10e3*470e-9*$ln(3.0)*1e6; forever #(half) osc=~osc; end
  // SW, R3, C8, R4, R26, U1C, U1D
  reg sw=0; real vc=0, vin=0, vo; reg s=0;
  initial begin #(P1) sw=1; #(W) sw=0; #(P2-P1-W) sw=1; #(W) sw=0; end
  always #10 begin vo=s?5.0:0.0;
    if(sw) vc=5.0; else vc=vc+(-vc/10e3+(vo-vc)/(10e3+R26))/10e-6*10e-6;
    vin=vc+(vo-vc)*10e3/(10e3+R26); s=(vin>VTH); end
  supply1 V;
  wire q1,nq1,q2,nq2,q3,nq3,q4,nq4,w6,ck,a4,b4,rst,a5,bf,ag,ce;
  dff U2A(nq1,s,V,V,q1,nq1);
  nand #0.01 U6A(w6,osc,q1); not #0.01 U1E(ck,w6);
  dff U2B(nq2,ck,V,rst,q2,nq2); dff U3A(nq3,nq2,V,rst,q3,nq3); dff U3B(nq4,nq3,V,rst,q4,nq4);
  nand #0.01 U4A(a4,q3,q4); nand #0.01 U4B(b4,a4,rst); nand #0.01 U4C(rst,b4,ck);
  nand #0.01 U5A(a5,q2,q4); nand #0.01 U5B(bf,a5,a5);
  nand #0.01 U5C(ag,nq3,nq4); nand #0.01 U5D(ce,nq4,nq2);
  wire d=nq2;
  // 目ごとに点く LED を数え、1 周の時間を測る (CK の H の真ん中で見る)
  integer n=0; real t0=0;
  always @(posedge ck) if($realtime>150000 && n<7) begin #1000;
    if(n>0 || {q4,q3,q2}==0) begin
      if(n<6) $display("count=%0d  d=%b ag=%b ce=%b bf=%b  LED %0d 個",{q4,q3,q2},d,ag,ce,bf,d+2*ag+2*ce+2*bf);
      else $display("1 周 %.1f ms",($realtime-t0)/1000);
      if(n==0) t0=$realtime; n=n+1; end end
  initial begin #(P2-1000) $display("R26=%0.0f k: 2 回めの押しの前 S=%b Q1=%b",R26/1000,s,q1);
    #(W+1000) $display("R26=%0.0f k: 2 回めの押しの後 Q1=%b",R26/1000,q1);
    #(TEND-P2-W) $finish; end
endmodule

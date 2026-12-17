`timescale 1ns/1ps
module tb_ram_full;
  reg [7:0] d,d1,d2; reg [6:0] a,a1,a2; reg we,we1,we2,clk,clk1,clk2; wire [7:0] q,q1,q2,r1,r2,t1,t2;
  reg [7:0] ref [0:127]; integer i,e,seed; reg [7:0] v1,v2;
  ram_single    s(.q(q),.a(a),.d(d),.we(we),.clk(clk));
  ram_dual      dd(.q1(r1),.a1(a1),.d1(d1),.we1(we1),.clk1(clk1),.q2(r2),.a2(a2),.d2(d2),.we2(we2),.clk2(clk2));
  ram_true_dual tt(.q1(t1),.a1(a1),.d1(d1),.we1(we1),.q2(t2),.a2(a2),.d2(d2),.we2(we2),.clk(clk));
  initial begin clk=0; forever #5 clk=~clk; end
  initial begin clk1=0; forever #5 clk1=~clk1; end
  initial begin clk2=0; forever #7 clk2=~clk2; end
  initial begin
    seed=126; we=0;we1=0;we2=0;
    // single: all 128 random, read back
    e=0; for(i=0;i<128;i=i+1) begin @(negedge clk); a=i; d=$random(seed); ref[i]=d; we=1; end @(negedge clk); we=0;
    for(i=0;i<128;i=i+1) begin a=i; #1; if(q!==ref[i]) e=e+1; end
    $display("single: write+read all 128: %0d errors",e);
    // dual: port1 writes all on clk1, port2 reads; port2 writes all on clk2, port1 reads
    e=0; for(i=0;i<128;i=i+1) begin @(negedge clk1); a1=i; d1=$random(seed); ref[i]=d1; we1=1; end @(negedge clk1); we1=0;
    for(i=0;i<128;i=i+1) begin a2=i; #1; if(r2!==ref[i]) e=e+1; end
    $display("dual: p1 write, p2 read all 128: %0d errors",e);
    e=0; for(i=0;i<128;i=i+1) begin @(negedge clk2); a2=i; d2=$random(seed); ref[i]=d2; we2=1; end @(negedge clk2); we2=0;
    for(i=0;i<128;i=i+1) begin a1=i; #1; if(r1!==ref[i]) e=e+1; end
    $display("dual: p2 write, p1 read all 128: %0d errors",e);
    // true dual: p1 even, p2 odd at the same time; both read all
    e=0; for(i=0;i<64;i=i+1) begin @(negedge clk); a1=2*i; d1=$random(seed); ref[2*i]=d1; a2=2*i+1; d2=$random(seed); ref[2*i+1]=d2; we1=1; we2=1; end @(negedge clk); we1=0; we2=0;
    for(i=0;i<128;i=i+1) begin a1=i; a2=127-i; #1; if(t1!==ref[i] || t2!==ref[127-i]) e=e+1; end
    $display("true: simultaneous writes, both read all 128: %0d errors",e);
    e=0; for(i=0;i<128;i=i+1) begin @(negedge clk); a1=i; a2=i; v1=$random(seed); v2=~v1; d1=v1; d2=v2; ref[i]=v1; we1=1; we2=1; end @(negedge clk); we1=0; we2=0;
    for(i=0;i<128;i=i+1) begin a2=i; #1; if(t2!==ref[i]) e=e+1; end
    $display("true: same-address writes, port 1 wins at all 128: %0d errors",e);
    $finish;
  end
endmodule

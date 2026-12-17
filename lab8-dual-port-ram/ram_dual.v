`timescale 1ns/1ps
module ram_dual(q1, a1, d1, we1, clk1,
                q2, a2, d2, we2, clk2);

    output [7:0] q1;
    input  [7:0] d1;
    input  [6:0] a1;
    input        we1, clk1;

    output [7:0] q2;
    input  [7:0] d2;
    input  [6:0] a2;
    input        we2, clk2;

    reg [7:0] mem [127:0];   //shared mem


    assign q1 = mem[a1];
    assign q2 = mem[a2];

    always @(posedge clk1) begin
        if (we1)
            mem[a1] <= d1;
    end

    always @(posedge clk2) begin
        if (we2)
            mem[a2] <= d2;
    end
endmodule

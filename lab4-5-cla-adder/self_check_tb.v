`timescale 1ns / 1ps

module self_check_tb();

    reg [3:0] A;
    reg [3:0] B;
    reg Ci;

    wire [3:0] S;
    wire Co;
    wire PG;
    wire GG;

    CLA4 dut (.A(A), .B(B), .Ci(Ci), .S(S), .Co(Co),.PG(PG), .GG(GG));

    initial begin

        A = 4'b0000; B = 4'b0001; Ci = 1'b0; #10;
        if (S !== 4'b0001 || Co !== 1'b0 || PG !== 1'b0 || GG !== 1'b0)
            $display("0 + 1 + 0 failed");
        A = 4'b0101; B = 4'b0011; Ci = 1'b0; #10;
        if (S !== 4'b1000 || Co !== 1'b0 || PG !== 1'b0 || GG !== 1'b0)
            $display("5 + 3 + 0 failed");
        A = 4'b1111; B = 4'b1110; Ci = 1'b0; #10;
        if (S !== 4'b1101 || Co !== 1'b1 || PG !== 1'b0 || GG !== 1'b1)
            $display("15 + 14 + 0 failed");
        A = 4'b1111; B = 4'b0000; Ci = 1'b1; #10;
        if (S !== 4'b0000 || Co !== 1'b1 || PG !== 1'b1 || GG !== 1'b0)
            $display("15 + 0 + 1 failed");
            $finish;
    end
endmodule
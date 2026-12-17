`timescale 1ns / 1ps

module testVec_tb();
    reg clk, reset;
    reg [3:0] A;
    reg [3:0] B;
    reg Ci;
    reg [3:0] S_expected;
    reg Co_expected;
    reg PG_expected;
    reg GG_expected;
    wire [3:0] S;
    wire Co;
    wire PG;
    wire GG;
    reg [31:0] vectornum;
    reg [31:0] errors;
    reg [15:0] testvectors [10000:0];

    CLA4 dut (.A(A), .B(B), .Ci(Ci), .S(S), .Co(Co), .PG(PG), .GG(GG));

    always begin
        clk = 1; #5; clk = 0; #5;
    end

    initial begin
        $readmemb("test_vector.tv", testvectors);
        vectornum = 0; errors = 0;
        reset = 1; #27; reset = 0;
    end

    always @(posedge clk) begin
        #1; 
        {A, B, Ci, S_expected, Co_expected, PG_expected, GG_expected} = testvectors[vectornum];
    end

    always @(negedge clk) begin
        if (!reset) begin 
            if ((S !== S_expected) || (Co !== Co_expected) || (PG !== PG_expected) || (GG !== GG_expected)) begin
                $display("Error: inputs A=%b B=%b Ci=%b", A, B, Ci);
                $display("  outputs = S=%b Co=%b PG=%b GG=%b", S, Co, PG, GG);
                errors = errors + 1;
            end
            vectornum = vectornum + 1;

            if (testvectors[vectornum] === 16'bx) begin
                $display("%d tests completed with %d errors", vectornum, errors);
                $finish;
            end
        end
    end
endmodule
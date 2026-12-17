`timescale 1ns / 1ps

module VendingMachineTB();
    
    localparam TV_FILE = "test_vector.tv";

    reg        clk, reset;
    reg        nickel, dime, quarter;
    wire       dispense, returnNickel, returnDime, returnTwoDimes;
    wire [2:0] stateOut;
    reg  [3:0] expected;
    reg [31:0] vectornum, errors, numvectors;
    reg  [6:0] testvectors[0:255];

    VendingMachineSim dut(clk, reset, nickel, dime, quarter,
                          dispense, returnNickel, returnDime, returnTwoDimes, stateOut);

    always begin
        clk = 1; #5; clk = 0; #5;
    end

    initial begin
        for (numvectors = 0; numvectors < 256; numvectors = numvectors + 1)
            testvectors[numvectors] = 7'bx;
        $readmemb(TV_FILE, testvectors);
        numvectors = 0;
        while (numvectors < 256 && (^testvectors[numvectors] !== 1'bx))
            numvectors = numvectors + 1;
        if (numvectors == 0) begin
            $finish;
        end
        vectornum = 0; errors = 0;
        reset = 1; #22; reset = 0;
    end

    always @(posedge clk) begin
        #1;
        if (vectornum < numvectors)
            {nickel, dime, quarter, expected} = testvectors[vectornum];
    end

    always @(negedge clk) begin
        if (~reset && numvectors != 0) begin
            if ({dispense, returnNickel, returnDime, returnTwoDimes} !== expected) begin
                $display("ERROR vector %0d: inputs N,D,Q=%b%b%b  outputs=%b  expected=%b",
                         vectornum, nickel, dime, quarter,
                         {dispense, returnNickel, returnDime, returnTwoDimes}, expected);
                errors = errors + 1;
            end
            vectornum = vectornum + 1;
            if (vectornum == numvectors) begin
                $display("%0d tests completed with %0d errors", vectornum, errors);
                $finish;
            end
        end
    end
endmodule
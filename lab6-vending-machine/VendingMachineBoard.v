`timescale 1ns / 1ps

module VendingMachineBoard(
    input        clk,
    input  [2:0] sw,
    input        btnC,
    input        btnU,
    output [3:0] led
);
    wire insertLevel, reset;
    Debounce dbInsert(clk, btnC, insertLevel);
    Debounce dbReset (clk, btnU, reset);

    reg insertPrev = 0;
    always @(posedge clk) insertPrev <= insertLevel;
    wire insert = insertLevel & ~insertPrev;

    reg [2:0] sw1 = 0, sw2 = 0;
    always @(posedge clk) begin sw1 <= sw; sw2 <= sw1; end

    wire nickel  = insert & sw2[0];
    wire dime    = insert & sw2[1];
    wire quarter = insert & sw2[2];

    wire dispense, returnNickel, returnDime, returnTwoDimes;
    wire [2:0] state;
    VendingMachineSim fsm(clk, reset, nickel, dime, quarter,
                          dispense, returnNickel, returnDime, returnTwoDimes, state);

    reg [3:0] held = 0;
    always @(posedge clk)
        if (reset)                         held <= 0;
        else if (dispense)                 held <= {dispense, returnNickel, returnDime, returnTwoDimes};
        else if (nickel | dime | quarter)  held <= 0;

    assign led = held;
endmodule


module Debounce #(parameter N = 1_000_000)
(
    input  clk,
    input  noisy,
    output reg clean
);
    reg s1 = 0, s2 = 0;
    reg [31:0] count = 0;
    initial clean = 0;
    always @(posedge clk) begin
        s1 <= noisy;
        s2 <= s1;
        if (s2 == clean)
            count <= 0;
        else if (count == N - 1) begin
            clean <= s2;
            count <= 0;
        end else
            count <= count + 1;
    end
endmodule
`timescale 1ns / 1ps

module VendingMachineSim(
    input  clk,
    input  reset,         
    input  nickel,
    input  dime,
    input  quarter,
    output reg dispense,
    output reg returnNickel,
    output reg returnDime,
    output reg returnTwoDimes,
    output [2:0] stateOut  
);

    localparam S0 = 3'b000;   
    localparam S1 = 3'b001;  
    localparam S2 = 3'b010;  
    localparam S3 = 3'b011;  
    localparam S4 = 3'b100;  

    reg [2:0] state, nextstate;
    assign stateOut = state;

    always @(posedge clk or posedge reset)begin
        if (reset) 
            state <= S0;
        else       
            state <= nextstate;
    end
    
    always @(*) begin
        nextstate = state;     
        dispense = 1'b0;
        returnNickel = 1'b0;
        returnDime  = 1'b0;
        returnTwoDimes = 1'b0;
        case (state)
            S0: begin
                if (nickel)  nextstate = S1;
                else if (dime)  nextstate = S2;
                else if (quarter) begin 
                    nextstate = S0; 
                    dispense = 1'b1; 
                end                    
            end
            S1: begin
                if (nickel)  nextstate = S2;
                else if (dime) nextstate = S3;
                else if (quarter) begin 
                    nextstate = S0; 
                    dispense = 1'b1; 
                    returnNickel = 1'b1; 
                end   
            end
            S2: begin
                if (nickel)   nextstate = S3;
                else if (dime)  nextstate = S4;
                else if (quarter) begin 
                    nextstate = S0; 
                    dispense = 1'b1; 
                    returnDime = 1'b1; 
                end   
            end
            S3: begin
                if (nickel) nextstate = S4;
                else if (dime)  begin 
                    nextstate = S0; 
                    dispense = 1'b1; 
                end                      
                else if (quarter) begin 
                    nextstate = S0; 
                    dispense = 1'b1; 
                    returnDime = 1'b1; 
                    returnNickel = 1'b1; 
                end 
            end
            S4: begin
                if (nickel) begin 
                    nextstate = S0; 
                    dispense = 1'b1; 
                end                    
                else if (dime) begin 
                    nextstate = S0; 
                    dispense = 1'b1; 
                    returnNickel = 1'b1; 
                end   
                else if (quarter) begin 
                    nextstate = S0; 
                    dispense = 1'b1; 
                    returnTwoDimes = 1'b1; 
                end 
            end
            default: nextstate = S0;   
        endcase
    end
endmodule
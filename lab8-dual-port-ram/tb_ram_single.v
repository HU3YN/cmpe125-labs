`timescale 1ns/1ps

module tb_ram_single;
    reg  [7:0] d;
    reg  [6:0] a;
    reg        we, clk;
    wire [7:0] q;
    integer i, errors;
    
    ram_single dut(.q(q), .a(a), .d(d), .we(we), .clk(clk));

    initial clk = 0;
    always #5 clk = ~clk; //100mhz clk      

    //zero extended to be 8bits
    function [7:0] zextend(input [6:0] addr);
        zextend = {1'b0, addr};
    endfunction

    initial begin
        errors = 0; we = 0; a = 0; d = 0;
        @(negedge clk);
        //write loop
        for (i = 0; i < 4; i = i + 1) begin
            a = i; d = zextend(i); we = 1;
            @(negedge clk);
        end
        we = 0;
        //check loop
        for (i = 0; i < 4; i = i + 1) begin
            a = i; #1;
            if (q !== zextend(i)) begin
                errors = errors + 1;
                $display("ERROR addr %0d: got %h expected %h", i, q, zextend(i));
            end
        end

        

        if (errors == 0) $display("PASS, all 4 addresses found");
        else             $display("FAIL, %0d errors", errors);
        $finish;
    end
endmodule
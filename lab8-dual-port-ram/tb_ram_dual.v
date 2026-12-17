`timescale 1ns/1ps

module tb_ram_dual;

    reg  [7:0] d1;
    reg  [6:0] a1;
    reg        we1, clk1;
    wire [7:0] q1;

    reg  [7:0] d2;
    reg  [6:0] a2;
    reg        we2, clk2;
    wire [7:0] q2;

    integer i, errors;

    ram_dual dut(.q1(q1), .a1(a1), .d1(d1), .we1(we1), .clk1(clk1),
                 .q2(q2), .a2(a2), .d2(d2), .we2(we2), .clk2(clk2));


    initial clk1 = 0;
    always #5 clk1 = ~clk1;     //100mhz clk

    initial clk2 = 0;
    always #7 clk2 = ~clk2;     //71mhz clk

    function [7:0] zextend(input [6:0] addr);
        zextend = {1'b0, addr};
    endfunction

    initial begin
        errors = 0;
        we1 = 0; a1 = 0; d1 = 0;
        we2 = 0; a2 = 0; d2 = 0;      
        @(negedge clk1);

        //write loop
        for (i = 0; i < 4; i = i + 1) begin
            a1 = i; d1 = zextend(i); we1 = 1;
            @(negedge clk1);
        end
        we1 = 0;

        //check loop
        for (i = 0; i < 4; i = i + 1) begin
            a1 = i; #1;
            if (q1 !== zextend(i)) begin
                errors = errors + 1;
                $display("ERROR port1 at addr %0d: got %h but expected %h", i, q1, zextend(i));
            end
        end

        if (errors == 0) $display("PASS, port 1 write/read, all 4 addresses");
        else             $display("FAIL, %0d errors", errors);

        //read port 1 data through port 2
        errors = 0;
        for (i = 0; i < 4; i = i + 1) begin
            a2 = i; #1;
            if (q2 !== zextend(i)) begin
                errors = errors + 1;
                $display("ERROR port2 at addr a2 %0d: got %h but expected %h", i, q2, zextend(i));
            end
        end
        if (errors == 0) $display("PASS, port 1 write read through port 2");
        else             $display("FAIL, %0d errors", errors);

        //new data written using port 2 inverted so address 0 is 255 and 1 is 254
        @(negedge clk2);
        for (i = 0; i < 4; i = i + 1) begin
            a2 = i; d2 = ~zextend(i); we2 = 1;
            @(negedge clk2);
        end
        we2 = 0;

        //using port 1 to check loop
        errors = 0;
        for (i = 0; i < 4; i = i + 1) begin
            a1 = i; #1;
            if (q1 !== ~zextend(i)) begin
                errors = errors + 1;
                $display("ERROR port1 at a2 addr %0d: got %h but expected %h", i, q1, ~zextend(i));
            end
        end
        if (errors == 0) $display("PASS, port 2 write read through port 1");
        else             $display("FAIL, %0d errors", errors);

        $finish;
    end
endmodule

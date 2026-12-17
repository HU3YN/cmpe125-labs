`timescale 1ns/1ps

module tb_ram_true_dual;

    reg  [7:0] d1;
    reg  [6:0] a1;
    reg        we1;
    wire [7:0] q1;
    reg  [7:0] d2;
    reg  [6:0] a2;
    reg        we2;
    wire [7:0] q2;

    reg        clk;

    integer i, errors;

    ram_true_dual dut(.q1(q1), .a1(a1), .d1(d1), .we1(we1),
                      .q2(q2), .a2(a2), .d2(d2), .we2(we2),
                      .clk(clk));

    initial clk = 0;
    always #5 clk = ~clk;       //100mhz clk

    function [7:0] zextend(input [6:0] addr);
        zextend = {1'b0, addr};
    endfunction

    initial begin
        errors = 0;
        we1 = 0; a1 = 0; d1 = 0;
        we2 = 0; a2 = 0; d2 = 0;
        @(negedge clk);

        //port 1 writes to 0-1 port 2 writes to 2-3
        for (i = 0; i < 2; i = i + 1) begin
            a1 = i; d1 = zextend(i); we1 = 1;
            a2 = 2 + i; d2 = zextend(2 + i); we2 = 1;
            @(negedge clk);
        end
        we1 = 0; we2 = 0;

        // check all addresses through both ports
        errors = 0;
        for (i = 0; i < 4; i = i + 1) begin
            a1 = i; a2 = i; #1;
            if (q1 !== zextend(i)) begin
                errors = errors + 1;
                $display("ERROR port1 addr %0d: got %0d but expected %0d", i, q1, zextend(i));
            end
            if (q2 !== zextend(i)) begin
                errors = errors + 1;
                $display("ERROR port2 addr %0d: got %0d but expected %0d", i, q2, zextend(i));
            end
        end
        if (errors == 0) $display("PASS, writes to different addresses at the same time");
        else             $display("FAIL, %0d errors", errors);

        //write to the same address at the same time a1 has priority
        @(negedge clk); 
        for (i = 0; i < 4; i = i + 1) begin
            a1 = i; d1 = 8'd1; we1 = 1;
            a2 = i; d2 = 8'd2; we2 = 1;
            @(negedge clk);
        end
        we1 = 0; we2 = 0;

        errors = 0;
        for (i = 0; i < 4; i = i + 1) begin
            a1 = i; a2 = i; #1;
            if (q1 !== 8'd1 || q2 !== 8'd1) begin
                errors = errors + 1;
                $display("ERROR addr %0d: q1=%0d q2=%0d but expected 1", i, q1, q2);
            end
        end
        if (errors == 0) $display("PASS, same address port 1 has priority");
        else             $display("FAIL, %0d errors", errors);

        //port 1 writes addresses 0-1 while port 2 reads the old addresses 2-3
        errors = 0;
        @(negedge clk);
        for (i = 0; i < 2; i = i + 1) begin
            a1 = i; d1 = zextend(i); we1 = 1;
            a2 = 2 + i; we2 = 0;
            #1;
            if (q2 !== 8'd1) begin
                errors = errors + 1;
                $display("ERROR port2 addr %0d: got %0d but expected 1", 2 + i, q2);
            end
            @(negedge clk);
        end
        we1 = 0;

        // port 2 loop checks port 1 from previous write loop
        for (i = 0; i < 2; i = i + 1) begin
            a2 = i; #1;
            if (q2 !== zextend(i)) begin
                errors = errors + 1;
                $display("ERROR check addr %0d: got %0d but expected %0d", i, q2, zextend(i));
            end
        end
        if (errors == 0) $display("PASS, port 1 writes while port 2 reads");
        else             $display("FAIL, %0d errors", errors);

        $finish;
    end
endmodule

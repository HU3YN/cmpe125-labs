`timescale 1ns / 1ps

module ALU_tb;

    parameter N = 32;

    reg  [N-1:0] A, B;
    reg  [2:0]   F;
    wire [N-1:0] Y;
    wire         Cout, Overflow, Zero;

    reg  [N-1:0] Yexp;
    reg  [2:0]   flagsExp;

    integer      fd;
    integer      count;
    integer      vectornum, errors;

    ALU #(.N(N)) dut (
        .A(A), .B(B), .F(F),
        .Y(Y), .Cout(Cout), .Overflow(Overflow), .Zero(Zero)
    );

    initial begin
        fd = $fopen("alu_tv.tv", "r");
        if (fd == 0) begin
            $display("ERROR: could not open alu_tv.tv");
            $finish;
        end

        vectornum = 0;
        errors    = 0;

        while (!$feof(fd)) begin
            count = $fscanf(fd, "%b %h %h %h %b\n", F, A, B, Yexp, flagsExp);

            if (count == 5) begin
                #5;
                if (Y !== Yexp || {Cout, Overflow, Zero} !== flagsExp) begin
                    $display("ERROR test %0d: F=%b A=%h B=%h | Y=%h (exp %h) CVZ=%b (exp %b)",
                             vectornum, F, A, B, Y, Yexp, {Cout, Overflow, Zero}, flagsExp);
                    errors = errors + 1;
                end else begin
                    $display("PASS  test %0d: F=%b A=%h B=%h -> Y=%h CVZ=%b",
                             vectornum, F, A, B, Y, {Cout, Overflow, Zero});
                end
                vectornum = vectornum + 1;
                #5;
            end
        end

        $fclose(fd);
        $display("%0d tests completed with %0d errors", vectornum, errors);
        $finish;
    end

endmodule

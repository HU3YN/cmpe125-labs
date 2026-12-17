`timescale 1ns / 1ps

module ALU_board (
    input  [10:0] sw,
    output [6:0]  led
);

    ALU #(.N(4)) alu4 (
        .A(sw[3:0]),
        .B(sw[7:4]),
        .F(sw[10:8]),
        .Y(led[3:0]),
        .Cout(led[4]),
        .Overflow(led[5]),
        .Zero(led[6])
    );

endmodule

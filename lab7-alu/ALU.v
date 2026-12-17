`timescale 1ns / 1ps

module ALU #(parameter N = 32) (
    input  [N-1:0] A,
    input  [N-1:0] B,
    input  [2:0]   F,
    output reg [N-1:0] Y,
    output         Cout,
    output         Overflow,
    output         Zero
);

    wire [N-1:0] BB;
    wire [N-1:0] S;
    wire [N-1:0] andOut, orOut, sltOut;

    assign BB = F[2] ? ~B : B;

    wire [N/4:0] carry;
    assign carry[0] = F[2];

    CLA4 cla [N/4-1:0] (
        .A (A),
        .B (BB),
        .Ci(carry[N/4-1:0]),
        .S (S),
        .Co(carry[N/4:1]),
        .PG(),
        .GG()
    );

    assign Cout = (F[1:0] == 2'b10) ? carry[N/4] : 1'b0;

    assign andOut = A & BB;
    assign orOut  = A | BB;

    wire addOverflow = ~(A[N-1] ^ BB[N-1]) & (A[N-1] ^ S[N-1]);
    assign sltOut = {{(N-1){1'b0}}, S[N-1] ^ addOverflow};

    always @(*) begin
        case (F[1:0])
            2'b00: Y = andOut;
            2'b01: Y = orOut;
            2'b10: Y = S;
            2'b11: Y = sltOut;
        endcase
    end

    assign Overflow = F[1] & ~F[0] & addOverflow;

    assign Zero = ~|Y;

endmodule

module GPFullAdder(
    input Ai,
    input Bi,
    input Cin,
    output G,
    output P,
    output Sum
);

    assign G = Ai & Bi;
    assign P = Ai ^ Bi;
    assign Sum = P ^ Cin;

endmodule

module CLALogic(
    input [3:0] G,
    input [3:0] P,
    input Ci,
    output [2:0] C,
    output Co,
    output PG,
    output GG
);

    assign C[0] = G[0] | (P[0] & Ci);

    assign C[1] = G[1] |
                  (P[1] & G[0]) |
                  (P[1] & P[0] & Ci);

    assign C[2] = G[2] |
                  (P[2] & G[1]) |
                  (P[2] & P[1] & G[0]) |
                  (P[2] & P[1] & P[0] & Ci);

    assign Co = G[3] |
                (P[3] & G[2]) |
                (P[3] & P[2] & G[1]) |
                (P[3] & P[2] & P[1] & G[0]) |
                (P[3] & P[2] & P[1] & P[0] & Ci);

    assign PG = P[3] & P[2] & P[1] & P[0];

    assign GG = G[3] |
                (P[3] & G[2]) |
                (P[3] & P[2] & G[1]) |
                (P[3] & P[2] & P[1] & G[0]);

endmodule

module CLA4(
    input [3:0] A,
    input [3:0] B,
    input Ci,
    output [3:0] S,
    output Co,
    output PG,
    output GG
);

    wire [3:0] G;
    wire [3:0] P;
    wire [2:0] C;

    GPFullAdder FA0 (.Ai(A[0]), .Bi(B[0]), .Cin(Ci),   .G(G[0]), .P(P[0]), .Sum(S[0]));
    GPFullAdder FA1 (.Ai(A[1]), .Bi(B[1]), .Cin(C[0]), .G(G[1]), .P(P[1]), .Sum(S[1]));
    GPFullAdder FA2 (.Ai(A[2]), .Bi(B[2]), .Cin(C[1]), .G(G[2]), .P(P[2]), .Sum(S[2]));
    GPFullAdder FA3 (.Ai(A[3]), .Bi(B[3]), .Cin(C[2]), .G(G[3]), .P(P[3]), .Sum(S[3]));

    CLALogic CLA (
        .G(G), .P(P), .Ci(Ci),
        .C(C), .Co(Co), .PG(PG), .GG(GG)
    );

endmodule

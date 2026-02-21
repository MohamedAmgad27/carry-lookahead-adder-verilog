`timescale 1ns / 1ps

module CLA_64bit(
    input Cin,
    input [63:0] A,
    input [63:0] B,
    output Cout,
    output [63:0] Sum
    );

wire [63:0] g;
wire [63:0] p;
wire [64:0] c;      // an array for all carries (Cin included)

wire [15:0] G_2nd;  // Generate signals on 2nd level
wire [15:0] P_2nd;  // Propagate signals on 2nd level

wire [3:0] G_3rd;   // Generate signals on 3rd level
wire [3:0] P_3rd;   // Propagate signals on 3rd level

wire G;             // Generate block signal for last CLA
wire P;             // Propagate block signal for last CLA

assign c[0] = Cin;
assign Cout = c[64];

// make G, P, K signals ready from our inputs
assign g = A & B;  // Bitwise AND for input
assign p = A ^ B;  // Bitwise XOR for input

// compute Sum
assign Sum = p ^ c[63:0];

// Third level CLA
CLA_4bit manager(
    .cin(Cin),
    .g(G_3rd[3 : 0]),
    .p(P_3rd[3:0]),
    .c1(c[16]),
    .c2(c[32]),
    .c3(c[48]),
    .c4(c[64]),
    .G(G),
    .P(P)
    );

// First and Second levels CLA
generate
    genvar i;
    for(i = 0; i < 64; i = i + 4)
        begin
        CLA_4bit firstLeaves(
            .cin(c[i]),
            .g(g[i + 3 : i]),
            .p(p[i + 3 : i]),
            .c1(c[i + 1]),
            .c2(c[i + 2]),
            .c3(c[i + 3]),
            .c4(),
            .G(G_2nd[i/4]),
            .P(P_2nd[i/4])
            );
    end
            
    for(i = 0; i < 4; i = i + 1)
        begin
        CLA_4bit secondLeaves(
            .cin(c[i * 16]),
            .g(G_2nd[i*4 + 3 : i*4]),
            .p(P_2nd[i*4 + 3 : i*4]),
            .c1(c[(i * 16) + 4]),
            .c2(c[(i * 16) + 8]),
            .c3(c[(i * 16) + 12]),
            .c4(),
            .G(G_3rd[i]),
            .P(P_3rd[i])
        );
    end    
endgenerate

endmodule



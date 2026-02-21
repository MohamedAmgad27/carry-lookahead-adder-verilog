`timescale 1ns / 1ps

module CLA_16bit(
    input cin,
    input [15:0] g,
    input [15:0] p,
    output [16:1] C,    //Carry (cin excluded)
    output G,   // Block Generate
    output P    // Block Propagate
    );

wire [3:0] G_block;     // generate output of first 4 CLA_4bit blocks 
wire [3:0] P_block;     // propagate output of first 4 CLA_4bit blocks 

// Second level CLA
CLA_4bit main_unit (
    .cin(cin),
    .g0(G_block[0]),
    .g1(G_block[1]),
    .g2(G_block[2]),
    .g3(G_block[3]),
    .p0(P_block[0]),
    .p1(P_block[1]),
    .p2(P_block[2]),
    .p3(P_block[3]),
    .c1(C[4]),
    .c2(C[8]),
    .c3(C[12]),
    .c4(C[16]),     // Final Carry
    .G(G),
    .P(P)
    );

// First level CLA
CLA_4bit block0 (
    .cin(cin),
    .g0(g[0]),
    .g1(g[1]),
    .g2(g[2]),
    .g3(g[3]),
    .p0(p[0]),
    .p1(p[1]),
    .p2(p[2]),
    .p3(p[3]),
    .c1(C[1]),
    .c2(C[2]),
    .c3(C[3]),
    .c4(),      // unwanted carry
    .G(G_block[0]),
    .P(P_block[0])
    );

CLA_4bit block1 (
    .cin(C[4]),
    .g0(g[4]),
    .g1(g[5]),
    .g2(g[6]),
    .g3(g[7]),
    .p0(p[4]),
    .p1(p[5]),
    .p2(p[6]),
    .p3(p[7]),
    .c1(C[5]),
    .c2(C[6]),
    .c3(C[7]),
    .c4(),      // unwanted carry
    .G(G_block[1]),
    .P(P_block[1])
    );

CLA_4bit block2 (
    .cin(C[8]),
    .g0(g[8]),
    .g1(g[9]),
    .g2(g[10]),
    .g3(g[11]),
    .p0(p[8]),
    .p1(p[9]),
    .p2(p[10]),
    .p3(p[11]),
    .c1(C[9]),
    .c2(C[10]),
    .c3(C[11]),
    .c4(),     // unwanted carry
    .G(G_block[2]),
    .P(P_block[2])
    );

CLA_4bit block3 (
    .cin(C[12]),
    .g0(g[12]),
    .g1(g[13]),
    .g2(g[14]),
    .g3(g[15]),
    .p0(p[12]),
    .p1(p[13]),
    .p2(p[14]),
    .p3(p[15]),
    .c1(C[13]),
    .c2(C[14]),
    .c3(C[15]),
    .c4(),      // unwanted carry
    .G(G_block[3]),
    .P(P_block[3])
    );
    

endmodule

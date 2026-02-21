`timescale 1ns / 1ps

module CLA_16bit_Modified(
    input cin,
    input [15:0] g,
    input [15:0] p,
    output [16:1] C,    // Carry outputs
    output G,           // Block Generate
    output P            // Block Propagate
    );

    wire [3:0] G_block; // Generate output of first 4 CLA_4bit blocks 
    wire [3:0] P_block; // Propagate output of first 4 CLA_4bit blocks 

    //-------------------------------------------------------
    // Second level CLA (The "Manager")
    //-------------------------------------------------------
    CLA_4bit main_unit (
        .cin(cin),
        // Connect the whole 4-bit bus at once!
        .g(G_block),      
        .p(P_block),
        // Outputs drive the boundary carries
        .c1(C[4]),
        .c2(C[8]),
        .c3(C[12]),
        .c4(C[16]),      // Final Carry
        .G(G),
        .P(P)
    );

    //-------------------------------------------------------
    // First level CLA (The Leaves)
    //-------------------------------------------------------
    
    CLA_4bit block0 (
        .cin(cin),
        .g(g[3:0]),      // Pass the 4-bit slice
        .p(p[3:0]),      // Pass the 4-bit slice
        .c1(C[1]), .c2(C[2]), .c3(C[3]), 
        .c4(),           // Disconnected (driven by main_unit)
        .G(G_block[0]),
        .P(P_block[0])
    );

    CLA_4bit block1 (
        .cin(C[4]),      // Comes from main_unit
        .g(g[7:4]),
        .p(p[7:4]),
        .c1(C[5]), .c2(C[6]), .c3(C[7]), 
        .c4(),           // Disconnected
        .G(G_block[1]),
        .P(P_block[1])
    );

    CLA_4bit block2 (
        .cin(C[8]),      // Comes from main_unit
        .g(g[11:8]),
        .p(p[11:8]),
        .c1(C[9]), .c2(C[10]), .c3(C[11]), 
        .c4(),           // Disconnected
        .G(G_block[2]),
        .P(P_block[2])
    );

    CLA_4bit block3 (
        .cin(C[12]),     // Comes from main_unit
        .g(g[15:12]),
        .p(p[15:12]),
        .c1(C[13]), .c2(C[14]), .c3(C[15]), 
        .c4(),           // Disconnected
        .G(G_block[3]),
        .P(P_block[3])
    );

endmodule
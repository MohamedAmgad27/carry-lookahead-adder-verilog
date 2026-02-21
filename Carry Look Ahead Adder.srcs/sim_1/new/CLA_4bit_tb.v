`timescale 1ns / 1ps

module CLA_4bit_tb;

    // Inputs
    reg cin;
    reg g0, g1, g2, g3;
    reg p0, p1, p2, p3;

    // Outputs
    wire c1, c2, c3, c4;
    wire G, P;

    // Instantiate the Unit Under Test (UUT)
    CLA_4bit uut (
        .cin(cin), 
        .g0(g0), .g1(g1), .g2(g2), .g3(g3), 
        .p0(p0), .p1(p1), .p2(p2), .p3(p3), 
        .c1(c1), .c2(c2), .c3(c3), .c4(c4), 
        .G(G), 
        .P(P)
    );

    initial begin
        // Initialize Inputs
        cin = 0;
        {g3, g2, g1, g0} = 0;
        {p3, p2, p1, p0} = 0;

        // Monitor changes
        $monitor("Time=%0t | Cin=%b G_in=%b%b%b%b P_in=%b%b%b%b | C1-4=%b%b%b%b | G_out=%b P_out=%b", 
                 $time, cin, g3,g2,g1,g0, p3,p2,p1,p0, c1,c2,c3,c4, G, P);

        // Wait 100 ns for global reset to finish
        #100;
        
        // -------------------------------------------------------
        // TEST CASE 1: Simple Generate (No Propagate needed)
        // -------------------------------------------------------
        // Set g0=1. Should generate c1 immediately.
        $display("TC1: Generate c1 from g0");
        g0 = 1; p0 = 0; cin = 0;
        #10;
        
        // -------------------------------------------------------
        // TEST CASE 2: Propagate Cin through all bits
        // -------------------------------------------------------
        // Set all P to 1, G to 0. 
        // Result: G_out should be 0 (no internal generation), 
        // but P_out should be 1. C4 should match Cin.
        $display("TC2: Full Propagate Check (G should be 0)");
        {g3, g2, g1, g0} = 4'b0000;
        {p3, p2, p1, p0} = 4'b1111;
        cin = 1;
        #10;
        // CHECK: If your code is wrong (includes cin in G), G_out will be 1 here. 
        // It SHOULD be 0.
        
        // -------------------------------------------------------
        // TEST CASE 3: Group Generate (Internal carry chain)
        // -------------------------------------------------------
        // Make g0=1 and propagate it to the end (p1, p2, p3 = 1).
        // This creates a carry that starts at bit 0 and exits at bit 3.
        // Result: G_out should be 1.
        $display("TC3: Group Generate (g0 propagates to end)");
        cin = 0;
        g0 = 1;
        {p3, p2, p1} = 3'b111; p0 = 0; // p0 doesn't matter for g0
        #10;

        // -------------------------------------------------------
        // TEST CASE 4: Complex Carry
        // -------------------------------------------------------
        // g1=1 (creates carry at c2). p2=1 (passes to c3).
        $display("TC4: Mixed Generation");
        {g3, g2, g1, g0} = 4'b0010;
        {p3, p2, p1, p0} = 4'b0100;
        cin = 0;
        #10;

        $finish;
    end
      
endmodule
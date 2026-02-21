`timescale 1ns / 1ps

module CLA_64bit_tb;

    // Inputs
    reg Cin;
    reg [63:0] A;
    reg [63:0] B;

    // Outputs
    wire Cout;
    wire [63:0] Sum;

    // Variables for Test 4 (Randomized Testing)
    integer i;
    integer error_count;
    reg [64:0] expected_result;

    // Instantiate the UUT
    CLA_64bit uut (
        .Cin(Cin), 
        .A(A), 
        .B(B), 
        .Cout(Cout), 
        .Sum(Sum)
    );

    initial begin
        // Initialize Inputs
        A = 0; B = 0; Cin = 0;
        #10;

        // TEST 1: Simple Addition (1 + 1)
        A = 1; B = 1; Cin = 0;
        #10;
        if (Sum == 2) $display("Test 1 (1+1): PASSED");
        else          $display("Test 1 (1+1): FAILED. Got %d", Sum);

        // TEST 2: Carry Ripple (Max + 1)
        // FFFFF... + 0 + 1 = 00000... with Cout=1
        A = 64'hFFFFFFFFFFFFFFFF; B = 0; Cin = 1;
        #10;
        if (Sum == 0 && Cout == 1) $display("Test 2 (Overflow): PASSED");
        else                       $display("Test 2 (Overflow): FAILED. Sum=%h, Cout=%b", Sum, Cout);

        // TEST 3: Random Large Number
        A = 64'h1000000000000000; B = 64'h2000000000000000; Cin = 0;
        #10;
        if (Sum == 64'h3000000000000000) $display("Test 3 (Large Add): PASSED");
        else                             $display("Test 3 (Large Add): FAILED");

        // TEST 4: 1000 Random Tests
        $display("Starting Test 4: 1000 Random Tests...");
        error_count = 0;
        
        for (i = 0; i < 1000; i = i + 1) begin
            // Concatenate two 32-bit $random numbers to create 64-bit inputs
            A = {$random, $random};
            B = {$random, $random};
            // Generate a random 1-bit Carry-in (0 or 1)
            Cin = $random % 2; 

            #10; // Wait for propagation delay

            // Calculate the expected 65-bit result (Cout + Sum)
            expected_result = A + B + Cin;

            // Compare actual concatenation of {Cout, Sum} with the expected result
            if ({Cout, Sum} !== expected_result) begin
                $display("Test 4 FAILED at iteration %0d:", i);
                $display("  A        = %h", A);
                $display("  B        = %h", B);
                $display("  Cin      = %b", Cin);
                $display("  Expected = %h", expected_result);
                $display("  Got      = %h", {Cout, Sum});
                error_count = error_count + 1;
            end
        end

        // Final results for Test 4
        if (error_count == 0)
            $display("Test 4 (1000 Random Tests): PASSED");
        else
            $display("Test 4: FAILED with %0d errors", error_count);

        $stop;
    end
      
endmodule
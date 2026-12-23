// Code your testbench here
// or browse Examples
`timescale 1ns / 1ps

module verilog_half_subtractor_tb;

    reg a, b;
    wire diff, borrow;

    // Instantiate the Half Subtractor
    verilog_half_subtractor uut (
      .a(a),
      .b(b),
      .diff(diff),
      .diff_en(),
      .borrow_en(),
      .borrow(borrow)
    );

    initial begin
        // Monitor input and output values
      $dumpfile("dump.vcd");
      $dumpvars(0, verilog_half_subtractor_tb);
      $monitor("Time=%0t | a=%b b=%b | diff=%b borrow=%b",
                  $time, a, b, diff, borrow);

        // Test Case 1
        a = 0; b = 0;
        #10;

        // Test Case 2
        a = 0; b = 1;
        #10;

        // Test Case 3
        a = 1; b = 0;
        #10;

        // Test Case 4
        a = 1; b = 1;
        #10;

        $finish;
    end

endmodule
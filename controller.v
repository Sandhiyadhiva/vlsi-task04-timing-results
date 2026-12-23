`timescale 1ns/1ps
// Task 02: small synthesizable controller (fictional practice case)
// Spec from Task 01: q = (NOT reset) AND enable AND input_a AND input_b
// Rising-edge clock, synchronous active-high reset (reset has priority).
module controller (
    input  wire clk,
    input  wire reset,    // synchronous, active-high
    input  wire enable,
    input  wire input_a,
    input  wire input_b,
    output reg  q         // registered output
);
    always @(posedge clk) begin
        if (reset)
            q <= 1'b0;
        else
            q <= enable & input_a & input_b;
    end
endmodule

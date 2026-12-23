`timescale 1ns/1ps
// Delay-annotated behavioural model of controller.v. ASSUMED delays (synthetic, not from a cell library):
//   TCQ   = clock-to-output delay
//   TCOMB = delay of the input logic (AND gates) before the flop
//   TSU   = flop setup time, THD = flop hold time
module controller (
    input  wire clk, input wire reset, input wire enable,
    input  wire input_a, input wire input_b,
    output reg  q
);
    parameter real TCQ = 0.5, TCOMB = 0.4, TSU = 0.3, THD = 0.1;
    real t_in = -1000.0, t_clk = -1000.0;
    reg hold_bad = 0;

    // record when inputs last changed; flag a hold violation if that is too soon after an edge
    always @(reset or enable or input_a or input_b) begin
        t_in = $realtime;
        if (($realtime - t_clk) < THD) hold_bad = 1;
    end

    always @(posedge clk) begin : capture
        reg val, bad;
        t_clk    = $realtime;
        hold_bad = 0;
        val = ~reset & enable & input_a & input_b;
        // setup: data (input change + logic delay) must arrive TSU before this edge
        bad = (($realtime - (t_in + TCOMB)) < TSU);
        #(TCQ);
        if (bad || hold_bad) q = 1'bx; else q = val;
    end
endmodule

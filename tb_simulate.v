`timescale 1ns/1ps
// Task 03: self-checking testbench for controller.v (fictional practice case)
module tb_simulate;
    reg clk = 0, reset = 0, enable = 0, input_a = 0, input_b = 0;
    wire q;
    controller dut (.clk(clk), .reset(reset), .enable(enable),
                    .input_a(input_a), .input_b(input_b), .q(q));
    always #5 clk = ~clk;                          // 100 MHz, rising edge at 5, 15, ...

    reg [4:0] vec [0:15];                          // {reset, enable, a, b, expected}
    integer i, errors, checks;
    reg exp;

    task tick; begin @(posedge clk); #1; end endtask   // apply, wait for edge, sample 1 ns later

    task check(input [8*40:1] id, input [8*40:1] name, input e);
        begin
            checks = checks + 1;
            if (q !== e) errors = errors + 1;
            $display("TEST,%0s,%0s,%b,%b,%0s", id, name, e, q, (q === e) ? "PASS" : "FAIL");
        end
    endtask

    initial begin
        errors = 0; checks = 0;
        $readmemb("vectors.mem", vec);

        // V1: power-up, no reset applied yet -> output must be unknown, not a false 0/1
        #1; check("V1", "Power-up before first clock edge", 1'bx);

        // V2: first reset edge clears the output
        reset = 1; tick; check("V2", "First reset edge clears output", 1'b0);

        // Part A: all 16 rows of practice-data.csv
        for (i = 0; i < 16; i = i + 1) begin
            {reset, enable, input_a, input_b, exp} = vec[i];
            tick;
            checks = checks + 1;
            if (q !== exp) errors = errors + 1;
            $display("ROW,%0d,reset=%b enable=%b a=%b b=%b,expected=%b,observed=%b,%0s",
                     i+1, reset, enable, input_a, input_b, exp, q, (q === exp) ? "PASS" : "FAIL");
        end

        // V3: normal case
        reset = 0; enable = 1; input_a = 1; input_b = 1; tick;
        check("V3", "Normal input (0 1 1 1)", 1'b1);

        // V4: enable dropped -> output returns to 0, does not hold
        enable = 0; tick;
        check("V4", "Enable low clears output", 1'b0);

        // V5: reset priority with every other input high
        enable = 1; reset = 1; tick;
        check("V5", "Reset priority (1 1 1 1)", 1'b0);

        // V6: reset is synchronous: a pulse between clock edges must not change q
        reset = 0; tick;                         // q = 1
        reset = 1; #3;                           // no clock edge in this window
        check("V6a", "Reset between edges does not change q", 1'b1);
        tick;
        check("V6b", "Reset takes effect on next clock edge", 1'b0);

        // V7: constraint violation: input_b = X
        reset = 0; input_b = 1'bx; tick;
        check("V7", "Invalid input (input_b = X) shows X", 1'bx);

        // V8: recovery after invalid input
        input_b = 1; tick;
        check("V8", "Recovers after valid input returns", 1'b1);

        $display("SUMMARY,checks=%0d,failures=%0d", checks, errors);
        $display("RESULT,%0s", (errors == 0) ? "ALL PASS" : "FAILURES FOUND");
        $finish;
    end
endmodule

`timescale 1ns/1ps
// Task 04: timing measurements on the delay-annotated model (assumed delays, see README)
module tb_timing;
    parameter real TCQ = 0.5, TCOMB = 0.4, TSU = 0.3, THD = 0.1;
    real P = 10.0;                            // clock period (ns)
    reg clk = 0, reset = 0, enable = 1, input_a = 1, input_b = 0;
    wire q;
    controller dut (.clk(clk), .reset(reset), .enable(enable),
                    .input_a(input_a), .input_b(input_b), .q(q));
    always begin clk = 1; #(P/2); clk = 0; #(P/2); end

    reg obs;
    real t0, t1, margin, need;
    integer k;
    initial begin #20000; $display("TIMEOUT"); $finish; end

    // Launch a change of input_b 'tl' ns after an edge; it is captured P-tl ns later.
    task setup_trial; input real per; input real tl; input [8*10:1] id; begin
        P = per;
        input_b = 0; @(posedge clk);
        #(tl) input_b = 1;
        @(posedge clk);
        #(TCQ + 0.2) obs = q;
        margin = per - tl; need = TCOMB + TSU;
        $display("TIMING,%0s,period=%0.2f ns data launched %0.2f ns after edge,margin=%0.2f ns slack=%0.2f ns,%b,%b,%0s",
                 id, per, tl, margin, margin - need,
                 (margin >= need) ? 1'b1 : 1'bx, obs,
                 ((margin >= need) ? (obs === 1'b1) : (obs === 1'bx)) ? "PASS" : "FAIL");
        input_b = 0; #(2);
    end endtask

    // Change input_b 'tl' ns AFTER an edge (hold test); expected X if tl < THD
    task hold_trial; input real tl; input [8*10:1] id; begin
        P = 10.0;
        input_b = 0; @(posedge clk);
        #(tl) input_b = 1;
        #(TCQ + 0.2 - tl) obs = q;
        $display("TIMING,%0s,input changes %0.2f ns after edge,hold=%0.2f ns,%b,%b,%0s",
                 id, tl, THD, (tl < THD) ? 1'bx : 1'b0, obs,
                 ((tl < THD) ? (obs === 1'bx) : (obs === 1'b0)) ? "PASS" : "FAIL");
        input_b = 0; #(P);
    end endtask

    initial begin
        $dumpfile("timing_waveform.vcd"); $dumpvars(0, tb_timing);
        P = 10.0; reset = 0; enable = 1; input_a = 1; input_b = 0;
        repeat (3) @(posedge clk);

        // T1: clock-to-output delay (q changes 0 -> 1 after an edge)
        input_b = 1; input_a = 0; repeat (2) @(posedge clk);   // q = 0
        #(2) input_a = 1;                                // early, large setup margin
        @(posedge clk) t0 = $realtime;
        @(q) t1 = $realtime;
        $display("TIMING,T1,Clock-to-output delay tCQ,measured=%0.2f ns assumed=%0.2f ns,%0.2f,%0.2f,%0s",
                 t1 - t0, TCQ, TCQ, t1 - t0, ((t1 - t0) > TCQ - 0.001 && (t1 - t0) < TCQ + 0.001) ? "PASS" : "FAIL");
        input_b = 0; input_a = 1; #(12);

        // T2: setup sweep at 100 MHz (period 10 ns); required margin = TCOMB + TSU = 0.70 ns
        setup_trial(10.0, 8.0,  "T2a");   // margin 2.00
        setup_trial(10.0, 9.0,  "T2b");   // margin 1.00
        setup_trial(10.0, 9.2,  "T2c");   // margin 0.80
        setup_trial(10.0, 9.25, "T2d");   // margin 0.75
        setup_trial(10.0, 9.35, "T2e");   // margin 0.65
        setup_trial(10.0, 9.4,  "T2f");   // margin 0.60
        setup_trial(10.0, 9.8,  "T2g");   // margin 0.20

        // T3: period sweep with input launched 1.0 ns after each edge (assumed external delay)
        setup_trial(10.0, 1.0, "T3a");
        setup_trial(5.0,  1.0, "T3b");
        setup_trial(2.5,  1.0, "T3c");
        setup_trial(2.0,  1.0, "T3d");
        setup_trial(1.8,  1.0, "T3e");
        setup_trial(1.75, 1.0, "T3f");    // smallest passing period in this sweep
        setup_trial(1.65, 1.0, "T3g");    // first failing period
        setup_trial(1.5,  1.0, "T3h");
        setup_trial(1.2,  1.0, "T3i");

        // T4: hold sweep; required hold = THD = 0.10 ns
        hold_trial(0.30, "T4a");
        hold_trial(0.11, "T4b");
        hold_trial(0.09, "T4c");
        hold_trial(0.05, "T4d");
        $finish;
    end
endmodule

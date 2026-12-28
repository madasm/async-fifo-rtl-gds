`timescale 1ns/1ps
module tb_reset_sync;
    reg  clk = 0;
    reg  rst_async_n = 0;
    wire rst_sync_n;

    always #5 clk = ~clk;   // rising edges at 5, 15, 25, 35, 45, ...

    reset_sync dut (
        .clk(clk), .rst_async_n(rst_async_n), .rst_sync_n(rst_sync_n)
    );

    integer errors = 0;

    initial begin
        // --- Check 1: async assert -------------------------------------
        #22;
        if (rst_sync_n !== 1'b0) begin
            $display("FAIL: output not low before release"); errors = errors + 1;
        end else $display("PASS: test 1 (output low during reset)");

        // --- Check 2: release between edges ----------------------------
        #5 rst_async_n = 1;
        #1;
        if (rst_sync_n !== 1'b0) begin
            $display("FAIL: output high too soon after release"); errors = errors + 1;
        end else $display("PASS: test 2 (output stays low after release)");

        // --- Check 3: still low after 1 edge (edge at t=35) ------------
        #12;
        if (rst_sync_n !== 1'b0) begin
            $display("FAIL: output high after 1 edge"); errors = errors + 1;
        end else $display("PASS: test 3 (still low after 1 edge)");

        // --- Check 4: high after 2 edges (edge at t=45) ----------------
        // t=46 — one ns after the edge. Non-blocking update has propagated.
        #6;
        if (rst_sync_n !== 1'b1) begin
            $display("FAIL: output never went high"); errors = errors + 1;
        end else $display("PASS: test 4 (high after 2 edges)");

        if (errors == 0) $display("=== ALL TESTS PASS ===");
        else             $display("=== %0d TESTS FAILED ===", errors);
        $finish;
    end
endmodule

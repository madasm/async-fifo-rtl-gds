`timescale 1ns/1ps
module tb_sync_2ff;
    parameter WIDTH = 5;
    reg              clk = 0;
    reg              rst_n = 0;
    reg  [WIDTH-1:0] d_async = 0;
    wire [WIDTH-1:0] q_sync;

    always #5 clk = ~clk;

    sync_2ff #(.WIDTH(WIDTH)) dut (
        .clk(clk), .rst_n(rst_n), .d_async(d_async), .q_sync(q_sync)
    );

    integer errors = 0;

    initial begin
        #12 rst_n = 1;
        #10 d_async = 5'b10101;
        #20;
        if (q_sync !== 5'b10101) begin
            $display("FAIL: test 1 q_sync=%b", q_sync); errors = errors + 1;
        end else $display("PASS: test 1 (2-clock delay)");

        d_async = 5'b01010;
        #20;
        if (q_sync !== 5'b01010) begin
            $display("FAIL: test 2 q_sync=%b", q_sync); errors = errors + 1;
        end else $display("PASS: test 2 (update propagates)");

        if (errors == 0) $display("=== ALL TESTS PASS ===");
        else             $display("=== %0d TESTS FAILED ===", errors);
        $finish;
    end
endmodule

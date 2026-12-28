`timescale 1ns/1ps
module clk_gate (
    input  wire clk,
    input  wire en,
    input  wire test_en,
    output wire gclk
);
    // Latch-based clock gate. Transparent when clk is LOW.
    // Prevents glitches when en changes while clk is HIGH.
    reg en_latched;
    always @(*) begin
        if (clk == 1'b0)
            en_latched = en | test_en;
    end
    assign gclk = clk & en_latched;
endmodule

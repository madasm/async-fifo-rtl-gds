//============================================================================
// Module      : sync_2ff
// Description : 2-flip-flop synchronizer. For Gray-code pointers only.
//               Do NOT use this for multi-bit binary signals.
//============================================================================
`timescale 1ns/1ps

module sync_2ff #(
    parameter integer WIDTH = 5
) (
    input  wire             clk,
    input  wire             rst_n,
    input  wire [WIDTH-1:0] d_async,
    output wire [WIDTH-1:0] q_sync
);

    (* ASYNC_REG = "TRUE" *) reg [WIDTH-1:0] meta_ff;
    (* ASYNC_REG = "TRUE" *) reg [WIDTH-1:0] sync_ff;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            meta_ff <= {WIDTH{1'b0}};
            sync_ff <= {WIDTH{1'b0}};
        end else begin
            meta_ff <= d_async;
            sync_ff <= meta_ff;
        end
    end

    assign q_sync = sync_ff;

endmodule

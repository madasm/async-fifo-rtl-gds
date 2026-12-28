//============================================================================
// Module      : reset_sync
// Description : Async-assert, sync-deassert reset synchronizer.
//               Output goes low immediately when input goes low.
//               Output goes high 2 clocks after input goes high.
//============================================================================
`timescale 1ns/1ps

module reset_sync (
    input  wire clk,
    input  wire rst_async_n,
    output wire rst_sync_n
);

    (* ASYNC_REG = "TRUE" *) reg [1:0] sync_ff;

    always @(posedge clk or negedge rst_async_n) begin
        if (!rst_async_n)
            sync_ff <= 2'b00;
        else
            sync_ff <= {sync_ff[0], 1'b1};
    end

    assign rst_sync_n = sync_ff[1];

endmodule

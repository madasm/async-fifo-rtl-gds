module hello_fifo (
    input  wire clk,
    input  wire rst_n,
    input  wire din,
    output reg  dout
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) dout <= 1'b0;
        else        dout <= din;
    end
endmodule

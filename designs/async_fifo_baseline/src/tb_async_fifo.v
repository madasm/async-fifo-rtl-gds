`timescale 1ns/1ps
module tb_async_fifo;
    localparam DATA_WIDTH = 8;
    localparam DEPTH = 8;
    localparam ADDR_WIDTH = 3;
    localparam PTR_WIDTH = 4;

    reg wr_clk = 0, rd_clk = 0;
    reg wr_rst_n = 0, rd_rst_n = 0;
    reg wr_en = 0, rd_en = 0;
    reg [DATA_WIDTH-1:0] din = 0;
    wire [DATA_WIDTH-1:0] dout;
    wire full, empty, almost_full, almost_empty;
    wire ecc_correct, ecc_uncorrect;
    reg [PTR_WIDTH-1:0] afull_thresh = 6;
    reg [PTR_WIDTH-1:0] aempty_thresh = 2;
    reg afull_thresh_we = 0, aempty_thresh_we = 0;

    always #5 wr_clk = ~wr_clk;
    always #7 rd_clk = ~rd_clk;

    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH), .DEPTH(DEPTH),
        .ADDR_WIDTH(ADDR_WIDTH), .PTR_WIDTH(PTR_WIDTH)
    ) dut (
        .wr_clk(wr_clk), .wr_rst_n(wr_rst_n), .wr_en(wr_en), .din(din),
        .full(full), .almost_full(almost_full),
        .afull_thresh(afull_thresh), .afull_thresh_we(afull_thresh_we),
        .rd_clk(rd_clk), .rd_rst_n(rd_rst_n), .rd_en(rd_en),
        .dout(dout), .empty(empty), .almost_empty(almost_empty),
        .aempty_thresh(aempty_thresh), .aempty_thresh_we(aempty_thresh_we),
        .ecc_correct(ecc_correct), .ecc_uncorrect(ecc_uncorrect)
    );

    integer errors = 0;
    integer i;
    reg [DATA_WIDTH-1:0] captured;

    task write_word(input [DATA_WIDTH-1:0] d);
        begin
            @(posedge wr_clk); #1;
            wr_en = 1; din = d;
            @(posedge wr_clk); #1;
            wr_en = 0; din = 0;
        end
    endtask

    task read_word;
        begin
            @(posedge rd_clk); #1;
            rd_en = 1;
            @(posedge rd_clk); #1;
            rd_en = 0;
            captured = dout;
        end
    endtask

    initial begin
        #20 wr_rst_n = 1;
        #20 rd_rst_n = 1;
        #100;

        // --- Test 1 ---
        for (i = 0; i < 4; i = i + 1) write_word(8'hA0 + i);
        #200;
        if (empty !== 1'b0) begin
            $display("FAIL t1"); errors = errors + 1;
        end else $display("PASS t1: 4 words written");

        // --- Test 2 ---
        for (i = 0; i < 4; i = i + 1) begin
            read_word;
            if (captured !== (8'hA0 + i)) begin
                $display("FAIL t2[%0d]: got %02h expected %02h", i, captured, 8'hA0 + i);
                errors = errors + 1;
            end
        end
        #200;
        if (empty !== 1'b1) begin
            $display("FAIL t2 empty"); errors = errors + 1;
        end else $display("PASS t2: 4 words read in order");

        // --- Test 3 ---
        for (i = 0; i < DEPTH; i = i + 1) write_word(8'h10 + i);
        #200;
        if (full !== 1'b1) begin
            $display("FAIL t3: not full"); errors = errors + 1;
        end else $display("PASS t3: full");

        // --- Test 4 ---
        for (i = 0; i < DEPTH; i = i + 1) begin
            read_word;
            if (captured !== (8'h10 + i)) begin
                $display("FAIL t4[%0d]: got %02h expected %02h", i, captured, 8'h10 + i);
                errors = errors + 1;
            end
        end
        #200;
        if (empty !== 1'b1) begin
            $display("FAIL t4 empty"); errors = errors + 1;
        end else $display("PASS t4: drained");

        if (errors == 0) $display("=== ALL TESTS PASS ===");
        else             $display("=== %0d FAILED ===", errors);
        $finish;
    end
endmodule

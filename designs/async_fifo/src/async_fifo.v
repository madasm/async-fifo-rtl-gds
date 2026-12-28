`timescale 1ns/1ps
module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 16,
    parameter ADDR_WIDTH = 4,
    parameter PTR_WIDTH  = 5,
    parameter AFULL_DEF  = 12,
    parameter AEMPTY_DEF = 4
) (
    input  wire                  wr_clk, wr_rst_n, wr_en,
    input  wire [DATA_WIDTH-1:0] din,
    output wire                  full, almost_full,
    input  wire [PTR_WIDTH-1:0]  afull_thresh,
    input  wire                  afull_thresh_we,

    input  wire                  rd_clk, rd_rst_n, rd_en,
    output reg  [DATA_WIDTH-1:0] dout,
    output wire                  empty, almost_empty,
    input  wire [PTR_WIDTH-1:0]  aempty_thresh,
    input  wire                  aempty_thresh_we,

    output reg                   ecc_correct, ecc_uncorrect
);
    localparam CW_WIDTH = DATA_WIDTH + 5;

    reg  [CW_WIDTH-1:0]  mem [0:DEPTH-1];
    reg  [PTR_WIDTH-1:0] wr_ptr_bin, rd_ptr_bin;
    reg  [PTR_WIDTH-1:0] afull_thresh_reg, aempty_thresh_reg;

    wire [PTR_WIDTH-1:0] wr_ptr_gray = wr_ptr_bin ^ (wr_ptr_bin >> 1);
    wire [PTR_WIDTH-1:0] rd_ptr_gray = rd_ptr_bin ^ (rd_ptr_bin >> 1);
    wire [PTR_WIDTH-1:0] rd_ptr_gray_sync_wr, wr_ptr_gray_sync_rd;
    wire wr_rst_sync_n, rd_rst_sync_n;

    reset_sync u_rst_wr (.clk(wr_clk), .rst_async_n(wr_rst_n), .rst_sync_n(wr_rst_sync_n));
    reset_sync u_rst_rd (.clk(rd_clk), .rst_async_n(rd_rst_n), .rst_sync_n(rd_rst_sync_n));

    sync_2ff #(.WIDTH(PTR_WIDTH)) u_sync_rd2wr (
        .clk(wr_clk), .rst_n(wr_rst_sync_n),
        .d_async(rd_ptr_gray), .q_sync(rd_ptr_gray_sync_wr));
    sync_2ff #(.WIDTH(PTR_WIDTH)) u_sync_wr2rd (
        .clk(rd_clk), .rst_n(rd_rst_sync_n),
        .d_async(wr_ptr_gray), .q_sync(wr_ptr_gray_sync_rd));

    function [PTR_WIDTH-1:0] gray2bin;
        input [PTR_WIDTH-1:0] g;
        integer k;
        begin
            gray2bin[PTR_WIDTH-1] = g[PTR_WIDTH-1];
            for (k = PTR_WIDTH-2; k >= 0; k = k - 1)
                gray2bin[k] = gray2bin[k+1] ^ g[k];
        end
    endfunction

    wire [PTR_WIDTH-1:0] rd_ptr_bin_sync_wr = gray2bin(rd_ptr_gray_sync_wr);
    wire [PTR_WIDTH-1:0] wr_ptr_bin_sync_rd = gray2bin(wr_ptr_gray_sync_rd);
    wire [PTR_WIDTH-1:0] wr_level = wr_ptr_bin - rd_ptr_bin_sync_wr;
    wire [PTR_WIDTH-1:0] rd_level = wr_ptr_bin_sync_rd - rd_ptr_bin;

    assign empty = (rd_ptr_bin == wr_ptr_bin_sync_rd);
    assign full  = (wr_ptr_gray == {~rd_ptr_gray_sync_wr[PTR_WIDTH-1:PTR_WIDTH-2],
                                     rd_ptr_gray_sync_wr[PTR_WIDTH-3:0]});
    assign almost_full  = (wr_level >= afull_thresh_reg);
    assign almost_empty = (rd_level <= aempty_thresh_reg);

    always @(posedge wr_clk or negedge wr_rst_sync_n)
        if (!wr_rst_sync_n) wr_ptr_bin <= 0;
        else if (wr_en && !full) wr_ptr_bin <= wr_ptr_bin + 1;

    always @(posedge rd_clk or negedge rd_rst_sync_n)
        if (!rd_rst_sync_n) rd_ptr_bin <= 0;
        else if (rd_en && !empty) rd_ptr_bin <= rd_ptr_bin + 1;

    wire [CW_WIDTH-1:0]   enc_codeword;
    wire [CW_WIDTH-1:0]   rd_codeword = mem[rd_ptr_bin[ADDR_WIDTH-1:0]];
    wire [DATA_WIDTH-1:0] dec_data;
    wire                  dec_correct_w, dec_uncorrect_w;

    ecc_secded u_ecc (
        .enc_data_in(din),
        .enc_codeword_out(enc_codeword),
        .dec_codeword_in(rd_codeword),
        .dec_data_out(dec_data),
        .dec_correct(dec_correct_w),
        .dec_uncorrect(dec_uncorrect_w));

    wire wr_en_gate = wr_en && !full;
    wire wr_clk_gated;
    clk_gate u_icg_wr (
        .clk(wr_clk), .en(wr_en_gate), .test_en(1'b0), .gclk(wr_clk_gated));

    always @(posedge wr_clk_gated)
        mem[wr_ptr_bin[ADDR_WIDTH-1:0]] <= enc_codeword;

    always @(posedge rd_clk or negedge rd_rst_sync_n)
        if (!rd_rst_sync_n) begin
            dout <= 0; ecc_correct <= 0; ecc_uncorrect <= 0;
        end else if (rd_en && !empty) begin
            dout <= dec_data;
            ecc_correct <= dec_correct_w;
            ecc_uncorrect <= dec_uncorrect_w;
        end else begin
            ecc_correct <= 0; ecc_uncorrect <= 0;
        end

    always @(posedge wr_clk or negedge wr_rst_sync_n)
        if (!wr_rst_sync_n) afull_thresh_reg <= AFULL_DEF;
        else if (afull_thresh_we) afull_thresh_reg <= afull_thresh;

    always @(posedge rd_clk or negedge rd_rst_sync_n)
        if (!rd_rst_sync_n) aempty_thresh_reg <= AEMPTY_DEF;
        else if (aempty_thresh_we) aempty_thresh_reg <= aempty_thresh;
endmodule

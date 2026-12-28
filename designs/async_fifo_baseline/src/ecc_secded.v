`timescale 1ns/1ps
module ecc_secded (
    input  wire [7:0]  enc_data_in,
    output wire [12:0] enc_codeword_out,
    input  wire [12:0] dec_codeword_in,
    output wire [7:0]  dec_data_out,
    output wire        dec_correct,
    output wire        dec_uncorrect
);

    // ---------- ENCODE ----------
    wire d0 = enc_data_in[0];
    wire d1 = enc_data_in[1];
    wire d2 = enc_data_in[2];
    wire d3 = enc_data_in[3];
    wire d4 = enc_data_in[4];
    wire d5 = enc_data_in[5];
    wire d6 = enc_data_in[6];
    wire d7 = enc_data_in[7];

    wire p1  = d0 ^ d1 ^ d3 ^ d4 ^ d6;
    wire p2  = d0 ^ d2 ^ d3 ^ d5 ^ d6;
    wire p4  = d1 ^ d2 ^ d3 ^ d7;
    wire p8  = d4 ^ d5 ^ d6 ^ d7;
    wire p13 = p1 ^ p2 ^ d0 ^ p4 ^ d1 ^ d2 ^ d3 ^ p8 ^ d4 ^ d5 ^ d6 ^ d7;

    assign enc_codeword_out = {p13, d7, d6, d5, d4, p8, d3, d2, d1, p4, d0, p2, p1};

    // ---------- DECODE ----------
    wire r1  = dec_codeword_in[0];
    wire r2  = dec_codeword_in[1];
    wire rd0 = dec_codeword_in[2];
    wire r4  = dec_codeword_in[3];
    wire rd1 = dec_codeword_in[4];
    wire rd2 = dec_codeword_in[5];
    wire rd3 = dec_codeword_in[6];
    wire r8  = dec_codeword_in[7];
    wire rd4 = dec_codeword_in[8];
    wire rd5 = dec_codeword_in[9];
    wire rd6 = dec_codeword_in[10];
    wire rd7 = dec_codeword_in[11];
    wire r13 = dec_codeword_in[12];

    wire c1  = r1  ^ rd0 ^ rd1 ^ rd3 ^ rd4 ^ rd6;
    wire c2  = r2  ^ rd0 ^ rd2 ^ rd3 ^ rd5 ^ rd6;
    wire c4  = r4  ^ rd1 ^ rd2 ^ rd3 ^ rd7;
    wire c8  = r8  ^ rd4 ^ rd5 ^ rd6 ^ rd7;
    wire c13 = r13 ^ r1 ^ r2 ^ rd0 ^ r4 ^ rd1 ^ rd2 ^ rd3 ^ r8 ^ rd4 ^ rd5 ^ rd6 ^ rd7;

    wire [3:0] syndrome = {c8, c4, c2, c1};

    wire single_error = (syndrome != 4'b0000) && (c13 == 1'b1);
    wire double_error = (syndrome != 4'b0000) && (c13 == 1'b0);
    wire p13_error    = (syndrome == 4'b0000) && (c13 == 1'b1);

    wire [12:0] corrected;
    genvar i;
    generate
        for (i = 0; i < 13; i = i + 1) begin : g_fix
            assign corrected[i] = (single_error && (syndrome == i + 1)) ?
                                  ~dec_codeword_in[i] : dec_codeword_in[i];
        end
    endgenerate

    assign dec_data_out = {corrected[11], corrected[10], corrected[9], corrected[8],
                           corrected[6],  corrected[5],  corrected[4], corrected[2]};

    assign dec_correct   = single_error || p13_error;
    assign dec_uncorrect = double_error;

endmodule

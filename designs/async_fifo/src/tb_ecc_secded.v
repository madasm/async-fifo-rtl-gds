`timescale 1ns/1ps
module tb_ecc_secded;
    reg  [7:0]  enc_data_in;
    wire [12:0] enc_codeword_out;
    reg  [12:0] dec_codeword_in;
    wire [7:0]  dec_data_out;
    wire        dec_correct;
    wire        dec_uncorrect;

    ecc_secded dut (
        .enc_data_in(enc_data_in),
        .enc_codeword_out(enc_codeword_out),
        .dec_codeword_in(dec_codeword_in),
        .dec_data_out(dec_data_out),
        .dec_correct(dec_correct),
        .dec_uncorrect(dec_uncorrect)
    );

    integer errors = 0;
    reg [12:0] clean;

    initial begin
        enc_data_in = 8'hA5;
        #1 clean = enc_codeword_out;

        // Test 1: no error
        dec_codeword_in = clean;
        #1;
        if (dec_data_out !== 8'hA5 || dec_correct !== 0 || dec_uncorrect !== 0) begin
            $display("FAIL t1: data=%h cor=%b unc=%b", dec_data_out, dec_correct, dec_uncorrect);
            errors = errors + 1;
        end else $display("PASS t1: clean codeword");

        // Test 2: single-bit error in data bit
        dec_codeword_in = clean ^ 13'b000_0000_0000_0100;
        #1;
        if (dec_data_out !== 8'hA5 || dec_correct !== 1 || dec_uncorrect !== 0) begin
            $display("FAIL t2: data=%h cor=%b unc=%b", dec_data_out, dec_correct, dec_uncorrect);
            errors = errors + 1;
        end else $display("PASS t2: single-bit data error corrected");

        // Test 3: single-bit error in parity bit
        dec_codeword_in = clean ^ 13'b000_0000_0000_0001;
        #1;
        if (dec_data_out !== 8'hA5 || dec_correct !== 1 || dec_uncorrect !== 0) begin
            $display("FAIL t3: data=%h cor=%b unc=%b", dec_data_out, dec_correct, dec_uncorrect);
            errors = errors + 1;
        end else $display("PASS t3: single-bit parity error corrected");

        // Test 4: double-bit error
        dec_codeword_in = clean ^ 13'b000_0000_0001_0100;
        #1;
        if (dec_uncorrect !== 1) begin
            $display("FAIL t4: data=%h cor=%b unc=%b", dec_data_out, dec_correct, dec_uncorrect);
            errors = errors + 1;
        end else $display("PASS t4: double-bit error detected");

        if (errors == 0) $display("=== ALL TESTS PASS ===");
        else             $display("=== %0d TESTS FAILED ===", errors);
        $finish;
    end
endmodule

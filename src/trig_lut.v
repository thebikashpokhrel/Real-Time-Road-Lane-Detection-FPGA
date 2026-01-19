`timescale 1ns / 1ps

module trig_lut(
    input clk,
    input [4:0] theta_idx,
    output reg signed [7:0] cos_val,
    output reg signed [7:0] sin_val
);
    reg signed [7:0] cos_table [0:31];
    reg signed [7:0] sin_table [0:31];

    initial begin
        // 180 degrees / 6 deg diff / 30 steps
        // Q1.5 format
        // Values scaled by 64 (1.0 = 64)
        cos_table[0] = 64; sin_table[0] = 0;
        cos_table[1] = 64; sin_table[1] = 7;
        cos_table[2] = 63; sin_table[2] = 13;
        cos_table[3] = 61; sin_table[3] = 20;
        cos_table[4] = 58; sin_table[4] = 26;
        cos_table[5] = 55; sin_table[5] = 32;
        cos_table[6] = 52; sin_table[6] = 38;
        cos_table[7] = 48; sin_table[7] = 43;
        cos_table[8] = 43; sin_table[8] = 48;
        cos_table[9] = 38; sin_table[9] = 52;
        cos_table[10] = 32; sin_table[10] = 55;
        cos_table[11] = 26; sin_table[11] = 58;
        cos_table[12] = 20; sin_table[12] = 61;
        cos_table[13] = 13; sin_table[13] = 63;
        cos_table[14] = 7; sin_table[14] = 64;
        cos_table[15] = 0; sin_table[15] = 64;
        cos_table[16] = -7; sin_table[16] = 64;
        cos_table[17] = -13; sin_table[17] = 63;
        cos_table[18] = -20; sin_table[18] = 61;
        cos_table[19] = -26; sin_table[19] = 58;
        cos_table[20] = -32; sin_table[20] = 55;
        cos_table[21] = -38; sin_table[21] = 52;
        cos_table[22] = -43; sin_table[22] = 48;
        cos_table[23] = -48; sin_table[23] = 43;
        cos_table[24] = -52; sin_table[24] = 38;
        cos_table[25] = -55; sin_table[25] = 32;
        cos_table[26] = -58; sin_table[26] = 26;
        cos_table[27] = -61; sin_table[27] = 20;
        cos_table[28] = -63; sin_table[28] = 13;
        cos_table[29] = -64; sin_table[29] = 7;
    end

    always @(posedge clk) begin
        cos_val <= cos_table[theta_idx];
        sin_val <= sin_table[theta_idx];
    end
endmodule
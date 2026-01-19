`timescale 1ns/1ps

module hough_accumulator #(
    parameter RHO_BITS = 10,
    parameter THETA_BITS = 5,
    parameter RHO_MAX = 362 // sqrt(w^2 + h^2) for 256x256 image
)(
    input clk,
    input rst,

    input vote_valid,
    input signed [RHO_BITS-1:0] rho_in,
    input [THETA_BITS-1:0] theta_in,

    output reg vote_done,
    output reg signed [RHO_BITS-1:0] rho_out,
    output reg [THETA_BITS-1:0] theta_out
);

    localparam THETA_SIZE = 30;
    localparam RHO_SIZE = 2*RHO_MAX + 1;
    reg [15:0] accumulator [0:RHO_SIZE-1][0:THETA_SIZE-1];
    reg [RHO_BITS-1:0] rho_idx;

    integer i, j;

    //voting process
    always @(posedge clk) begin
        if(rst) begin
            for (i = 0; i< RHO_SIZE; i = i + 1) begin
                for (j = 0; j < THETA_SIZE; j = j + 1) begin
                    accumulator[i][j] <= 16'd0;
                end
            end
        end

        else if (vote_valid) begin
            rho_idx = rho_in + RHO_MAX;

            if(rho_in < RHO_SIZE && theta_in < THETA_SIZE) begin
                accumulator[rho_in][theta_in] <= accumulator[rho_in][theta_in] + 1'b1;
            end
        end
    end

    //peak detection process
    reg [RHO_BITS-1:0] rho_idx_2;
    reg [THETA_BITS-1:0] theta_idx_2;
    reg [15:0] max_votes;

    localparam IDLE = 2'd0;
    localparam SCAN = 2'd1;
    localparam DONE = 2'd2;

    reg [1:0] state;

    always @(posedge clk ) begin
        if(rst) begin
            state <= IDLE;
            rho_idx_2 <= 0;
            theta_idx_2 <= 0;
            max_votes <= 16'd0;
            rho_out <= 0;
            theta_out <= 0;
            vote_done <= 1'b0;
        end

        else begin
            case (state)
                IDLE: begin
                    vote_done <= 1'b0;
                    if(!vote_valid) begin
                        state <= SCAN;
                        rho_idx_2 <= 0;
                        theta_idx_2 <= 0;
                        max_votes <= 16'd0;
                    end
                end

                SCAN: begin
                    if(accumulator[rho_idx_2][theta_idx_2] > max_votes) begin
                        max_votes <= accumulator[rho_idx_2][theta_idx_2];
                        rho_out <= rho_idx_2;
                        theta_out <= theta_idx_2;
                    end

                    if (theta_idx_2 < THETA_SIZE - 1) 
                        theta_idx_2 <= theta_idx_2 + 1'b1;
                    else begin
                        theta_idx_2 <= 0;
                        if (rho_idx_2 < RHO_SIZE - 1) begin
                            rho_idx_2 <= rho_idx_2 + 1'b1;
                        end
                        else begin
                            state <= DONE;
                        end
                    end
                end

                DONE: begin
                    vote_done <= 1'b1;
                    state <= IDLE;
                end
            endcase
        end
    end
endmodule
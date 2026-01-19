`timescale 1ns / 1ps

module hough_voting(
    input clk,
    input rst,

    input pixel_in_valid,
    input coord_valid,

    input [7:0] edge_pixel,
    input [7:0] x_coord,
    input [7:0] y_coord,

    input signed [7:0] cos_theta,
    input signed [7:0] sin_theta,

    output reg signed [9:0] rho_out,
    output reg [4:0] theta_out,
    output reg vote_valid
);

    reg [4:0] theta_counter;
    reg edge_pixel_latched;
    reg [7:0] x_latched;
    reg [7:0] y_latched;

    always @(posedge clk) begin
        if(rst) begin
            edge_pixel_latched <= 1'b0;
            x_latched <= 8'd0;
            y_latched <= 8'd0;
            theta_counter <= 5'd0;
        end

        else begin
            if(pixel_in_valid && edge_pixel == 8'hFF && !edge_pixel_latched) begin
                edge_pixel_latched <= 1'b1;
                x_latched <= x_coord;
                y_latched <= y_coord;
                theta_counter <= 5'd0;
            end
            else if (edge_pixel_latched) begin
                if(theta_counter == 5'd29)
                    edge_pixel_latched <= 1'b0;
                else
                    theta_counter <= theta_counter + 1'b1;
            end
        end
    end

    wire signed [15:0] rho_temp;

    assign rho_temp = (x_latched * cos_theta + y_latched * sin_theta);

    always @(posedge clk ) begin
        if(rst) begin
            rho_out <= 10'd0;
            theta_out <= 5'd0;
            vote_valid <= 1'b0;
        end

        else if(edge_pixel_latched) begin
            rho_out <= rho_temp >>> 6;
            theta_out <= theta_counter;
            vote_valid <= 1'b1;
        end

        else 
            vote_valid <= 1'b0;
    end
endmodule


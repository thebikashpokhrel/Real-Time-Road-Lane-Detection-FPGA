`timescale 1ns/1ps

module coordinate_gen(
    input clk,
    input rst,
    input pixel_in_valid,

    output reg [7:0] x_coord,
    output reg [7:0] y_coord,
    output reg coord_valid
);

    always @(posedge clk) begin
        if(rst) begin
            x_coord <= 8'd0;
            y_coord <= 8'd0;
        end

        else begin
            coord_valid <= pixel_in_valid;

            if(pixel_in_valid) begin
                if(x_coord == 8'd255) begin
                    x_coord <= 8'd0;

                    if(y_coord == 8'd255)
                        y_coord <= 8'd0;
                    else
                        y_coord <= y_coord + 1'd1; 
                end

                else begin
                    x_coord <= x_coord + 1'd1;
                end
            end
        end
    end
    
endmodule
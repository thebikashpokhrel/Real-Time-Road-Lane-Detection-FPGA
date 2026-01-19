`timescale 1ns / 1ps
module tb;

    reg clk;
    reg reset;
    reg [7:0] img_flat [0:65535];  // 256x256 image
    reg [7:0] img_data;
    reg image_data_valid;
    integer i;

    // Output file
    integer out_file;

    // Lane detection outputs
    wire vote_done;
    wire signed [9:0] rho_out;
    wire [4:0] theta_out;

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;  // 100 MHz clock
    end

    // Load image and feed pixels
    initial begin
        reset = 0;
        image_data_valid = 0;

        #100;
        reset = 1;
        #100;

        $readmemh("input_image.txt", img_flat);
        out_file = $fopen("detected_lines.txt", "w");

        // Feed entire image
        for (i = 0; i < 256*256; i = i + 1) begin
            @(posedge clk);
            img_data <= img_flat[i];
            image_data_valid <= 1'b1;
        end

        @(posedge clk);
        image_data_valid <= 0;
    end

    // Capture multiple peaks
    always @(posedge clk) begin
        if (vote_done) begin
            $fwrite(out_file, "%0d %0d\n", rho_out, theta_out);  // write each peak
        end
    end

    // Stop simulation after enough time
    initial begin
        #2000000;  // adjust depending on pipeline depth
        $fclose(out_file);
        $stop;
    end

    // Instantiate lane detection top
    lane_detection_top dut (
        .axi_clk(clk),
        .axi_rst_n(reset),
        .pixel_in_valid(image_data_valid),
        .pixel_in(img_data),
        .pixel_out_ready(),
        .vote_done(vote_done),
        .rho_out(rho_out),
        .theta_out(theta_out)
    );

endmodule

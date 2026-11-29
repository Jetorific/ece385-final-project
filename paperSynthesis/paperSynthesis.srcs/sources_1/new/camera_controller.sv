`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/28/2026 03:41:21 PM
// Design Name: 
// Module Name: camera_controller
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

// For purpose of receiving VGA camera data and providing a suitable access point
//  to the MicroBlaze. Will be turned into an IP. Does not handle OV7670 setup/config.
module camera_controller(
    input logic S_VS,
    input logic S_HS,
    input logic S_PCLK,
    input logic [7:0] S_DATA,
    
    input logic [9:0] disp_drawX,
    input logic [9:0] disp_drawY,
    input logic disp_pixel_clk,
    
    output logic [11:0] disp_rgb
);
    logic [18:0] addra;
    logic [3:0] wr_data;
    logic wea;
    
    logic [18:0] addrb;
    logic [3:0] rd_data;
    
    blk_mem_gen_0 bram (
        .addra(addra),
        .clka(S_PCLK),
        .dina(wr_data),
        .ena(1'b1),
        .wea(wea),
        
        .addrb(addrb),
        .clkb(disp_pixel_clk),
        .doutb(rd_data),
        .enb(1'b1)
    );
    
    // Write camera data to BRAM
    logic byte_phase;   // 0: Y, 1: U/V
    always_ff @(posedge S_PCLK) begin
        if (S_VS) begin         // New frame
            addra <= 'b0;
            byte_phase <= 1'b0;
            wea <= 1'b0;
        end else begin
            wea <= 1'b0;
            if (wea && (addra < 19'd307199))    // 307200 pixels in total
                addra <= addra + 19'b1;
                
            if (S_HS) begin     // Valid data
                byte_phase <= ~byte_phase;
                if (!byte_phase) begin      // Ignore U and V bits
                    wr_data <= S_DATA[7:4]; // Get 4 bits of Y (luminance)
                    wea <= 1'b1;    // Write luminance to BRAM
                end
            end else begin
                byte_phase <= 1'b0; // Reset at each new line
            end
        end
    end
    
    // Read camera data from BRAM
    logic in_range, in_range_d;
    always_comb begin
        in_range = (disp_drawX < 10'd640) && (disp_drawY < 10'd480);
        
        // y*640 + x = (y<<9) + (y<<7) + x
        if (in_range)
            addrb = ({9'd0, disp_drawY} << 9) + ({9'd0, disp_drawY} << 7) + {9'd0, disp_drawX};
        else
            addrb = 19'b0;
        
        disp_rgb = in_range_d ? {rd_data, rd_data, rd_data} : 12'h000;
    end
    
    // in_range_d accounts for 1 clock cycle of BRAM latency
    always_ff @(posedge disp_pixel_clk) begin
        in_range_d <= in_range;
    end
endmodule

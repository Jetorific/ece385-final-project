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
    input  logic        clk,          // system clock (sys_clk_100)
    input  logic        S_VS,
    input  logic        S_HS,
    input  logic        S_PCLK,       // sampled as data, NOT used as a clock
    input  logic [7:0]  S_DATA,

    input  logic [9:0]  disp_drawX,
    input  logic [9:0]  disp_drawY,
    input  logic        disp_pixel_clk,

    output logic [11:0] disp_rgb
);
    logic [18:0] addra;
    logic [3:0] wr_data;
    logic wea;
    
    logic [18:0] addrb;
    logic [3:0] rd_data;
    
    blk_mem_gen_0 bram (
        .addra(addra),
        .clka(clk),
        .dina(wr_data),
        .ena(1'b1),
        .wea(wea),

        .addrb(addrb),
        .clkb(disp_pixel_clk),
        .doutb(rd_data),
        .enb(1'b1)
    );
    
    // Two-stage sampling of camera signals in the clk domain.
    // PCLK, VS, HS and DATA all go through the same pipeline so they stay aligned.
    logic       pclk_s1, pclk_s2;
    logic       vs_s1,   vs_s2;
    logic       hs_s1,   hs_s2;
    logic [7:0] data_s1, data_s2;

    always_ff @(posedge clk) begin
        pclk_s1 <= S_PCLK;  pclk_s2 <= pclk_s1;
        vs_s1   <= S_VS;    vs_s2   <= vs_s1;
        hs_s1   <= S_HS;    hs_s2   <= hs_s1;
        data_s1 <= S_DATA;  data_s2 <= data_s1;
    end

    // Rising edge seen at stage 1. Stage 2 values were sampled just before
    // that edge, when the OV7670 data is stable (it changes after the falling edge).
    logic pclk_rise;
    assign pclk_rise = pclk_s1 & ~pclk_s2;

    // Write camera data to BRAM
    logic byte_phase;   // 0: Y, 1: U/V
    always_ff @(posedge clk) begin
        wea <= 1'b0;    // wea is a one-clk pulse

        // Advance the address after each write (wea is high for one clk only)
        if (wea && (addra < 19'd307199))
            addra <= addra + 19'b1;

        if (vs_s2) begin                // New frame
            addra      <= 19'b0;
            byte_phase <= 1'b0;
        end else if (pclk_rise) begin   // One camera pixel-clock tick
            if (hs_s2) begin            // Valid data
                byte_phase <= ~byte_phase;
                if (!byte_phase) begin
                    wr_data <= data_s2[7:4];
                    wea     <= 1'b1;
                end
            end else begin
                byte_phase <= 1'b0;     // Reset at each new line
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

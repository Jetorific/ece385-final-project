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
    input  logic [15:0] sw,

    output logic [7:0] disp_rgb [3]
);
    logic [17:0] addra; // Indexing 153600 vertically-merged pixels
    logic [7:0] wr_data;
    logic wea;
    
    logic [17:0] addrb;
    logic [7:0] rd_data;
    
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
    
    // ---- 3-stage synchronizer for every camera signal ----
    logic [2:0] pclk_sr, vs_sr, hs_sr;      // Shift registers
    logic [7:0] data_s1, data_s2, data_s3;
    
    always_ff @(posedge clk) begin
        pclk_sr <= {pclk_sr[1:0], S_PCLK};
        vs_sr   <= {vs_sr[1:0],   S_VS};
        hs_sr   <= {hs_sr[1:0],   S_HS};
        data_s1 <= S_DATA; data_s2 <= data_s1; data_s3 <= data_s2;
    end
    
    // 2/3 majority filter on PCLK: rejects single-sample glitches
    logic pclk_maj, pclk_maj_q, pclk_rise;
    assign pclk_maj = (pclk_sr[0] & pclk_sr[1]) | (pclk_sr[1] & pclk_sr[2]) | (pclk_sr[0] & pclk_sr[2]);
    always_ff @(posedge clk) pclk_maj_q <= pclk_maj;
    assign pclk_rise = pclk_maj & ~pclk_maj_q;
    
    // VSYNC counts only if high for 3 consecutive samples
    logic vs_f;             // Filtered vysnc
    assign vs_f = &vs_sr;   // ANDs all bits of vs_sr
    
    // Oldest stage = value sampled just before the PCLK edge
    logic       hs_now;
    logic [7:0] data_now;
    assign hs_now   = hs_sr[2];
    assign data_now = data_s3;
    
    // ---- Line tracking with debounced end-of-line ----
    localparam int LINE_END_CLKS = 16;      // Expect 16 clock pulses at the end of the line
    logic [4:0] hs_low_cnt;                 // When hsync goes low, the line has finished
    logic       in_line;
    
    always_ff @(posedge clk) begin
        if (vs_f) begin
            in_line    <= 1'b0;
            hs_low_cnt <= '0;
        end else if (hs_now) begin
            in_line    <= 1'b1;
            hs_low_cnt <= '0;
        end else if (in_line) begin
            if (hs_low_cnt == LINE_END_CLKS) in_line <= 1'b0;
            else                             hs_low_cnt <= hs_low_cnt + 1'b1;
        end
    end
    
    logic in_line_q;
    always_ff @(posedge clk) in_line_q <= in_line;
    logic line_start, line_end;
    assign line_start = in_line  & ~in_line_q;  // Helps to synchronize x coordinate and phase
    assign line_end   = ~in_line &  in_line_q;  //  ...
    
    // ---- x/y counters and BRAM write ----
    logic [9:0] x, y;
    logic       phase;     // 0: Y byte, 1: U/V byte
    
    // ---- Average two rows together ----
    (* ram_style = "distributed" *) logic [7:0] linebuf [0:639];    // Store pixel data for one line to be averaged later (LUTRAM)
    logic [8:0] pair_sum;                                           // old pixel + new pixel
    assign pair_sum = {1'b0, linebuf[x[9:0]]} + {1'b0, data_now};   //  ...
    
    always_ff @(posedge clk) begin
        wea <= 1'b0;
    
        if (vs_f) begin
            x <= '0; y <= '0; phase <= 1'b0;
        end else begin
            if (line_end) begin
                if (y < 10'd1000) y <= y + 1'b1;
                x     <= '0;
                phase <= 1'b0;
            end else if (line_start) begin
                x     <= '0;
                phase <= 1'b0;
            end else if (in_line && pclk_rise) begin
                phase <= ~phase;    // Invert phase for next byte
                if (!phase) begin   // Capture data if looking at Y byte
                    if (hs_now && x < 10'd640 && y < 10'd480) begin // If (x,y) within active camera region
                        if (!y[0]) begin
                            linebuf[x] <= data_now;
                        end else begin
                            addra   <= ({9'd0, y[9:1]} << 9) + ({9'd0, y[9:1]} << 7) + {9'd0, x}; // 640*floor(y/2) + x
                            wr_data <= pair_sum[8:1];   // Get 8 bits of luminance
                            wea     <= 1'b1;            // Write to memory
                        end
                    end
                    x <= x + 1'b1;
                end
            end
        end
    end
    
    // Read camera data from BRAM
    logic in_range, in_range_d;
    always_comb begin
        in_range = (disp_drawX < 10'd640) && (disp_drawY < 10'd480);
        
        // y*640 + x = (y<<9) + (y<<7) + x
        if (in_range)
            addrb = ({9'd0, disp_drawY[9:1]} << 9) + ({9'd0, disp_drawY[9:1]} << 7) + {9'd0, disp_drawX};
        else
            addrb = 18'b0;
        
        disp_rgb = in_range_d ? '{rd_data, rd_data, rd_data} : '{8'h00, 8'h00, 8'h00};
    end
    
    // in_range_d accounts for 1 clock cycle of BRAM latency
    always_ff @(posedge disp_pixel_clk) begin
        in_range_d <= in_range;
    end
endmodule

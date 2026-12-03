`timescale 1 ns / 1 ps

module camera_controller_v1_0 #(
    // Users to add parameters here

    // User parameters ends
    // Do not modify the parameters beyond this line

    parameter int C_S00_AXI_DATA_WIDTH = 32,
    parameter int C_S00_AXI_ADDR_WIDTH = 6
)(
    // Users to add ports here
    input  logic        clk,          // system clock (sys_clk_100)
    input  logic        S_VS,
    input  logic        S_HS,
    input  logic        S_PCLK,       // sampled as data, NOT used as a clock
    input  logic [7:0]  S_DATA,
    
    input  logic [9:0]  disp_drawX,
    input  logic [9:0]  disp_drawY,
    input  logic        disp_pixel_clk,
    
    output logic [23:0] disp_rgb,

    // User ports ends
    // Do not modify the ports beyond this line

    input  logic                                   s00_axi_aclk,
    input  logic                                   s00_axi_aresetn,
    input  logic [C_S00_AXI_ADDR_WIDTH-1:0]        s00_axi_awaddr,
    input  logic [2:0]                             s00_axi_awprot,
    input  logic                                   s00_axi_awvalid,
    output logic                                   s00_axi_awready,
    input  logic [C_S00_AXI_DATA_WIDTH-1:0]        s00_axi_wdata,
    input  logic [(C_S00_AXI_DATA_WIDTH/8)-1:0]    s00_axi_wstrb,
    input  logic                                   s00_axi_wvalid,
    output logic                                   s00_axi_wready,
    output logic [1:0]                             s00_axi_bresp,
    output logic                                   s00_axi_bvalid,
    input  logic                                   s00_axi_bready,
    input  logic [C_S00_AXI_ADDR_WIDTH-1:0]        s00_axi_araddr,
    input  logic [2:0]                             s00_axi_arprot,
    input  logic                                   s00_axi_arvalid,
    output logic                                   s00_axi_arready,
    output logic [C_S00_AXI_DATA_WIDTH-1:0]        s00_axi_rdata,
    output logic [1:0]                             s00_axi_rresp,
    output logic                                   s00_axi_rvalid,
    input  logic                                   s00_axi_rready
);
    logic phase_init, swap_bytes;
    logic [9:0]  probe_x;
    logic [31:0] probe_data;

    camera_controller_v1_0_S00_AXI #(
        .C_S_AXI_DATA_WIDTH(C_S00_AXI_DATA_WIDTH),
        .C_S_AXI_ADDR_WIDTH(C_S00_AXI_ADDR_WIDTH)
    ) camera_controller_v1_0_S00_AXI_inst (
        .phase_init(phase_init),
        .swap_bytes(swap_bytes),
        .probe_x(probe_x),
        .probe_data(probe_data),
        
        .S_AXI_ACLK    (s00_axi_aclk),
        .S_AXI_ARESETN (s00_axi_aresetn),
        .S_AXI_AWADDR  (s00_axi_awaddr),
        .S_AXI_AWPROT  (s00_axi_awprot),
        .S_AXI_AWVALID (s00_axi_awvalid),
        .S_AXI_AWREADY (s00_axi_awready),
        .S_AXI_WDATA   (s00_axi_wdata),
        .S_AXI_WSTRB   (s00_axi_wstrb),
        .S_AXI_WVALID  (s00_axi_wvalid),
        .S_AXI_WREADY  (s00_axi_wready),
        .S_AXI_BRESP   (s00_axi_bresp),
        .S_AXI_BVALID  (s00_axi_bvalid),
        .S_AXI_BREADY  (s00_axi_bready),
        .S_AXI_ARADDR  (s00_axi_araddr),
        .S_AXI_ARPROT  (s00_axi_arprot),
        .S_AXI_ARVALID (s00_axi_arvalid),
        .S_AXI_ARREADY (s00_axi_arready),
        .S_AXI_RDATA   (s00_axi_rdata),
        .S_AXI_RRESP   (s00_axi_rresp),
        .S_AXI_RVALID  (s00_axi_rvalid),
        .S_AXI_RREADY  (s00_axi_rready)
    );

    // Add user logic here
    
    logic [17:0] fb_addra;      // Indexing 153600 vertically-merged pixels
    logic [8:0]  fb_wr_data;    // 9 bits per "pixeL"
    logic        fb_wea;
    
    logic [17:0] fb_addrb;
    logic [8:0]  fb_rd_data;
    
    // Frame buffer for HDMI output
    blk_mem_gen_0 frame_buffer (
        .addra(fb_addra),
        .clka(clk),
        .dina(fb_wr_data),
        .ena(1'b1),
        .wea(fb_wea),

        .addrb(fb_addrb),
        .clkb(disp_pixel_clk),
        .doutb(fb_rd_data),
        .enb(1'b1)
    );
    
    logic [9:0]  tc_addra;      // Indexing 640 columns
    logic [25:0] tc_wr_data;    // 26 bits of data per column, as specified below
    logic        tc_wea;
    
    logic [9:0]  tc_addrb;
    logic [25:0] tc_rd_data;
    
    // Store thresholded pixel counts per column, as well as a running sum of their positions
    //  [25:17] - # of thresholded pixels in given column
    //  [16:0] - sum of positions of thresholded pixels
    blk_mem_gen_1 threshold_counts (
        .addra(tc_addra),
        .clka(clk),
        .dina(tc_wr_data),
        .ena(1'b1),
        .wea(tc_wea),

        .addrb(tc_addrb),
        .clkb(s00_axi_aclk),
        .doutb(tc_rd_data),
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
    logic       phase;     // 0: RRRRR GGG;   1: GGG BBBBB
    
    // ---- Average two rows together ----
    (* ram_style = "distributed" *) logic [8:0] linebuf [0:639];    // Store pixel data for one line to be averaged later (LUTRAM)
    // LUTRAM good for smaller buffers
//    logic [5:0]  pixel_rg;                                          // Store 3 bits each of red and green
//    logic [8:0]  pixel_rgb;                                         // Red, green, and blue
//    assign pixel_rgb = {pixel_rg, data_now[4:2]};                   //  ...
    
    logic [8:0] pixel_rgb;
    logic [7:0] first_byte;
    logic [7:0] hi, lo;
    assign hi = swap_bytes ? data_now  : first_byte;
    assign lo = swap_bytes ? first_byte : data_now;
    assign pixel_rgb = {hi[7:5], hi[2:0], lo[4:2]};
    
    logic [11:0] pair_sum;                                          // old pixel + new pixel
    assign pair_sum = {                                             //  ...
        {1'b0, linebuf[x[9:0]][8:6]} + {1'b0, pixel_rgb[8:6]},      //  ... (red)
        {1'b0, linebuf[x[9:0]][5:3]} + {1'b0, pixel_rgb[5:3]},      //  ... (green)
        {1'b0, linebuf[x[9:0]][2:0]} + {1'b0, pixel_rgb[2:0]}       //  ... (blue)
    };
    
    always_ff @(posedge clk) begin
        fb_wea <= 1'b0;
    
        if (vs_f) begin
            x <= '0; y <= '0; phase <= phase_init;
        end else begin
            if (line_end) begin
                if (y < 10'd1000) y <= y + 1'b1;
                x     <= '0;
                phase <= phase_init;
            end else if (line_start) begin
                x     <= '0;
                phase <= phase_init;
            end else if (in_line && pclk_rise) begin
                phase <= ~phase;    // Invert phase for next byte
                if (hs_now && x < 10'd640 && y < 10'd480) begin     // If (x,y) within active camera region
                    if (phase && y == 10'd240 && x == probe_x)
                        probe_data <= {16'd0, first_byte, data_now};
                    if (!y[0]) begin
                        if (!phase)
//                            pixel_rg <= {data_now[7:5], data_now[2:0]}; // Get most significant 3 bits of red and green
                            first_byte <= data_now;
                        else
                            linebuf[x] <= pixel_rgb;        // Store old pixel rgb in buffer
                    end else begin
                        if (!phase) begin
//                            pixel_rg <= {data_now[7:5], data_now[2:0]}; // Get most significant 3 bits of red and green
                            first_byte <= data_now;
                        end else begin
                            fb_addra   <= ({9'd0, y[9:1]} << 9) + ({9'd0, y[9:1]} << 7) + {9'd0, x}; // 640*floor(y/2) + x
//                            fb_wr_data <= {pair_sum[11:9], pair_sum[7:5], pair_sum[3:1]};    // Get averaged 3 bits each of rgb
                            fb_wr_data <= pixel_rgb;
                            fb_wea     <= 1'b1;             // Write to memory
                        end
                    end
                end
                if (phase)
                    x <= x + 1'b1;
            end
        end
    end
    
    // Turn 3 bit color into 8 bit color
    function automatic logic [7:0] expand3(input logic [2:0] c);
        return {c, c, c[2:1]};
    endfunction
    
    // Read camera data from BRAM
    logic in_range, in_range_d;
    always_comb begin
        in_range = (disp_drawX < 10'd640) && (disp_drawY < 10'd480);
        
        // y*640 + x = (y<<9) + (y<<7) + x
        if (in_range)
            fb_addrb = ({9'd0, disp_drawY[9:1]} << 9) + ({9'd0, disp_drawY[9:1]} << 7) + {9'd0, disp_drawX};
        else
            fb_addrb = 18'b0;
        
        disp_rgb = in_range_d ? {expand3(fb_rd_data[8:6]), expand3(fb_rd_data[5:3]), expand3(fb_rd_data[2:0])} : 24'h000000;
    end
    
    // in_range_d accounts for 1 clock cycle of BRAM latency
    always_ff @(posedge disp_pixel_clk) begin
        in_range_d <= in_range;
    end

    // User logic ends

endmodule
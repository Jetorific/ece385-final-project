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
    logic [4:0] threshold;
    logic [1:0] channel;
    logic       overlay_mask;
    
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
    logic [25:0] tc_wra_data;   // 26 bits of data per column, as specified below
    logic [25:0] tc_rda_data;   //  ...
    logic        tc_wea;
    
    logic [9:0]  tc_addrb;
    logic [25:0] tc_rdb_data;
    
    // Store thresholded pixel counts per column, as well as a running sum of their positions
    //  [25:17] - # of thresholded pixels in given column
    //  [16:0] - sum of positions of thresholded pixels
    blk_mem_gen_1 threshold_counts (
        .addra(tc_addra),
        .clka(clk),
        .dina(tc_wra_data),
        .douta(tc_rda_data),
        .ena(1'b1),
        .wea(tc_wea),

        .addrb(tc_addrb),
        .clkb(s00_axi_aclk),
        .dinb(26'b0),
        .doutb(tc_rdb_data),
        .enb(1'b1),
        .web(1'b0)
    );

    camera_controller_v1_0_S00_AXI #(
        .C_S_AXI_DATA_WIDTH(C_S00_AXI_DATA_WIDTH),
        .C_S_AXI_ADDR_WIDTH(C_S00_AXI_ADDR_WIDTH)
    ) camera_controller_v1_0_S00_AXI_inst (
        .threshold(threshold),
        .channel(channel),
        .overlay_mask(overlay_mask),
        
        .bram_addr(tc_addrb),
        .bram_data(tc_rdb_data),
        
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
    assign line_start = ~in_line  & in_line_q;  // Helps to synchronize x coordinate and phase
    assign line_end   = in_line &  ~in_line_q;  //  ...
    
    // ---- x/y counters and BRAM write ----
    logic [9:0] x, y;
    logic       phase;     // 0: RRRRR GGG;   1: GGG BBBBB
    
    // ---- Average two rows together ----
    (* ram_style = "distributed" *) logic [8:0] linebuf [0:639];    // Store pixel data for one line to be averaged later (LUTRAM)
    // LUTRAM good for smaller buffers
    
    logic [8:0] pixel_rgb;
    logic [14:0] full_pixel_rgb;
    logic [8:0] channel_rgb;
    logic [8:0] average_rgb;
    logic [7:0] first_byte;
    logic [7:0] hi, lo;
    assign hi = data_now;   // Swap hi and lo if there are some weird ah colors
    assign lo = first_byte; //  ...
    assign pixel_rgb = {hi[7:5], hi[1:0], lo[7:7], lo[4:2]}; // TEMPORARILY CUTTING TOP BIT OF GREEN OFF
    assign full_pixel_rgb = {hi[7:0], lo[7:6], lo[4:0]};
    
    logic [11:0] pair_sum;                                          // old pixel + new pixel
    assign pair_sum = {                                             //  ...
        {1'b0, linebuf[x[9:0]][8:6]} + {1'b0, pixel_rgb[8:6]},      //  ... (red)
        {1'b0, linebuf[x[9:0]][5:3]} + {1'b0, pixel_rgb[5:3]},      //  ... (green)
        {1'b0, linebuf[x[9:0]][2:0]} + {1'b0, pixel_rgb[2:0]}       //  ... (blue)
    };
    assign average_rgb = {pair_sum[11:9], pair_sum[7:5], pair_sum[3:1]}; // Get averaged 3 bits each of rgb
    
    logic [5:0] rg_sum, rb_sum, gb_sum;
    
    logic pixel_masked;
    always_comb begin
        rg_sum = full_pixel_rgb[14:10] + full_pixel_rgb[9:5];
        rb_sum = full_pixel_rgb[14:10] + full_pixel_rgb[4:0];
        gb_sum = full_pixel_rgb[9:5] + full_pixel_rgb[4:0];
        case (channel)
            2'h0: begin   // Mask red
                pixel_masked = {full_pixel_rgb[14:10], 1'b0} > gb_sum ? ({full_pixel_rgb[14:10], 1'b0} - gb_sum > threshold) : 1'b0;
                channel_rgb = 9'b111111111;
            end
            2'h1: begin   // Mask green
                pixel_masked = {full_pixel_rgb[9:5], 1'b0} > rb_sum ? ({full_pixel_rgb[9:5], 1'b0} - rb_sum > threshold) : 1'b0;
                channel_rgb = 9'b111111111;
            end
            2'h2: begin   // Mask blue
                pixel_masked = {full_pixel_rgb[4:0], 1'b0} > rg_sum ? ({full_pixel_rgb[4:0], 1'b0} - rg_sum > threshold) : 1'b0;
                channel_rgb = 9'b111111111;
            end
            2'h3: begin   // Mask black
                pixel_masked = (full_pixel_rgb[14:10] < threshold && full_pixel_rgb[9:5] < threshold && full_pixel_rgb[4:0] < threshold);
                channel_rgb = 9'b111111111;
            end
        endcase
    end
    
    logic [25:0] threshold_count;   // Temporarily store a columns existing threshold count
    assign tc_addra = x < 10'd640 ? x : 10'd639;
    
    always_ff @(posedge clk) begin
        fb_wea <= 1'b0;
        tc_wea <= 1'b0;
    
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
                if (hs_now && x < 10'd640 && y < 10'd480) begin     // If (x,y) within active camera region
                    // Threshold counts
                    if (!phase) begin
                        // Grab existing threshold count based on x
                        threshold_count <= (y == 10'd0) ? 26'b0 : tc_rda_data;
                    end else begin
                        tc_wra_data <= {threshold_count[25:17] + {8'b0, pixel_masked}, threshold_count[16:0] + (pixel_masked ? {7'b0, y} : 17'b0)};
                        tc_wea <= 1'b1;
                    end
                    
                    // Frame buffer shenanigans
                    if (!y[0]) begin
                        if (!phase)
                            first_byte <= data_now;
                        else
                            linebuf[x] <= pixel_rgb;        // Store old pixel rgb in buffer
                    end else begin
                        if (!phase) begin
                            first_byte <= data_now;
                        end else begin
                            fb_addra   <= ({9'd0, y[9:1]} << 9) + ({9'd0, y[9:1]} << 7) + {9'd0, x}; // 640*floor(y/2) + x
                            fb_wr_data <= (overlay_mask && pixel_masked) ? channel_rgb : average_rgb; 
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
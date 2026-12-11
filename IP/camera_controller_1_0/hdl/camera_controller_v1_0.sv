`timescale 1 ns / 1 ps

module camera_controller_v1_0 #(
    // Users to add parameters here

    // User parameters ends
    // Do not modify the parameters beyond this line

    parameter int C_S00_AXI_DATA_WIDTH = 32,
    parameter int C_S00_AXI_ADDR_WIDTH = 13   // 8 KB: regs 0x000, waveform 0x400, debug text 0x1000-0x195F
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

    // Audio visualizer: the oscillator bank's output sample and its new-sample toggle.
    // Both come from the oscillator bank, which runs on the same clock as clk.
    input  logic [31:0] audio_sample,       // oscillator_bank_0/audio_hold
    input  logic        audio_ack_toggle,   // oscillator_bank_0/ack_toggle, flips once per sample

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
    localparam int FLASH_FRAMES = 2;   // Display frames (60 Hz): 10 = ~167 ms

    logic [7:0]     threshold;
    logic           overlay_mask;
    logic           level_guide;
    logic [31:0]    frame_count;
    logic           reset_frame_count;
    logic           capture_image;
    logic           flash_screen;
    logic [31:0]    flash_screen_frames;
    logic [1:0]     channel;
    
    logic [17:0] fb_addra;      // Indexing 153600 vertically-merged pixels
    logic [7:0]  fb_wr_data;    // 9 bits per "pixeL"
    logic        fb_wea;
    
    logic [17:0] fb_addrb;
    logic [7:0]  fb_rd_data;
    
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
    
    logic [11:0] wd_addra;       // Indexing 640*4 = 2560 columns
    logic [8:0]  wd_wr_data;     // 9 bits of data per column
    logic        wd_wea;
    
    logic [11:0] wd_addrb;
    logic [8:0]  wd_rd_data;
    
    blk_mem_gen_2 waveform_disp (
        .addra(wd_addra),
        .clka(s00_axi_aclk),
        .dina(wd_wr_data),
        .ena(1'b1),
        .wea(wd_wea),
        
        .addrb(wd_addrb),
        .clkb(disp_pixel_clk),
        .doutb(wd_rd_data),
        .enb(1'b1)
    );
    
    logic [9:0]  dbg_addra;
    logic [31:0] dbg_wr_data;
    logic [3:0]  dbg_wea;
    
    logic [9:0]  dbg_addrb;
    logic [31:0] dbg_rd_data;
    
    blk_mem_gen_3 debug_buffer (
        .addra(dbg_addra),
        .clka(s00_axi_aclk),
        .dina(dbg_wr_data),
        .ena(1'b1),
        .wea(dbg_wea),
        
        .addrb(dbg_addrb),
        .clkb(disp_pixel_clk),
        .doutb(dbg_rd_data),
        .enb(1'b1)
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
    assign line_start = in_line  & ~in_line_q;  // Helps to synchronize x coordinate and phase
    assign line_end   = ~in_line &  in_line_q;  //  ...
    
    // ---- x/y counters and BRAM write ----
    logic [9:0] x, y;
    logic       phase;     // 0: Y;   1: U/V
    
    // ---- Average two rows together ----
    (* ram_style = "distributed" *) logic [7:0] linebuf [0:639];    // Store pixel data for one line to be averaged later (LUTRAM)
    // LUTRAM good for smaller buffers
    
    
    logic [7:0] luminance;              // Luminance of current pixel
    
    logic [8:0] average_luminance;      // Average luminance from vertically merged pixels
    assign average_luminance = {({1'b0, linebuf[x[9:0]]} + {1'b0, luminance}) >> 1};
    
    logic pixel_masked;
    assign pixel_masked = luminance < threshold;
    
    logic [25:0] threshold_count;   // Temporarily store a columns existing threshold count
    logic [9:0] tc_wr_addr;
    assign tc_addra = tc_wea ? tc_wr_addr : x;
    
    always_ff @(posedge clk) begin
        fb_wea <= 1'b0;
        tc_wea <= 1'b0;
        if (reset_frame_count) begin
            frame_count         <= 'b0;
        end
        if (vs_f) begin
            x <= '0; y <= '0; phase <= 1'b0;
        end else begin
            if (line_start && y == '0) begin
                frame_count <= frame_count + 1'b1;     // Camera frames (~7.5 fps), not display frames
            end
            if (line_end) begin
                if (y < 10'd1000) y <= y + 1'b1;
                x     <= '0;
                phase <= 1'b0;
            end else if (hs_now && pclk_rise) begin
                phase <= ~phase;    // Invert phase for next byte
                if (hs_now && x < 10'd640 && y < 10'd480) begin     // If (x,y) within active camera region
                    // Threshold count shenanigans
                    if (!phase) begin
                        // Grab existing threshold count based on x
                        threshold_count <= (y == 10'd0) ? 26'b0 : tc_rda_data;
                    end else begin
                        tc_wr_addr <= x;
                        tc_wra_data <= {threshold_count[25:17] + {8'b0, pixel_masked}, threshold_count[16:0] + (pixel_masked ? {7'b0, y} : 17'b0)};
                        tc_wea <= ~capture_image;
                    end
                    
                    // Frame buffer shenanigans
                    if (!y[0]) begin
                        if (!phase)
                            luminance <= data_now;
                        else
                            linebuf[x] <= luminance;        // Store old pixel rgb in buffer
                    end else begin
                        if (!phase) begin
                            luminance <= data_now;
                        end else begin
                            fb_addra   <= ({9'd0, y[9:1]} << 9) + ({9'd0, y[9:1]} << 7) + {9'd0, x}; // 640*floor(y/2) + x
                            fb_wr_data <= (overlay_mask && pixel_masked) ? 8'hFF : average_luminance; 
                            fb_wea     <= 1'b1;             // Write to memory
                        end
                    end
                    
                end
                if (phase)
                    x <= x + 1'b1;
            end
        end
    end
    
    // ---- Audio visualizer ----
    // Once per video frame, wait for a rising zero crossing (like a scope trigger, so the trace stands
    // still), then record VIS_WIDTH samples as screen rows. With silence there is no crossing, so the
    // capture starts after VIS_TRIG_TIMEOUT samples and draws a flat line at the center row.
    // Two buffers: capture fills one while the display shows the other, swapped during vertical blank.
    localparam int VIS_WIDTH        = 640;
    localparam int VIS_CENTER       = 240;
    localparam int VIS_HALF_HEIGHT  = 239;  // Trace is clamped to rows 1..479
    localparam int VIS_SHIFT        = 21;   // sample >>> VIS_SHIFT = rows from center. One full-scale voice (+/-2^27) is +/-64 rows
    localparam int VIS_DECIM        = 1;    // Keep every Nth sample. 640 samples at 96 kHz = 6.7 ms on screen per N
    localparam int VIS_TRIG_TIMEOUT = 768;  // Samples to wait for a zero crossing (8 ms) before capturing anyway
    // A capture takes up to VIS_TRIG_TIMEOUT + VIS_WIDTH*VIS_DECIM samples. Over one frame (~1600 samples)
    // it still works, the trace just updates every other frame.

    function automatic logic [8:0] audio_to_row(input logic signed [31:0] s);
        logic signed [31:0] v;
        v = s >>> VIS_SHIFT;
        if (v > VIS_HALF_HEIGHT)       v = VIS_HALF_HEIGHT;
        else if (v < -VIS_HALF_HEIGHT) v = -VIS_HALF_HEIGHT;
        return 9'(VIS_CENTER - v);      // Positive samples go up the screen
    endfunction

    // Display-side signals (disp_pixel_clk domain), declared first because the capture side reads vis_frame_tgl
    (* ASYNC_REG = "TRUE" *) logic [1:0] vis_ready_sync = '0;
    logic       vis_disp_buf = 1'b0;    // Buffer being shown this frame
    logic       vis_frame_tgl = 1'b0;   // Flips at the start of each vertical blank
    logic [8:0] vis_rd_row;             // Trace row for column disp_drawX_d (1 cycle read latency)
    logic       is_audio_point;

    // Two 1024-entry buffers so the address is just {buffer, x}: 2048 x 9 bits fits one 18Kb BRAM
    (* ram_style = "block" *) logic [8:0] vis_buf [0:2047];
    initial for (int i = 0; i < 2048; i++) vis_buf[i] = 9'(VIS_CENTER);   // Flat line before the first capture

    // Capture side (clk domain)
    typedef enum logic [1:0] {VIS_IDLE, VIS_ARM, VIS_CAPTURE} vis_state_t;
    vis_state_t         vis_state = VIS_IDLE;
    logic               vis_ack_q = 1'b0;
    logic               vis_strobe;                 // New sample this cycle
    logic signed [31:0] vis_prev = '0;              // Previous sample, for zero-crossing detection
    logic [9:0]         vis_x = '0;
    logic [9:0]         vis_wait = '0;
    logic [$clog2(VIS_DECIM+1)-1:0] vis_decim = '0;
    logic               vis_wbuf = 1'b0;            // Buffer being written
    logic               vis_ready = 1'b0;           // Last completed buffer, shown from the next frame
    logic               vis_we = 1'b0;
    logic [10:0]        vis_waddr;
    logic [8:0]         vis_wdata;
    (* ASYNC_REG = "TRUE" *) logic [2:0] vis_frame_sync = '0;
    logic               vis_frame_tick;

    // ack_toggle is a register in the same clock domain, so one register is enough to see it flip
    assign vis_strobe     = audio_ack_toggle ^ vis_ack_q;
    assign vis_frame_tick = vis_frame_sync[2] ^ vis_frame_sync[1];

    // Screen flash after a capture, timed in display frames (60 Hz) using the same vertical blank tick as the
    // visualizer. The flash stays on while capture_image is held, then for FLASH_FRAMES more display frames.
    always_ff @(posedge clk) begin
        if (reset_frame_count) begin
            flash_screen        <= 1'b0;
            flash_screen_frames <= '0;
        end else if (capture_image) begin
            flash_screen        <= 1'b1;
            flash_screen_frames <= FLASH_FRAMES;
        end else if (flash_screen_frames == '0) begin
            flash_screen        <= 1'b0;
        end else if (vis_frame_tick) begin
            flash_screen_frames <= flash_screen_frames - 1'b1;     // Stops at 0, no wrap
        end
    end

    always_ff @(posedge clk) begin
        vis_ack_q      <= audio_ack_toggle;
        vis_frame_sync <= {vis_frame_sync[1:0], vis_frame_tgl};
        vis_we         <= 1'b0;
        if (vis_strobe) vis_prev <= audio_sample;

        unique case (vis_state)
            VIS_IDLE: begin
                if (vis_frame_tick) begin
                    vis_state <= VIS_ARM;
                    vis_wait  <= '0;
                end
            end

            VIS_ARM: begin
                if (vis_strobe) begin
                    if ((vis_prev < 0 && $signed(audio_sample) >= 0) || vis_wait == 10'(VIS_TRIG_TIMEOUT - 1)) begin
                        vis_state <= VIS_CAPTURE;
                        vis_x     <= '0;
                        vis_decim <= '0;
                    end else begin
                        vis_wait <= vis_wait + 1'b1;
                    end
                end
            end

            VIS_CAPTURE: begin
                if (vis_strobe) begin
                    vis_decim <= (vis_decim == VIS_DECIM - 1) ? '0 : vis_decim + 1'b1;
                    if (vis_decim == '0) begin
                        vis_we    <= 1'b1;
                        vis_waddr <= {vis_wbuf, vis_x};
                        vis_wdata <= audio_to_row(audio_sample);
                        if (vis_x == 10'(VIS_WIDTH - 1)) begin
                            vis_ready <= vis_wbuf;      // Display picks this buffer up at the next vertical blank
                            vis_wbuf  <= ~vis_wbuf;
                            vis_state <= VIS_IDLE;      // Wait for the next frame before capturing again
                        end else begin
                            vis_x <= vis_x + 1'b1;
                        end
                    end
                end
            end

            default: vis_state <= VIS_IDLE;
        endcase
    end

    always_ff @(posedge clk) begin
        if (vis_we) vis_buf[vis_waddr] <= vis_wdata;
    end

    // Display side (disp_pixel_clk domain)
    always_ff @(posedge disp_pixel_clk) begin
        vis_ready_sync <= {vis_ready_sync[0], vis_ready};
        if (disp_drawX == 10'd0 && disp_drawY == 10'd480) begin    // First pixel of vertical blank
            vis_disp_buf  <= vis_ready_sync[1];
            vis_frame_tgl <= ~vis_frame_tgl;
        end
        vis_rd_row <= vis_buf[{vis_disp_buf, disp_drawX}];
    end

    // Read camera data from BRAM
    logic in_range, in_range_d;
    logic [9:0] disp_drawX_d;
    logic [9:0] disp_drawY_d;
    logic is_waveform_point;

    logic [8:0] wd_prev, wd_lo, wd_hi;
    
    always_comb begin
        // channel*640 + x
        wd_addrb = ({10'd0, channel} << 9) + ({10'd0, channel} << 7) + {2'd0, disp_drawX};
        if (disp_drawX_d == 10'd0) begin          // no previous column
            wd_lo = wd_rd_data; wd_hi = wd_rd_data;
        end else begin
            wd_lo = (wd_prev < wd_rd_data) ? wd_prev : wd_rd_data;
            wd_hi = (wd_prev < wd_rd_data) ? wd_rd_data : wd_prev;
        end
    end
    
    logic dbg_draw_pixel;
    debug_text debug (
        .drawX(disp_drawX),
        .drawY(disp_drawY),
        .drawX_d(disp_drawX_d),
        .drawY_d(disp_drawY_d),
        .regs_data(dbg_rd_data),
        
        .regs_addr(dbg_addrb),
        .draw_pixel(dbg_draw_pixel)
    );
    
    logic [23:0] wave_color;
    always_comb begin
        unique case (channel)
            2'b00:  wave_color = 24'hEB4034;
            2'b01:  wave_color = 24'hF5AF0C;
            2'b10:  wave_color = 24'h64F51B;
            2'b11:  wave_color = 24'h20BEF7;
        endcase
    end
    
    always_comb begin  
        in_range = (disp_drawX < 10'd640) && (disp_drawY < 10'd480);
        
        // y*640 + x = (y<<9) + (y<<7) + x
        if (in_range)
            fb_addrb = ({9'd0, disp_drawY[9:1]} << 9) + ({9'd0, disp_drawY[9:1]} << 7) + {9'd0, disp_drawX};
        else
            fb_addrb = 18'b0;
        
        is_waveform_point = (disp_drawY_d >= {1'b0, wd_lo}) && (disp_drawY_d <= {1'b0, wd_hi});
        // One point per column, not filled between columns, so it reads differently from the drawn waveform
        is_audio_point    = (disp_drawY_d == {1'b0, vis_rd_row});

        if (in_range_d) begin
            if (flash_screen) begin
                disp_rgb = 24'hFFFFFF;
            end else if (dbg_draw_pixel) begin
                disp_rgb = 24'hF274D9;
            end else if (is_waveform_point) begin
                disp_rgb = wave_color;
            end else if (is_audio_point && level_guide) begin  // Audio trace replaces the old center line, behind everything but the camera image
                disp_rgb = 24'hEBDB34;
            end else begin
                disp_rgb = {3{fb_rd_data[7:0]}};
            end
        end else begin
            disp_rgb = 24'h000000;
        end
    end
    
    // in_range_d accounts for 1 clock cycle of BRAM latency
    always_ff @(posedge disp_pixel_clk) begin
        in_range_d <= in_range;
        disp_drawX_d <= disp_drawX;
        disp_drawY_d <= disp_drawY;
        wd_prev      <= wd_rd_data;
    end

    // User logic ends
    
    camera_controller_v1_0_S00_AXI #(
        .C_S_AXI_DATA_WIDTH(C_S00_AXI_DATA_WIDTH),
        .C_S_AXI_ADDR_WIDTH(C_S00_AXI_ADDR_WIDTH)
    ) camera_controller_v1_0_S00_AXI_inst (
        .reset_frame_count(reset_frame_count),
        .threshold     (threshold),
        .overlay_mask  (overlay_mask),
        .level_guide   (level_guide),
        .frame_count   (frame_count),
        .capture_image (capture_image),
        .vs            (vs_f),
        .hs            (hs_now),
        .channel       (channel),
        
        .tc_addr       (tc_addrb),
        .tc_data       (tc_rdb_data),

        .wd_addr       (wd_addra),
        .wd_data       (wd_wr_data),
        .wd_we         (wd_wea),
        
        .dbg_addr      (dbg_addra),
        .dbg_data      (dbg_wr_data),
        .dbg_we        (dbg_wea),
        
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

endmodule
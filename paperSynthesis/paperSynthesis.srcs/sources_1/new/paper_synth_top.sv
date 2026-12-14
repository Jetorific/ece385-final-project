`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: UIUC ECE385
// Engineers: Jet Trommer & Michael Bauer
// 
// Create Date: 11/14/2026 08:59:01 PM
// Design Name: 
// Module Name: paper_synth_top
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


module paper_synth_top(
    input logic Clk,
    input logic reset_rtl_0,
    input logic [15:0] sw_i,
    
    output logic [15:0] led_o,
    
    // USB signals
    input logic [0:0] gpio_usb_int_tri_i,
    output logic gpio_usb_rst_tri_o,
    input logic usb_spi_miso,
    output logic usb_spi_mosi,
    output logic usb_spi_sclk,
    output logic usb_spi_ss,
    
    // UART
    input logic uart_rtl_0_rxd,
    output logic uart_rtl_0_txd,
    
    // HDMI
    output logic hdmi_tmds_clk_n,
    output logic hdmi_tmds_clk_p,
    output logic [2:0]hdmi_tmds_data_n,
    output logic [2:0]hdmi_tmds_data_p,
        
    // HEX displays
    output logic [7:0] hex_segA,
    output logic [3:0] hex_gridA,
    output logic [7:0] hex_segB,
    output logic [3:0] hex_gridB,
    
    // I2S outputs
    output logic S_IIS_BCK,
    output logic S_IIS_DIN,
    output logic S_IIS_LRCK,
    
    // OV7670 camera
    input logic S_CAM_VS,
    input logic S_CAM_HS,
    input logic S_CAM_PCLK,
    input logic [7:0] S_CAM_DATA,
    inout wire S_CAM_SDA,
    inout wire S_CAM_SCL,
    output logic S_CAM_XCLK,

    // microSD socket (SPI mode)
    output logic SD_CLK,   // SCLK
    output logic SD_CMD,   // MOSI
    input  logic SD_DQ0,   // MISO
    output logic SD_DQ3    // CS, active low
);
    logic sys_clk_100;
    logic sys_aresetn;
    logic sys_reset_ah;
    assign sys_reset_ah = ~sys_aresetn;

    logic [31:0] midi_data;
    logic [31:0] audio_hold;
    
    logic req_toggle;
    logic ack_toggle;
    
//    logic [31:0] keycode0_gpio, keycode1_gpio;
    logic clk_25MHz, clk_125MHz, clk_12MHz, clk_50MHz;
    logic locked;
    logic [9:0] drawX, drawY;
    logic [31:0] ch0, ch1;
    logic sample_en;

    logic [23:0] rgb;
    logic [23:0] cam_rgb;
    logic reset_ah;
    
    logic cam_scl, cam_scl_i, cam_scl_t;
    logic cam_sda, cam_sda_i, cam_sda_t;
    
    assign reset_ah = reset_rtl_0;
    
    // Temporary VGA output
    always_comb begin
        if (sw_i[12]) begin
            rgb = cam_rgb;
        end else begin
            if (drawX[4] ^ drawY[4])
                rgb = 24'hFF5F05;
            else
                rgb = 24'h13294B;
        end
    end
    
    //Keycode HEX drivers
    hex_driver HexA (
        .clk(Clk),
        .reset(reset_ah),
        .in('{midi_data[31:28], midi_data[27:24], midi_data[23:20], midi_data[19:16]}),
        .hex_seg(hex_segA),
        .hex_grid(hex_gridA)
    );
    
    hex_driver HexB (
        .clk(Clk),
        .reset(reset_ah),
        .in('{midi_data[15:12], midi_data[11:8], midi_data[7:4], midi_data[3:0]}),
        .hex_seg(hex_segB),
        .hex_grid(hex_gridB)
    );
    
    // SD card loader -> BRAM port B (MicroBlaze reads it through axi_bram_ctrl_0 at 0xC0000000)
    logic [31:0] addrb;
    logic [31:0] dinb;
    logic [3:0] web;
    logic enb;

    logic [24:0] ram_address;
    logic [15:0] ram_data;
    logic ram_we;
    logic ram_init_done;

    // gpio_midi channel 2: bit 0 = SD loader reset (MicroBlaze output), bit 1 = SD loader done (MicroBlaze input)
    logic [1:0] gpio_sd_i, gpio_sd_o, gpio_sd_t;
    logic sd_reset_req;
    logic [1:0] sd_reset_sync;
    logic sd_reset;

    assign sd_reset_req = reset_ah | ~locked | ~sys_aresetn | gpio_sd_o[0];

    // Reset comes from the 100 MHz MicroBlaze domain / async sources: assert immediately, release synchronously to clk_50MHz
    always_ff @(posedge clk_50MHz or posedge sd_reset_req) begin
        if (sd_reset_req)
            sd_reset_sync <= 2'b11;
        else
            sd_reset_sync <= {sd_reset_sync[0], 1'b0};
    end
    assign sd_reset = sd_reset_sync[1];

    assign gpio_sd_i = {ram_init_done, gpio_sd_o[0]};

    // Byte address of the 32-bit word; MicroBlaze is little-endian, so even halfwords go in the low lanes
    assign addrb = {5'b0, ram_address[24:1], 2'b0};
    assign dinb = {ram_data, ram_data};
    assign web = ram_we ? (ram_address[0] ? 4'b1100 : 4'b0011) : 4'b0000;
    assign enb = 1'b1;

    sdcard_init sdcard(
        .clk50(clk_50MHz),
        .reset(sd_reset),
        .ram_we(ram_we),
        .ram_address(ram_address),
        .ram_data(ram_data),
        .ram_op_begun(1'b1), // BRAM write completes in one cycle
        .ram_init_done(ram_init_done),
        .cs_bo(SD_DQ3),
        .sclk_o(SD_CLK),
        .mosi_o(SD_CMD),
        .miso_i(SD_DQ0)
    );

    assign led_o = {
        15'b0,
        ram_init_done
    };

    mb_block mb_block_i (
        .clk_100MHz(Clk),
        .clk_50MHz(clk_50MHz),
        .addrb(addrb),
        .dinb(dinb),
        .web(web),
        .enb(enb),
        .gpio_usb_int_tri_i(gpio_usb_int_tri_i),
        .gpio_usb_rst_tri_o(gpio_usb_rst_tri_o),
        .reset_rtl_0(~reset_ah), //Block designs expect active low reset, all other modules are active high
        .uart_rtl_0_rxd(uart_rtl_0_rxd),
        .uart_rtl_0_txd(uart_rtl_0_txd),
        .usb_spi_miso(usb_spi_miso),
        .usb_spi_mosi(usb_spi_mosi),
        .usb_spi_sclk(usb_spi_sclk),
        .usb_spi_ss(usb_spi_ss),
        .gpio_midi_o_tri_o(midi_data),
        .gpio_sd_tri_i(gpio_sd_i),
        .gpio_sd_tri_o(gpio_sd_o),
        .gpio_sd_tri_t(gpio_sd_t),
        .sys_clk_100(sys_clk_100),
        .sys_aresetn(sys_aresetn),
        
        .iic_rtl_0_scl_i(cam_scl_i),
        .iic_rtl_0_scl_o(cam_scl),
        .iic_rtl_0_scl_t(cam_scl_t),
        .iic_rtl_0_sda_i(cam_sda_i),
        .iic_rtl_0_sda_o(cam_sda),
        .iic_rtl_0_sda_t(cam_sda_t),
        
        .S_VS(S_CAM_VS),
        .S_HS(S_CAM_HS),
        .S_PCLK(S_CAM_PCLK),
        .S_DATA(S_CAM_DATA),
        
        .disp_drawX(drawX),
        .disp_drawY(drawY),
        .disp_pixel_clk(clk_25MHz),
        .disp_rgb(cam_rgb),
        
        .sw(sw_i),
        .req_toggle(req_toggle),
        .ack_toggle(ack_toggle),
        .audio_hold(audio_hold)
    );
    
    IOBUF scl_iobuf (.I(cam_scl), .O(cam_scl_i), .T(cam_scl_t), .IO(S_CAM_SCL));
    IOBUF sda_iobuf (.I(cam_sda), .O(cam_sda_i), .T(cam_sda_t), .IO(S_CAM_SDA));
        
    //clock wizard configured with a 1x and 5x clock for HDMI. Also generating sample clock for audio interface.
    clk_wiz_0 clk_wiz (
        .clk_out1(clk_25MHz),
        .clk_out2(clk_125MHz),
        .clk_out3(clk_12MHz), // Intended to be around 6.144MHz, actually 6.14754MHz.
        .clk_out4(S_CAM_XCLK),
        .clk_out5(clk_50MHz),
        .reset(reset_ah),
        .locked(locked),
        .clk_in1(Clk) //Sync with MicroBlaze peripheral clock
    );
    
    assign ch0 = audio_hold;
    assign ch1 = ch0;
    
    // Audio interface receives audio data and transmits it to P5102A DAC via IIS
    audio_interface audio (
        .bck(clk_12MHz), // Choosing 6MHz instead of the generated 3MHz gets a 96kHz sample rate
        .reset(sys_reset_ah),
        .ch0(ch0), // Left channel
        .ch1(ch1), // Right channel
        .ack_toggle(ack_toggle),
        
        .S_BCK(S_IIS_BCK),
        .S_DIN(S_IIS_DIN),
        .S_LRCK(S_IIS_LRCK),
        .req_toggle(req_toggle)
    );
    
    // ---- HDMI video + audio (hdl-util/hdmi, IP/hdl_util_hdmi) ----
    // The HDMI core generates the 640x480 timing itself (CEA-861 VIC 1, 800x525 frame) and
    // gives back the current pixel position, which drives drawX/drawY like vga_controller did.
    // Audio: the synth mix (audio_hold) at 48 kHz, 24-bit, same sound on both channels.

    // Reset for the pixel-clock domain: asserted while the clock wizard is unlocked
    logic hdmi_reset;
    xpm_cdc_async_rst #(
        .DEST_SYNC_FF(4),
        .RST_ACTIVE_HIGH(1)
    ) hdmi_reset_sync (
        .src_arst  (reset_ah | ~locked),
        .dest_clk  (clk_25MHz),
        .dest_arst (hdmi_reset)
    );

    logic hdmi_clk_audio;
    logic signed [23:0] hdmi_audio_word;

    hdmi_audio_feed hdmi_audio (
        .bck        (clk_12MHz),
        .reset      (sys_reset_ah),
        .sample     (audio_hold),
        .ack_toggle (ack_toggle),
        .clk_audio  (hdmi_clk_audio),
        .word       (hdmi_audio_word)
    );

    logic [2:0] tmds;
    logic tmds_clock;
    logic [9:0] cx, cy;

    hdmi #(
        .VIDEO_ID_CODE(1),
        .VIDEO_REFRESH_RATE(60.0),
        .AUDIO_RATE(48000),
        .AUDIO_BIT_WIDTH(24),
        .VENDOR_NAME({"UIUC", 32'd0}),
        .PRODUCT_DESCRIPTION({"Paper Synth", 40'd0})
    ) hdmi_out (
        .clk_pixel_x5     (clk_125MHz),
        .clk_pixel        (clk_25MHz),
        .clk_audio        (hdmi_clk_audio),
        .reset            (hdmi_reset),
        .rgb              (rgb),
        .audio_sample_word('{hdmi_audio_word, hdmi_audio_word}),
        .tmds             (tmds),
        .tmds_clock       (tmds_clock),
        .cx               (cx),
        .cy               (cy),
        .frame_width      (),
        .frame_height     (),
        .screen_width     (),
        .screen_height    ()
    );

    assign drawX = cx;
    assign drawY = cy;

    OBUFDS obufds_tmds_clk (.I(tmds_clock), .O(hdmi_tmds_clk_p), .OB(hdmi_tmds_clk_n));
    genvar tmds_i;
    generate
        for (tmds_i = 0; tmds_i < 3; tmds_i++) begin : gen_tmds_obufds
            OBUFDS obufds_tmds_data (.I(tmds[tmds_i]), .O(hdmi_tmds_data_p[tmds_i]), .OB(hdmi_tmds_data_n[tmds_i]));
        end
    endgenerate

endmodule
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
    output logic S_CAM_XCLK
);
    logic sys_clk_100;
    logic sys_aresetn;
    logic sys_reset_ah;
    assign sys_reset_ah = ~sys_aresetn;

    logic [31:0] midi_data;
    logic midi_toggle_previous, midi_toggle;
    logic midi_valid;
    logic [15:0] audio_hold;
    
    logic req_toggle;
    logic ack_toggle;
    
//    logic [31:0] keycode0_gpio, keycode1_gpio;
    logic clk_25MHz, clk_125MHz, clk_12MHz;
    logic locked;
    logic [9:0] drawX, drawY;
    logic [31:0] ch0, ch1;
    logic sample_en;

    logic hsync, vsync, vde;
    logic [23:0] rgb;
    logic [23:0] cam_rgb;
    logic reset_ah;
    
    logic cam_scl, cam_scl_i, cam_scl_t;
    logic cam_sda, cam_sda_i, cam_sda_t;
    
    assign reset_ah = reset_rtl_0;
    
    // Temporary VGA output
    always_comb begin
        if (sw_i[12]) begin
            case (sw_i[1:0])
                2'h1:       rgb = '{cam_rgb[0], cam_rgb[0], cam_rgb[0]};
                2'h2:       rgb = '{cam_rgb[1], cam_rgb[1], cam_rgb[1]};
                2'h3:       rgb = '{cam_rgb[2], cam_rgb[2], cam_rgb[2]};
                default:    rgb = cam_rgb;
            endcase
        end else begin
            if (drawX[4] ^ drawY[4])
                rgb = 24'hFF5F05;
            else
                rgb = 24'h13294B;
        end
    end
    
    // MIDI is valid if midi_toggle has changed
    always_ff @(posedge sys_clk_100) begin
        if (sys_reset_ah)
            midi_toggle_previous <= 1'b0;
        else
            midi_toggle_previous <= midi_toggle;
    end
    assign midi_valid = !sys_reset_ah && (midi_toggle ^ midi_toggle_previous);
    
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
    
//    assign led_o = audio_hold;
    logic midi_seen;
    logic [7:0] midi_event_count;
    
    always_ff @(posedge sys_clk_100) begin
        if (sys_reset_ah) begin
            midi_seen        <= 1'b0;
            midi_event_count <= '0;
        end else if (midi_valid) begin
            midi_seen        <= 1'b1;
            midi_event_count <= midi_event_count + 1'b1;
        end
    end
    
    assign led_o = {
        6'b0,
        midi_toggle,
        midi_seen,
        midi_event_count
    };
    
    mb_block mb_block_i (
        .clk_100MHz(Clk),
        .gpio_usb_int_tri_i(gpio_usb_int_tri_i),
//        .gpio_usb_keycode_0_tri_o(keycode0_gpio),
//        .gpio_usb_keycode_1_tri_o(keycode1_gpio),
        .gpio_usb_rst_tri_o(gpio_usb_rst_tri_o),
        .reset_rtl_0(~reset_ah), //Block designs expect active low reset, all other modules are active high
        .uart_rtl_0_rxd(uart_rtl_0_rxd),
        .uart_rtl_0_txd(uart_rtl_0_txd),
        .usb_spi_miso(usb_spi_miso),
        .usb_spi_mosi(usb_spi_mosi),
        .usb_spi_sclk(usb_spi_sclk),
        .usb_spi_ss(usb_spi_ss),
        .gpio_midi_o_tri_o(midi_data),
        .gpio_midi_toggle_tri_o(midi_toggle),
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
        .disp_rgb(cam_rgb)
    );
    
    IOBUF scl_iobuf (.I(cam_scl), .O(cam_scl_i), .T(cam_scl_t), .IO(S_CAM_SCL));
    IOBUF sda_iobuf (.I(cam_sda), .O(cam_sda_i), .T(cam_sda_t), .IO(S_CAM_SDA));
        
    //clock wizard configured with a 1x and 5x clock for HDMI. Also generating sample clock for audio interface.
    clk_wiz_0 clk_wiz (
        .clk_out1(clk_25MHz),
        .clk_out2(clk_125MHz),
        .clk_out3(clk_12MHz), // Intended to be around 6.144MHz, actually 6.14754MHz.
        .clk_out4(S_CAM_XCLK),
        .reset(reset_ah),
        .locked(locked),
        .clk_in1(Clk) //Sync with MicroBlaze peripheral clock
    );
    
    // Oscillator bank receives MIDI data and performs wavetable synthesis
    //  Note: Will be moved to separate IP later
    oscillator_bank #(
        .NUM_OSCILLATORS(16)
    ) osc_bank (
        .Clk(sys_clk_100),
        .reset(sys_reset_ah),
        .sw(sw_i),
        .midi_data(midi_data),
        .midi_valid(midi_valid),
        .req_toggle(req_toggle),
        
        .audio_hold(audio_hold),
        .ack_toggle(ack_toggle)
    );
    
    assign ch0 = {{2{audio_hold[15]}}, audio_hold, 14'b0};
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
    
    // Camera controller outputs pixel data from OV7670 camera
    //  Note: Does not initialize/configure camera
    //  Note: Will be moved to separate IP later
//    camera_controller cam_ctrl (
//        .clk(sys_clk_100),
//        .S_VS(S_CAM_VS),
//        .S_HS(S_CAM_HS),
//        .S_PCLK(S_CAM_PCLK),
//        .S_DATA(S_CAM_DATA),
        
//        .disp_drawX(drawX),
//        .disp_drawY(drawY),
//        .disp_pixel_clk(clk_25MHz),
//        .disp_rgb(cam_rgb)
//    );
    
    //VGA Sync signal generator
    vga_controller vga (
        .pixel_clk(clk_25MHz),
        .reset(reset_ah),
        .hs(hsync),
        .vs(vsync),
        .active_nblank(vde),
        .drawX(drawX),
        .drawY(drawY)
    );    

    //Real Digital VGA to HDMI converter
    hdmi_tx_0 vga_to_hdmi (
        //Clocking and Reset
        .pix_clk(clk_25MHz),
        .pix_clkx5(clk_125MHz),
        .pix_clk_locked(locked),
        .rst(reset_ah),
        //Color and Sync Signals
        .red(rgb[23:16]),
        .green(rgb[15:8]),
        .blue(rgb[7:0]),
        .hsync(hsync),
        .vsync(vsync),
        .vde(vde),
        
        //aux Data (unused)
        .aux0_din(4'b0),
        .aux1_din(4'b0),
        .aux2_din(4'b0),
        .ade(1'b0),
        
        //Differential outputs
        .TMDS_CLK_P(hdmi_tmds_clk_p),          
        .TMDS_CLK_N(hdmi_tmds_clk_n),          
        .TMDS_DATA_P(hdmi_tmds_data_p),         
        .TMDS_DATA_N(hdmi_tmds_data_n)          
    );
    
endmodule
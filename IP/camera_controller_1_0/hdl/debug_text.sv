`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/10/2026 05:33:41 PM
// Design Name: 
// Module Name: debug_text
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


module debug_text(
    input  logic [9:0]  drawX,
    input  logic [9:0]  drawY,
    input  logic [31:0] regs_data,
    
    output logic [9:0]  regs_addr,
    output logic        draw_pixel
);
    logic [7:0] char_data;
    logic [10:0] font_addr;
    logic [7:0] char_byte; // Byte stored in part of selected register
    logic [6:0] char_ascii;
    logic pixel;
    logic invert;
    
    font_rom font_rom(.addr(font_addr), .data(char_data));
    
    always_comb begin
        // Gets regs_data by indexing slv_regs in ..._AXI.sv
        regs_addr = (drawY >> 4) * 20 + (drawX >> 5);
        
        char_byte = regs_data[drawX[4:3]*8 +: 8];
        char_ascii = char_byte[6:0];
        invert = char_byte[7];
        
        font_addr = {char_ascii, drawY[3:0]};
        pixel = char_data[7-drawX[2:0]];
        
        // Draw nothing for ascii 0
        draw_pixel = (pixel ^ invert) && (char_ascii != 0);
    end
endmodule

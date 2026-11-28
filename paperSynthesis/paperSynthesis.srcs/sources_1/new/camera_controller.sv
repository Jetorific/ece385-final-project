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


module camera_controller(
    input logic S_VS,
    input logic S_HS,
    input logic S_PCLK,
    input logic [7:0] S_DATA,
    
    output logic S_SCL,
    output logic S_XCLK,
    
    inout wire S_SDA
);
    logic sda, sda_o;
    logic wen;
    assign S_SDA = wen ? sda_o : 1'bz;
    
    
endmodule

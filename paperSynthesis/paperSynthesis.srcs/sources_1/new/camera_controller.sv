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

    output logic S_XCLK
);
    
endmodule

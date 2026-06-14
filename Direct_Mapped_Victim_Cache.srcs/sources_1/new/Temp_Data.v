`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.06.2026 19:25:30
// Design Name: 
// Module Name: Temp_Data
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


module Temp_Data(
    input clk,
    input [127:0] Data_in,
    input load,
    output [127:0] Data_out
    );
    
    reg [127:0] temp_data = 128'd0;
    
    always@(posedge clk) begin
        if(load) temp_data <= Data_in;
    end
    
    assign Data_out = temp_data;
    
endmodule

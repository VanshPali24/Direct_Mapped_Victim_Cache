`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.05.2026 18:54:31
// Design Name: 
// Module Name: Data_victim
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


module Data_victim(
    input clk, load_vic,
    input [127:0] vic_blk_in,
    input [1:0] index,
    output reg [127:0] vic_blk_out // block transfer
    );
    
    reg [127:0] Data_vic [0:3];
    integer i;
    
    initial begin
        for(i=0;i<4;i = i+1) begin
            Data_vic[i] = 128'd0;
        end
        
    end
    always @(posedge clk) begin
        if(load_vic) begin
            Data_vic[index] <= vic_blk_in;
        end
        
        vic_blk_out <= Data_vic[index];
    end
    
endmodule

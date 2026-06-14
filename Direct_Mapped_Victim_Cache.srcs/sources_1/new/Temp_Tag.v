`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.06.2026 19:25:30
// Design Name: 
// Module Name: Temp_Tag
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


module Temp_Tag(
    input clk, tag_wr_en, set_dirt,
    input [29:0] Tag_in,
    output [29:0]tag_out,
    output dirt_out
    );
    
    reg [30:0] temp_tag = 31'd0;
    
    always @(posedge clk) begin
        if(tag_wr_en) begin
            temp_tag[29:0] <= Tag_in;
            temp_tag[30] <= set_dirt; 
           
        end
        
    end
    
    assign  tag_out = temp_tag[29:0];
    assign dirt_out = temp_tag[30];
    
endmodule

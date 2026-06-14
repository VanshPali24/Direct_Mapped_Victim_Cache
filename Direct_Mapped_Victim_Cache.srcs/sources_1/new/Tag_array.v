`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 29.05.2026 23:23:25
// Design Name: 
// Module Name: Tag_array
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


module Tag_array(
    input clk, tag_wr_en, set_dirt,
    input [29:0] addr_in,
    output dirt_out,
    output reg miss,
    output [29:0] tag_out,
    output valid_out
    );
    
    reg [23:0] Tag_direct[0:255]; // [23][22][21..0] = [Valid][Dirty][Tag]
    wire [7:0] index;
    wire [21:0] tag;
    integer i;
    
    assign tag = addr_in[29:8];
    assign index = addr_in[7:0];
    assign tag_out = {Tag_direct[index][21:0], index};
    assign valid_out = Tag_direct[index][23];
    
    initial begin
        for(i = 0; i<256; i = i+1) begin
            Tag_direct[i] = 24'd0;
        end
    end
    
    always @(*) begin
        if(Tag_direct[index][23] == 1'b1 && Tag_direct[index][21:0] == tag) begin//hit
            miss = 1'b0;
        end
        else miss = 1'b1;
    end
    
    always @(posedge clk) begin
        if(tag_wr_en) begin
            Tag_direct[index][21:0] <= tag;
            Tag_direct[index][23] <= 1'b1; //updating valid
        end
        
        if(set_dirt) Tag_direct[index][22] <= 1'b1; //setting dirty bit
    end
    
    assign dirt_out = Tag_direct[index][22];

    
endmodule

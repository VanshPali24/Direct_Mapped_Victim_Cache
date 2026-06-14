`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 29.05.2026 23:23:25
// Design Name: 
// Module Name: Data_array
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


module Data_array(
    input clk, load, cpu_wr_en, blk_wr_en,
    input [127:0] blk_data_in,
    input [31:0] cpu_data_in,
    input [31:0] addr,              // [31..10][9..2][1..0] = [tag][index][offset]
    output reg [31:0] cpu_data_out, // 32 bit word output
    output reg [127:0] blk_data_out // block transfer
    );
    reg [127:0] Data_cache [0:255] ; 
    wire [7:0] index;
    wire [21:0] tag;
    wire [1:0] offset;
    integer i;
    initial begin
        for(i=0;i<256;i = i+1) begin
            Data_cache[i] = 128'd0;
        end
    end
    
    assign tag = addr[31:10];
    assign index = addr[9:2];
    assign offset = addr[1:0];
    
    always @(posedge clk) begin
        if (load == 1'b1) begin
                if(cpu_wr_en && blk_wr_en) begin
                    Data_cache[index] <= blk_data_in;
                    Data_cache[index][ 32 * offset +: 32 ] <= cpu_data_in;
//                    cpu_data_out <= cpu_data_in;
                end
                else if(cpu_wr_en == 1'b1) begin
                    Data_cache[index][ 32 * offset +: 32 ] <= cpu_data_in; //cpu write
//                    cpu_data_out <= cpu_data_in;
                end
                else if(blk_wr_en == 1'b1) begin
                    Data_cache[index]<= blk_data_in; //blk write
//                    mem_data_out <= mem_data_in;
                end
        end
            
        cpu_data_out <= Data_cache[index][ 32 * offset +: 32 ]; //cpu read word
        blk_data_out <= Data_cache[index]; //read block
    end
    
endmodule

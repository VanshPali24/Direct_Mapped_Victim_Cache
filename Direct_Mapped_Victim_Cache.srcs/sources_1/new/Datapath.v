`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.06.2026 09:46:34
// Design Name: 
// Module Name: Datapath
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


module Datapath(
    input clk,
    input valid, rw,
    input [31:0] addr,
    input [31:0] cpu_data_in,
    output [31:0] cpu_data_out,
    output stall
    );
    wire req, mem_write, ready, load_direct, cpu_wr_en, blk_wr_en, tag_wr_en_direct, set_dirt_direct, dirt_out_direct, miss_direct, load_vic, tag_wr_en_vic, set_dirt_vic,
     dirt_out_vic, miss_vic, load_temp, tag_wr_en_temp, set_dirt_temp, dirt_out_temp, vic_sel, direct_tag_sel, direct_blk_sel, index_sel, mem_addr_sel, out_switch, swap_wr_en_vic, valid_out_direct;
    wire [29:0] tag_out_direct, tag_in_vic, tag_out_vic, tag_out_temp, addr_in;
    wire [29:0] addr_mem;
    wire [127:0] mem_data_out, blk_data_in, blk_data_out, vic_blk_out, temp_data_out;
    wire [1:0] index, lru, mru;
    
    
    
    
    Main_mem mem(clk, req, mem_write, addr_mem, vic_blk_out, ready, mem_data_out);
    
    Data_array dd(clk, load_direct, cpu_wr_en, blk_wr_en, blk_data_in, cpu_data_in, addr, cpu_data_out, blk_data_out);
    
    Tag_array dt(clk, tag_wr_en_direct, set_dirt_direct, addr_in, dirt_out_direct, miss_direct, tag_out_direct, valid_out_direct); 
    
    Data_victim vc(clk, load_vic, blk_data_out, index, vic_blk_out);
    
    Tag_victim vt(clk, tag_wr_en_vic, set_dirt_vic, out_switch, swap_wr_en_vic, tag_in_vic, dirt_out_vic, miss_vic, lru, mru, tag_out_vic); 
    
    Temp_Data td(clk, vic_blk_out, load_temp, temp_data_out);
    
    Temp_Tag tt(clk, tag_wr_en_temp, set_dirt_temp, addr[31:2], tag_out_temp, dirt_out_temp);
    
    mux2#(30) vic_tag_mux(addr[31:2], tag_out_direct, vic_sel, tag_in_vic);
    
    mux2#(30) direct_tag_mux(tag_out_temp, addr[31:2], direct_tag_sel, addr_in);
    
    mux2#(128) direct_data_mux(temp_data_out, mem_data_out, direct_blk_sel, blk_data_in);
    
    mux2#(2) victim_index_mux(lru, mru, index_sel, index);
    
    mux2#(30) mem_addr_mux(tag_out_vic, addr[31:2], mem_addr_sel, addr_mem);
    
    Controller cc(clk, valid, ready, rw,
                    miss_direct, miss_vic,
                    dirt_out_direct, dirt_out_vic, dirt_out_temp, valid_out_direct,
                    mem_write, load_direct, load_vic, load_temp, 
                    cpu_wr_en, blk_wr_en, 
                    tag_wr_en_direct, tag_wr_en_vic, tag_wr_en_temp,
                    set_dirt_direct, set_dirt_vic, set_dirt_temp,
                    vic_sel, direct_tag_sel, direct_blk_sel, index_sel, mem_addr_sel,
                    stall, req, out_switch, swap_wr_en_vic);
    
    
endmodule

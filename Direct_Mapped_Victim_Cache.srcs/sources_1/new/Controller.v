`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.06.2026 19:34:38
// Design Name: 
// Module Name: Controller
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


module Controller(
    input clk, 
    input valid,
    input ready, rw,
    input miss_direct, miss_vic,
    input dirt_out_direct, dirt_out_vic, dirt_out_temp, valid_out_direct,
    output reg mem_write, load_direct, load_vic, load_temp, 
    output reg cpu_wr_en, blk_wr_en, 
    output reg tag_wr_en_direct, tag_wr_en_vic, tag_wr_en_temp,
    output reg set_dirt_direct, set_dirt_vic, set_dirt_temp,
    output reg vic_sel, direct_tag_sel, direct_blk_sel, index_sel, mem_addr_sel,
    output reg stall, req, out_switch, swap_wr_en_vic
    );
    
    reg [3:0] state, next_state;
    
    parameter IDLE = 4'd0, CHK_DIRECT = 4'd1, HIT_DIRECT = 4'd2, MISS_DIRECT = 4'd3, HIT_VIC = 4'd4, SWAP0 = 4'd5, SWAP1 = 4'd6, MISS_VIC = 4'd7, WR_VIC=4'd8, REPLACE = 4'd9, REPLACE_BUF = 4'd10;
    
    initial begin
        state = IDLE;
    end
    
    always @(*) begin
        case(state) 
            IDLE : begin
                    {stall, mem_write, load_direct, load_vic, load_temp, cpu_wr_en, blk_wr_en, tag_wr_en_direct, tag_wr_en_vic,
                    tag_wr_en_temp, set_dirt_direct, set_dirt_vic, set_dirt_temp, vic_sel, direct_tag_sel, direct_blk_sel,
                    index_sel, mem_addr_sel, req, out_switch, swap_wr_en_vic} = 21'd0; 
                    
                    if(valid) next_state = CHK_DIRECT;
                    else next_state = IDLE;
                   end
                   
            CHK_DIRECT : begin
                            stall = 1'b1;
                            direct_tag_sel = 1'b1; //{tag_in,index_in} = addr[31:2]
                            if(~valid_out_direct) next_state = REPLACE;
                            else if(miss_direct) next_state = MISS_DIRECT;
                            else next_state = HIT_DIRECT;
                         end
            
            HIT_DIRECT : begin
                            stall = 1'b1;
                            if(rw) begin //write
                                tag_wr_en_direct = 1'b1; //not necessary
                                set_dirt_direct = 1'b1;
                                
                                load_direct = 1'b1;
                                cpu_wr_en = 1'b1;
                            end
                            
                            else begin //read
                                load_direct = 1'b0;
                                
                            end
                            
                            next_state = IDLE;
                         end
            MISS_DIRECT : begin
                            stall = 1'b1;
                            vic_sel = 1'b0; //tag_in_vic = addr[31:2]
                            
                            if(miss_vic) next_state = MISS_VIC;
                            else begin
                                next_state = HIT_VIC;
                                index_sel = 1'b1; //index of vic_data = mru index
                            end
                          end 
            
            HIT_VIC : begin //vic to temp
                        stall = 1'b1;
                        out_switch = 1'b1; // tag_out_vic and dirt_out_vic of mru
                        tag_wr_en_temp = 1'b1;
                        set_dirt_temp = dirt_out_vic; 
                        
//                        index_sel = 1'b1; 
                        load_direct = 1'b0;
                        load_temp = 1'b1;
                        
                        next_state = SWAP0;
                      end
                      
            SWAP0 : begin //direct to vic  
                        stall = 1'b1;
                        tag_wr_en_temp = 1'b0;
                        load_temp = 1'b0;
            
                        vic_sel = 1'b1; //tag_in_vic = tag_out_direct
                        direct_tag_sel = 1'b1; //{tag_in,index_in} = addr[31:2]
                        swap_wr_en_vic = 1'b1; //change the write tag to mru
                        set_dirt_vic = dirt_out_direct;
                        
                        index_sel = 1'b1; //index = mru
                        load_vic = 1'b1;
                        
                        next_state = SWAP1;
                        
                    end
            SWAP1 : begin //temp to direct
                        stall = 1'b1;
                        swap_wr_en_vic = 1'b0;
                        load_vic = 1'b0;
                        
                        direct_tag_sel = 1'b0; //{tag_in,index_in} = temp_tag_out
                        tag_wr_en_direct = 1'b1;
                        if(rw) set_dirt_direct = 1'b1;
                        else set_dirt_direct = dirt_out_temp;
                        
                        direct_blk_sel = 1'b0; //blk_data_in = temp_data_out
                        blk_wr_en = 1'b1;
                        if(rw) cpu_wr_en = 1'b1;
                        load_direct = 1'b1;
                        
                        next_state = IDLE;
                    end
                    
            MISS_VIC : begin //write back lru to memory if dirty
                        stall = 1'b1;
                        out_switch = 1'b0; //tag_out_vic and dirt_out_vic of lru blk
                        
                        if(dirt_out_vic) begin //dirty lru block
                            mem_addr_sel = 1'b0; //addr_mem = tag_out_vic
                            index_sel = 1'b0; //index = lru
                            load_vic = 1'b0; //read           
                            mem_write = 1'b1;
                            req = 1'b1;
                            
                            if(ready) next_state = WR_VIC;
                            else next_state = MISS_VIC;

                        end
                        else next_state = WR_VIC;
                        
                        
                        
                       end
            WR_VIC : begin //write evicted block to victim
                        stall = 1'b1;
                        mem_write = 1'b0;
                        req = 1'b0;
                        
                        direct_tag_sel = 1'b1; 
                        vic_sel = 1'b1; 
                        tag_wr_en_vic = 1'b1;
                        set_dirt_vic = dirt_out_direct;
                        
                        index_sel = 1'b0; //index = lru
                        load_vic = 1'b1;
                        
                        next_state = REPLACE;
                        
                     
                     end
                     
            REPLACE : begin
                        stall = 1'b1;
                        tag_wr_en_vic = 1'b0;
                        load_vic = 1'b0;
                        
                        mem_addr_sel = 1'b1; //mem_addr = addr[31:2]
                        mem_write = 1'b0;
                        req = 1'b1;
                        direct_blk_sel = 1'b1; // blk_data_in = mem_data_out
                        
                            
                        if(ready) begin
                              req = 1'b0;           
//                            load_direct = 1'b1;
//                            blk_wr_en = 1'b1; 
//                            if(rw) cpu_wr_en = 1'b1;
                                
//                            direct_tag_sel = 1'b1; //addr_in (tag) = addr[31:2]
//                            tag_wr_en_direct = 1'b1;
//                            set_dirt_direct = rw;
                                
                            next_state = REPLACE_BUF;
                                                   
                        end
                        else next_state = REPLACE;
                        
                      end
            REPLACE_BUF : begin
                            
                            load_direct = 1'b1;
                            blk_wr_en = 1'b1; 
                            if(rw) cpu_wr_en = 1'b1;
                                
                            direct_tag_sel = 1'b1; //addr_in (tag) = addr[31:2]
                            tag_wr_en_direct = 1'b1;
                            set_dirt_direct = rw;
                            
                            next_state = IDLE;
                          end

        endcase
    end
    
    always @(posedge clk) state <= next_state;
    
    
 
endmodule

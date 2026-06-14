`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.05.2026 18:12:50
// Design Name: 
// Module Name: Tag_victim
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


module Tag_victim(
    input clk, tag_wr_en, set_dirt, out_switch, swap_wr_en,
    input [29:0] tag_in,
    output dirt_out,
    output reg miss,
    output reg [1:0] lru,
    output reg [1:0] mru,
    output [29:0] tag_out
    );
    reg Valid [0:3];
    reg Dirt [0:3];
    reg [29:0] Tag_vic [0:3]; // [31][30][29..0] = [valid][dirt][tag]
    reg [1:0] age [0:3]; //lru age bits
    reg [1:0] hit_way;
    reg [2:0] valid_cnt;
    integer i;
    
    initial begin
        for(i = 0; i< 4; i=i+1) begin
            Valid[i] = 1'b0;
            Dirt[i] = 1'b0;
            Tag_vic[i] = 30'd0;
        end
        
        lru = 2'b00; //indicates the next/new lru block
        valid_cnt = 3'b000;
        mru = 2'b11;
    end
    
    always @(*) begin 
        if( Tag_vic[0] === tag_in && Valid[0] === 1'b1) begin
            hit_way = 2'b00;
            miss = 1'b0;
        end
        else if(Tag_vic[1] === tag_in && Valid[1] === 1'b1) begin
            hit_way = 2'b01;
            miss = 1'b0;
        end
        else if(Tag_vic[2] === tag_in && Valid[2] === 1'b1) begin
            hit_way = 2'b10;
            miss = 1'b0;
        end
        else if(Tag_vic[3] === tag_in && Valid[3] === 1'b1) begin
            hit_way = 2'b11;
            miss = 1'b0;
        end
        else begin
            miss = 1'b1;
            hit_way = 2'b00;
        end
        
    end
    
    always @(posedge clk) begin
    
        if(tag_wr_en) begin
            if(valid_cnt > 3'b011) begin // cache is full i.e all are valid entries
                Tag_vic[lru] <= tag_in;
                Valid[lru] <= 1'b1; //updating valid
                Dirt[lru] <= set_dirt; //setting dirty bit
                
                
                for( i = 0; i < 4 ; i = i + 1) begin
                    if(age[i] > 2'b00) begin
                        age[i] <= age[i] - 2'b01;
                    end
                end
                
                age[lru] <= 2'b11;
            end
            
            else begin //cache is partially filled, few valid entries
                Tag_vic[valid_cnt[1:0]] <= tag_in;
                Valid[valid_cnt[1:0]] <= 1'b1; //updating valid
                Dirt[valid_cnt[1:0]] <= set_dirt; //setting dirty bit
                age[valid_cnt[1:0]] <= valid_cnt;
                
                valid_cnt <= valid_cnt + 3'b001;
            end
        end
        else if(swap_wr_en) begin //writes to mru block instead of lru
            Tag_vic[mru] <= tag_in;
            Valid[mru] <= 1'b1;
            Dirt[mru] <= set_dirt;
        end
        else if(miss == 1'b0) begin
         
            for( i = 0; i < 4 ; i = i + 1) begin
                if(i != hit_way && age[i] > age[hit_way] && Valid[i]) begin
                    age[i] <= age[i] - 2'b01;
                end
            end
            
            if(valid_cnt > 3'b011) age[hit_way] <= 2'b11;
            else age[hit_way] <= valid_cnt - 3'b001;
        end
        
    end
    
    always @(*) begin
        for( i = 0; i < 4 ; i = i + 1) begin
            if(valid_cnt < 3'b100) lru = valid_cnt;
            else if(age[i] == 2'b00 && Valid[i]) lru = i;
            
            if(valid_cnt > 3'b011 && age[i] == 2'b11) mru = i;
            else if(valid_cnt < 3'b100 && age[i] == valid_cnt - 3'b001) mru = i;
                
        end
    end
    
    assign tag_out = out_switch ? Tag_vic[mru] : Tag_vic[lru];
    assign dirt_out = out_switch ? Dirt[mru] : Dirt[lru];
    
endmodule

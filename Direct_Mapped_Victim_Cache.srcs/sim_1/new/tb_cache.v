`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11.06.2026 22:45:00
// Design Name: 
// Module Name: tb_cache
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


module tb_cache(
    );
    reg clk, valid, rw;
    reg [31:0] addr, cpu_data_in;
    wire [31:0] cpu_data_out;
    wire stall;
    
    Datapath dp(clk, valid, rw, addr, cpu_data_in, cpu_data_out, stall);
    
    initial begin
        clk = 1'b0;
        rw = 1'b0;
        valid = 1'b0;
        addr = 32'b0;
        cpu_data_in = 32'b0;
    end
    
    always #5 clk = ~clk;
    
    initial begin
        
        #14 valid = 1'b1; //write miss, new blk0 ; exp out - 64
            rw = 1'b1;
            addr = 32'd1; //tag-0, index-0, offset-1
            cpu_data_in =  32'd64;
            
        #10 valid = 1'b0;
        
        #200 valid = 1'b1; //write hit, blk0 updated ; exp out = 32
            rw = 1'b1;
            addr = 32'd3; //tag-0, index-0, offset-3
            cpu_data_in = 32'd32;
            
         #10 valid = 1'b0;
         
         
         #200 valid = 1'b1; //read hit; exp out = 64 
            rw = 1'b0;
            addr = 32'd1; //tag-0, index-0, offset-1
         
         #10 valid = 1'b0;
            
         #200 valid = 1'b1; //write miss, new blk0, victim gets prev blk0; exp out = 64
            rw = 1'b1;
            addr = 32'd2048; //tag-2, index-0, offset-0
            rw = 1'b1;
            cpu_data_in = 32'd128;
            
         #10 valid = 1'b0;
         
         #200 valid = 1'b1; //write miss, new blk3; exp out = 41
            rw = 1'b1;
            addr = 32'd1038; //tag-1, index-3, offset-2
            cpu_data_in = 32'd41;
            
         #10 valid = 1'b0;
         
         #200 valid = 1'b1; //cache miss, victim hit, swap blk0; exp out = 32
            rw = 1'b0;
            addr = 32'd3; //tag-0, index-0, offset-3
            
         #10 valid = 1'b0;
         
         #200 valid = 1'b1; //write miss; new blk3, victim gets prev blk3; exp out = 14
            rw = 1'b1;
            addr = 32'd15; //tag-0, index-3, offset-3
            cpu_data_in = 32'd14;
            
         #10 valid = 1'b0;
         
         #200 valid = 1'b1; //write miss, new blk4; exp out = 23
            rw = 1'b1;
            addr = 32'd18; //tag-0, index-4, offset-2
            cpu_data_in = 32'd23;
            
         #10 valid = 1'b0;
         
         #200 valid = 1'b1; // read cache miss, victim hit, swap blk3; exp out = 41
            rw = 1'b0;
            addr = 32'd1038; //tag-1, index-3, offset-2
            
         #10 valid = 1'b0;
         
         #200 valid = 1'b1; //write miss, new blk4, victim gets prev blk4; exp out = 36
            rw = 1'b1;
            addr = 32'd1042; //tag-1, index-4, offset-2
            cpu_data_in = 32'd36;
            
         #10 valid = 1'b0;
         
         #200 valid = 1'b1; //write miss, new blk17; exp out = 10
            rw = 1'b1;
            addr = 32'd71; //tag-0, index-17, offset-3
            cpu_data_in = 32'd10;
            
         #10 valid = 1'b0;
         
         #200 valid = 1'b1; //write miss, new blk17, victim gets prev blk17; exp out = 20
            rw = 1'b1;
            addr = 32'd1095; //tag-1, index-17, offset-3
            cpu_data_in = 32'd20;
            
         #10 valid = 1'b0;
         
         #200 valid = 1'b1; //write miss, new blk7; exp out = 30
            rw = 1'b1;
            addr = 32'd29; //tag-0, index-7, offset-1
            cpu_data_in = 32'd30;
            
         #10 valid = 1'b0;
         
         #200 valid = 1'b1; //read miss, new blk7, victim gets prev blk7; lru blk0 write back; exp out = 0
            rw = 1'b0;
            addr = 32'd2078; //tag-2, index-7, offset-2
            
         #10 valid = 1'b0;
         
         #200 valid = 1'b1; //read miss, new blk0, victim gets prev blk0 ; lru gets write back exp out = 128
            rw = 1'b0;
            addr = 32'd2048; //tag-2, index-0, offset-0
            
         #10 valid = 1'b0;
         
         #200 valid = 1'b1; //read miss, victim hit, swap blk4; exp out = 23
            rw = 1'b0;
            addr = 32'd18; //tag-0, index-4, offset-2
            
         #10 valid = 1'b0;
         
        #1000 $finish;
        
    end
    
    
    
    
    
    
    
    
    
    
    
endmodule

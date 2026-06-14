`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.06.2026 18:26:48
// Design Name: 
// Module Name: tb_cache2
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


module tb_cache2(
    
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
        #14 valid = 1'b1;
            rw = 1'b1;
            addr = 32'd1;
            cpu_data_in = 32'd3;
            
        #10 valid = 1'b0;
        
        #200 valid = 1'b1;
             rw = 1'b1;
             addr = 32'd1025;
             cpu_data_in = 32'd5;
        
        #10 valid = 1'b0;
        
        #200 valid = 1'b1;
             rw = 1'b1;
             addr = 32'd5;
             cpu_data_in = 32'd7;
        
        #10 valid = 1'b0;
        
        #200 valid = 1'b1;
             rw = 1'b1;
             addr = 32'd1029;
             cpu_data_in = 32'd9;
        
        #10 valid = 1'b0;
        
        #200 valid = 1'b1;
             rw = 1'b1;
             addr = 32'd8;
             cpu_data_in = 32'd11;
        
        #10 valid = 1'b0;
        
        #200 valid = 1'b1;
             rw = 1'b1;
             addr = 32'd1032;
             cpu_data_in = 32'd13;
        
        #10 valid = 1'b0;
        
        #200 valid = 1'b1;
             rw = 1'b1;
             addr = 32'd2049;
             cpu_data_in = 32'd15;
        
        #10 valid = 1'b0;
        
        #200 valid = 1'b1;
             rw = 1'b1;
             addr = 32'd2056;
             cpu_data_in = 32'd16;
        
        #10 valid = 1'b0;
        
        #200 valid = 1'b1;
             rw = 1'b0;
             addr = 32'd1;
             cpu_data_in = 32'hffff;
        
        #10 valid = 1'b0;
        
        #200 $finish;
        
    end
    
endmodule

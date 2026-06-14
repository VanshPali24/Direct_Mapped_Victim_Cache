`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 29.05.2026 23:23:25
// Design Name: 
// Module Name: Main_mem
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


module Main_mem(
    input clk,
    input request,
    input mem_write,
    input [29:0] addr,
    input [127:0] write_data,
    output reg ready,
    output reg [127:0] data_out // Block by block transfer
    );
    
    reg [2:0] counter;
    reg [127:0] Mem [0:1023]; //main memory array
    wire [9:0] addr_in;
    integer i;
    assign addr_in = addr[9:0];
    
    
    initial begin
//        $readmemh("MainMem.hex", Mem);
        for(i = 0; i < 1024; i = i+1) begin
            Mem[i] = 128'd0;
        end
        ready = 1'b0;
        counter = 3'd0;
    end
    
    always @(posedge clk) begin
        if ((request == 1'b1 & counter == 3'd0 && ready == 1'b0) || (counter != 3'd0)) begin // check condition
            if (counter == 3'd5) begin
                ready <= 1'b1;
                counter <= 3'd0;
            end
            else begin
                counter <= counter + 3'd1;
            end
        end
    end
    
    always @(posedge clk) begin
        if ( ready == 1'b1) begin
            if (mem_write == 1'b1) begin //write
                Mem[addr_in] <= write_data;
                data_out <= write_data;
            end
            else begin
                data_out <= Mem[addr_in];
            end
            ready <= 1'b0;
        end
     end
     

endmodule

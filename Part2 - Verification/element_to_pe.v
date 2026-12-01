//
// Verilog Module My_NEWProject_lib.element_to_pe
//
// Created:
//          by - ayhamln.UNKNOWN (TOMER)
//          at - 10:55:45 02/14/2024
//
// using Mentor Graphics HDL Designer(TM) 2019.2 (Build 5)
//

`resetall
`timescale 1ns/10ps
module element_to_pe 
#(               parameter SPN=4, //The number of addressable targets in SP
                 parameter ADDR_WIDTH=32,//APB address space bit-width
                 parameter BUS_WIDTH=32, //APB Bus data bit-width
                 parameter data_width = 8, //Bit-Width of a single element
                 parameter MAX_DIM=4 //maximal dimension
                 )
(
    input wire clk,
    input wire rst,
    input wire start_bit,
    input [(MAX_DIM*BUS_WIDTH)-1:0] mat_a ,
    input [(MAX_DIM*BUS_WIDTH)-1:0] mat_b ,
    output  reg [BUS_WIDTH-1:0] regA,
    output  reg [BUS_WIDTH-1:0] regB
);
reg [5-1:0] count;
integer i ;
///////---------------------------------
always @(posedge clk) begin:proc1
     if(!rst || !start_bit)
      begin
      regA<=0;
      regB<=0;
      count<=0;
    end 
    else 
    if(start_bit)
     begin 
       for (i=0;i<MAX_DIM;i=i+1)
           begin
             if(count<MAX_DIM+i && count>=i)
             begin 
               regA[(((i+1)*data_width)-1)-:data_width]<=mat_a[((BUS_WIDTH*(MAX_DIM-i))-((count-i)*(data_width))-1)-:data_width];
               regB[(((i+1)*data_width)-1)-:data_width]<=mat_b[((BUS_WIDTH*(MAX_DIM-i))-((count-i)*(data_width))-1)-:data_width];
             end 
             else
             begin
              regA[(((i+1)*data_width)-1)-:data_width]<=0;
              regB[(((i+1)*data_width)-1)-:data_width]<=0;
             end 
            
       count<=count+1;
       end 
       end
       else
       count<=0;
       end
endmodule


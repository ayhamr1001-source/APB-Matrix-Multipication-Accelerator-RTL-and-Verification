
///
//Verilog Module My_NEWProject_lib.PE_one
// Created:
//          by - ayhamln.UNKNOWN (TOMER)
//          at - 12:05:20 01/29/2024
//
// Module Definition:This module compute  multiplication for two numbers 
//at each cycleclock and  
//adds the result to the previous result 
//it has already calculated.
// 
// using Mentor Graphics HDL Designer(TM) 2019.2 (Build 5)
//

`resetall
`timescale 1ns/10ps

module pe_one # (
        parameter data_width=8,
        parameter BUS_WIDTH=32                         ) //Bit-Width of a single element
(input wire rst,//reset 
               input wire clk,//clock
                 input wire start_bit, 
                 input wire signed [data_width-1:0]  a_in,  //the first number
                 
                  //the first numer in multiplication
                   input wire signed [data_width-1:0]  b_in, //the second number
                    //the second number 
                    input wire signed [BUS_WIDTH-1:0]  c_in,
                  output reg signed [BUS_WIDTH-1:0] c_out, 
                  //the result +  the previous result 
                 output reg  signed[data_width-1:0]  a_out, //output to the next col
                 
                output reg    signed[data_width-1:0]   b_out,  //output to the next row
                output reg flag
                );
  
  
wire  signed [2*data_width-1:0] mul_ab ; 
wire signed [BUS_WIDTH-1:0] sum ;
reg flag2;
assign sum=c_out+mul_ab;
assign mul_ab=a_in*b_in;    
always @(posedge clk)//or negedge rst -check the problem of reset 
   begin :_proc //the process of module
      if(!rst) ///can use flag for c_in
      begin //in reset all is 0
   
      a_out<= {data_width{1'b0}}; //in reset a_out =0
      b_out<={data_width{1'b0}};//in reset b_out=0
      c_out<=0;//in reset the result is 0
      flag<=0;
      flag2<=0;
      end
    else
        begin
      if(!start_bit) ///can use flag for c_in
      begin //in reset all is 0
   
      a_out<= {data_width{1'b0}}; //in reset a_out =0
      b_out<={data_width{1'b0}};//in reset b_out=0
      c_out<=0;
      flag2<=0;
      end 
   
   else
     begin 
      a_out<=a_in; //to  the next PE that use it (matrix)
      b_out<=b_in; //to  the next PE that use it (matrix)
      flag<=((!c_out[BUS_WIDTH-1])&&(!mul_ab[2*data_width-1])&&(sum[BUS_WIDTH-1]))||((c_out[BUS_WIDTH-1])&&(mul_ab[2*data_width-1])&&(!sum[BUS_WIDTH-1]))||flag;
       if(!flag2) begin
           c_out<=c_in+mul_ab;
           flag2<=1; 
       end
       else
           begin
           c_out<=c_out+mul_ab; //mult the two numbers + previous result 
                              
            end
end
end
end//end_proc
 

endmodule //endmodule

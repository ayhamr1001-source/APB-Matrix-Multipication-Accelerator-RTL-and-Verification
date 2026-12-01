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
        parameter data_size=8) //Bit-Width of a single element
(			   input wire rst,//reset 
               input wire clk,//clock 
               input wire [data_size-1:0]  a_in,  //the first number
                  //the first numer in multiplication
               input wire [data_size-1:0]  b_in, //the second number
                    //the second number 
               output reg [2*data_size:0]  c_out, 
                  //the result +  the previous result 
               output reg [data_size-1:0]  a_out, //output to the next col
                 
               output reg [data_size-1:0]  b_out  //output to the next row
                
                );
  
  
       
always @(posedge clk )//or negedge rst -check the problem of reset 
   begin :_proc //the process of module
      if(!rst) 
      begin //in reset all is 0
   
      a_out<= {data_size{1'b0}}; //in reset a_out =0
      b_out<={data_size{1'b0}};//in reset b_out=0
      c_out<=0;//in reset the result is 0
    end
    else
     begin 
    
     
      c_out<=c_out+(a_in*b_in); //mult the two numbers + pervois resultn 
      a_out<=a_in; //to  the next PE that use it (matrix)
      b_out<=b_in; //to  the next PE that use it (matrix)
    end
 end//end_proc
 

endmodule //endmodule


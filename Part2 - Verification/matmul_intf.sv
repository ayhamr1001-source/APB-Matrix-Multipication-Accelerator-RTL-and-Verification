
// Verilog interface My_NEWProject_lib.matmul_interface
//
// Created:
//          by - ayhamln.UNKNOWN (TOMER)
//          at - 19:19:37 02/15/2024
//
// using Mentor Graphics HDL Designer(TM) 2019.2 (Build 5)
//

`resetall
`timescale 1ns/10ps
interface matmul_interface
                #( parameter DATA_WIDTH = 8, //Bit-Width of a single element
                   parameter BUS_WIDTH=32, //APB Bus data bit-width
                   parameter ADDR_WIDTH=32,//APB address space bit-width
                    parameter SP_NTARGETS=1)
          (input logic clk_i, input logic rst_ni);


	 
    
  logic  psel_i; 
  logic   penable_i;   
  logic  pwrite_i;   

  logic  [(BUS_WIDTH/DATA_WIDTH)-1:0] pstrb_i;     
  logic [ADDR_WIDTH-1:0] paddr_i;
  logic [BUS_WIDTH-1:0] pwdata_i; 
  logic   pready_o; 
  logic    pslverr_o; 
  logic   [BUS_WIDTH-1:0] prdata_o; 
  logic busy_o;  
  logic   [1:0]	 		 APB_state;	
                    
                     

	modport STIMULUS(output psel_i,  penable_i, pwrite_i,paddr_i,pwdata_i,pstrb_i,APB_state,input  rst_ni,clk_i);
   	modport golden_model    															 		
	(input clk_i,prdata_o,pready_o,pstrb_i);

	
	



endinterface

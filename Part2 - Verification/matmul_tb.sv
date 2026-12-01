//
// Verilog Module My_NEWProject_lib.tb_overall
//
// Created:
//          by - ayhamln.UNKNOWN (TOMER)
//          at - 10:09:37 02/17/2024
//
// using Mentor Graphics HDL Designer(TM) 2019.2 (Build 5)
//

`resetall
`timescale 1ns/10ps
module matmul_tb ;
  

  
 // Internal signal declarations
logic clk = 1'b0, rst;
// Interface instantiation
matmul_interface tb(
	.clk_i(clk), .rst_ni(rst)
);
// Init clock process
initial forever 
	#10 clk = ~clk;
// Init reset process
initial begin: TOP_RST
	rst = 1'b0; // Assert reset
	// Reset for RST_CYC cycles
	repeat(2) @(posedge clk);
	rst = 1'b1; // Deassert reset
end


matmul   dut (
   .clk_i    (clk),
   .rst_ni (rst),
   .psel_i    (tb.psel_i),
   .penable_i (tb.penable_i),
   .pwrite_i  (tb.pwrite_i),
   .pstrb_i   (tb.pstrb_i),
   .paddr_i  ( tb.paddr_i),
   .pwdata_i (tb.pwdata_i),
   .pready_o ( tb.pready_o),
   .pslverr_o (tb.pslverr_o),
   .prdata_o  (tb.prdata_o),
   .busy_o    (tb.busy_o )
);




matmul_stim	     stimulus_inst				//instantiate stimulus as stimulus modport
(
.stim_bus 		(tb)
);

golden_model	   	golden_model_inst		//instantiate golden model as golden model modport			
(
.goldenmodel_bus (tb)
);



endmodule

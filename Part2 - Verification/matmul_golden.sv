
// -------------- SystemVerilog golden_modle ----------------

`resetall
`timescale 1ns/10ps

module golden_model #(
                parameter string MAT_C_FILE = "C:/Users/yomna alnaami/PycharmProjects/pythonProject/result_matrixN.txt",
                string  hardware_output_save_path = "C:/Users/yomna alnaami/PycharmProjects/pythonProject/Hardware__output.txt",
                parameter SPN=1, 
                parameter ADDR_WIDTH=32,
                 parameter BUS_WIDTH=32, 
                 parameter DATA_WIDTH = 8,
                 parameter MAX_DIM=4)
(
      matmul_interface.golden_model 	goldenmodel_bus	  );	  
`define NULL 0

integer data_file;
integer scan_file;
integer data_file_hardware;
integer j;


logic flag;
logic  [BUS_WIDTH-1:0]overflow;
logic [BUS_WIDTH-1:0] mat_c;
logic [BUS_WIDTH-1:0] prdata;
integer hit = 0;
integer miss = 0;

initial
begin : init_proc
    flag=0;
    data_file= $fopen(MAT_C_FILE , "r"); // opening file in reading format
    if (data_file == `NULL) begin // checking if we mangaed to open it
      $display("MAT_C_FILE  was NULL");
      $finish;
    end

	data_file_hardware = $fopen(hardware_output_save_path, "w"); // opening file in writing format
    if (data_file_hardware == `NULL) begin
      $display("data_file_hardware handle was NULL");
      $finish;
    end
	    //------------------------------------------------------------------------------------------
    //// Initilization
    hit = 0;
    miss = 0;
    j=0;
end

always @(posedge goldenmodel_bus.clk_i)
begin : res_proc
            if ( (goldenmodel_bus.pready_o==1) && (goldenmodel_bus.pstrb_i==0))begin
                if(!flag) begin
		 scan_file = $fscanf(data_file, "%b\n",mat_c);
                 prdata=goldenmodel_bus.prdata_o;
                 flag=1;
                 end 
                 else
                 begin
                 overflow=goldenmodel_bus.prdata_o;
                 flag=0;
		
                  if ( (prdata == mat_c) || (overflow[j]==1) ) begin
					hit = hit + 1;
					$fwrite(data_file_hardware, " hit\n");
					end
				 else begin
					miss = miss + 1;
					$fwrite(data_file_hardware, " miss\n");
					end
			j=j+1;
                      if(j==MAX_DIM*MAX_DIM)begin
                         j=0;
                       end	
                  end 
                  end 
                  end
		

endmodule

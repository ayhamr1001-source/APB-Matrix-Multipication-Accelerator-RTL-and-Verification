//
// Verilog Module My_NEWProject_lib.matmul_stim
//
// Created:
//          by - ayhamln.UNKNOWN (TOMER)
//          at - 21:25:13 02/15/2024
//
// using Mentor Graphics HDL Designer(TM) 2019.2 (Build 5)
//

`resetall
`timescale 1ns/10ps
module matmul_stim #(
                parameter string MAT_FILE = "C:/Users/yomna alnaami/PycharmProjects/pythonProject/matricesABN.txt",
                parameter SPN=1, 
                parameter ADDR_WIDTH=32,
                 parameter BUS_WIDTH=32, 
                 parameter DATA_WIDTH = 8,
                 parameter MAX_DIM=4,
                 parameter IDLE   = 2'b00,
		             parameter SETUP  = 2'b01,
		             parameter    ACCESS = 2'b10
                 )
                 (
                   matmul_interface.STIMULUS    stim_bus

    
                 );
`define NULL 0
integer data_file;
integer scan_file; 
integer m_dim,k_dim,n_dim;
            
logic  PSEL; 
logic  PENABLE;   
logic  PWRITE;  
logic [2-1:0] state; 

logic [ADDR_WIDTH-1:0]PADDR;
logic [BUS_WIDTH-1:0] PWDATA; 
logic [ADDR_WIDTH-1:0]PADDR1;
logic [BUS_WIDTH-1:0] PWDATA1; 
logic [BUS_WIDTH-1:0] MAT_A[MAX_DIM-1:0];
logic [BUS_WIDTH-1:0] MAT_B[MAX_DIM-1:0];
logic [DATA_WIDTH-1:0] MAT_C[0:MAX_DIM-1][0:MAX_DIM-1];
logic  [(BUS_WIDTH/DATA_WIDTH)-1:0] pstrb;  
wire        clk    = stim_bus.clk_i;
wire        rst    = stim_bus.rst_ni;

assign  stim_bus.paddr_i=PADDR;
assign  stim_bus.penable_i=PENABLE;
assign  stim_bus.pwrite_i=PWRITE;
assign  stim_bus.psel_i=PSEL;
assign  stim_bus.pwdata_i=PWDATA;
assign  stim_bus.APB_state=state;
assign  stim_bus. pstrb_i=pstrb;

task do_reset; begin
       PADDR1=0;
       PWDATA1=0;
        PSEL      = 0;
        PENABLE       = 0;
        PWRITE       = 0;
        PADDR       = 0;
        PWDATA    = 0;
        pstrb=0;
        // Open Stimulus files
        open_file(1'b0); // Open file
        wait( !rst ); // Wait for reset to be asserted
        wait( rst ); // Wait for reset to be deasserted
        // Reset done.
    end endtask

 task open_file(input logic reopen); begin
        if( !reopen ) begin
            // First time
            data_file = $fopen(MAT_FILE, "r");
            if(data_file== 0) $fatal(1, $sformatf("Failed to open %s", MAT_FILE));
        end   
    end endtask

   task set_metadata(input logic first); begin
        if($fscanf(data_file, "%1d%1d%1d\n", m_dim,k_dim,n_dim) != 3) begin
            if(first) 
                $fatal(1, "Failed to read the metadata line of MAT_FILE");
            $fclose(data_file);
          //  open_file(1'b0); // Both pixel files reopened
            //if($fscanf(data_file, "%1d%1d\n", mat1_dim, mat2_dim) != 2)
            //    $fatal(1, "Failed to read the metadata line of MAT_FILE");
        end
        
    end endtask




task APB_transfer_write(input [ADDR_WIDTH-1:0] PADDR1,input [BUS_WIDTH-1:0] PWDATA1);	//This is a generic task to write from the master to the DUT using the APB bus (according to APB bus protocol)
	  begin		
	  state=SETUP;
	  PENABLE = 1'b0;
	  PSEL    = 1'b1;				
   	PADDR   = PADDR1;			//write DATA_IN 
	 PWRITE  = 1'b1; 
	 PWDATA  = PWDATA1;
    @(posedge clk); 				
	 PENABLE = 1'b1;
	  
	  state=ACCESS;	
	  @(posedge clk); 
           @(posedge clk);
           @(posedge clk);
	  state = IDLE; 
	  PSEL    = 1'b0;  						
	  PENABLE = 1'b0;
	 					
	 	  end	  
endtask : APB_transfer_write


task APB_transfer_read(input [ADDR_WIDTH-1:0] PADDR1);		//This is a generic task to read from the DUT register bank to the master using the APB bus (according to APB bus protocol)
	  begin
	 state=SETUP;
	  PSEL    = 1'b1;		
	  PADDR   = PADDR1;			//read the specified register
	  PWRITE  = 1'b0; 	
	  PENABLE = 1'b0;
         @(posedge clk); 				
	 PENABLE = 1'b1;
	  
	  state=ACCESS;	
	  @(posedge clk); 
          @(posedge clk); 
          @(posedge clk); 
	  state = IDLE;  
	  PSEL    = 1'b0; 							
	  PENABLE = 1'b0;
	  end
endtask : APB_transfer_read


task write_to_matrix();		//This is a generic task to read from the DUT register bank to the master using the APB bus (according to APB bus protocol)
	  begin
	    for(int i=0;i<(MAX_DIM+MAX_DIM);i=i+1) begin
	         if(i<m_dim)begin
	         scan_file=$fscanf(data_file, "%b\n", MAT_A[i]);
	         @(posedge clk);
	         end 
	         else
	         begin//
                  if(i<(m_dim+n_dim))begin
	          scan_file=$fscanf(data_file, "%b\n", MAT_B[i-m_dim]);
                  @(posedge clk);
                  end 
                  else
                  begin 
                  MAT_B[i-m_dim]=0;
                  @(posedge clk);
                  end
                  if(i<MAX_DIM) begin 
                   MAT_A[i]=0;
                  @(posedge clk);
                   end
	         
	      end 
	      end
	    end
	
endtask:write_to_matrix
task start();		//This is a generic task to read from the DUT register bank to the master using the APB bus (according to APB bus protocol)
	  begin 
            PWDATA1[7:2]=0;
	    PADDR1=0;
	    PWDATA1[9:8]=n_dim-1;
	    PWDATA1[11:10]=k_dim-1;
	    PWDATA1[13:12]=m_dim-1;
	    PWDATA1[1:0]=3;
            pstrb=3;
       APB_transfer_write( PADDR1, PWDATA1);
       @(posedge clk); 
       @(posedge clk); 
        end
	 
endtask :start

task delay();		//This is a generic task to read from the DUT register bank to the master using the APB bus (according to APB bus protocol)
	  begin 
	   
       for(int i=0;i<(n_dim+m_dim+k_dim+1);i=i+1)
       begin
       @(posedge clk); 
    end
  end
	 
endtask :delay



initial begin: INIT_STIM
     // Initial checks
        if(MAT_FILE == "") $fatal(1, "MAT_FILE is not set");
        // Reset bus and wait for reset process to end
        do_reset();
        // Reset Done
     while (!$feof(MAT_FILE)) begin	
        set_metadata(1'b1); // First must succeed
        // Start Image Stimulus
        write_to_matrix();
          
       for(int i=0;i<MAX_DIM;i=i+1) begin //MAT_A
         PADDR1[4:0]=4;
         PADDR1[6:5]=i;
         PWDATA1=MAT_A[i];
         pstrb=15;
         APB_transfer_write( PADDR1, PWDATA1);
          @(posedge clk); 
         @(posedge clk); 
         end
         
        for(int i=0;i<MAX_DIM;i=i+1) begin //MAT_B
         PADDR1[4:0]=8;
         PADDR1[6:5]=i;
         PWDATA1=MAT_B[i];
         pstrb=15;
         APB_transfer_write( PADDR1, PWDATA1);
          @(posedge clk); 
          @(posedge clk); 
         end
         start();
         
         //write when the design is active 
          APB_transfer_write('h04,'h06);
          delay();
          @(posedge clk); 
         for (int i=0;i<MAX_DIM;i=i+1)
          begin
            for (int j=0;j<MAX_DIM;j=j+1) 
            begin
            PADDR1[4:0]=16;              //read mat c in sp 
             PADDR1[6:5]=j;
             PADDR1[8:7]=i; 
             pstrb=0;
             APB_transfer_read(PADDR1); //read flag :overflow
             PADDR1[4:0]=12;
             pstrb=0;
             APB_transfer_read(PADDR1);
       end
       end
    end
end 

endmodule


//
// Created:
//          by - ayhamln.UNKNOWN (TOMER)
//          at - 09:39:14 01/28/2024
//
// using Mentor Graphics HDL Designer(TM) 2019.2 (Build 5)
//



`include "systolic_matrix.v"
`include "fsm_slave.v"
`include "element_to_pe.v"


module matmul 
                #( parameter DATA_WIDTH = 8, //Bit-Width of a single element
                   parameter BUS_WIDTH=32, //APB Bus data bit-width
                   parameter ADDR_WIDTH=32,//APB address space bit-width
                    parameter SP_NTARGETS=1
                
                 )
                 
                    (input wire clk_i,   //Clock signal for the design
                     input wire rst_ni, //Reset signal, active low
                     input wire   psel_i,  //APB select
                     input wire  penable_i,   //APB enable
                     input wire  pwrite_i,   //APB write enable

                     input wire[(BUS_WIDTH/DATA_WIDTH)-1:0] pstrb_i,     //APB write strobe (?byte? select)
                     input  wire [BUS_WIDTH-1:0] pwdata_i, //APB write data
                     input  wire [ADDR_WIDTH-1:0] paddr_i, //APB address
                     output   pready_o, //APB slave ready
                     output   pslverr_o, //APB slave error
                     output  reg [BUS_WIDTH-1:0] prdata_o, //APB read data
                     output busy_o   // Busy signal
                     );
                     
                     
///------------------------SIGNAL DECLARATION----------- 
genvar r,t;
integer i,k,l,n;
reg [5-1:0] count;// for cycles for PE 
wire       start_bit  ; //start PE
reg         done; //WHEN PE is finished.
wire       mode_bit;   //start bit,mode bit  from control register 
wire  [2-1:0]   N_dim ; // the 1st dimension of matrix A and the 
wire  [2-1:0]   K_dim ,M_dim    ;// the 2nd dimension of matrix B
wire  [2-1:0]  W_Target; //the destination inside SP
wire   [2-1:0] R_Source  ; //the source in SP
wire [2-1:0]   state;
wire [4-1:0]   Address;
parameter[3-1:0]    MAX_DIM=BUS_WIDTH/DATA_WIDTH;  //static 
localparam LOG2 = $clog2(MAX_DIM);
wire [MAX_DIM*MAX_DIM*BUS_WIDTH-1:0] c  ;
reg [MAX_DIM*MAX_DIM*BUS_WIDTH-1:0] c_sp  ;
wire [BUS_WIDTH-1:0] regA,regB;
reg [MAX_DIM-1:0]  flagc [MAX_DIM-1:0]; 
 /////////for bits not used 
//-------------------------------------------------------


//--------REGISTERS -----------------
reg [16-1:0] control ; //Control Register Holds the writeable control signals for the design 
reg [MAX_DIM*BUS_WIDTH - 1:0] OperandA ; // These hold values for Matrix-A
reg [MAX_DIM*BUS_WIDTH - 1:0] OperandB ; //These hold values for Matrix-B 
wire [MAX_DIM*MAX_DIM-1:0]  flag ; //Registers that hold flags indicating if an over/under flow 
reg [BUS_WIDTH - 1:0] SP[SP_NTARGETS-1:0][MAX_DIM-1:0][MAX_DIM-1:0]; //  SP memory

//---------------------------------

            


///-------------------------

fsm_slave #(.SPN(SP_NTARGETS), .ADDR_WIDTH(ADDR_WIDTH),.BUS_WIDTH(BUS_WIDTH),.data_width(DATA_WIDTH),.MAX_DIM(MAX_DIM)) U_0
(
   .PCLK      (clk_i),//clock
   .PRESETn   (rst_ni), //reset
   .PSEL      (psel_i),    // for slave 
   .PENABLE   (penable_i),   //enable
   .PWRITE    (pwrite_i),  //write from APB
   .PADDR     (paddr_i), //ADDRESS
   .PREADY    (pready_o),//slave is ready
   .Pslverr   (pslverr_o), //error
   .start_bit (start_bit), //design is active 
   .mode_bit  (mode_bit),
   .state     (state), //state of fsm 
   .busy      (busy_o) //busy
);







//transfer rows/cols of matrix A/B 

element_to_pe #(.SPN(SP_NTARGETS), .ADDR_WIDTH(ADDR_WIDTH),.BUS_WIDTH(BUS_WIDTH),.data_width(DATA_WIDTH),.MAX_DIM(MAX_DIM)) U_1
(
   .clk       (clk_i),
   .rst       (rst_ni),
   .start_bit (start_bit),
   .mat_a     (OperandA),
   .mat_b     (OperandB),
   .regA      (regA),
   .regB      (regB)
);

///MATRIX_PE module (compute  matrix multiplication)




systolic_matrix #(.SPN(SP_NTARGETS), .ADDR_WIDTH(ADDR_WIDTH),.BUS_WIDTH(BUS_WIDTH),.data_width(DATA_WIDTH),.MAX_DIM(MAX_DIM)) U_2
(
   .a         (regA),
   .b         (regB),
   .clk       (clk_i),
   .rst       (rst_ni),
   .start_bit (start_bit),
   .mode_bit (mode_bit),
   .c_sp   (c_sp),
   .c1        (c),
   .flag1  (flag)
);


//////////////////////////////////////////////

assign start_bit=control[0]; //start bit 
assign  mode_bit=control[1]; //mode bit
assign N_dim=control[9:8];
assign M_dim=control[13:12];
assign K_dim=control[11:10];
assign W_Target=control[4-1:2];//write to sp
assign R_Source=control[6-1:4];//read from sp 
assign Address=paddr_i[9-1:5];
                  
////-----------------sp memory-----------------------------
always @(posedge clk_i)	
        begin:proc_SP
         if (!rst_ni)
              begin //reset for SP
              for (i=0;i<SP_NTARGETS;i=i+1)
              begin
              for (k=0;k<MAX_DIM;k=k+1)
              begin 
              for (l=0;l<MAX_DIM;l=l+1)
              begin 
                    SP[i][k][l]<=0;
             end 
             end 
             end      
             end 
        else 
            
            begin
            if(done)begin
            for (l=0;l<MAX_DIM;l=l+1)
            begin 
            for (k=0;k<MAX_DIM;k=k+1)
            begin 
                SP[W_Target][l][k]<=c[((MAX_DIM*BUS_WIDTH*(MAX_DIM-l)-(BUS_WIDTH*k))-1)-:BUS_WIDTH];
            end
            end
            end
            end 
                     
               
    end

///////-------------------mat c ----------------------------------------///////////////////
generate 
      for(r=0;
           r < MAX_DIM;
           r=r+1)
           begin
         for(t=0;
           t < MAX_DIM;
             t=t+1)
            begin
           assign c_sp[(((MAX_DIM*BUS_WIDTH*(MAX_DIM-r))-(BUS_WIDTH*t))-1)-:BUS_WIDTH]=SP[R_Source][r][t];

       end 
     end
endgenerate 


///----------------------check if done  ---------
always @(posedge clk_i)	
begin :check_done
        if (!rst_ni ||done)
        begin 
          done<=0;
          count<=0;
        end 
        else  if(start_bit) 
        begin
            if(count>((N_dim+1)+(K_dim+1)+(M_dim+1)))
          begin 
              done<=1;
           end  
         else
          count<=count+1;
      end  
    end 
////-----------------register with slave -----------------------------
  always @(posedge clk_i)	
        begin:proc_reg
           if (!rst_ni) //reset registers is 0
            begin 
              control <=64; //bit7-6=1  Output-Static
              OperandA<=0;
              OperandB<=0;
              prdata_o<=0;
           
            end //if reret
           else 
           if (done==1)// if PEs is finish 
              begin
                   control[0]<=1'b0;
                                       ///mode bit set and start bit is low 
               end 
            else 
            begin
            if(state==2'b10) //state is write from master(APB-slave) 
            begin
                  case(paddr_i[5-1:0])
                  0:begin
                      for(n=0;n<MAX_DIM;n=n+1)
                      begin
                        if (pstrb_i[n])begin
                      
                      control[(DATA_WIDTH*(n+1)-1)-:DATA_WIDTH]<=pwdata_i[(DATA_WIDTH*(n+1)-1)-:DATA_WIDTH];
                       end //control register 
                       end
                   end 
                  4:begin  
                     for(n=0;n<MAX_DIM;n=n+1)begin
                     if (pstrb_i[n])begin
                      
                    OperandA[((((MAX_DIM-Address[LOG2-1:0])*BUS_WIDTH)-1)-((MAX_DIM-1-n)*DATA_WIDTH))-:DATA_WIDTH]<= pwdata_i[(DATA_WIDTH*(n+1)-1)-:DATA_WIDTH]; // write to registers of matrix A
                   end
                   end
                   end
                 8:begin  
                      for(n=0;n<MAX_DIM;n=n+1)begin
                     if (pstrb_i[n])begin
                    OperandB[((((MAX_DIM-Address[LOG2-1:0])*BUS_WIDTH)-1)-((MAX_DIM-1-n)*DATA_WIDTH))-:DATA_WIDTH]<= pwdata_i[(DATA_WIDTH*(n+1)-1)-:DATA_WIDTH]; // write to registers of matrix A
                   end
                   end    
                   end                                             
            endcase
            end 
            else 
            if (state==2'b11) //state is read from registers to master (APB)-slave
            begin 
              case(paddr_i[5-1:0])
               0: begin 
                       	prdata_o <=control; //contol register 
                 	end 
               4:begin     	 
                       	prdata_o <=OperandA[(((MAX_DIM-Address[LOG2-1:0])*BUS_WIDTH)-1)-:BUS_WIDTH]; //registers of matrix A - **sub addressing (Address) for static 
                 	  end
                    	 
                8:begin  		 
                     	 prdata_o <=OperandB[(((MAX_DIM-Address[LOG2-1:0])*BUS_WIDTH)-1)-:BUS_WIDTH]; //registers of matrix B
                	 end 
              	12:begin
                 	   
                    	prdata_o <=flag; // flag register
                  	end 
                 default
                   	prdata_o <=SP[R_Source][Address[2*LOG2-1:LOG2]][Address[LOG2-1:0]]; //read from sp
                 endcase 
              end 
            end
            
              
             
    end       
endmodule //matmul

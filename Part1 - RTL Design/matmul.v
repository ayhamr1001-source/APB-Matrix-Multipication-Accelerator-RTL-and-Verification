//
// Verilog Module My_NEWProject_lib.MATMUL
//
// Created:
//          by - ayhamln.UNKNOWN (TOMER)
//          at - 09:39:14 01/28/2024
//
// using Mentor Graphics HDL Design//
// Verilog Module My_NEWProject_l//
// Created:
//          by - ayhamln.UNKNOWN (TOMER)
//          at - 09:39:14 01/28/2024
//
// using Mentor Graphics HDL Design//
// Verilog Module My_NEWProject_lib.MATMUL
//
// Created:
//          by - ayhamln.UNKNOWN (TOMER)
//          at - 09:39:14 01/28/2024
//
// using Mentor Graphics HDL Designer(TM) 2019.2 (Build 5)
//



`include "systolic_matrix.v"
`include "apb_slave.v"
`include "inputorder.v"


module matmul 
              #(parameter SPN=4, //The number of addressable targets in SP
                parameter ADDR_WIDTH=32,//APB address space bit-width
                 parameter BUS_WIDTH=32, //APB Bus data bit-width
                 parameter data_width = 8, //Bit-Width of a single element
                 parameter MAX_DIM=4 //maximal dimension
                 )
                 
                    (input wire PCLK,   //Clock signal for the design
                     input wire PRESETn, //Reset signal, active low
                     input wire   PSEL,  //APB select
                     input wire  PENABLE,   //APB enable
                     input wire  PWRITE,   //APB write enable

                     //input wire pstrb,     //APB write strobe (’byte’ select)
                     input [9-1:0]PADDR, //APB address
                     input [BUS_WIDTH-1:0] PWDATA, //APB write data
                     output   PREADY, //APB slave ready
                     output   Pslverr, //APB slave error
                     output  reg [BUS_WIDTH-1:0] PRDATA, //APB read data
                     output busy  // Busy signal
                     );
                     
                     
///------------------------SIGNAL DECLARATION----------- 
integer j,i,l,k,s,q;
reg [4-1:0] count;// for cycles for PE 
wire       start_bit  ; //start PE
reg         done; //WHEN PE is finished.
wire       mode_bit;   //start bit,mode bit  from control register 
//wire  [1:0]   N ; // the 1st dimension of matrix A and the 
//wire  [1:0]   K     ;// the 2nd dimension of matrix B
wire  [2-1:0]  W_Target; //the destination inside SP
wire   [2-1:0] R_Source  ; //the source in SP
wire [4-1:0]   Address;  //static 
//------------for apb slave fsm ----------
 



//--------REGISTERS -----------------
reg [16-1:0] control ; //Control Register Holds the writeable control signals for the design 
reg [BUS_WIDTH - 1:0] OperandA [MAX_DIM-1:0]; // These hold values for Matrix-A
reg [BUS_WIDTH - 1:0] OperandB [MAX_DIM-1:0]; //These hold values for Matrix-B 
reg [MAX_DIM-1:0]  flag [MAX_DIM-1:0]; //Registers that hold flags indicating if an over/under flow 
reg [BUS_WIDTH - 1:0] SP[SPN-1:0][MAX_DIM-1:0][MAX_DIM-1:0]; //  SP memory

//---------------------------------

wire [data_width-1:0]  a0,a1,a2,a3,b0,b1,b2,b3; //row elemnts of matrix A/B 
wire read,w_ena; //from slave read or write 
wire [MAX_DIM*MAX_DIM*2*data_width-1:0] c  ;
//wire [2*data_width:0]  c  [MAX_DIM*MAX_DIM-1:0];
reg [BUS_WIDTH-1:0] c0[MAX_DIM-1:0]; //row1 of matrix A*B
reg [BUS_WIDTH-1:0] c1[MAX_DIM-1:0];  //row2 of matrix A*B
reg [BUS_WIDTH-1:0] c2[MAX_DIM-1:0];
reg [BUS_WIDTH-1:0] c3[MAX_DIM-1:0];             
//wire [BUS_WIDTH-1:0] c3[4-1:0]; //row4 of matrix A*B
//assign c0[0]=c[0:2*data_width-1*MAX_DIM];
//assign c0[0]=c[0:2*data_width-1];
//assign c0[0]=c[0:2*data_width-1];
//assign c0[0]=c[0:2*data_width-1];

///-------------------------


//slave with APB_bus
apb_slave  U_0(
   .PCLK      (PCLK),//clock
   .PRESETn   (PRESETn), //reset
   .PSEL      (PSEL),   // for slave 
   .PENABLE   (PENABLE), //enable
   .PWRITE    (PWRITE), //write from APB
   .PADDR     (PADDR), //ADDRESS
   .PREADY    (PREADY),   //slave is ready
   .Pslverr   (Pslverr), //error 
   .start_bit (start_bit), //for slave to know when the deisgn is active 
   .mode_bit  (mode_bit),   // read from SP 
   .w_ena     (w_ena), // state is write -slave to registers 
   .read      (read),//state is read 
   .busy      (busy) //busy
);



//transfer rows/cols of matrix A/B 
inputorder U_2
 (
    .clk(PCLK), //clock
    .rst(PRESETn), //reset 
     .start_bit (start_bit),
    .arow1(OperandA[0]), //row_1 matrix A
     .arow2(OperandA[1]), //row_2 matrix A
     .arow3(OperandA[2]), //row_3 matrix A
     .arow4(OperandA[3]),//row_4 matrix A
     .brow1(OperandB[0]), //col_1 matrix B
    .brow2(OperandB[1]),  ///col_2 matrix B
     .brow3(OperandB[2]),  //col_3 matrix B
    .brow4(OperandB[3]),   //col_4 matrix B
    .oarow1(a0),     //elemnt row_1,matrixA
    .oarow2(a1),     //elemnt row_2,matrixA
    .oarow3(a2),      //elemnt row_3,matrixA
    .oarow4(a3),     //elemnt row_4,matrixA
    .obrow1(b0),  //elemnt    col_1,matrixB
    .obrow2(b1),   //elemnt col_2,matrixB
    .obrow3(b2),    //elemnt col_3,matrixB
     .obrow4(b3)  //elemnt col_4,matrixB
  );

///MATRIX_PE module (compute  matrix multiplication)



systolic_matrix  U_3(
   .a1  (a0),
   .a2  (a1),
   .a3  (a2),
   .a4  (a3),
   .b1  (b0),
   .b2  (b1),
   .b3  (b2),
   .b4  (b3),
   .clk (PCLK),
   .rst (PRESETn),
   .c1  (c)
);



assign start_bit=control[0]; //start bit 
assign  mode_bit=control[1]; //mode bit
//assign N=control[9:8];
//assign K=control[13:12];
assign W_Target=control[4-1:2];//write to sp
assign R_Source=control[6-1:4];//read from sp 
assign Address=PADDR[9-1:5];


//////SYSTOLIC MATRIX -------------------------------------

 always @(posedge PCLK)	
        begin:proc_mat
          for(q=0;q<MAX_DIM;q=q+1)
          begin 
            if (q==0)
            begin 
            for(s=0;s<MAX_DIM;s=s+1)
            begin 
            if(s==0)
            c0[0]<=c[2*data_width-1:0];
            else
            if(s==1)
           c0[1]<=c[4*data_width-1:2*data_width];
              else 
            if(s==2) 
              c0[2]<=c[6*data_width-1:4*data_width];
             else 
              c0[3]<=c[8*data_width-1:6*data_width];
           end
         end
           
       else   
          if (q==1)
            begin 
            for(s=0;s<MAX_DIM;s=s+1)
            begin 
            if(s==0)
            c1[0]<=c[10*data_width-1:8*data_width];
            else
            if(s==1)
           c1[1]<=c[12*data_width-1:10*data_width];
              else 
            if(s==2) 
              c1[2]<=c[14*data_width-1:12*data_width];
             else 
              c1[3]<=c[16*data_width-1:14*data_width];
           end
         end
             else   
          if (q==2)
            begin 
            for(s=0;s<MAX_DIM;s=s+1)
            begin 
            if(s==0)
            c2[0]<=c[18*data_width-1:16*data_width];
            else
            if(s==1)
           c2[1]<=c[20*data_width-1:18*data_width];
              else 
            if(s==2) 
              c2[2]<=c[22*data_width-1:20*data_width];
             else 
              c2[3]<=c[24*data_width-1:22*data_width];
           end
         end
             else   
          
            begin 
            for(s=0;s<MAX_DIM;s=s+1)
            begin 
            if(s==0)
            c3[0]<=c[26*data_width-1:24*data_width];
            else
            if(s==1)
           c3[1]<=c[28*data_width-1:26*data_width];
              else 
            if(s==2) 
              c3[2]<=c[30*data_width-1:28*data_width];
             else 
              c3[3]<=c[32*data_width-1:30*data_width];
           end
         end
           
        end
      end
      ////////////////////////////////////////// 
                    
////-----------------sp memory-----------------------------

  always @(posedge PCLK)	
        begin:proc_SP
         if (!PRESETn)
              begin //reset for SP
              for (i=0;i<SPN;i=i+1)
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
            if(start_bit) //design is active ,store results
            begin 
              for (l=0;l<MAX_DIM;l=l+1)
               begin 
                     
                   SP[W_Target][0][l]<=c0[l] +SP[R_Source][0][l];
                    SP[W_Target][1][l]<=c1[l] +SP[R_Source][1][l];
                    SP[W_Target][2][l]<=c2[l] +SP[R_Source][2][l];
                    SP[W_Target][3][l]<=c3[l] +SP[R_Source][3][l];
                  end 
                
                end 
    end
///////---------------flag register ------------------
always @(posedge PCLK)	
        begin:proc_flag
         if (!PRESETn)
              begin //reset for registers 
              flag[0]<=0;
              flag[1]<=0;
              flag[2]<=0;
              flag[3]<=0;
            end 
       else 
        if (done) 
           begin 
              for (j=0;j<MAX_DIM;j=j+1) 
               begin 
                   flag[0][j]<= SP[W_Target][0][j][BUS_WIDTH]; 
                   flag[1][j]<=SP[W_Target][1][j][BUS_WIDTH];
                   flag[2][j]<=SP[W_Target][2][j][BUS_WIDTH];
                   flag[3][j]<=SP[W_Target][3][j][BUS_WIDTH];
        end
       end 
        end 

///----------------------check if done  ---------
always @(posedge PCLK)	
begin :check_done
        if (!PRESETn ||!start_bit)
        begin 
          done<=0;
          count<=0;
        end 
        else if(count==4'b1010)
          begin 
              done<=1;
           end  
         else
          count<=count+1;
      end   
////-----------------register with slave -----------------------------
  always @(posedge PCLK)	
        begin:proc_reg
           if (!PRESETn) //reset registers is 0
            begin 
              control <=0;
              OperandA[0]<=0;
              OperandA[1]<=0;
              OperandA[2]<=0;
              OperandA[3]<=0;
              OperandB[0]<=0;
              OperandB[1]<=0;
              OperandB[2]<=0;
              OperandB[3]<=0;
            end 
           else if (done==1)// if PE is finish 
              begin
                   control[2-1:0]<=2'b10; ///mode bit set and start bit is low 
               end  
            else if(w_ena) //state is write from master(APB-slave) 
            begin
              
                  if(PADDR[5-1:0]==0)
                  begin 
                     control<=PWDATA; //control register 
                   end 
                   else    
                    if(PADDR[5-1:0]==4)
                    begin    
                    OperandA[Address]<=PWDATA; // write to registers of matrix A
                  end
                    else
                    OperandB[Address]<=PWDATA; // write registers of matrix B
              
            end 
            else if (read) //state is read from registers to master (APB)-slave
            begin 
                     if(PADDR[5-1:0]==0)
                     begin
                       	PRDATA <=control; //contol register 
                     	end 
                    	else 
                    	if(PADDR[5-1:0]==4) 
                    	begin
                       	PRDATA <=OperandA[Address]; //registers of matrix A - **sub addressing (Address) for static 
                 	 end
                    	else 
                    		if(PADDR[5-1:0]==8) 
                    		begin 
                     	 PRDATA <=OperandB[Address]; //registers of matrix B
                   	 end 
                 	 else 	if(PADDR[5-1:0]==12)
                 	    begin 
                    	PRDATA <=flag[Address]; // flag register
                  	end 
                  else 
                   	PRDATA <=SP[R_Source][Address[4-1:2]][Address]; //read from sp
                 end 
                
            
              
             
    end       
endmodule //matmul 

// Verilog 
//
// Created:
//          by - ayhamln.UNKNOWN (TOMER)
//          at - 13:46:12 02/ 7/2024
//
// using Mentor Graphics HDL Designer(TM) 2019.2 (Build 5)
//

`resetall
`timescale 1ns/10ps
`include "pe_one.v"

module systolic_matrix 
          #(
		  parameter data_size = 8, //Bit-Width of a single element
          parameter  max_dim=4 ,
		  parameter BUS_WIDTH=32 //APB Bus data bit-width
)

              (  input   wire    [data_size-1:0]  a1, //This is for the #1 row and  at each cycle It moves forward 
                                     //and the next index in row  enters in its place,
                                     // that's how the process works .
                 input   wire    [data_size-1:0]  a2, //This is for the #2 row 
                 input   wire    [data_size-1:0]  a3, //This is for the #3 row
                 input   wire    [data_size-1:0]  a4, //This is for the #4 row
                 input   wire    [data_size-1:0]  b1, //This is for the #1 col
                 input   wire    [data_size-1:0]  b2,  //This is for the #2 col
                 input   wire    [data_size-1:0]  b3,  //This is for the #3 col
                 input   wire    [data_size-1:0]  b4,  //This is for the #4 col
                 input   wire                    clk, //clock 
                 input   wire                    rst, //reset
                 output reg [max_dim*max_dim-1:0][2*data_size:0]  c1  );
				 
genvar i, j,l,k;
integer m;
reg [data_size-1:0] a,b;
wire  [data_size-1:0] b_out,a_out;
wire [data_size-1:0]mat_a [max_dim-1:0][max_dim-2:0];
wire[data_size-1:0]mat_b [max_dim-1:0][max_dim-2:0];
wire[2*data_size:0]   c [max_dim*max_dim-1:0] ;

//-------------------- process for matrix c -output<= c1=a*b --------
always @(posedge clk) begin:proc1
    for (m = 0; 
    m <=(max_dim*max_dim)-1;
     m = m + 1) 
    
       c1[m]<=c[m];

end
//----------------------- block of PES -------------------------------

generate
    for (i = 0; 			//i=0,1,2
    i < max_dim-1;
     i = i + 1) 
    
     begin// cols		
        for (j = 0; 		//j=0,1,2
        j < max_dim-1; 
        j = j + 1)
        
         begin // rows
      
            
                pe_one U_0( 
                .rst   (rst), 
                .clk   (clk), 
                .a_in  (i == 0 ? (j == 0 ? a1 : (j == 1 ? a2 : (j == 2 ? a3 : a4))) : mat_a[i-1][j]), 
                .b_in  (j == 0 ? (i == 0 ? b1 : (i == 1 ? b2 : (i == 2 ? b3 : b4))) : mat_b[i][j-1]), 
               .c_out (c[i*max_dim+j]), 
               .a_out ( mat_a[i][j] ), 
               .b_out ( mat_b[i][j])
 ); 
    
          
 
      end
    end
endgenerate
//-------------------- the last row of PEs -----------------------
generate 
  for (k=0;
      k<max_dim-1;
      k=k+1
  )
  begin // rows
      
            
                pe_one U_1( 
                .rst   (rst), 
                .clk   (clk), 
                .a_in  (k == 0 ? (max_dim == 1? a1 : (max_dim == 2 ? a2 : (max_dim == 3 ? a3 : a4))) : mat_a[max_dim-1][k-1]), 
                .b_in  (mat_b[k][max_dim-2]), 
               .c_out (c[((max_dim-1)*max_dim)+k]), 
               .a_out ( mat_a[max_dim-1][k] )
               
 ); 
 end 
 endgenerate 
//---------------- the last col of PEs without the last PE ------------------
generate
 for (l=0;
      l<max_dim-1;
      l=l+1
  )
  begin // rows
      
            
                pe_one U_2( 
                .rst   (rst), 
                .clk   (clk), 
                .a_in  (mat_a[max_dim-2][l]), 
                .b_in  (l == 0 ? (max_dim == 1? b1 : (max_dim == 2 ? b2 : (max_dim == 3 ? b3 : b4))) : mat_b[max_dim-1][l-1]), 
                .c_out (c[(l*max_dim)+max_dim-1]), 
                .b_out ( mat_b[max_dim-1][l])
               
 ); 
    end
endgenerate
//--------------- the last PE because there is no a_out and b_out//unused -----
  pe_one U_3( 
                .rst   (rst), 
                .clk   (clk), 
                .a_in  (mat_a[max_dim-1][max_dim-2]), 
                .b_in  (mat_b[max_dim-1][max_dim-2]), 
                .c_out (c[max_dim*max_dim-1])
                );    
      
endmodule
    
          
 
 
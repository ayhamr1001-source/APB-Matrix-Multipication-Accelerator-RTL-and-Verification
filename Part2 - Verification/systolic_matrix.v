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
 #(             parameter SPN=1, //The number of addressable targets in SP
                 parameter ADDR_WIDTH=32,//APB address space bit-width
                 parameter BUS_WIDTH=32, //APB Bus data bit-width
                 parameter data_width = 8, //Bit-Width of a single element
                 parameter MAX_DIM=4 //maximal dimension
                 )
               (input   wire    [BUS_WIDTH-1:0]  a, //regester for elements in mat A
                 input   wire    [BUS_WIDTH-1:0]  b, //regester for elements in mat B
                 input   wire                    clk, //clock 
                 input   wire                    rst, //reset
                 input   wire                       start_bit,
                 input   wire                       mode_bit,
                  input  wire [MAX_DIM*MAX_DIM*BUS_WIDTH-1:0]  c_sp   ,
                 output reg [MAX_DIM*MAX_DIM*BUS_WIDTH-1:0]  c1   ,
                  output reg [MAX_DIM*MAX_DIM-1:0]  flag1                                                       );
genvar i, j,l,k;
integer m,h;
reg [4-1:0] count;
//wire  [data_width-1:0] b_out,a_out;
wire [data_width-1:0]mat_a [MAX_DIM-1:0][MAX_DIM-1:0];
wire [BUS_WIDTH-1:0]  matc [MAX_DIM-1:0][MAX_DIM-1:0];
wire[data_width-1:0]mat_b [MAX_DIM-1:0][MAX_DIM-1:0];
wire flag  [MAX_DIM-1:0][MAX_DIM-1:0];


///---------------------------------process for matrix c -output<= c1=a*b 
always @(posedge clk) begin:proc1
     if(!rst ) 
     begin 
       count<=0; 
       c1<=0;
       flag1<=0;
   end
 
     else
     begin
    if(start_bit && count<3*MAX_DIM) 
      begin 
        count<=count+1; //count for PEs
    for (m = 0; 
    m <MAX_DIM;
     m = m + 1)
     begin 
     for (h=0;
          h<MAX_DIM;
           h=h+1 ) begin
      
       c1[((MAX_DIM*BUS_WIDTH*(MAX_DIM-m)-(h*BUS_WIDTH))-1)-:BUS_WIDTH]<=matc[m][h];
       flag1[m*MAX_DIM+h]<=flag[m][h];
     end
    end 
   end
 
 else 
 count<=0;
 end

end
///-------------------------block of PES 

generate
    for (i = 0; 
    i < MAX_DIM;
     i = i + 1) 
    
     begin// cols
        for (j = 0; 
        j < MAX_DIM; 
        j = j + 1)
         begin // row        
                pe_one U_0(  //PE
                .rst   (rst), 
                .clk   (clk), 
                 .start_bit (start_bit),
                .a_in  (i == 0 ? a[((j+1)*data_width-1)-:data_width] : mat_a[i-1][j]), 
                .b_in  (j == 0 ? b[((i+1)*data_width-1)-:data_width] : mat_b[i][j-1]), 
                .c_in (mode_bit==1 ? c_sp[(((MAX_DIM*BUS_WIDTH*(MAX_DIM-j))-(BUS_WIDTH*i))-1)-:BUS_WIDTH]:0),
               .c_out (matc[j][i]), 
               .a_out ( mat_a[i][j] ), 
               .b_out ( mat_b[i][j]),
               .flag (flag[i][j])
 );     
 
      end
    end
endgenerate
   
                
      

endmodule

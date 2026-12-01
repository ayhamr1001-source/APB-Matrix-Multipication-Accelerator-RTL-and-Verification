///
// Verilog Module mat_multy_lib.inputorder
//
// Created:
//          by - ahmadigb.UNKNOWN (SHOHAM)
//          at - 20:02:40 01/29/2024
//
// using Mentor Graphics HDL Designer(TM) 2019.2 (Build 5)
//


//top-level matmul.v stores each row of matrices A and B in a 32-bit register. But each matrix element is only 8 bits.
//The purpose of inputorder.v is to select 8-bit pieces of the 32-bit inputs over successive 
//clock cycles and send them to the matrix computation module.



`resetall
`timescale 1ns/10ps
module inputorder(
    input wire clk,
    input wire rst,
    input wire start_bit,
    input wire [31:0] arow1,
    input wire [31:0] arow2,
    input wire [31:0] arow3,
    input wire [31:0] arow4,
    input wire [31:0] brow1,
    input wire [31:0] brow2,
    input wire [31:0] brow3,
    input wire [31:0] brow4,
    output reg [7:0]  oarow1,
    output reg [7:0]  oarow2,
    output reg [7:0]  oarow3,
    output reg [7:0]  oarow4,
    output reg [7:0]  obrow1,
    output reg [7:0]  obrow2,
    output reg [7:0]  obrow3,
    output reg [7:0]  obrow4
) ;
  reg [2:0] counter;  // Counter to select 8 bits at a time
  //reg [7:0] zero = 8'b0;
  always @(posedge clk) 
  begin :proc1
    if (!rst) 
    begin
      counter <= 3'b000;  // Reset counter on reset signal
    end 
    else 
    begin
      if(start_bit)
      begin 
      // Increment counter on each positive clock edge
      counter <= counter + 1;
    end
    end
  end

  always @(posedge clk)
   begin :proc2    
    // Use a case statement to select the appropriate set of 8 bits
    case (counter)
      3'b000: begin
              oarow1 <= arow1[7:0];      // Use bits [7:0]
              oarow2 <= 8'b0;
              oarow3 <= 8'b0;
              oarow4 <= 8'b0;
              obrow1 <= brow1[7:0];
              obrow2 <= 8'b0;
              obrow3 <= 8'b0;
              obrow4 <= 8'b0;
              end
      3'b001: begin
              oarow1 <= arow1[15:8];    // Use bits [15:8]
              oarow2 <= arow2[7:0];      
              oarow3 <= 8'b0;      
              oarow4 <= 8'b0;      
              obrow1 <= brow1[15:8];
              obrow2 <= brow2[7:0];      
              obrow3 <= 8'b0;      
              obrow4 <= 8'b0; 
              end     

      3'b010:  begin
               oarow1 <= arow1[23:16];    // Use bits [23:16] 
               oarow2 <= arow2[15:8];                        
               oarow3 <= arow3[7:0];                              
               oarow4 <= 8'b0;                              
               obrow1 <= brow1[23:16];                       
               obrow2 <= brow2[15:8];                        
               obrow3 <= brow3[7:0];                              
               obrow4 <= 8'b0;  
               end                            
                                              

      3'b011: begin
              oarow1 <= arow1[31:24];   
              oarow2 <= arow2[23:16];                        
              oarow3 <= arow3[15:8];                         
              oarow4 <= arow4[7:0];                               
              obrow1 <= brow1[31:24];                       
              obrow2 <= brow2[23:16];                        
              obrow3 <= brow3[15:8];                         
              obrow4 <= brow4[7:0]; 
              end
              
      3'b100: begin
              oarow1 <= 8'b0;    
              oarow2 <= arow2[31:24];                        
              oarow3 <= arow3[23:16];                         
              oarow4 <= arow4[15:8];                               
              obrow1 <= 8'b0;                       
              obrow2 <= brow2[31:24];                        
              obrow3 <= brow3[23:16];                         
              obrow4 <= brow4[15:8];
              end  
              
      3'b101: begin
              oarow1 <= 8'b0;    
              oarow2 <= 8'b0;                        
              oarow3 <= arow3[31:24];                         
              oarow4 <= arow4[23:16];                               
              obrow1 <= 8'b0;                       
              obrow2 <= 8'b0;                        
              obrow3 <= brow3[31:24];                         
              obrow4 <= brow4[23:16]; 
              end
                                                                
      3'b110: begin
              oarow1 <= 8'b0;    
              oarow2 <= 8'b0;                        
              oarow3 <= 8'b0;                         
              oarow4 <= arow4[31:24];                               
              obrow1 <= 8'b0;                       
              obrow2 <= 8'b0;                        
              obrow3 <= 8'b0;                         
              obrow4 <= brow4[31:24]; 
              end                                                  

     
      default:begin
              oarow1 <= 8'b0;    
              oarow2 <= 8'b0;                        
              oarow3 <= 8'b0;                         
              oarow4 <= 8'b0;                               
              obrow1 <= 8'b0;                       
              obrow2 <= 8'b0;                        
              obrow3 <= 8'b0;                         
              obrow4 <= 8'b0;  
              end             
    endcase
  end

endmodule

  


// ### Please start your Verilog code here ###

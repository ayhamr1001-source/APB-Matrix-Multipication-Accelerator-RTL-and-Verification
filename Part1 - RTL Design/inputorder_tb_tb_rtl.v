/// /Verilog Module mat_multy_lib.order_tb
//
// Created:
//          by - ahmadigb.UNKNOWN (SHOHAM)
//          at - 22:07:39 01/29/2024
//
// using Mentor Graphics HDL Designer(TM) 2019.2 (Build 5)
//

`resetall
`timescale 1ns/10ps
module inputorder_tb ;
  reg clk;
  reg rst;
  reg [31:0] arow1, arow2, arow3, arow4;
  reg [31:0] brow1, brow2, brow3, brow4;
  wire [7:0] oarow1, oarow2, oarow3, oarow4;
  wire [7:0] obrow1, obrow2, obrow3, obrow4;
  reg start_bit;

  // Instantiate the module under test
  inputorder uut (
    .clk(clk),
    .rst(rst),
    .start_bit(start_bit),
    .arow1(arow1), .arow2(arow2), .arow3(arow3), .arow4(arow4),
    .brow1(brow1), .brow2(brow2), .brow3(brow3), .brow4(brow4),
    .oarow1(oarow1), .oarow2(oarow2), .oarow3(oarow3), .oarow4(oarow4),
    .obrow1(obrow1), .obrow2(obrow2), .obrow3(obrow3), .obrow4(obrow4)
  );

  // Clock generation
  initial begin
     clk = 0;
    forever #5 clk = ~clk;
  end

  // Initial stimulus
  initial begin
      rst=0 ;
    arow1 = 32'b0;
    arow2 = 32'b0;
    arow3 = 32'b0;
    arow4 = 32'b0;
    brow1 = 32'b0;
    brow2 = 32'b0;
    brow3 = 32'b0;
    brow4 = 32'b0;
    start_bit=1;

    // Apply reset for some time
   

    // Apply stimulus
    // ... add your test vectors here

    // Add simulation time as needed

    // Example: Test case 1
    #10 rst = 1;
        
        arow1 = 32'b11001100110011001100110011001100; // Set arow1 to a specific value
        arow2 = 32'b10101010101010101010101010101010; // Set arow2 to a specific value
        arow3 = 32'b00001111000011110000111100001111; // Set arow1 to another value
        arow4 = 32'b11110000111100001111000011110000; // Set arow2 to another value
        
        brow1 = 32'b11001100110011111111111111111111; // Set arow1 to a specific value
        brow2 = 32'b11111111111110101010101010101010; // Set arow2 to a specific value
        brow3 = 32'b00001111111111111111111100001111; // Set arow1 to another value
        brow4 = 32'b11110000111111111111000011110000; // Set arow2 to another value
      #80 start_bit=0;  
    
   end

 
endmodule



// ### Please start your Verilog code here ###



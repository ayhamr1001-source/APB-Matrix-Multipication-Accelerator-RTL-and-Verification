//
// Verilog Module My_NEWProject_lib.APB_Slave
//
// Created:
//          by - ayhamln.UNKNOWN (TOMER)
//          at - 08:09:55 01/25/2024
//
// using Mentor Graphics HDL Designer(TM) 2019.2 (Build 5)
//

`resetall
`timescale 1ns/10ps

module apb_slave 
          #( parameter ADDR_WIDTH=32,
                parameter BUS_WIDTH=32) (
                     input wire PCLK,   //clock
                     

                     input wire PRESETn,//reset 
                     input wire   PSEL, //slave is set
                     input wire  PENABLE, // enable from bus 
                     input wire  PWRITE, //write from bus
                     input [4:0]PADDR, //ADDRESS
                     output reg PREADY, //slave is read 
                     output reg Pslverr, //error 
                     input wire  start_bit,  //design is active 
                     input wire mode_bit, 
                     output reg w_ena,//write stete 
                     output reg read ,//read state 
                     output reg busy); //busy 



always @(posedge PCLK) //clock
 begin :proc
         if (!PRESETn)
        begin 
           PREADY <= 0;
           busy<=0;
           Pslverr<=0;
           w_ena<=0;
           read<=0;
         end
       else
         if(!PSEL || !PENABLE ) 
	           begin
	            PREADY <= 0; 
	             busy<=0;
              Pslverr<=0;
               w_ena<=0;
               read<=0;  
	           end
      else if(PSEL && PENABLE) // psel is 1 and enable 
	     begin  
	          if (PADDR[4:0]==0||PADDR[4:0]==4||PADDR[4:0]==8||PADDR[4:0]==12||(PADDR[4:0]==16 && mode_bit))   //check address
	           begin
	             if (!PWRITE) //read state
	                 begin
	                 PREADY<= 1;
	                  read<=1;
	                  Pslverr<=0;
	                  busy<=0;
	                 end 
	               else if(!start_bit && (PADDR[4:0]==0||PADDR[4:0]==4||PADDR[4:0]==8)) //write state 
	                   begin
	                    w_ena<=1; //write state 
	                      PREADY <= 1; // slave is ready 
	                       Pslverr<=0;
	                       busy<=0;
	                    
	                     end 
	                    else  //or design is active or address RO/illegal ADDRESS 
	                    
	                    begin
	                      PREADY <= 0;
	                      Pslverr <=1; //error 
	                      busy<=1;
	                      read<=0;
	                      w_ena<=0;
	                      end 
	                end 
	                else //illegal ADDRESS 
	                begin
	                PREADY <= 0;
	                 Pslverr <=1;
	                 busy<=1;
	                  read<=0;
	                  w_ena<=0; 
	                  end 
	         
	        end          
	               
end

endmodule

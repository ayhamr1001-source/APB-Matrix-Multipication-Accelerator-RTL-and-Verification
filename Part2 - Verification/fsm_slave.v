// using Mentor Graphics HDL Designer(TM) 2019.2 (Build 5)

`resetall
`timescale 1ns/10ps

module fsm_slave  
                #(parameter SPN=4, //The number of addressable targets in SP
                parameter ADDR_WIDTH=32,//APB address space bit-width
                 parameter BUS_WIDTH=32, //APB Bus data bit-width
                 parameter data_width = 8, //Bit-Width of a single element
                 parameter MAX_DIM=4 //maximal dimension
                 )
                   (  input wire PCLK,   //clock
                     

                     input wire PRESETn,//reset 
                     input wire   PSEL, //slave is set
                     input wire  PENABLE, // enable from bus 
                     input wire  PWRITE, //write from bus
                     input [4:0]PADDR, //ADDRESS
                     output reg PREADY, //slave is read 
                     output reg Pslverr, //error 
                     input wire  start_bit,  //design is active 
                     input wire mode_bit, 
                     output [2-1:0] state,
                     output reg busy); //busy
                     
reg [2-1:0]  current_state,next_state; 
reg flag,flag1; 
reg PREADY1,busy1,Pslverr1;
parameter [2-1:0] IDLE = 2'b00,    // pragma enum_current_state
   SETUP = 2'b01,
   W_STATE = 2'b10,
   R_STATE = 2'b11;
//---------------------
assign state=next_state;           
                                

always @(posedge PCLK ) //clock
 begin :proc1
        if (!PRESETn)
        begin 
           PREADY <= 0;
           busy<=0;
           flag1<=0;
           Pslverr<=0;
          current_state<=2'b00;
         end
      else 
      begin
      current_state<=next_state ;
      PREADY <=PREADY1;
      busy<=busy1;
      flag1<=flag;
      Pslverr<=Pslverr1;
     end
   end 
always @(*) //clock
 begin :proc2   
      next_state=current_state;
      PREADY1=0;
      Pslverr1=0;
      busy1=0;
      flag=0;
       case(current_state)   
       IDLE: begin   //IDLE
			       	if (PSEL) 
			       	 next_state = 2'b01;//SETUP;					//when PSEL is asserted the bus is in SETUP
			       	else     
			       	 next_state = 2'b00;//IDLE;
				end
      SETUP :begin
	        if (PENABLE && PWRITE)
		     begin
                   if (flag1)begin
                       flag=0;
                    if (start_bit)
                     begin
                        PREADY1 = 1;
                        Pslverr1 = 1;
                        busy1 = 1;
                        next_state = 2'b00; // IDLE
                    end 
                    else if (PADDR[4:0] == 0 || PADDR[4:0] == 4 || PADDR[4:0] == 8) 
                    begin
                        PREADY1= 1;
                        next_state = 2'b10; // WRITE STATE
                    end 
                    else 
                    begin
                        PREADY1 = 1;
                        Pslverr1 = 1;
                        next_state = 2'b00; // IDLE
                    end
                  end 
                   else 
                    begin 
                    flag=1;
                    end
                end 
                else 
                  begin
                if (PENABLE && !PWRITE) 
                begin
                    if(flag1)begin //state wait
                       flag=0;
                    if (PADDR[4:0] == 0 || PADDR[4:0] == 4 || PADDR[4:0] == 8 || PADDR[4:0] == 12 || PADDR[4:0] == 16 ) 
                    begin
                        PREADY1 = 1;
                        next_state = 2'b11; // READ STATE
                    end 
                    else
                     begin
                        PREADY1 = 1;
                        Pslverr1 = 1;
                        next_state = 2'b00; // IDLE 
                    end
                    end 
                      else 
                        begin
                        flag=1;
                        end
                end 
                 else
                begin
                  
                    next_state = 2'b01;
                end
              end
             end
      W_STATE: begin
						if (PSEL) 
						    next_state = 2'b01;		    //ACCESS state is exactly one cycle and then we return to IDLE/ SETUP according to transfer request (unseen to slave)
						else	   
						next_state = 2'b00;						
						end
      R_STATE: begin
						if (PSEL) 
						      next_state = 2'b01;		    //ACCESS state is exactly one cycle and then we return to IDLE/ SETUP according to transfer request (unseen to slave)
						else	   
						next_state = 2'b00;						
						end
       default: 
		next_state = 2'b00;								//to avoid latches, default of next APB_current_state is IDLE
		endcase	
				 

end

endmodule

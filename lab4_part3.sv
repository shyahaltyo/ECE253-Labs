// Implementing a Morse code encoder

module part3
#(parameter CLOCK_FREQUENCY=500)(
    input logic ClockIn, Reset, Start,
    input logic [2:0] Letter,
    output logic DotDashOut, NewBitOut
);


    // making 0.5 seconds cycles for the counter to count down from 
    localparam int half_seconds = (CLOCK_FREQUENCY / 2);
    localparam int rate = $clog2(half_seconds);

    // counting for clock, transmitting to see if it is counting  
    logic [rate-1:0] count; 
    logic [rate-1:0] limit = half_seconds - 1; 
    logic transmitting; 

    // get morse code for letter 
    logic [11:0] pattern; 

    always_comb begin 
        case (Letter)
            3'b000: pattern = 12'b101110000000; 
            3'b001: pattern = 12'b111010101000; 
            3'b010: pattern = 12'b101110100000; 
            3'b011: pattern = 12'b101010000000; 
            3'b100: pattern = 12'b111000000000; 
            3'b101: pattern = 12'b101011100000; 
            3'b110: pattern = 12'b101010111000; 
            3'b111: pattern = 12'b101110111000; 
            default: pattern = 12'b000000000000;
        endcase
    end 

    // rate divider 
    always_ff @ (posedge ClockIn) begin 
        // reset everything to 0 
        if (Reset)
            begin 
                count <= limit;
            end
        // pressed start button, start counting 
        else if (!transmitting && Start) 
            begin 
                count <= limit; 
            end 
        // finished counting to 0.5 seconds 
        else if (count == 0)
            begin 
                count <= limit; 
            end 
        // nothing, just count down 
        else 
            begin 
                count <= count - 1;
            end 
    end 

    // transmit information 
    logic [11:0] cur_pattern; 
    logic [3:0] cur_counter; 

    always_ff @ (posedge ClockIn) begin 
        // reset everything 
        if (Reset) 
            begin 
                cur_pattern <= 12'b000000000000; 
                cur_counter <= 4'b0000; 
                NewBitOut <= 1'b0; 
                DotDashOut <= 1'b0; 
                transmitting <= 0;
            end 
        // set NewBitOut to 0 to pulse with next letter 
        else 
            begin 
                NewBitOut <= 1'b0; 
                // got signal to begin, fetch the letter 
                if (transmitting == 0 && Start)
                    begin  
                        cur_pattern <= pattern; 
                        cur_counter <= 4'b0000; 
                        DotDashOut <= 1'b0;
                        transmitting <= 1;
                    end 
                // already transmitting, continue   
                else if (transmitting == 1 && count == 0)
                    begin 
                        // not done the pattern (aka not 12 bits done)
                        if (cur_counter != 4'b1100)
                        begin 
                            DotDashOut <= cur_pattern[11]; 
                            cur_pattern <= {cur_pattern[10:0], 1'b0};
                            cur_counter <= cur_counter + 1; 
                            NewBitOut <= 1'b1;
                        end 
                        // done pattern, stop transmitting 
                        else 
                            begin
                                transmitting <= 1'b0; 
                                DotDashOut <= 1'b0; 
                            end 
                    end 
            end 
    end 

endmodule            
                        

                                

                







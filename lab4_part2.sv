// Designing a counter that continuously outputs the hexadecimal values 0 through F

module Rate_Divider
#(parameter CLOCK_FREQUENCY=500) (
    input logic ClockIn,
    input logic Reset,
    input logic [1:0] Speed,
    output logic Enable
);

    // to count for clock i guess
    logic [31:0] count; 
    logic [31:0] limit;

    always_comb begin 
        case (Speed)
            2'b00: limit = 0; 
            2'b01: limit = CLOCK_FREQUENCY - 1; 
            2'b10: limit = (2 * CLOCK_FREQUENCY) - 1; 
            2'b11: limit = (4 * CLOCK_FREQUENCY) - 1; 
            default: limit = 0; 
        endcase 
    end 

    always_ff @ (posedge ClockIn)
    begin 
        if (Reset)
            begin 
                Enable <= 1;
                count <= 0; 
            end 
        else if (count == 0)
            begin
                Enable <= 1;
                count <= limit; // pulse then go back to beginning 
            end 
        else 
            begin
                count <= count - 1; // keep counting 
                Enable <= 0; 
            end
    end 
endmodule 

module Display_Counter (
    input logic Clock, // why is this Clock????
    input logic Reset,
    input logic EnableDC,
    output logic [3:0] CounterValue
);

    always_ff @ (posedge Clock)
    begin 
        if (Reset)
            CounterValue <= 4'b0000;
        else if (EnableDC)
            CounterValue <= CounterValue + 1'b1;
    end 
endmodule 

module part2
#(parameter CLOCK_FREQUENCY = 500)(
    input logic ClockIn,
    input logic Reset,
    input logic [1:0] Speed,
    output logic [3:0] CounterValue
);

    logic Enable; 

    // instantiate 

    Rate_Divider #(.CLOCK_FREQUENCY(CLOCK_FREQUENCY)) u_rd (
        .ClockIn(ClockIn),
        .Reset(Reset),
        .Speed(Speed),
        .Enable(Enable)
    );

    Display_Counter u_dc (
        .Clock(ClockIn),
        .Reset(Reset),
        .EnableDC(Enable),
        .CounterValue(CounterValue)
    );
endmodule 


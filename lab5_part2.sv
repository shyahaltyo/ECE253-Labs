// Implementing a sequential ALU to build a processor

`timescale 1ns /1 ns
/************************** Control path **************************************************/
module control_path(
    input logic clk,
    input logic reset, 
    input logic run, 
    input logic [15:0] INSTRin,
    output logic R0in, R1in, Ain, Rin, IRin, 
    output logic [1:0] select, ALUOP,
    output logic done
); 

/* OPCODE format: II M X DDDDDDDDDDDD, where 
    *     II = instruction, M = Immediate, X = rX; X = (rX==0) ? r0:r1
    *     If M = 0, DDDDDDDDDDDD = 00000000000Y = rY; Y = (rY==0) r0:r1
    *     If M = 1, DDDDDDDDDDDD = #D is the immediate operand 
    *
    *  II M  Instruction   Description
    *  -- -  -----------   -----------
    *  00 0: mv    rX,rY    rX <- rY
    *  00 1: mv    rX,#D    rX <- D (sign extended)
    *  01 0: add   rX,rY    rX <- rX + rY
    *  01 1: add   rX,#D    rX <- rX + D
    *  10 0: sub   rX,rY    rX <- rX - rY
    *  10 1: sub   rX,#D    rX <- rX - D
    *  11 0: mult  rX,rY    rX <- rX * rY
    *  11 1: mult  rX,#D    rX <- rX * D 
*/

parameter mv = 2'b00, add = 2'b01, sub = 2'b10, mult = 2'b11;

logic [1:0] II;
logic M, rX, rY;

assign II = INSTRin[15:14];
assign M =  INSTRin[13];
assign rX = INSTRin[12];
assign rY = INSTRin[0];

// control FSM states
typedef enum logic[1:0]
{
    C0 = 'd0,
    C1 = 'd1, 
    C2 = 'd2, 
    C3 = 'd3
} statetype;

statetype current_state, next_state;


// control FSM state table
always_comb begin
    case(current_state)
	C0: next_state = run? C1:C0;
        C1: next_state = done? C0:C2;
        C2: next_state = C3;
        C3: next_state = C0;
    endcase
end

// output logic i.e: datapath control signals
always_comb begin
    // by default, make all our signals 0
    R0in = 1'b0; R1in = 1'b0;
    Ain = 1'b0; Rin = 1'b0; IRin = 1'b0;
    select = 2'bxx; 
    ALUOP = 2'bxx;
    done = 1'b0;

    case(current_state)
        C0: begin // Set Rin to 1 
            IRin = 1'b1; 
        end 
        C1: begin // either move or set Ain 
            if (II == 2'b00) begin // mv 
                case ({M, rY})
                    2'b10, 2'b11: select = 2'b11; // if M = 1 immediate 
                    2'b00: select = 2'b01; // else if rY = 0 -> r0 
                    2'b01: select = 2'b10; // rY = 1 -> r1 
                    default: select = 2'bxx; 
                endcase
                case (rX)
                    1'b0: R0in = 1; // rX = 0 -> r0 
                    1'b1: R1in = 1; // rX = 1 -> r1
                    default: select = 2'bxx; 
                endcase 
                done = 1'b1;
            end else begin // other 
                case (rX)
                    1'b0: select = 2'b01; // rX = 0 -> r0 
                    1'b1: select = 2'b10; // rX = 1 -> r1
                    default: select = 2'bxx; 
                endcase  
                Ain = 1'b1; 
            end 
        end 
        C2: begin // set alu 
            if (II != 2'b00) begin  
                case ({M, rY})
                    2'b10, 2'b11: select = 2'b11; // if M = 1 immediate 
                    2'b00: select = 2'b01; // else if rY = 0 -> r0 
                    2'b01: select = 2'b10; // rY = 1 -> r1 
                    default: select = 2'bxx; 
                endcase
                ALUOP = II - 2'b01; 
                Rin = 1'b1; 
            end 
        end 
        C3: begin // put to R0 or R1 
            if (II != 2'b00) begin 
                select = 2'b00; 
                R0in = ~rX; 
                R1in = rX; 
                done = 1'b1;
            end 
        end 
    endcase 
end


// control FSM FlipFlop
always_ff @(posedge clk) begin
    if(reset)
        current_state <= C0;
    else
       current_state <= next_state;
end

endmodule




/************************** Datapath **************************************************/
module datapath(
    input logic clk, 
    input logic reset,
    input logic [15:0] INSTRin,
    input logic IRin, R0in, R1in, Ain, Rin,
    input logic [1:0] select, ALUOP,
    output logic [15:0] r0, r1, a, r // for testing purposes these are outputs
);

logic [15:0] ir_out;
logic [15:0] mux_out;
logic [15:0] alu_out; 

// IR 
always_ff @ (posedge clk) begin 
    if (reset) 
        ir_out <= 16'b0; 
    else if (IRin)
        ir_out <= INSTRin; 
end 

// MUX 
always_comb begin 
    case (select)
        2'b00: mux_out = r; 
        2'b01: mux_out = r0; 
        2'b10: mux_out = r1; 
        2'b11: mux_out = {{4{ir_out[11]}}, ir_out[11:0]}; 
        default: mux_out = 16'b0; 
    endcase 
end 

// A 
always_ff @ (posedge clk) begin 
    if (reset)
        a <= 16'b0; 
    else if (Ain)
        a <= mux_out; 
end 

// ALU 
always_comb begin 
    case (ALUOP)
        2'b00: alu_out = a + mux_out; 
        2'b01: alu_out = a - mux_out; 
        2'b10: alu_out = a * mux_out; 
        default: alu_out = 16'b0;
    endcase 
end 

// R 
always_ff @ (posedge clk) begin 
    if (reset) 
        r <= 16'b0; 
    else if (Rin)
        r <= alu_out;
end 

// R0 
always_ff @ (posedge clk) begin 
    if (reset) 
        r0 <= 16'b0; 
    else if (R0in)
        r0 <= mux_out;
end  

// R1 
always_ff @ (posedge clk) begin 
    if (reset) 
        r1 <= 16'b0; 
    else if (R1in)
        r1 <= mux_out;
end 

endmodule



/************************** processor  **************************************************/
module part2(
    input logic [15:0] INSTRin,
    input logic reset, 
    input logic clk,
    input logic run,
    output logic done,
    output logic[15:0] r0_out,r1_out, a_out, r_out
);

// intermediate logic 
logic r0in, r1in, ain, rin, irin;
logic[1:0] select, aluop;

control_path control(
   .clk(clk),
   .reset(reset), 
   .run(run), 
   .INSTRin(INSTRin),
   .R0in(r0in), 
   .R1in(r1in), 
   .Ain(ain), 
   .Rin(rin), 
   .IRin(irin), 
   .select(select), 
   .ALUOP(aluop),
   .done(done)
);

datapath data(
    .clk(clk), 
    .reset(reset),
    .INSTRin(INSTRin),
    .IRin(irin), 
    .R0in(r0in),
    .R1in(r1in), 
    .Ain(ain),
    .Rin(rin),
    .select(select), 
    .ALUOP(aluop),
    .r0(r0_out), 
    .r1(r1_out),
    .a(a_out),
    .r(r_out)
);

endmodule

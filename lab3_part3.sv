// Extending the ALU to include sequential elements using registers to store values
// A register consists of D flip-flops and is used to store intermediate results

`timescale 1 ns / 1 ns // `timescale time_unit / time_precision 

module part3 (input logic Clock, Reset_b, input logic [3:0] Data, input logic [2:0] Function,
                output logic [7:0] ALU_reg_out); 

    logic [7:0] ALUout;

    // why is function 3 bit wthelly 
    always_comb begin 
        case (Function)
            3'b000: ALUout = {4'b0, Data} + {4'b0, ALU_reg_out[3:0]}; 
            3'b001: ALUout = Data * ALU_reg_out[3:0]; 
            3'b010: ALUout = {4'b0, ALU_reg_out[3:0]} << Data; 
            3'b011: ALUout = ALU_reg_out;
            default: ALUout = 8'b00000000; 
        endcase 
    end 

    always_ff @ (posedge Clock)
    begin 
        if (Reset_b) ALU_reg_out <= 8'b0; 
        else ALU_reg_out <= ALUout; 
    end 

endmodule 
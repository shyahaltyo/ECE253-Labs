// Implementing a basic Arithmetic Logic Unit (ALU)

`timescale 1 ns / 1 ns // `timescale time_unit / time_precision 

module FA (input logic a, b, c_in,
                output logic s, c_out);

    assign s = a ^ b ^ c_in; 
    assign c_out = (a & b) | (b & c_in) | (a & c_in);

endmodule 

module part1 (input logic [3:0] a, b, input logic c_in,
                output logic [3:0] s, c_out);

    logic c1, c2, c3, cout; 
    
    FA fa0 (.a(a[0]), .b(b[0]), .c_in(c_in), .s(s[0]), .c_out(c1)); 
    FA fa1 (.a(a[1]), .b(b[1]), .c_in(c1), .s(s[1]), .c_out(c2)); 
    FA fa3 (.a(a[2]), .b(b[2]), .c_in(c2), .s(s[2]), .c_out(c3)); 
    FA fa4 (.a(a[3]), .b(b[3]), .c_in(c3), .s(s[3]), .c_out(cout)); 

    assign c_out = {cout, c3, c2, c1};
endmodule 

module part2 (input logic [3:0] A, B, input logic [1:0] Function, 
                output logic [7:0] ALUout); 

    logic [3:0] s; 
    logic [3:0] c_out; 

    // instantiate ripple carry adder 
    part1 rca (.a(A), .b(B), .c_in(1'b0), .s(s), .c_out(c_out));

    // the cases 
    always_comb begin 
        case (Function)
            2'b00: ALUout = {4'b0000, s}; 
            2'b01: ALUout = (|{A, B}); 
            2'b10: ALUout = (&{A, B}); 
            2'b11: ALUout = {A, B};
            default: ALUout = 8'b00000000;
        endcase 
    end
endmodule 

   
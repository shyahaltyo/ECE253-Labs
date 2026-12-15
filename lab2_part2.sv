// In this part, you will write System Verilog to implement modules with the functionality of
// three 7400-series chips, then implement a 2-to-1 multiplexer.

`timescale 1 ns / 1 ns // `timescale time_unit / time_precision

module v7404 (input logic pin1, pin3, pin5, pin9, pin11, pin13,
                output logic pin2, pin4, pin6, pin8, pin10, pin12); 
    
    assign pin2 = (~pin1); 
    assign pin4 = (~pin3);
    assign pin6 = (~pin5); 
    assign pin8 = (~pin9); 
    assign pin10 = (~pin11); 
    assign pin12 = (~pin13); 

endmodule 

module v7408 (input logic pin1, pin2, pin4, pin5, pin9, pin10, pin12, pin13, 
                output logic pin3, pin6, pin8, pin11); 
    
    assign pin3 = (pin1 & pin2);
    assign pin6 = (pin4 & pin5); 
    assign pin8 = (pin9 & pin10); 
    assign pin11 = (pin12 & pin13); 

endmodule 

module v7432 (input logic pin1, pin2, pin4, pin5, pin9, pin10, pin12, pin13, 
                output logic pin3, pin6, pin8, pin11);

    assign pin3 = (pin1 | pin2); 
    assign pin6 = (pin4 | pin5); 
    assign pin8 = (pin9 | pin10); 
    assign pin11 = (pin12 | pin13); 

endmodule 

module mux2to1 (input logic x, y, s, 
                    output logic m);  
    
    logic s_not; 
    logic s_not_and_x; 
    logic s_and_y; 

    v7404 u0 (.pin1(s), .pin2(s_not)); 
    v7408 u1 (.pin1(s_not), .pin2(x), .pin3(s_not_and_x), .pin4(s), .pin5(y), .pin6(s_and_y));
    v7432 u2 (.pin1(s_not_and_x), .pin2(s_and_y), .pin3(m)); 

endmodule

module mux2to1 (input logic x, y, s, 
                    output logic m);  
    
    logic s_not; 
    logic s_not_and_x; 
    logic s_and_y; 

    v7404 u0 (.pin1(s), .pin2(s_not)); 
    v7408 u1 (.pin1(s_not), .pin2(x), .pin3(s_not_and_x), .pin4(s), .pin5(y), .pin6(s_and_y));
    v7432 u2 (.pin1(s_not_and_x), .pin2(s_and_y), .pin3(m)); 

endmodule
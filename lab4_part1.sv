// 4-bit rotating register with parallel load

module sub_circuit (
    input  logic clock,
    input  logic reset,
    input  logic loadn,
    input  logic RotateRight,
    input  logic D,
    input  logic right,
    input  logic left,  
    output logic Q
); 
    // why is there no loadleft what 

    logic mux_rotate_right; // 1 = rotate right, 0 = rotate left 
    logic mux_parallel_loadn; // data 

    assign mux_rotate_right = (RotateRight & left) | (~RotateRight & right);
    assign mux_parallel_loadn = (loadn & mux_rotate_right) | (~loadn & D); 

    always_ff @ (posedge clock) 
    begin 
        if (reset) 
            Q <= 1'b0; 
        else 
            Q <= mux_parallel_loadn;
    end 
endmodule 

module part1 (
    input  logic clock,
    input  logic reset,
    input  logic ParallelLoadn,
    input  logic RotateRight,
    input  logic ASRight,
    input  logic [3:0] Data_IN,
    output logic [3:0] Q
); 

    // to store whatever new thing is 
    logic [3:0] left_in;
    logic [3:0] right_in;

    // for 3 it either copies or wraps around depending on ASRight 
    assign left_in[3] = (ASRight & Q[3]) | (~ASRight & Q[0]);
    assign left_in[2] = Q[3];
    assign left_in[1] = Q[2];
    assign left_in[0] = Q[1];

    assign right_in[3] = Q[2]; 
    assign right_in[2] = Q[1];
    assign right_in[1] = Q[0];
    assign right_in[0] = Q[3];

    // instantiate 
    sub_circuit u0 (
        .clock(clock), 
        .reset(reset), 
        .loadn(ParallelLoadn),
        .RotateRight(RotateRight),
        .D(Data_IN[0]), 
        .right(right_in[0]),
        .left(left_in[0]),
        .Q(Q[0])
    ); 

    sub_circuit u1 (
        .clock(clock), 
        .reset(reset), 
        .loadn(ParallelLoadn),
        .RotateRight(RotateRight),
        .D(Data_IN[1]), 
        .right(right_in[1]),
        .left(left_in[1]),
        .Q(Q[1])
    ); 

    sub_circuit u2 (
        .clock(clock), 
        .reset(reset), 
        .loadn(ParallelLoadn),
        .RotateRight(RotateRight),
        .D(Data_IN[2]), 
        .right(right_in[2]),
        .left(left_in[2]),
        .Q(Q[2])
    ); 

    sub_circuit u3 (
        .clock(clock), 
        .reset(reset), 
        .loadn(ParallelLoadn),
        .RotateRight(RotateRight),
        .D(Data_IN[3]), 
        .right(right_in[3]),
        .left(left_in[3]),
        .Q(Q[3])
    ); 
endmodule
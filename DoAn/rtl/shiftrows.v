`timescale 1ns/1ps
module shiftrows (
    input  wire [127:0] state_in,
    output wire [127:0] state_out
);
// Byte ordering:
// b0=state_in[127:120], ..., b15=state_in[7:0]
// AES state is column-major:
// [ b0  b4  b8  b12 ]
// [ b1  b5  b9  b13 ]
// [ b2  b6  b10 b14 ]
// [ b3  b7  b11 b15 ]
wire [7:0] b [0:15];
genvar i;
generate
    for (i = 0; i < 16; i = i + 1)
        assign b[i] = state_in[127 - 8*i -: 8];
endgenerate

assign state_out = {
    b[0],  b[5],  b[10], b[15],
    b[4],  b[9],  b[14], b[3],
    b[8],  b[13], b[2],  b[7],
    b[12], b[1],  b[6],  b[11]
};
endmodule


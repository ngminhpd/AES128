`timescale 1ns/1ps
module mixcolumns (
    input  wire [127:0] state_in,
    output wire [127:0] state_out
);

function [7:0] xtime;
    input [7:0] a;
    begin
        xtime = {a[6:0],1'b0} ^ (8'h1b & {8{a[7]}});
    end
endfunction

function [31:0] mix_one_column;
    input [31:0] c;
    reg [7:0] a0, a1, a2, a3;
    reg [7:0] r0, r1, r2, r3;
    begin
        a0 = c[31:24];
        a1 = c[23:16];
        a2 = c[15:8];
        a3 = c[7:0];

        r0 = xtime(a0) ^ (xtime(a1) ^ a1) ^ a2 ^ a3;
        r1 = a0 ^ xtime(a1) ^ (xtime(a2) ^ a2) ^ a3;
        r2 = a0 ^ a1 ^ xtime(a2) ^ (xtime(a3) ^ a3);
        r3 = (xtime(a0) ^ a0) ^ a1 ^ a2 ^ xtime(a3);

        mix_one_column = {r0, r1, r2, r3};
    end
endfunction

assign state_out[127:96] = mix_one_column(state_in[127:96]);
assign state_out[95:64]  = mix_one_column(state_in[95:64]);
assign state_out[63:32]  = mix_one_column(state_in[63:32]);
assign state_out[31:0]   = mix_one_column(state_in[31:0]);

endmodule


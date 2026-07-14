`timescale 1ns/1ps
module key_expansion (
    input  wire [127:0] current_key,
    input  wire [3:0]   round_index,   // 1..10
    output wire [127:0] next_key
);

wire [31:0] w0 = current_key[127:96];
wire [31:0] w1 = current_key[95:64];
wire [31:0] w2 = current_key[63:32];
wire [31:0] w3 = current_key[31:0];

wire [7:0] s0, s1, s2, s3;
sbox sb0 (.in(w3[23:16]), .out(s0));
sbox sb1 (.in(w3[15:8]),  .out(s1));
sbox sb2 (.in(w3[7:0]),   .out(s2));
sbox sb3 (.in(w3[31:24]), .out(s3));

function [7:0] rcon;
    input [3:0] r;
    begin
        case (r)
            4'd1:  rcon = 8'h01;
            4'd2:  rcon = 8'h02;
            4'd3:  rcon = 8'h04;
            4'd4:  rcon = 8'h08;
            4'd5:  rcon = 8'h10;
            4'd6:  rcon = 8'h20;
            4'd7:  rcon = 8'h40;
            4'd8:  rcon = 8'h80;
            4'd9:  rcon = 8'h1b;
            4'd10: rcon = 8'h36;
            default: rcon = 8'h00;
        endcase
    end
endfunction

wire [31:0] temp = {s0 ^ rcon(round_index), s1, s2, s3};
wire [31:0] nw0 = w0 ^ temp;
wire [31:0] nw1 = w1 ^ nw0;
wire [31:0] nw2 = w2 ^ nw1;
wire [31:0] nw3 = w3 ^ nw2;

assign next_key = {nw0, nw1, nw2, nw3};

endmodule


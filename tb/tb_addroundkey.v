`timescale 1ns/1ps
module tb_addroundkey;
reg [127:0] state_in, round_key;
wire [127:0] state_out;
addroundkey dut(.state_in(state_in), .round_key(round_key), .state_out(state_out));
initial begin
  state_in=128'h00102030405060708090a0b0c0d0e0f0;
  round_key=128'h000102030405060708090a0b0c0d0e0f;
  #1;
  if(state_out!==128'h00112233445566778899aabbccddeeff) begin
    $display("FAIL addroundkey: %032h",state_out); $fatal;
  end
  $display("PASS: addroundkey"); $finish;
end
endmodule

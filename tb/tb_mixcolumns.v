`timescale 1ns/1ps
module tb_mixcolumns;
reg [127:0] state_in;
wire [127:0] state_out;
mixcolumns dut(.state_in(state_in), .state_out(state_out));
initial begin
  state_in = 128'h6353e08c0960e104cd70b751bacad0e7;
  #1;
  if (state_out !== 128'h5f72641557f5bc92f7be3b291db9f91a) begin
    $display("FAIL mixcolumns: %032h", state_out); $fatal;
  end
  $display("PASS: mixcolumns"); $finish;
end
endmodule

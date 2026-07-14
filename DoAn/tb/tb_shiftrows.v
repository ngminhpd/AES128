`timescale 1ns/1ps
module tb_shiftrows;
reg [127:0] state_in;
wire [127:0] state_out;
shiftrows dut(.state_in(state_in), .state_out(state_out));
initial begin
  state_in = 128'h63cab7040953d051cd60e0e7ba70e18c;
  #1;
  if (state_out !== 128'h6353e08c0960e104cd70b751bacad0e7) begin
    $display("FAIL shiftrows: %032h", state_out); $fatal;
  end
  $display("PASS: shiftrows"); $finish;
end
endmodule

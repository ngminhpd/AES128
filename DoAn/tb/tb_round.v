`timescale 1ns/1ps

module tb_round;

reg  [127:0] state_in;
reg  [127:0] round_key;
reg          final_round;
wire [127:0] state_out;

aes_round dut (
    .state_in    (state_in),
    .round_key   (round_key),
    .final_round (final_round),
    .state_out   (state_out)
);

initial begin
    // State sau Initial AddRoundKey
    state_in =
        128'h00102030405060708090a0b0c0d0e0f0;

    // Round key 1
    round_key =
        128'hd6aa74fdd2af72fadaa678f1d6ab76fe;

    final_round = 1'b0;

    #1;

    if (state_out !== 128'h89d810e8855ace682d1843d8cb128fe4) begin
        $display("FAIL: aes_round");
        $display("GOT      = %032h", state_out);
        $display("EXPECTED = 89d810e8855ace682d1843d8cb128fe4");
        $fatal;
    end

    $display("PASS: aes_round normal round");
    $finish;
end

endmodule

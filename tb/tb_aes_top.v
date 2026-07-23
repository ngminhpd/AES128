`timescale 1ns/1ps
module tb_aes_top;
  reg clk = 1'b0;
  reg rst_n = 1'b0;
  reg start = 1'b0;
  reg [127:0] plaintext;
  reg [127:0] key;
  wire [127:0] ciphertext;
  wire busy, done;

  aes_top dut (
    .clk(clk), .rst_n(rst_n), .start(start),
    .plaintext(plaintext), .key(key),
    .ciphertext(ciphertext), .busy(busy), .done(done)
  );

  always #5 clk = ~clk;

  initial begin
    plaintext = 128'h00112233445566778899aabbccddeeff;
    key       = 128'h000102030405060708090a0b0c0d0e0f;
    repeat (3) @(posedge clk);
    @(negedge clk);
    rst_n <= 1'b1;
    // Allow both reset-synchronizer stages and the synchronous functional
    // reset to settle before applying start.
    repeat (3) @(posedge clk);
    start <= 1'b1;
    @(posedge clk);
    start <= 1'b0;

    fork
      begin
        wait(done === 1'b1);
        #1;
        if (ciphertext !== 128'h69c4e0d86a7b0430d8cdb78070b4c55a) begin
          $display("GLS_FAIL ciphertext=%032h", ciphertext);
          $fatal(1);
        end
        $display("GLS_PASS ciphertext=%032h", ciphertext);
        $finish;
      end
      begin
        repeat (40) @(posedge clk);
        $display("GLS_FAIL timeout");
        $fatal(1);
      end
    join_any
    disable fork;
  end
endmodule

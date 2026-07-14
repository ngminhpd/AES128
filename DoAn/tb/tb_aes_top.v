`timescale 1ns/1ps

module tb_aes_top;

reg clk;
reg rst_n;
reg start;
reg [127:0] plaintext;
reg [127:0] key;

wire [127:0] ciphertext;
wire busy;
wire done;

localparam [127:0] EXPECTED = 128'h69c4e0d86a7b0430d8cdb78070b4c55a;

aes_top dut (
    .clk(clk),
    .rst_n(rst_n),
    .start(start),
    .plaintext(plaintext),
    .key(key),
    .ciphertext(ciphertext),
    .busy(busy),
    .done(done)
);

always #5 clk = ~clk;

initial begin
    $dumpfile("aes_top.vcd");
    $dumpvars(0, tb_aes_top);

    clk       = 1'b0;
    rst_n     = 1'b0;
    start     = 1'b0;
    plaintext = 128'h00112233445566778899aabbccddeeff;
    key       = 128'h000102030405060708090a0b0c0d0e0f;

    #20;
    rst_n = 1'b1;

    @(negedge clk);
    start = 1'b1;
    @(negedge clk);
    start = 1'b0;

    wait(done == 1'b1);
    #1;

    if (ciphertext === EXPECTED)
        $display("PASS: ciphertext = %032h", ciphertext);
    else begin
        $display("FAIL: ciphertext = %032h", ciphertext);
        $display("EXP : ciphertext = %032h", EXPECTED);
        $fatal;
    end

    #10;
    $finish;
end

initial begin
    #2000;
    $display("FAIL: simulation timeout");
    $fatal;
end

endmodule


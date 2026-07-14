`timescale 1ns/1ps

module tb_sbox_basic;

reg  [7:0] in;
wire [7:0] out;

sbox dut (
    .in  (in),
    .out (out)
);

task check;
    input [7:0] test_in;
    input [7:0] expected;
    begin
        in = test_in;
        #1;

        if (out !== expected) begin
            $display(
                "FAIL: sbox input=%02h got=%02h expected=%02h",
                test_in, out, expected
            );
            $fatal;
        end
    end
endtask

initial begin
    check(8'h00, 8'h63);
    check(8'h01, 8'h7c);
    check(8'h53, 8'hed);
    check(8'h7c, 8'h10);
    check(8'hae, 8'he4);
    check(8'hff, 8'h16);

    $display("PASS: sbox basic vectors");
    $finish;
end

endmodule

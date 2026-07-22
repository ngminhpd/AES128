`timescale 1ns/1ps
module tb_key_expansion;
reg [127:0] current_key;
reg [3:0] round_index;
wire [127:0] next_key;
key_expansion dut(.current_key(current_key),.round_index(round_index),.next_key(next_key));
task check;
 input [127:0] k; input [3:0] r; input [127:0] exp;
 begin current_key=k; round_index=r; #1;
  if(next_key!==exp) begin
   $display("FAIL key r%0d got=%032h expected=%032h",r,next_key,exp); $fatal;
  end
 end
endtask
initial begin
 check(128'h000102030405060708090a0b0c0d0e0f,4'd1,128'hd6aa74fdd2af72fadaa678f1d6ab76fe);
 check(128'hd6aa74fdd2af72fadaa678f1d6ab76fe,4'd2,128'hb692cf0b643dbdf1be9bc5006830b3fe);
 check(128'h549932d1f08557681093ed9cbe2c974e,4'd10,128'h13111d7fe3944a17f307a78b4d2b30c5);
 $display("PASS: key_expansion"); $finish;
end
endmodule

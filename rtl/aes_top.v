`timescale 1ns/1ps
module aes_top (
    input  wire         clk,
    input  wire         rst_n,
    input  wire         start,
    input  wire [127:0] plaintext,
    input  wire [127:0] key,
    output reg  [127:0] ciphertext,
    output wire         busy,
    output wire         done
);

reg [127:0] state_reg;
reg [127:0] key_reg;

// External rst_n may change asynchronously.  The two-stage synchronizer
// contains metastability and produces a reset-release indication that is
// sampled only by clk.  Functional state uses this synchronized indication
// as a synchronous reset, so recovery/removal checks do not fan out to every
// AES register.
(* async_reg = "true" *) reg [1:0] rst_sync_ff;
wire rst_core_n = rst_sync_ff[1];

wire load_input;
wire do_initial_addkey;
wire do_round;
wire final_round;
wire [3:0] round_index;

wire [127:0] initial_state;
wire [127:0] next_round_key;
wire [127:0] round_state;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        rst_sync_ff <= 2'b00;
    else
        rst_sync_ff <= {rst_sync_ff[0], 1'b1};
end

controller u_controller (
    .clk               (clk),
    .rst_sync_n        (rst_core_n),
    .start             (start),
    .load_input        (load_input),
    .do_initial_addkey (do_initial_addkey),
    .do_round          (do_round),
    .final_round       (final_round),
    .busy              (busy),
    .done              (done),
    .round_index       (round_index)
);

addroundkey u_initial_addroundkey (
    .state_in  (state_reg),
    .round_key(key_reg),
    .state_out (initial_state)
);

key_expansion u_key_expansion (
    .current_key(key_reg),
    .round_index(round_index),
    .next_key(next_round_key)
);

aes_round u_round (
    .state_in   (state_reg),
    .round_key  (next_round_key),
    .final_round(final_round),
    .state_out  (round_state)
);

always @(posedge clk) begin
    if (!rst_core_n) begin
        state_reg  <= 128'd0;
        key_reg    <= 128'd0;
        ciphertext <= 128'd0;
    end else begin
        if (load_input) begin
            state_reg <= plaintext;
            key_reg   <= key;
        end else if (do_initial_addkey) begin
            state_reg <= initial_state;
        end else if (do_round) begin
            state_reg <= round_state;
            key_reg   <= next_round_key;
            if (final_round)
                ciphertext <= round_state;
        end
    end
end

endmodule

`timescale 1ns/1ps
module controller (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       start,
    output reg        load_input,
    output reg        do_initial_addkey,
    output reg        do_round,
    output reg        final_round,
    output reg        busy,
    output reg        done,
    output reg [3:0]  round_index
);

localparam ST_IDLE  = 3'd0;
localparam ST_INIT  = 3'd1;
localparam ST_ROUND = 3'd2;
localparam ST_FINAL = 3'd3;
localparam ST_DONE  = 3'd4;

reg [2:0] state, next_state;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        state       <= ST_IDLE;
        round_index <= 4'd0;
    end else begin
        state <= next_state;

        if (state == ST_IDLE && start)
            round_index <= 4'd0;
        else if (state == ST_INIT)
            round_index <= 4'd1;
        else if (state == ST_ROUND)
            round_index <= round_index + 4'd1;
    end
end

always @* begin
    load_input        = 1'b0;
    do_initial_addkey = 1'b0;
    do_round          = 1'b0;
    final_round       = 1'b0;
    busy              = 1'b1;
    done              = 1'b0;
    next_state        = state;

    case (state)
        ST_IDLE: begin
            busy = 1'b0;
            if (start) begin
                load_input = 1'b1;
                next_state = ST_INIT;
            end
        end

        ST_INIT: begin
            do_initial_addkey = 1'b1;
            next_state = ST_ROUND;
        end

        ST_ROUND: begin
            do_round = 1'b1;
            if (round_index == 4'd9)
                next_state = ST_FINAL;
        end

        ST_FINAL: begin
            do_round    = 1'b1;
            final_round = 1'b1;
            next_state  = ST_DONE;
        end

        ST_DONE: begin
            busy = 1'b0;
            done = 1'b1;
            next_state = ST_IDLE;
        end

        default: next_state = ST_IDLE;
    endcase
end

endmodule


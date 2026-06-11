`timescale 1ns / 1ps

module controller_mod(
    input clk,
    input rst,
    input start,
    input conv_done,
    input relu_done,
    input pool_done,
    input fc_done,
    input argmax_done,

    output reg load_img,
    output reg conv_en,
    output reg relu_en,
    output reg pool_en,
    output reg fc_en,
    output reg argmax_en,
    output reg done
);

    reg [2:0] state, next_state;

    parameter IDLE   = 3'd0,
              LOAD   = 3'd1,
              CONV   = 3'd2,
              RELU   = 3'd3,
              POOL   = 3'd4,
              FC     = 3'd5,
              ARGMAX = 3'd6,
              FINISH = 3'd7;

    // ==========================
    // STATE REGISTER
    // ==========================
    always @(posedge clk or posedge rst) begin
        if (rst)
            state <= IDLE;
        else
            state <= next_state;
    end

    // ==========================
    // NEXT STATE LOGIC
    // ==========================
    always @(*) begin
        next_state = state;

        case(state)
            IDLE: begin
                if (start)
                    next_state = LOAD;
            end

            LOAD: begin
                next_state = CONV;
            end

            CONV: begin
                if (conv_done)
                    next_state = RELU;
            end

            RELU: begin
                if (relu_done)
                    next_state = POOL;
            end

            POOL: begin
                if (pool_done)
                    next_state = FC;
            end

            FC: begin
                if (fc_done)
                    next_state = ARGMAX;
            end

            ARGMAX: begin
                if (argmax_done)
                    next_state = FINISH;
            end

            FINISH: begin
                // Stay in FINISH forever until new start pulse after reset
                next_state = FINISH;
            end
        endcase
    end

    // ==========================
    // CONTROL OUTPUTS
    // ==========================
    always @(*) begin
        load_img  = 0;
        conv_en   = 0;
        relu_en   = 0;
        pool_en   = 0;
        fc_en     = 0;
        argmax_en = 0;

        case(state)
            LOAD:   load_img  = 1;
            CONV:   conv_en   = 1;
            RELU:   relu_en   = 1;
            POOL:   pool_en   = 1;
            FC:     fc_en     = 1;
            ARGMAX: argmax_en = 1;
        endcase
    end

    // ==========================
    // DONE LATCH
    // ==========================
    always @(posedge clk or posedge rst) begin
        if (rst)
            done <= 0;
        else if (start)
            done <= 0;     // clear done when new inference starts
        else if (state == FINISH)
            done <= 1;     // latch done high permanently
    end

endmodule
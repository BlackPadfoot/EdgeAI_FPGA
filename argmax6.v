`timescale 1ns / 1ps

module argmax6(
    input clk,
    input rst,
    input en,

    input [15:0] score0,
    input [15:0] score1,
    input [15:0] score2,
    input [15:0] score3,
    input [15:0] score4,
    input [15:0] score5,

    output reg [2:0] class_out,
    output reg [15:0] max_score
);

    reg [15:0] temp_max;
    reg [2:0] temp_class;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            class_out <= 0;
            max_score <= 0;
        end else if (en) begin
            temp_max = score0;
            temp_class = 3'd0;

            if (score1 > temp_max) begin
                temp_max = score1;
                temp_class = 3'd1;
            end

            if (score2 > temp_max) begin
                temp_max = score2;
                temp_class = 3'd2;
            end

            if (score3 > temp_max) begin
                temp_max = score3;
                temp_class = 3'd3;
            end

            if (score4 > temp_max) begin
                temp_max = score4;
                temp_class = 3'd4;
            end

            if (score5 > temp_max) begin
                temp_max = score5;
                temp_class = 3'd5;
            end

            max_score <= temp_max;
            class_out <= temp_class;
        end
    end

endmodule
`timescale 1ns / 1ps

module fc_layer(
    input clk,
    input rst,
    input en,
    input [15:0] din,

    output reg [15:0] score0,
    output reg [15:0] score1,
    output reg [15:0] score2,
    output reg [15:0] score3,
    output reg [15:0] score4,
    output reg [15:0] score5
);

    wire [7:0] w0, w1, w2, w3, w4, w5;
    wire [15:0] b0, b1, b2, b3, b4, b5;

    fc_weight_rom fcw0 (.addr(16'd0), .data(w0));
    fc_weight_rom fcw1 (.addr(16'd1), .data(w1));
    fc_weight_rom fcw2 (.addr(16'd2), .data(w2));
    fc_weight_rom fcw3 (.addr(16'd3), .data(w3));
    fc_weight_rom fcw4 (.addr(16'd4), .data(w4));
    fc_weight_rom fcw5 (.addr(16'd5), .data(w5));

    fc_bias_rom fcb0 (.addr(16'd0), .data(b0));
    fc_bias_rom fcb1 (.addr(16'd1), .data(b1));
    fc_bias_rom fcb2 (.addr(16'd2), .data(b2));
    fc_bias_rom fcb3 (.addr(16'd3), .data(b3));
    fc_bias_rom fcb4 (.addr(16'd4), .data(b4));
    fc_bias_rom fcb5 (.addr(16'd5), .data(b5));

    always @(posedge clk or posedge rst) begin
    if (rst) begin
        score0 <= 0;
        score1 <= 0;
        score2 <= 0;
        score3 <= 0;
        score4 <= 0;
        score5 <= 0;
    end else if (en) begin
        score0 <= ((din * w0) >> 4) + b0;
        score1 <= ((din * w1) >> 4) + b1;
        score2 <= ((din * w2) >> 4) + b2;
        score3 <= ((din * w3) >> 4) + b3;
        score4 <= ((din * w4) >> 4) + b4;
        score5 <= ((din * w5) >> 4) + b5;
    end
end

endmodule
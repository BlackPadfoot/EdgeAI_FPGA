`timescale 1ns / 1ps

module mac_unit(
    input clk,
    input rst,
    input en,
    input clear_acc,
    input [7:0] pixel,
    input [7:0] weight,
    input [15:0] bias,
    output reg [31:0] result
);

    reg [31:0] acc;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            acc <= 0;
            result <= 0;
        end else if (clear_acc) begin
            acc <= 0;
            result <= 0;
        end else if (en) begin
            acc <= acc + (pixel * weight);
            result <= acc + bias;
        end
    end

endmodule
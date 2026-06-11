`timescale 1ns / 1ps

module maxpool_unit(
    input clk,
    input rst,
    input en,
    input [15:0] din,
    output reg [15:0] dout
);

    reg [15:0] temp;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            temp <= 0;
            dout <= 0;
        end else if (en) begin
            if (din > temp)
                temp <= din;
            dout <= temp;
        end
    end

endmodule
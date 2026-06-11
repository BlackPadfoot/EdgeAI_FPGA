`timescale 1ns / 1ps

module relu_unit(
    input clk,
    input rst,
    input en,
    input [15:0] din,
    output reg [15:0] dout
);

    always @(posedge clk or posedge rst) begin
        if (rst)
            dout <= 0;
        else if (en) begin
            if (din[15] == 1'b1)
                dout <= 16'd0;
            else
                dout <= din;
        end
    end

endmodule
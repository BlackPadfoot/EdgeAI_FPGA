`timescale 1ns / 1ps

module output_buffer(
    input clk,
    input we,
    input [3:0] addr,
    input [15:0] din,
    output reg [15:0] dout
);

    reg [15:0] mem [0:15];

    always @(posedge clk) begin
        if (we)
            mem[addr] <= din;
        dout <= mem[addr];
    end

endmodule
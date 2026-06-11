`timescale 1ns / 1ps

module bias_rom(
    input [3:0] addr,
    output reg [15:0] data
);

    always @(*) begin
        case(addr)
            4'd0: data = 16'd5;
            4'd1: data = 16'd10;
            4'd2: data = 16'd15;
            4'd3: data = 16'd20;
            default: data = 16'd0;
        endcase
    end

endmodule
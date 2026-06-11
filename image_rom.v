`timescale 1ns / 1ps

module image_rom(
    input [7:0] addr,
    output reg [7:0] data
);

    always @(*) begin
        case(addr)
            8'd0:  data = 8'd12;
            8'd1:  data = 8'd34;
            8'd2:  data = 8'd56;
            8'd3:  data = 8'd78;
            8'd4:  data = 8'd90;
            8'd5:  data = 8'd45;
            8'd6:  data = 8'd23;
            8'd7:  data = 8'd67;
            8'd8:  data = 8'd89;
            8'd9:  data = 8'd11;
            8'd10: data = 8'd22;
            8'd11: data = 8'd33;
            8'd12: data = 8'd44;
            8'd13: data = 8'd55;
            8'd14: data = 8'd66;
            8'd15: data = 8'd77;
            default: data = 8'd0;
        endcase
    end

endmodule
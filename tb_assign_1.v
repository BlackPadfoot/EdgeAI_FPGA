`timescale 1ns / 1ps

module tb_assign_1;

    reg clk;
    reg rst;
    reg start;
    wire done;
    wire [2:0] disease_class;
    wire [15:0] confidence_score;

    assign_1 uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .done(done),
        .disease_class(disease_class),
        .confidence_score(confidence_score)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;
        start = 0;

        #20;
        rst = 0;

        #20;
        start = 1;

        #20;
        start = 0;

        #10000;

        $display("Done = %d", done);
        $display("Predicted Class = %d", disease_class);
        $display("Confidence Score = %h", confidence_score);

        $finish;
    end

endmodule
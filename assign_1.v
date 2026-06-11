`timescale 1ns / 1ps

module assign_1(
    input clk,
    input rst,
    input start,
    output done,
    output [2:0] disease_class,
    output [15:0] confidence_score
);

    wire load_img;
    wire conv_en;
    wire relu_en;
    wire pool_en;
    wire fc_en;
    wire argmax_en;

    wire conv_done;
    wire relu_done;
    wire pool_done;
    wire fc_done;
    wire argmax_done;

    wire [15:0] conv_out;
    wire [15:0] relu_out;
    wire [15:0] pool_out;

    controller_mod controller_inst (
        .clk(clk),
        .rst(rst),
        .start(start),
        .conv_done(conv_done),
        .relu_done(relu_done),
        .pool_done(pool_done),
        .fc_done(fc_done),
        .argmax_done(argmax_done),
        .load_img(load_img),
        .conv_en(conv_en),
        .relu_en(relu_en),
        .pool_en(pool_en),
        .fc_en(fc_en),
        .argmax_en(argmax_en),
        .done(done)
    );

    server_mod server_inst (
        .clk(clk),
        .rst(rst),
        .load_img(load_img),
        .conv_en(conv_en),
        .relu_en(relu_en),
        .pool_en(pool_en),
        .fc_en(fc_en),
        .argmax_en(argmax_en),
        .conv_done(conv_done),
        .relu_done(relu_done),
        .pool_done(pool_done),
        .fc_done(fc_done),
        .argmax_done(argmax_done),
        .conv_out(conv_out),
        .relu_out(relu_out),
        .pool_out(pool_out),
        .disease_class(disease_class),
        .confidence_score(confidence_score)
    );

endmodule
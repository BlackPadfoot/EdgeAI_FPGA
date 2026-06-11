`timescale 1ns / 1ps

module server_mod(
    input clk,
    input rst,
    input load_img,
    input conv_en,
    input relu_en,
    input pool_en,
    input fc_en,
    input argmax_en,

    output reg conv_done,
    output reg relu_done,
    output reg pool_done,
    output reg fc_done,
    output reg argmax_done,

    output [15:0] conv_out,
    output [15:0] relu_out,
    output [15:0] pool_out,
    output [2:0] disease_class,
    output [15:0] confidence_score
);

    wire [7:0] pixel_data;
    wire [7:0] weight_data;
    wire [15:0] bias_data;

    reg [15:0] img_addr;
    reg [15:0] wt_addr;
    reg clear_acc;

    wire [31:0] mac_result;
    wire [15:0] score0, score1, score2, score3, score4, score5;

    image_rom img_rom_inst(
        .addr(img_addr),
        .data(pixel_data)
    );

    weight_rom wt_rom_inst(
        .addr(wt_addr),
        .data(weight_data)
    );

    bias_rom bias_rom_inst(
        .addr(4'd0),
        .data(bias_data)
    );

    mac_unit mac_inst(
        .clk(clk),
        .rst(rst),
        .en(conv_en),
        .clear_acc(clear_acc),
        .pixel(pixel_data),
        .weight(weight_data),
        .bias(bias_data),
        .result(mac_result)
    );

    assign conv_out = mac_result[15:0];

    relu_unit relu_inst(
        .clk(clk),
        .rst(rst),
        .en(relu_en),
        .din(conv_out),
        .dout(relu_out)
    );

    maxpool_unit pool_inst(
        .clk(clk),
        .rst(rst),
        .en(pool_en),
        .din(relu_out),
        .dout(pool_out)
    );

    fc_layer fc_inst(
        .clk(clk),
        .rst(rst),
        .en(fc_en),
        .din(pool_out),
        .score0(score0),
        .score1(score1),
        .score2(score2),
        .score3(score3),
        .score4(score4),
        .score5(score5)
    );

    argmax6 argmax_inst(
        .clk(clk),
        .rst(rst),
        .en(argmax_en),
        .score0(score0),
        .score1(score1),
        .score2(score2),
        .score3(score3),
        .score4(score4),
        .score5(score5),
        .class_out(disease_class),
        .max_score(confidence_score)
    );

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            img_addr <= 0;
            wt_addr <= 0;
            clear_acc <= 0;
            conv_done <= 0;
            relu_done <= 0;
            pool_done <= 0;
            fc_done <= 0;
            argmax_done <= 0;
        end else begin
            clear_acc <= 0;

            
            relu_done <= 0;
            pool_done <= 0;
            fc_done <= 0;
            argmax_done <= 0;

            if (load_img) begin
                img_addr <= 0;
                wt_addr <= 0;
                clear_acc <= 1;
                conv_done <= 0;
            end

            if (conv_en && !conv_done) begin
                img_addr <= img_addr + 1;
                wt_addr <= wt_addr + 1;

                if (img_addr >= 16'd255)
                    conv_done <= 1;
            end

            if (relu_en)
                relu_done <= 1;

            if (pool_en)
                pool_done <= 1;

            if (fc_en)
                fc_done <= 1;

            if (argmax_en)
                argmax_done <= 1;
        end
    end

endmodule
`timescale 1ns / 1ps

module tb_stream_processor;

    parameter DATA_WIDTH = 8;
    parameter PACK_RATIO = 4;

    reg clk;
    reg rst;
    reg [DATA_WIDTH-1:0] data_in;
    reg valid_in;
    wire ready_in;

    wire [DATA_WIDTH*PACK_RATIO-1:0] data_out;
    wire valid_out;
    reg ready_out;

    // Instantiate DUT
    stream_processor #(
        .DATA_WIDTH(DATA_WIDTH),
        .PACK_RATIO(PACK_RATIO)
    ) DUT (
        .clk(clk),
        .rst(rst),
        .data_in(data_in),
        .valid_in(valid_in),
        .ready_in(ready_in),
        .data_out(data_out),
        .valid_out(valid_out),
        .ready_out(ready_out)
    );

    // Clock
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;
        valid_in = 0;
        ready_out = 1;
        #20 rst = 0;

        // Send sample data
        send_data(8'd5);
        send_data(8'd8);
        send_data(8'd3);
        send_data(8'd12);
        send_data(8'd6);
        send_data(8'd10);

        #200 $finish;
    end

    task send_data(input [7:0] val);
    begin
        @(posedge clk);
        data_in = val;
        valid_in = 1;
        @(posedge clk);
        valid_in = 0;
    end
    endtask

endmodule

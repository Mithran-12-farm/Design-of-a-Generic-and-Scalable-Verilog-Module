`timescale 1ns / 1ps

module stream_processor #(
    parameter DATA_WIDTH = 8,
    parameter PACK_RATIO = 4
)(
    input  wire clk,
    input  wire rst,

    // Input Stream
    input  wire [DATA_WIDTH-1:0] data_in,
    input  wire valid_in,
    output wire ready_in,

    // Output Stream
    output reg  [DATA_WIDTH*PACK_RATIO-1:0] data_out,
    output reg  valid_out,
    input  wire ready_out
);

    // Internal signals
    reg [DATA_WIDTH-1:0] filter_data;
    reg [DATA_WIDTH*PACK_RATIO-1:0] pack_buffer;
    reg [$clog2(PACK_RATIO):0] pack_count;

    wire filter_pass;

    //------------------------------------------------
    // Ready logic (Backpressure support)
    //------------------------------------------------
    assign ready_in = ready_out || !valid_out;

    //------------------------------------------------
    // Simple Filter: Allow only even numbers
    //------------------------------------------------
    assign filter_pass = (data_in[0] == 1'b0);

    //------------------------------------------------
    // Packing Logic
    //------------------------------------------------
    always @(posedge clk or posedge rst)
    begin
        if (rst)
        begin
            pack_buffer <= 0;
            pack_count  <= 0;
            valid_out   <= 0;
            data_out    <= 0;
        end
        else
        begin
            if (valid_in && ready_in && filter_pass)
            begin
                pack_buffer <= {pack_buffer[(DATA_WIDTH*PACK_RATIO-DATA_WIDTH-1):0], data_in};
                pack_count  <= pack_count + 1;

                if (pack_count == PACK_RATIO-1)
                begin
                    data_out  <= {pack_buffer[(DATA_WIDTH*PACK_RATIO-DATA_WIDTH-1):0], data_in};
                    valid_out <= 1'b1;
                    pack_count <= 0;
                end
            end

            if (valid_out && ready_out)
            begin
                valid_out <= 1'b0;
            end
        end
    end

endmodule

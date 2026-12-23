module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 3
)(
    input wire wr_clk,
    input wire rd_clk,
    input wire rst,

    input wire wr_en,
    input wire rd_en,

    input wire [DATA_WIDTH-1:0] din,

    output reg [DATA_WIDTH-1:0] dout,

    output reg full,
    output reg empty
);

    localparam DEPTH = (1 << ADDR_WIDTH);

    // FIFO memory
    reg [DATA_WIDTH-1:0] memory [0:DEPTH-1];

    // Binary pointers
    reg [ADDR_WIDTH:0] wr_bin;
    reg [ADDR_WIDTH:0] rd_bin;

    // Gray pointers
    reg [ADDR_WIDTH:0] wr_gray;
    reg [ADDR_WIDTH:0] rd_gray;

    // Synchronized pointers
    reg [ADDR_WIDTH:0] rd_gray_sync1;
    reg [ADDR_WIDTH:0] rd_gray_sync2;

    reg [ADDR_WIDTH:0] wr_gray_sync1;
    reg [ADDR_WIDTH:0] wr_gray_sync2;

    // Next pointers
    wire [ADDR_WIDTH:0] wr_bin_next;
    wire [ADDR_WIDTH:0] rd_bin_next;

    wire [ADDR_WIDTH:0] wr_gray_next;
    wire [ADDR_WIDTH:0] rd_gray_next;

    wire full_next;
    wire empty_next;

    // Write pointer calculations
    assign wr_bin_next =
        wr_bin + (wr_en && !full);

    assign wr_gray_next =
        (wr_bin_next >> 1) ^ wr_bin_next;

    // Read pointer calculations
    assign rd_bin_next =
        rd_bin + (rd_en && !empty);

    assign rd_gray_next =
        (rd_bin_next >> 1) ^ rd_bin_next;

    // Full detection
    assign full_next =
        (wr_gray_next ==
        {~rd_gray_sync2[ADDR_WIDTH:ADDR_WIDTH-1],
          rd_gray_sync2[ADDR_WIDTH-2:0]});

    // Empty detection
    assign empty_next =
        (rd_gray_next == wr_gray_sync2);

    // WRITE DOMAIN
    always @(posedge wr_clk or posedge rst) begin

        if (rst) begin

            wr_bin <= 0;
            wr_gray <= 0;
            full <= 0;

        end

        else begin

            if (wr_en && !full) begin
                memory[wr_bin[ADDR_WIDTH-1:0]] <= din;
            end

            wr_bin <= wr_bin_next;
            wr_gray <= wr_gray_next;
            full <= full_next;

        end
    end

    // READ DOMAIN
    always @(posedge rd_clk or posedge rst) begin

        if (rst) begin

            rd_bin <= 0;
            rd_gray <= 0;
            dout <= 0;
            empty <= 1;

        end

        else begin

            if (rd_en && !empty) begin
                dout <= memory[rd_bin[ADDR_WIDTH-1:0]];
            end

            rd_bin <= rd_bin_next;
            rd_gray <= rd_gray_next;
            empty <= empty_next;

        end
    end

    // READ POINTER SYNCHRONIZER
    always @(posedge wr_clk or posedge rst) begin

        if (rst) begin

            rd_gray_sync1 <= 0;
            rd_gray_sync2 <= 0;

        end

        else begin

            rd_gray_sync1 <= rd_gray;
            rd_gray_sync2 <= rd_gray_sync1;

        end
    end

    // WRITE POINTER SYNCHRONIZER
    always @(posedge rd_clk or posedge rst) begin

        if (rst) begin

            wr_gray_sync1 <= 0;
            wr_gray_sync2 <= 0;

        end

        else begin

            wr_gray_sync1 <= wr_gray;
            wr_gray_sync2 <= wr_gray_sync1;

        end
    end

endmodule
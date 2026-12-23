`timescale 1ns/1ps

module async_fifo_tb;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 3;
    parameter DEPTH = 8;

    reg wr_clk = 0;
    reg rd_clk = 0;
    reg rst = 0;

    reg wr_en = 0;
    reg rd_en = 0;

    reg [DATA_WIDTH-1:0] din = 0;

    wire [DATA_WIDTH-1:0] dout;

    wire full;
    wire empty;

    integer passed = 0;
    integer failed = 0;
    integer i;

    reg [DATA_WIDTH-1:0] expected [0:DEPTH-1];

    // DUT
    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) DUT (
        .wr_clk(wr_clk),
        .rd_clk(rd_clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .din(din),
        .dout(dout),
        .full(full),
        .empty(empty)
    );

    // Write clock: 10 ns period
    always #5 wr_clk = ~wr_clk;

    // Read clock: 14 ns period
    always #7 rd_clk = ~rd_clk;

    // Test procedure
    initial begin

        $dumpfile("async_fifo.vcd");
        $dumpvars(0, async_fifo_tb);

        $display("--------------------------------");
        $display(" ASYNCHRONOUS FIFO TESTBENCH");
        $display("--------------------------------");

        // Reset
        rst = 1;

        #30;
        rst = 0;

        #30;

        // TEST 1: Empty after reset
        if (empty) begin
            $display("TEST 1 PASS: FIFO empty after reset");
            passed = passed + 1;
        end
        else begin
            $display("TEST 1 FAIL: FIFO should be empty");
            failed = failed + 1;
        end

        // TEST 2: Write eight values
        $display("\nWriting data...");

        for (i = 0; i < DEPTH; i = i + 1) begin

            @(negedge wr_clk);

            wr_en = 1;
            din = 8'h10 + i;

            expected[i] = 8'h10 + i;

            @(posedge wr_clk);
            #1;

        end

        @(negedge wr_clk);
        wr_en = 0;

        // Allow pointer synchronization
        repeat (4) @(posedge rd_clk);
        #1;

        if (full) begin
            $display("TEST 2 PASS: FIFO full after 8 writes");
            passed = passed + 1;
        end
        else begin
            $display("TEST 2 FAIL: FIFO full not detected");
            failed = failed + 1;
        end

        // TEST 3: Read all eight values
        $display("\nReading data...");

        for (i = 0; i < DEPTH; i = i + 1) begin

            @(negedge rd_clk);
            rd_en = 1;

            @(posedge rd_clk);
            #1;

            if (dout === expected[i]) begin

                $display(
                    "READ PASS: Expected=%h Actual=%h",
                    expected[i], dout
                );

                passed = passed + 1;

            end

            else begin

                $display(
                    "READ FAIL: Expected=%h Actual=%h",
                    expected[i], dout
                );

                failed = failed + 1;

            end

        end

        @(negedge rd_clk);
        rd_en = 0;

        repeat (4) @(posedge wr_clk);
        #1;

        // TEST 4: Empty after reading all data
        if (empty) begin
            $display("\nTEST 4 PASS: FIFO empty after reading");
            passed = passed + 1;
        end
        else begin
            $display("\nTEST 4 FAIL: FIFO empty not detected");
            failed = failed + 1;
        end

        // TEST 5: Attempt read while empty
        @(negedge rd_clk);
        rd_en = 1;

        @(posedge rd_clk);
        #1;

        if (empty) begin
            $display("TEST 5 PASS: Empty condition maintained");
            passed = passed + 1;
        end
        else begin
            $display("TEST 5 FAIL");
            failed = failed + 1;
        end

        @(negedge rd_clk);
        rd_en = 0;

        // TEST 6: Attempt write while full
        for (i = 0; i < DEPTH; i = i + 1) begin

            @(negedge wr_clk);
            wr_en = 1;
            din = 8'hA0 + i;

            @(posedge wr_clk);
            #1;

        end

        @(negedge wr_clk);
        wr_en = 0;

        repeat (4) @(posedge rd_clk);
        #1;

        if (full) begin
            $display("TEST 6 PASS: FIFO full condition detected");
            passed = passed + 1;
        end
        else begin
            $display("TEST 6 FAIL");
            failed = failed + 1;
        end

        @(negedge wr_clk);
        wr_en = 1;
        din = 8'hFF;

        @(posedge wr_clk);
        #1;

        if (full) begin
            $display("TEST 7 PASS: Overflow write blocked");
            passed = passed + 1;
        end
        else begin
            $display("TEST 7 FAIL");
            failed = failed + 1;
        end

        @(negedge wr_clk);
        wr_en = 0;

        // Final result
        #30;

        $display("\n--------------------------------");
        $display(" TOTAL PASSED: %0d", passed);
        $display(" TOTAL FAILED: %0d", failed);
        $display("--------------------------------");

        if (failed == 0)
            $display("FIFO TESTING COMPLETED SUCCESSFULLY");
        else
            $display("FIFO TESTING FAILED");

        #30;
        $finish;

    end

endmodule
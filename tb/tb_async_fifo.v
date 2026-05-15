//==============================================================================
// File         : tb_async_fifo.v
// Description  : Testbench for Asynchronous FIFO
//                - wr_clk = 100 MHz, rd_clk = 75 MHz (different domains)
//                - Tests: write until full, read until empty, mixed read/write
//                - Generates VCD waveform for GTKWave/ModelSim
//==============================================================================
`timescale 1ns/1ps

module tb_async_fifo;

    // ----------------------------------------------------------------------
    // Parameters
    // ----------------------------------------------------------------------
    localparam DATA_WIDTH = 8;
    localparam ADDR_WIDTH = 4;            // depth = 16
    localparam DEPTH      = 1 << ADDR_WIDTH;

    localparam WR_PERIOD  = 10;           // 100 MHz
    localparam RD_PERIOD  = 13;           // ~76.9 MHz (intentionally different)

    // ----------------------------------------------------------------------
    // DUT signals
    // ----------------------------------------------------------------------
    reg                   wr_clk;
    reg                   rd_clk;
    reg                   wr_rst_n;
    reg                   rd_rst_n;
    reg                   wr_en;
    reg  [DATA_WIDTH-1:0] wr_data;
    wire                  full;
    reg                   rd_en;
    wire [DATA_WIDTH-1:0] rd_data;
    wire                  empty;

    // ----------------------------------------------------------------------
    // DUT instantiation
    // ----------------------------------------------------------------------
    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) dut (
        .wr_clk   (wr_clk),
        .wr_rst_n (wr_rst_n),
        .wr_en    (wr_en),
        .wr_data  (wr_data),
        .full     (full),
        .rd_clk   (rd_clk),
        .rd_rst_n (rd_rst_n),
        .rd_en    (rd_en),
        .rd_data  (rd_data),
        .empty    (empty)
    );

    // ----------------------------------------------------------------------
    // Clock generation
    // ----------------------------------------------------------------------
    initial wr_clk = 0;
    always  #(WR_PERIOD/2) wr_clk = ~wr_clk;

    initial rd_clk = 0;
    always  #(RD_PERIOD/2) rd_clk = ~rd_clk;

    // ----------------------------------------------------------------------
    // Scoreboard (simple)
    // ----------------------------------------------------------------------
    reg [DATA_WIDTH-1:0] expected_queue [0:255];
    integer wr_idx = 0;
    integer rd_idx = 0;
    integer error_count = 0;

    // ----------------------------------------------------------------------
    // Tasks
    // ----------------------------------------------------------------------
    task fifo_write(input [DATA_WIDTH-1:0] data);
        begin
            @(posedge wr_clk);
            if (!full) begin
                wr_en   <= 1'b1;
                wr_data <= data;
                expected_queue[wr_idx] = data;
                wr_idx = wr_idx + 1;
                $display("[%0t] WR  data=0x%02h  (idx=%0d)", $time, data, wr_idx-1);
            end else begin
                wr_en <= 1'b0;
                $display("[%0t] WR BLOCKED (full)", $time);
            end
            @(posedge wr_clk);
            wr_en <= 1'b0;
        end
    endtask

    task fifo_read;
        reg [DATA_WIDTH-1:0] expected;
        begin
            @(posedge rd_clk);
            if (!empty) begin
                rd_en <= 1'b1;
                @(posedge rd_clk);
                rd_en <= 1'b0;
                expected = expected_queue[rd_idx];
                if (rd_data !== expected) begin
                    $display("[%0t] RD MISMATCH! got=0x%02h exp=0x%02h (idx=%0d)",
                             $time, rd_data, expected, rd_idx);
                    error_count = error_count + 1;
                end else begin
                    $display("[%0t] RD  data=0x%02h  (idx=%0d) OK", $time, rd_data, rd_idx);
                end
                rd_idx = rd_idx + 1;
            end else begin
                rd_en <= 1'b0;
                $display("[%0t] RD BLOCKED (empty)", $time);
            end
        end
    endtask

    // ----------------------------------------------------------------------
    // Stimulus
    // ----------------------------------------------------------------------
    integer i;
    initial begin
        // Init
        wr_rst_n = 0;
        rd_rst_n = 0;
        wr_en    = 0;
        rd_en    = 0;
        wr_data  = 0;

        #50;
        wr_rst_n = 1;
        rd_rst_n = 1;
        $display("=== Reset deasserted ===");

        // ---------- Test 1: Write until full ----------
        $display("\n--- Test 1: Fill FIFO until FULL ---");
        for (i = 0; i < DEPTH + 2; i = i + 1) begin
            fifo_write(8'hA0 + i);
        end

        if (!full) begin
            $display("ERROR: FIFO should be FULL after %0d writes", DEPTH);
            error_count = error_count + 1;
        end else begin
            $display("PASS: FIFO is FULL as expected");
        end

        // ---------- Test 2: Drain FIFO until empty ----------
        $display("\n--- Test 2: Drain FIFO until EMPTY ---");
        for (i = 0; i < DEPTH + 2; i = i + 1) begin
            fifo_read();
        end

        if (!empty) begin
            $display("ERROR: FIFO should be EMPTY after draining");
            error_count = error_count + 1;
        end else begin
            $display("PASS: FIFO is EMPTY as expected");
        end

        // ---------- Test 3: Mixed write/read ----------
        $display("\n--- Test 3: Concurrent random write/read ---");
        fork
            // Writer thread
            begin
                for (i = 0; i < 50; i = i + 1) begin
                    fifo_write($random);
                    repeat ($urandom_range(0,3)) @(posedge wr_clk);
                end
            end
            // Reader thread
            begin
                #200;
                for (i = 0; i < 50; i = i + 1) begin
                    fifo_read();
                    repeat ($urandom_range(0,4)) @(posedge rd_clk);
                end
            end
        join

        // Drain remaining
        repeat (DEPTH+5) fifo_read();

        // ---------- Summary ----------
        #200;
        $display("\n========================================");
        if (error_count == 0)
            $display("=== ALL TESTS PASSED ===");
        else
            $display("=== TESTS FAILED: %0d errors ===", error_count);
        $display("========================================");
        $finish;
    end

    // ----------------------------------------------------------------------
    // Waveform dump
    // ----------------------------------------------------------------------
    initial begin
        $dumpfile("async_fifo.vcd");
        $dumpvars(0, tb_async_fifo);
    end

    // ----------------------------------------------------------------------
    // Watchdog
    // ----------------------------------------------------------------------
    initial begin
        #50000;
        $display("ERROR: Simulation timeout!");
        $finish;
    end

endmodule

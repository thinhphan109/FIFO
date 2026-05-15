//==============================================================================
// File         : async_fifo.v
// Description  : Asynchronous FIFO Top Module
//                - Independent write/read clock domains
//                - Gray-coded pointer with 2-flop synchronizer
//                - Parameterizable DATA_WIDTH and ADDR_WIDTH (depth = 2^ADDR_WIDTH)
//
// Reference    : Clifford E. Cummings, "Simulation and Synthesis Techniques
//                for Asynchronous FIFO Design", Sunburst Design 2002
//==============================================================================
`timescale 1ns/1ps

module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 4   // FIFO depth = 2^ADDR_WIDTH
)(
    // Write domain
    input  wire                  wr_clk,
    input  wire                  wr_rst_n,
    input  wire                  wr_en,
    input  wire [DATA_WIDTH-1:0] wr_data,
    output wire                  full,

    // Read domain
    input  wire                  rd_clk,
    input  wire                  rd_rst_n,
    input  wire                  rd_en,
    output wire [DATA_WIDTH-1:0] rd_data,
    output wire                  empty
);

    // ----------------------------------------------------------------------
    // Internal signals
    // ----------------------------------------------------------------------
    wire [ADDR_WIDTH-1:0] wr_addr;
    wire [ADDR_WIDTH-1:0] rd_addr;
    wire [ADDR_WIDTH:0]   wr_ptr_gray;
    wire [ADDR_WIDTH:0]   rd_ptr_gray;
    wire [ADDR_WIDTH:0]   wr_ptr_gray_sync;  // wr -> rd domain
    wire [ADDR_WIDTH:0]   rd_ptr_gray_sync;  // rd -> wr domain

    // ----------------------------------------------------------------------
    // Memory (dual-port)
    // ----------------------------------------------------------------------
    fifo_mem #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) u_mem (
        .wr_clk  (wr_clk),
        .wr_en   (wr_en),
        .full    (full),
        .wr_addr (wr_addr),
        .rd_addr (rd_addr),
        .wr_data (wr_data),
        .rd_data (rd_data)
    );

    // ----------------------------------------------------------------------
    // Write controller (in wr_clk domain)
    // ----------------------------------------------------------------------
    wr_ctrl #(
        .ADDR_WIDTH(ADDR_WIDTH)
    ) u_wr_ctrl (
        .wr_clk            (wr_clk),
        .wr_rst_n          (wr_rst_n),
        .wr_en             (wr_en),
        .rd_ptr_gray_sync  (rd_ptr_gray_sync),
        .wr_addr           (wr_addr),
        .wr_ptr_gray       (wr_ptr_gray),
        .full              (full)
    );

    // ----------------------------------------------------------------------
    // Read controller (in rd_clk domain)
    // ----------------------------------------------------------------------
    rd_ctrl #(
        .ADDR_WIDTH(ADDR_WIDTH)
    ) u_rd_ctrl (
        .rd_clk            (rd_clk),
        .rd_rst_n          (rd_rst_n),
        .rd_en             (rd_en),
        .wr_ptr_gray_sync  (wr_ptr_gray_sync),
        .rd_addr           (rd_addr),
        .rd_ptr_gray       (rd_ptr_gray),
        .empty             (empty)
    );

    // ----------------------------------------------------------------------
    // Synchronizers (CDC)
    // ----------------------------------------------------------------------
    // wr_ptr_gray (wr_clk) -> rd_clk domain
    sync_2ff #(
        .WIDTH(ADDR_WIDTH+1)
    ) u_sync_wr2rd (
        .dest_clk    (rd_clk),
        .dest_rst_n  (rd_rst_n),
        .async_in    (wr_ptr_gray),
        .sync_out    (wr_ptr_gray_sync)
    );

    // rd_ptr_gray (rd_clk) -> wr_clk domain
    sync_2ff #(
        .WIDTH(ADDR_WIDTH+1)
    ) u_sync_rd2wr (
        .dest_clk    (wr_clk),
        .dest_rst_n  (wr_rst_n),
        .async_in    (rd_ptr_gray),
        .sync_out    (rd_ptr_gray_sync)
    );

endmodule

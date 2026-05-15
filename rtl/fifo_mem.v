//==============================================================================
// File         : fifo_mem.v
// Description  : Dual-port memory array for Asynchronous FIFO
//                - Write port: synchronous to wr_clk
//                - Read port : asynchronous (combinational read)
// Author       : Group Project - Digital IC Design
// Reference    : Cummings, "Simulation and Synthesis Techniques for
//                Asynchronous FIFO Design", Sunburst Design 2002
//==============================================================================
`timescale 1ns/1ps

module fifo_mem #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 4   // FIFO depth = 2^ADDR_WIDTH = 16
)(
    input  wire                  wr_clk,
    input  wire                  wr_en,
    input  wire                  full,
    input  wire [ADDR_WIDTH-1:0] wr_addr,
    input  wire [ADDR_WIDTH-1:0] rd_addr,
    input  wire [DATA_WIDTH-1:0] wr_data,
    output wire [DATA_WIDTH-1:0] rd_data
);

    localparam DEPTH = 1 << ADDR_WIDTH;

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // Synchronous write, only when not full
    always @(posedge wr_clk) begin
        if (wr_en && !full)
            mem[wr_addr] <= wr_data;
    end

    // Asynchronous read (combinational)
    assign rd_data = mem[rd_addr];

endmodule

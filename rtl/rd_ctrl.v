//==============================================================================
// File         : rd_ctrl.v
// Description  : Read pointer controller for Asynchronous FIFO.
//                - Maintains binary read pointer (for memory addressing)
//                - Generates Gray-coded read pointer (for CDC to write domain)
//                - Computes EMPTY flag using wr pointer synced from wr_clk domain
//
// EMPTY condition: rd_ptr_gray_next == wr_ptr_gray_synced
//==============================================================================
`timescale 1ns/1ps

module rd_ctrl #(
    parameter ADDR_WIDTH = 4
)(
    input  wire                  rd_clk,
    input  wire                  rd_rst_n,
    input  wire                  rd_en,
    input  wire [ADDR_WIDTH:0]   wr_ptr_gray_sync,  // synced from wr domain

    output wire [ADDR_WIDTH-1:0] rd_addr,
    output reg  [ADDR_WIDTH:0]   rd_ptr_gray,
    output reg                   empty
);

    reg  [ADDR_WIDTH:0] rd_ptr_bin;
    wire [ADDR_WIDTH:0] rd_ptr_bin_next;
    wire [ADDR_WIDTH:0] rd_ptr_gray_next;
    wire                empty_next;

    assign rd_ptr_bin_next  = rd_ptr_bin + (rd_en & ~empty);
    assign rd_ptr_gray_next = rd_ptr_bin_next ^ (rd_ptr_bin_next >> 1);

    // EMPTY when next rd gray pointer catches up to wr gray pointer
    assign empty_next = (rd_ptr_gray_next == wr_ptr_gray_sync);

    assign rd_addr = rd_ptr_bin[ADDR_WIDTH-1:0];

    always @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            rd_ptr_bin  <= {(ADDR_WIDTH+1){1'b0}};
            rd_ptr_gray <= {(ADDR_WIDTH+1){1'b0}};
            empty       <= 1'b1;   // FIFO starts empty
        end else begin
            rd_ptr_bin  <= rd_ptr_bin_next;
            rd_ptr_gray <= rd_ptr_gray_next;
            empty       <= empty_next;
        end
    end

endmodule

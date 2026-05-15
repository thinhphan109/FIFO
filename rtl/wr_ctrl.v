//==============================================================================
// File         : wr_ctrl.v
// Description  : Write pointer controller for Asynchronous FIFO.
//                - Maintains binary write pointer (for memory addressing)
//                - Generates Gray-coded write pointer (for CDC to read domain)
//                - Computes FULL flag using rd pointer synced from rd_clk domain
//
// FULL condition (Cummings 2002):
//   wr_ptr_gray_next == { ~rd_ptr_gray_synced[ADDR_WIDTH:ADDR_WIDTH-1],
//                          rd_ptr_gray_synced[ADDR_WIDTH-2:0] }
//   (top 2 MSBs inverted, lower bits equal)
//==============================================================================
`timescale 1ns/1ps

module wr_ctrl #(
    parameter ADDR_WIDTH = 4   // pointer = ADDR_WIDTH+1 bits to distinguish full/empty
)(
    input  wire                  wr_clk,
    input  wire                  wr_rst_n,
    input  wire                  wr_en,
    input  wire [ADDR_WIDTH:0]   rd_ptr_gray_sync,  // synced from rd domain

    output wire [ADDR_WIDTH-1:0] wr_addr,           // memory write address
    output reg  [ADDR_WIDTH:0]   wr_ptr_gray,       // exported to rd domain
    output reg                   full
);

    reg  [ADDR_WIDTH:0] wr_ptr_bin;
    wire [ADDR_WIDTH:0] wr_ptr_bin_next;
    wire [ADDR_WIDTH:0] wr_ptr_gray_next;
    wire                full_next;

    // Next binary pointer
    assign wr_ptr_bin_next  = wr_ptr_bin + (wr_en & ~full);

    // Convert next binary -> next gray
    assign wr_ptr_gray_next = wr_ptr_bin_next ^ (wr_ptr_bin_next >> 1);

    // FULL when next wr gray equals rd gray with top 2 bits inverted
    assign full_next = (wr_ptr_gray_next == { ~rd_ptr_gray_sync[ADDR_WIDTH:ADDR_WIDTH-1],
                                                rd_ptr_gray_sync[ADDR_WIDTH-2:0] });

    // Memory address = lower ADDR_WIDTH bits of binary pointer
    assign wr_addr = wr_ptr_bin[ADDR_WIDTH-1:0];

    always @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            wr_ptr_bin  <= {(ADDR_WIDTH+1){1'b0}};
            wr_ptr_gray <= {(ADDR_WIDTH+1){1'b0}};
            full        <= 1'b0;
        end else begin
            wr_ptr_bin  <= wr_ptr_bin_next;
            wr_ptr_gray <= wr_ptr_gray_next;
            full        <= full_next;
        end
    end

endmodule

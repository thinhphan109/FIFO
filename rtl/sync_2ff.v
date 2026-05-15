//==============================================================================
// File         : sync_2ff.v
// Description  : 2-flop synchronizer for clock domain crossing (CDC)
//                Reduces probability of metastability propagation.
//                Should be used ONLY on Gray-coded multi-bit signals
//                or single-bit signals.
//==============================================================================
`timescale 1ns/1ps

module sync_2ff #(
    parameter WIDTH = 5
)(
    input  wire             dest_clk,
    input  wire             dest_rst_n,
    input  wire [WIDTH-1:0] async_in,
    output reg  [WIDTH-1:0] sync_out
);

    reg [WIDTH-1:0] meta_q;

    always @(posedge dest_clk or negedge dest_rst_n) begin
        if (!dest_rst_n) begin
            meta_q   <= {WIDTH{1'b0}};
            sync_out <= {WIDTH{1'b0}};
        end else begin
            meta_q   <= async_in;
            sync_out <= meta_q;
        end
    end

endmodule

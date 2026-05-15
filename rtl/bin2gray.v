//==============================================================================
// File         : bin2gray.v
// Description  : Binary to Gray code converter
//                gray = bin XOR (bin >> 1)
//==============================================================================
`timescale 1ns/1ps

module bin2gray #(
    parameter WIDTH = 5
)(
    input  wire [WIDTH-1:0] bin,
    output wire [WIDTH-1:0] gray
);

    assign gray = bin ^ (bin >> 1);

endmodule

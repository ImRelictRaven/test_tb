`timescale 1ns/1ps

// 320-bit PIPO: 10 words * 32 bits, synchronous reset.
module PIPO (
  input  wire         clk,
  input  wire         reset,
  input  wire [319:0] d_in,
  output reg  [319:0] d_out
);

  always @(posedge clk) begin
    if (reset) d_out <= 320'b0;
    else       d_out <= d_in;
  end

endmodule


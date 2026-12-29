/*
* Rise and fall edge detector
* Pedro Oliveira, 2026
*
*/

module edge_detector (
    input  logic clk,
    input  logic resetn,
    input  logic async_i,
    output logic rise_o,
    output logic fall_o
);

  logic sample_q;

  always_ff @(posedge clk or negedge resetn) begin : Sample
    if (!resetn) begin
      sample_q <= 1'b0;
    end else begin
      sample_q <= async_i;
    end
  end

  assign rise_o = async_i & ~sample_q;
  assign fall_o = ~async_i & sample_q;

endmodule

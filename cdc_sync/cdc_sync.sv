`timescale 1ns / 1ps
/**
*   Single-bit CDC Synchronizer
*   Pedro Oliveira, 2026
*
**/

module cdc_sync #(
    parameter int SYNC_STAGES = 2
) (
    input  logic clk,
    input  logic aresetn,
    input  logic async_i,
    output logic sync_o
);

  logic [SYNC_STAGES-1:0] sync_ff;

  always_ff @(posedge clk or negedge aresetn) begin : Sync
    if (!aresetn) begin
      for (int i = 0; i < SYNC_STAGES; i++) begin
        sync_ff[i] <= 1'b0;
      end
    end else begin
      sync_ff[0] <= async_i;
      for (int i = 1; i < SYNC_STAGES; i++) begin
        sync_ff[i] <= sync_ff[i-1];
      end
    end
  end

  assign sync_o = sync_ff[SYNC_STAGES-1];

endmodule

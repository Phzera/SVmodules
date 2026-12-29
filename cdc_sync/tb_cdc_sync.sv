`timescale 1ns / 1ps
/**
*   TB Single-bit CDC Synchronizer
*   Pedro Oliveira, 2026
**/

module tb_cdc_sync ();

  logic tb_clk;
  logic tb_aresetn;

  logic tb_async_i;
  logic tb_sync_o;

  parameter int SYNC_STAGES = 3;

  // Instantiates the CDC synchronizer
  cdc_sync #(
      .SYNC_STAGES(SYNC_STAGES)
  ) dut (
      .clk(tb_clk),
      .aresetn(tb_aresetn),
      .async_i(tb_async_i),
      .sync_o(tb_sync_o)
  );

  // Clock generation
  always #5 tb_clk = ~tb_clk;

  initial begin
    // Dump waves
    $dumpfile("sim_cdc_sync.vcd");

    // Set time format for simulation output
    $timeformat(-9, 0, " ns", 10);

    $display("CDC synchronizer test bench started");
    $dumpvars(0, tb_cdc_sync);

    // Initialize signals
    tb_clk = 1'b0;
    tb_aresetn = 1'b1;
    tb_async_i = 1'b0;

    // Reset sequence
    #10;
    tb_aresetn = 1'b0;
    #20;
    tb_aresetn = 1'b1;

    // Main test sequence
    #13.333;
    tb_async_i = 1'b1;

    // Wait next 2 positive edges of the clock
    repeat (SYNC_STAGES) @(posedge tb_clk);
    @(negedge tb_clk);

    // Check if the synchronized output is high
    if (tb_sync_o !== 1'b1) begin
      $error("\n [%0t] Error: Synchronized output not high", $time);
    end

    // Set the asynchronous input low
    tb_async_i = 1'b0;

    // Wait next SYNC_STAGES positive edges of the clock
    repeat (SYNC_STAGES) @(posedge tb_clk);
    @(negedge tb_clk);

    // Check if the synchronized output is low
    if (tb_sync_o !== 1'b0) begin
      $error("\n [%0t] Error: Synchronized output not low", $time);
    end

    $display("[%0t] CDC synchronizer test bench completed successfully", $time);
    $finish;
  end

endmodule

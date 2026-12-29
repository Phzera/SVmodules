`timescale 1ns / 1ps
/*
* Testbench Edge Detector
* Author: Pedro Oliveira
*/

module tb_edge_detector ();

  logic tb_clk = 'b0;
  logic tb_resetn = 1'b1;

  logic tb_async_i = 1'b0;
  logic tb_edge_up;
  logic tb_edge_down;

  // Instance of the edge detector
  edge_detector dut (
      .clk(tb_clk),
      .resetn(tb_resetn),
      .async_i(tb_async_i),
      .rise_o(tb_edge_up),
      .fall_o(tb_edge_down)
  );

  // Create clock
  always #5 tb_clk = ~tb_clk;

  initial begin
    // Dump waves
    $dumpfile("sim_edge_detector.vcd");

    $timeformat(-9, 0, " ns", 10);

    $display("Edge detector test bench started");
    $dumpvars(0, tb_edge_detector);

    #10;
    // Reset
    tb_resetn = 1'b0;
    #10;
    tb_resetn = 1'b1;

    // Main test sequence
    #1;

    // No edge expected
    if (tb_edge_up !== 1'b0 || tb_edge_down !== 1'b0) begin
      $fatal(1, "Error: Unexpected edge detected at time %0t", $time);
    end

    // Generate rising edge
    @(negedge tb_clk);
    tb_async_i = 1'b1;

    #1;
    // Check for rising edge detection
    if (tb_edge_up !== 1'b1 || tb_edge_down !== 1'b0) begin
      $fatal(1, "Error: Rising edge not detected at time %0t", $time);
    end
    $display("Rising edge detected successfully at time %0t", $time);

    // Keep the signal high for a few cycles
    repeat (3) @(posedge tb_clk);
    if (tb_edge_up !== 1'b0 || tb_edge_down !== 1'b0) begin
      $fatal(1, "Error: Unexpected edge detected at time %0t", $time);
    end

    // Generate falling edge
    @(negedge tb_clk);
    tb_async_i = 1'b0;

    // Check for falling edge detection
    #1;
    if (tb_edge_up !== 1'b0 || tb_edge_down !== 1'b1) begin
      $fatal(1, "Error: Falling edge not detectected at time %0t", $time);
    end
    $display("Falling edge detected successfully at time %0t", $time);

    // Keep the signal low for a few cycles
    repeat (3) @(posedge tb_clk);
    if (tb_edge_up !== 1'b0 || tb_edge_down !== 1'b0) begin
      $fatal(1, "Error: Unexpected edge detected at time %0t", $time);
    end

    #20;
    $display("All tests passed successfully.");
    $finish;
  end

endmodule

`timescale 1ns / 1ps

module tb_sync_fifo;

  localparam int WIDTH = 8;
  localparam int DEPTH = 16;

  logic clk;
  logic rst_n;
  logic wr_en;
  logic rd_en;
  logic [WIDTH-1:0] din;
  logic [WIDTH-1:0] dout;
  logic full;
  logic empty;
  logic [$clog2(DEPTH+1)-1:0] count;

  sync_fifo #(
      .WIDTH(WIDTH),
      .DEPTH(DEPTH)
  ) dut (
      .clk  (clk),
      .rst_n(rst_n),
      .wr_en(wr_en),
      .rd_en(rd_en),
      .din  (din),
      .dout (dout),
      .full (full),
      .empty(empty),
      .count(count)
  );

  always #5 clk = ~clk;

  initial begin

    $display("sync_fifo test bench started");
    $dumpfile("tb_sync_fifo.vcd");
    $dumpvars(0, tb_sync_fifo);

    clk   = 0;
    rst_n = 0;
    wr_en = 0;
    rd_en = 0;
    din   = '0;

    repeat (3) @(posedge clk);
    rst_n = 1;

    @(posedge clk);
    if (!empty) begin
      $fatal(1, "FIFO should be empty after reset");
    end

    wr_en = 1;
    for (int i = 0; i < DEPTH; i++) begin
      din = i;
      $display("Writing %0d to FIFO", din);
      @(posedge clk);
    end
    wr_en = 0;

    @(posedge clk);
    if (!full) begin
      $fatal(1, "FIFO should report full after %0d writes", DEPTH);
    end

    repeat (2) @(posedge clk);  // We dont need to rush the reads, just check the output values

    rd_en = 1;

    for (int i = 0; i < DEPTH; i++) begin
      #1;
      if (dout !== i[WIDTH-1:0]) begin
        $fatal(1, "Mismatch at read %0d: expected %0d, got %0d", i, i[WIDTH-1:0], dout);
      end else begin
        $display("Reading from FIFO, expected %0d, got %0d", i, dout);
      end

      @(posedge clk);
    end
    rd_en = 0;

    @(posedge clk);
    if (!empty) begin
      $fatal(1, "FIFO should be empty after draining");
    end

    $display("sync_fifo test passed");
    $finish;
  end

endmodule

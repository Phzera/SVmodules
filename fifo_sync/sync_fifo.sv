module sync_fifo #(
    parameter int WIDTH = 8,
    parameter int DEPTH = 16
) (
    input  logic                       clk,
    input  logic                       rst_n,
    input  logic                       wr_en,
    input  logic                       rd_en,
    input  logic [          WIDTH-1:0] din,
    output logic [          WIDTH-1:0] dout,
    output logic                       full,
    output logic                       empty,
    output logic [$clog2(DEPTH+1)-1:0] count
);

  localparam int ADDR_WIDTH  = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
  localparam int COUNT_WIDTH = (DEPTH <= 1) ? 1 : $clog2(DEPTH + 1);

  logic [WIDTH-1:0] mem[DEPTH];  // Memory array for FIFO storage
  logic [ADDR_WIDTH-1:0] wr_ptr;
  logic [ADDR_WIDTH-1:0] rd_ptr;
  logic [COUNT_WIDTH-1:0] next_count;

  always_comb begin
    next_count = count;

    if (wr_en && (count < DEPTH)) begin
      next_count = count + 1'b1;
    end

    if (rd_en && (count > 0)) begin
      next_count = next_count - 1'b1;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      wr_ptr <= '0;
      rd_ptr <= '0;
      count  <= '0;
      dout   <= '0;
      full   <= 1'b0;
      empty  <= 1'b1;
    end else begin
      if (wr_en && (count < DEPTH)) begin
        mem[wr_ptr] <= din;
        if (wr_ptr == DEPTH - 1) begin
          wr_ptr <= '0;
        end else begin
          wr_ptr <= wr_ptr + 1'b1;
        end
      end

      if (rd_en && (count > 0)) begin
        dout <= mem[rd_ptr];
        if (rd_ptr == DEPTH - 1) begin
          rd_ptr <= '0;
        end else begin
          rd_ptr <= rd_ptr + 1'b1;
        end
      end

      count <= next_count;
      empty <= (next_count == 0);
      full  <= (next_count == DEPTH);
    end
  end

endmodule

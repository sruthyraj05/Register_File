// 32 x 32, 3-read / 2-write processor register file.
// Reads are asynchronous. Writes are synchronous to clk_i.
// Same-cycle collision priority: write port 0 wins over write port 1.
module register_file_3r2w #(
  parameter int ADDR_W = 5,
  parameter int DATA_W = 32,
  parameter int DEPTH  = 1 << ADDR_W
) (
  input  logic                   clk_i,
  input  logic                   rst_ni,

  input  logic                   we0_i,
  input  logic [ADDR_W-1:0]      waddr0_i,
  input  logic [DATA_W-1:0]      wdata0_i,
  input  logic                   we1_i,
  input  logic [ADDR_W-1:0]      waddr1_i,
  input  logic [DATA_W-1:0]      wdata1_i,

  input  logic [ADDR_W-1:0]      raddr0_i,
  input  logic [ADDR_W-1:0]      raddr1_i,
  input  logic [ADDR_W-1:0]      raddr2_i,
  output logic [DATA_W-1:0]      rdata0_o,
  output logic [DATA_W-1:0]      rdata1_o,
  output logic [DATA_W-1:0]      rdata2_o
);

  logic [DATA_W-1:0] mem [0:DEPTH-1];
  integer i;

  // Port 0 has priority for a same-address write. x0 is never writable.
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      for (i = 0; i < DEPTH; i++) mem[i] <= '0;
    end else begin
      if (we1_i && (waddr1_i != '0)) mem[waddr1_i] <= wdata1_i;
      if (we0_i && (waddr0_i != '0)) mem[waddr0_i] <= wdata0_i;
    end
  end

  // Combinational read path with write-through forwarding. The ordering of
  // these conditions implements x0 constant-zero and port-0-over-port-1.
  function automatic logic [DATA_W-1:0] read_with_bypass(
    input logic [ADDR_W-1:0] raddr
  );
    if (raddr == '0) begin
      read_with_bypass = '0;
    end else if (we0_i && (waddr0_i == raddr) && (waddr0_i != '0)) begin
      read_with_bypass = wdata0_i;
    end else if (we1_i && (waddr1_i == raddr) && (waddr1_i != '0)) begin
      read_with_bypass = wdata1_i;
    end else begin
      read_with_bypass = mem[raddr];
    end
  endfunction

  always_comb begin
    rdata0_o = read_with_bypass(raddr0_i);
    rdata1_o = read_with_bypass(raddr1_i);
    rdata2_o = read_with_bypass(raddr2_i);
  end

`ifdef ASSERTIONS
  // Architectural invariants. Disable these during reset/X-propagation.
  assert property (@(posedge clk_i) disable iff (!rst_ni)
    mem[0] == '0);
  assert property (@(posedge clk_i) disable iff (!rst_ni)
    (we0_i && (waddr0_i == '0)) |-> (mem[0] == '0));
`endif
endmodule

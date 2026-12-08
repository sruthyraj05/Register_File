`timescale 1ns/1ps
module tb_register_file_3r2w;
  localparam int AW = 5;
  localparam int DW = 32;
  logic clk = 0, rst_n = 0;
  logic we0, we1;
  logic [AW-1:0] wa0, wa1, ra0, ra1, ra2;
  logic [DW-1:0] wd0, wd1, rd0, rd1, rd2;

  always #5 clk = ~clk;
  register_file_3r2w dut (
    .clk_i(clk), .rst_ni(rst_n), .we0_i(we0), .waddr0_i(wa0), .wdata0_i(wd0),
    .we1_i(we1), .waddr1_i(wa1), .wdata1_i(wd1), .raddr0_i(ra0),
    .raddr1_i(ra1), .raddr2_i(ra2), .rdata0_o(rd0), .rdata1_o(rd1), .rdata2_o(rd2));

  task automatic check(input string name, input logic [DW-1:0] got, exp);
    if (got !== exp) $fatal(1, "%s: got %h expected %h", name, got, exp);
  endtask

  initial begin
    we0=0; we1=0; wa0='0; wa1='0; wd0='0; wd1='0; ra0='0; ra1='0; ra2='0;
    repeat (2) @(posedge clk);
    rst_n = 1;

    // Two independent writes.
    @(negedge clk); we0=1; wa0=5; wd0=32'h1111_0005; we1=1; wa1=7; wd1=32'h2222_0007;
    @(posedge clk); #1; we0=0; we1=0;
    ra0=5; ra1=7; ra2=0; #1;
    check("read port 0", rd0, 32'h1111_0005); check("read port 1", rd1, 32'h2222_0007); check("x0", rd2, '0);

    // Same-address write collision: port 0 must win, including bypass.
    @(negedge clk); we0=1; wa0=9; wd0=32'hAAAA_AAAA; we1=1; wa1=9; wd1=32'hBBBB_BBBB; ra0=9;
    #1; check("port-0 bypass priority", rd0, 32'hAAAA_AAAA);
    @(posedge clk); #1; we0=0; we1=0; check("stored priority", rd0, 32'hAAAA_AAAA);

    // x0 cannot be changed and always reads zero.
    @(negedge clk); we0=1; wa0=0; wd0='1; ra0=0; #1; check("x0 bypass", rd0, '0);
    @(posedge clk); #1; we0=0; check("x0 stored", rd0, '0);
    $display("PASS: register_file_3r2w smoke test");
    $finish;
  end
endmodule


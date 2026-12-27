// Self-checking: prints PASS or FAIL lines and exits nonzero on failure.
module tb_top;

  localparam int unsigned HALF = 4;  // shrink 50M-cycle blink to 4 cycles

  logic clk;
  logic btnC;
  logic [15:0] sw;
  logic [15:0] led;
  logic [3:0] an;
  int errors = 0;

  top #(.HALF_PERIOD(HALF)) dut (.*);

  initial clk = 1'b0;
  always #5 clk = ~clk;  // 100 MHz

  task automatic check(input logic cond, input string msg);
    if (!cond) begin
      $display("  FAIL %s (led=%h an=%b)", msg, led, an);
      errors++;
    end
  endtask

  initial begin
    if ($test$plusargs("dump")) begin
      $dumpfile("build/tb_top.vcd");
      $dumpvars(0, tb_top);
    end

    btnC = 1'b1;
    sw   = 16'h25C3;  // sw[15] low: blink runs
    repeat (2) @(posedge clk);
    btnC = 1'b0;
    #1;
    check(led[14:0] == sw[14:0], "switches mirror to led[14:0]");
    check(led[15] == 1'b0, "blink low after reset");
    check(an == 4'b1111, "7-seg blanked");

    repeat (HALF) @(posedge clk);
    #1 check(led[15] == 1'b1, "blink high after HALF cycles");
    repeat (HALF) @(posedge clk);
    #1 check(led[15] == 1'b0, "blink low after 2*HALF cycles");

    sw = 16'hFFFF;  // sw[15] = pause
    #1 check(led[14:0] == 15'h7FFF, "switch change is combinational");
    repeat (3 * HALF) @(posedge clk);
    #1 check(led[15] == 1'b0, "blink held while sw[15] is up");

    if (errors == 0) $display("=== PASS tb_top");
    else $fatal(1, "=== FAIL tb_top: %0d errors", errors);
    $finish;
  end

endmodule

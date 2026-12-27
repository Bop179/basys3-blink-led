// Self-checking: prints PASS or FAIL lines and exits nonzero on failure.

module tb_blinky;
  localparam int LedBit = 2;
  localparam int HalfPeriodCycles = 2 ** LedBit;
  logic clk;
  logic led;

  blinky #(
      .LedBit(LedBit)
  ) dut (
      .clk(clk),
      .led(led)
  );

  always #5 clk = ~clk;

  initial begin
    clk = 0;
    if ($test$plusargs("dump")) begin
      $dumpfile("build/tb_blinky.vcd");
      $dumpvars(0, tb_blinky);
    end
    repeat (HalfPeriodCycles - 1) @(negedge clk);
    if (led !== 1'b0) $fatal(1, "LED on too early");
    @(negedge clk);
    if (led !== 1'b1) $fatal(1, "LED not on");
    repeat (HalfPeriodCycles - 1) @(negedge clk);
    if (led !== 1'b1) $fatal(1, "LED not on");
    @(negedge clk);
    if (led !== 1'b0) $fatal(1, "LED on too early");
    $finish;
  end

endmodule

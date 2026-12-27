// Basys 3 smoke test: sw[14:0] drive LEDs, LED15 blinks at 1 Hz,
// sw[15] pauses the blink, btnC resets.
// If this works on the board, clock, I/O pins and the whole flow are good.
module top #(
    parameter int unsigned HALF_PERIOD = 50_000_000  // 100 MHz clk -> 1 Hz blink
) (
    input  logic        clk,
    input  logic        btnC,
    input  logic [15:0] sw,
    output logic [15:0] led,
    output logic [ 3:0] an    // 7-seg anodes, active low
);

  localparam int unsigned W = $clog2(HALF_PERIOD);
  localparam logic [W-1:0] LAST = W'(HALF_PERIOD - 1);

  logic [W-1:0] cnt;
  logic blink;

  always_ff @(posedge clk) begin
    if (btnC) begin
      cnt   <= '0;
      blink <= 1'b0;
    end else if (sw[15]) begin
      // paused: hold cnt and blink
    end else if (cnt == LAST) begin
      cnt   <= '0;
      blink <= ~blink;
    end else begin
      cnt <= cnt + 1'b1;
    end
  end

  assign led = {blink, sw[14:0]};
  assign an  = 4'b1111;  // display off; floating anodes show ghost segments

endmodule

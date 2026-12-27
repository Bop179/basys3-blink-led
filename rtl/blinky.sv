// Make U16 led blink
module blinky #(
    parameter int LedBit = 23
) (
    input  logic clk,  // 100 MHz clk from basys 3
    output logic led   // Connect to one led
);

  reg [LedBit:0] counter = 0;  // 24 bit counter for clock division

  always_ff @(posedge clk) begin
    counter <= counter + 1;
  end

  assign led = counter[LedBit];  // blink rate depends on bit position

endmodule

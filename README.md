## Blink LED

Make U16 LED of Basys 3 blink.

Runs a flip flop loop that increments a counter that is a register of size LedBit + 1 (where LedBit defaults to 23, giving a 24-bit counter).
The LED is turned on when the MSB is 1. Under a 100 MHz clock from the Basys 3, the LED has a period of 168 ms

# How to run it

SystemVerilog for a Digilent Basys 3, developed
entirely on an Apple Silicon Mac: simulate, lint, build the bitstream with the
open-source openXC7 flow, and flash.

```bash
make sim      # Verilator, self-checking testbench -> "=== PASS tb_top"
make lint     # verilator -Wall + Verible
make oss-bit  # yosys -> nextpnr-xilinx -> build/top.bit   (~12 s)
make flash    # load into the FPGA over USB (lost on power-off)
make flash-persist   # write to the board's SPI flash instead
make wave     # VCD in Surfer
```

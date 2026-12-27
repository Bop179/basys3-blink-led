# Basys 3 (xc7a35tcpg236-1). Pins copied from Digilent's Basys-3-Master.xdc:
# https://github.com/Digilent/digilent-xdc/blob/master/Basys-3-Master.xdc
# Add more ports from that file as blinky.sv grows (seg/dp, btnU/L/R/D, RsRx/RsTx).

set_property -dict { PACKAGE_PIN W5   IOSTANDARD LVCMOS33 } [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

set_property -dict { PACKAGE_PIN U16  IOSTANDARD LVCMOS33 } [get_ports led]

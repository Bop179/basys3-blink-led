# Vivado non-project build:  vivado -mode batch -nojournal -source build.tcl
set part xc7a35tcpg236-1
set top  top
file mkdir build

read_verilog -sv [glob rtl/*.sv]
read_xdc xdc/basys3.xdc

synth_design -top $top -part $part
opt_design
place_design
route_design

report_timing_summary -file build/timing.rpt
report_utilization    -file build/util.rpt

# A bitstream that misses timing "works" until it doesn't; refuse to write one.
set wns [get_property SLACK [get_timing_paths -max_paths 1 -nworst 1 -setup]]
if {$wns ne "" && $wns < 0} { error "timing failed: WNS = $wns ns (see build/timing.rpt)" }

write_bitstream -force build/$top.bit

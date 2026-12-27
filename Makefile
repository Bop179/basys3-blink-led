# basys3-sv -- SystemVerilog on a Basys 3 from an Apple Silicon Mac
#
#   make sim         Verilator: build + run tb/tb_<TOP>.sv          (default)
#   make wave        sim with VCD dump, open in Surfer
#   make lint        Verilator -Wall lint + Verible style lint
#   make synth       Yosys synth_xilinx: quick LUT/FF count, no Vivado needed
#   make oss-bit     open-source build on this Mac (openXC7 via Apio)
#   make timing      show final nextpnr clock frequencies after routing
#   make bit         Vivado build (wherever `vivado` is on PATH)
#   make remote-bit  rsync to ececomp, build there, copy build/top.bit back
#   make flash       load build/top.bit into FPGA RAM (lost on power-off)
#   make flash-persist  write it to the board's SPI flash instead
#   make clean

TOP   ?= blinky
XDC   ?= xdc/basys3.xdc
RTL   := $(wildcard rtl/*.sv)
TB    := tb/tb_$(TOP).sv
BUILD := build
BIT   := $(BUILD)/$(TOP).bit

REMOTE     ?= ececomp
REMOTE_DIR ?= fpga/basys3-sv
# Prefix for the remote shell, e.g. "module load vivado &&" or
# "source /opt/Xilinx/Vivado/2024.2/settings64.sh &&" once you know which.
VIVADO_ENV ?=

# openXC7 (yosys + nextpnr-xilinx + prjxray), installed by `apio packages install`.
PART    := xc7a35tcpg236-1
OXC7    ?= $(HOME)/.apio/packages/openxc7
OXC7_DB := $(OXC7)/share/nextpnr/external/prjxray-db/artix7
CHIPDB  := $(OXC7)/chipdb/xc7a35tcpg236.bin

VFLAGS := --binary --timing --timescale 1ns/1ps -Wall -Wno-DECLFILENAME \
          -Mdir $(BUILD)/obj --top-module tb_$(TOP)

.PHONY: sim wave lint synth oss-bit timing bit remote-bit flash flash-persist clean

sim: | $(BUILD)
	@verilator $(VFLAGS) $(RTL) $(TB) >$(BUILD)/verilator.log 2>&1 \
	  || { cat $(BUILD)/verilator.log; exit 1; }
	@$(BUILD)/obj/Vtb_$(TOP)

wave: | $(BUILD)
	@verilator $(VFLAGS) --trace $(RTL) $(TB) >$(BUILD)/verilator.log 2>&1 \
	  || { cat $(BUILD)/verilator.log; exit 1; }
	@$(BUILD)/obj/Vtb_$(TOP) +dump
	@surfer $(BUILD)/tb_$(TOP).vcd

lint:
	@verilator --lint-only -Wall --top-module $(TOP) $(RTL)
	@verible-verilog-lint --rules_config .rules.verible_lint $(RTL) $(TB)
	@echo "lint clean"

synth: | $(BUILD)
	@yosys -q -p "read_verilog -sv $(RTL); synth_xilinx -family xc7 -top $(TOP); \
	              tee -o $(BUILD)/yosys_stat.txt stat" >/dev/null
	@grep -E '^ +[0-9]+ +(cells|.*(LUT|FD|CARRY))' $(BUILD)/yosys_stat.txt \
	  || cat $(BUILD)/yosys_stat.txt

# .DELETE_ON_ERROR: a half-written .bit flashes "fine" and does nothing.
.DELETE_ON_ERROR:

oss-bit: $(BIT)

timing: $(BUILD)/$(TOP).fasm
	@awk '/Max frequency for clock/ { report[$$6] = $$0 } \
	      END { if (!length(report)) exit 1; for (clock in report) print report[clock] }' \
	      $(BUILD)/nextpnr.log

$(BUILD)/$(TOP).json: $(RTL) | $(BUILD)
	yosys -q -l $(BUILD)/yosys.log -p "read_verilog -sv $(RTL); \
	  synth_xilinx -flatten -abc9 -family xc7 -top $(TOP); write_json $@"

$(BUILD)/$(TOP).fasm: $(BUILD)/$(TOP).json $(XDC)
	$(OXC7)/bin/nextpnr-xilinx --chipdb $(CHIPDB) --xdc $(XDC) \
	  --json $< --fasm $@ -l $(BUILD)/nextpnr.log -q

$(BIT): $(BUILD)/$(TOP).fasm
	$(OXC7)/bin/fasm2frames --part $(PART) --db-root $(OXC7_DB) $< > $(BUILD)/$(TOP).frames
	$(OXC7)/bin/xc7frames2bit --part_file $(OXC7_DB)/$(PART)/part.yaml --part_name $(PART) \
	  --frm_file $(BUILD)/$(TOP).frames --output_file $@

bit:
	vivado -mode batch -nojournal -nolog -source build.tcl

remote-bit:
	ssh $(REMOTE) 'mkdir -p $(REMOTE_DIR)'
	rsync -az --delete --exclude build --exclude .git ./ $(REMOTE):$(REMOTE_DIR)/
	ssh $(REMOTE) 'cd $(REMOTE_DIR) && $(VIVADO_ENV) vivado -mode batch -nojournal -nolog -source build.tcl'
	@mkdir -p $(BUILD)
	scp '$(REMOTE):$(REMOTE_DIR)/build/{$(TOP).bit,timing.rpt,util.rpt}' $(BUILD)/

flash:
	openFPGALoader -b basys3 $(BIT)

flash-persist:
	openFPGALoader -b basys3 -f $(BIT)

$(BUILD):
	@mkdir -p $(BUILD)

clean:
	rm -rf $(BUILD) .Xil

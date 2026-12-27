# basys3-sv

SystemVerilog for a Digilent Basys 3 (Artix-7 `xc7a35tcpg236-1`), developed
entirely on an Apple Silicon Mac: simulate, lint, build the bitstream with the
open-source openXC7 flow, and flash. No Vivado, no VPN.

```bash
make sim      # Verilator, self-checking testbench -> "=== PASS tb_top"
make lint     # verilator -Wall + Verible
make oss-bit  # yosys -> nextpnr-xilinx -> build/top.bit   (~12 s)
make flash    # load into the FPGA over USB (lost on power-off)
make flash-persist   # write to the board's SPI flash instead
make wave     # VCD in Surfer
```

## New project

This repo is a GitHub template. Start each design in its own repo:

```bash
cd ~/Documents/GitHub && gh repo create Bop179/<name> --template Bop179/basys3-sv --public --clone
```

Use `--private` instead of `--public` for class work. To build a submodule on
its own, give it a testbench `tb/tb_<module>.sv` and run `make sim TOP=<module>`.

## Starter design

The starter `rtl/top.sv` is a smoke test: `sw[14:0]` mirror to the LEDs,
LED15 blinks at 1 Hz, `sw[15]` pauses it, and `btnC` resets it. Once it works on the
board, every link in the chain is proven. New ports come from Digilent's
[master XDC](https://github.com/Digilent/digilent-xdc/blob/master/Basys-3-Master.xdc)
and go into `xdc/basys3.xdc`.

## Toolchain

| Step | Tool | Install |
|---|---|---|
| sim, lint | Verilator 5, Verible | `brew install verilator`; Verible from its [GitHub releases](https://github.com/chipsalliance/verible/releases) (not in Homebrew) |
| synth | Yosys | `brew install yosys` |
| place, route, bitstream | openXC7 (nextpnr-xilinx, prjxray) | Apio, see below |
| flash | openFPGALoader | `brew install openfpgaloader` |

openXC7 comes from [Apio](https://github.com/FPGAwars/apio)'s prebuilt package:

```bash
python3 -m venv ~/.venvs/apio && ~/.venvs/apio/bin/pip install apio
~/.venvs/apio/bin/apio packages install      # downloads every package; only openxc7 is used,
                                             # so you can stop it once openxc7 shows OK
```

The chip database (`~/.apio/packages/openxc7/chipdb/xc7a35tcpg236.bin`) is
downloaded on first use. It must come from the same release as the package, so
reinstall both together.

**Known limits of the open flow:** no Vivado IP (Clocking Wizard, MIG, ILA).
Instantiate `MMCME2_BASE`/`PLLE2_BASE` directly for other clocks. nextpnr ignores
the `[current_design]` config lines in the XDC (they only matter to Vivado), and
its timing report is less thorough than Vivado's. Read the "Max frequency" lines
in `build/nextpnr.log`.

## Vivado fallback

`make bit` (local) and `make remote-bit` (ececomp) run `build.tcl` if you ever
get Vivado. ececomp has none available today: it isn't on PATH, there's no module
for it, and `/package/eda` needs the `cae` group. Your 19.6 GB home quota is too
small to install it yourself, so you'd have to ask ECN.

Off campus, ececomp needs the Purdue VPN through the **Cisco Secure Client
app**, not the `vpn` CLI. While it's connected, your Mac can't resolve DNS through
the WireGuard tunnel's AdGuard, so disconnect when you're done.

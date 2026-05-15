#!/bin/bash
# Run async FIFO simulation with Icarus Verilog
# Requires: iverilog, gtkwave (optional)

set -e

cd "$(dirname "$0")/.."

echo "=== Compiling RTL + testbench ==="
iverilog -g2012 -o sim/async_fifo.vvp \
    rtl/fifo_mem.v \
    rtl/bin2gray.v \
    rtl/sync_2ff.v \
    rtl/wr_ctrl.v \
    rtl/rd_ctrl.v \
    rtl/async_fifo.v \
    tb/tb_async_fifo.v

echo "=== Running simulation ==="
vvp sim/async_fifo.vvp

echo "=== Waveform saved to async_fifo.vcd ==="
echo "Open with: gtkwave async_fifo.vcd"

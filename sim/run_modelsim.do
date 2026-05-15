# ModelSim/Questa simulation script
# Usage: vsim -do run_modelsim.do

if {[file exists work]} {
    vdel -all
}
vlib work

# Compile (paths relative to fifo_project/)
vlog -sv ../rtl/fifo_mem.v
vlog -sv ../rtl/bin2gray.v
vlog -sv ../rtl/sync_2ff.v
vlog -sv ../rtl/wr_ctrl.v
vlog -sv ../rtl/rd_ctrl.v
vlog -sv ../rtl/async_fifo.v
vlog -sv ../tb/tb_async_fifo.v

# Simulate
vsim -voptargs="+acc" tb_async_fifo

# Waveforms
add wave -divider "Write Domain"
add wave sim:/tb_async_fifo/wr_clk
add wave sim:/tb_async_fifo/wr_rst_n
add wave sim:/tb_async_fifo/wr_en
add wave -hex sim:/tb_async_fifo/wr_data
add wave sim:/tb_async_fifo/full

add wave -divider "Read Domain"
add wave sim:/tb_async_fifo/rd_clk
add wave sim:/tb_async_fifo/rd_rst_n
add wave sim:/tb_async_fifo/rd_en
add wave -hex sim:/tb_async_fifo/rd_data
add wave sim:/tb_async_fifo/empty

add wave -divider "Internal Pointers"
add wave -hex sim:/tb_async_fifo/dut/wr_ptr_gray
add wave -hex sim:/tb_async_fifo/dut/rd_ptr_gray
add wave -hex sim:/tb_async_fifo/dut/wr_ptr_gray_sync
add wave -hex sim:/tb_async_fifo/dut/rd_ptr_gray_sync

run -all
wave zoom full

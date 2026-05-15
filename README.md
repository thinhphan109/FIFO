# Asynchronous FIFO - Đồ án Thiết kế hệ thống vi mạch số

## 1. Tổng quan

Đề tài thiết kế một **Asynchronous FIFO** (FIFO bất đồng bộ) bằng Verilog HDL theo phương pháp chuẩn của paper:

> **Clifford E. Cummings**, "Simulation and Synthesis Techniques for Asynchronous FIFO Design", Sunburst Design 2002.

### Đặc điểm

- 2 clock domain độc lập (`wr_clk` ≠ `rd_clk`)
- Pointer mã hóa **Gray code** + **synchronizer 2-flop** chống metastability
- Cờ `full` / `empty` chính xác cho cả 2 domain
- Parameterizable: `DATA_WIDTH`, `ADDR_WIDTH` (depth = 2^ADDR_WIDTH)

## 2. Cấu trúc thư mục

```
fifo_project/
├── rtl/
│   ├── fifo_mem.v       # Dual-port memory
│   ├── bin2gray.v       # Binary -> Gray converter
│   ├── sync_2ff.v       # 2-flop CDC synchronizer
│   ├── wr_ctrl.v        # Write pointer + full logic
│   ├── rd_ctrl.v        # Read pointer + empty logic
│   └── async_fifo.v     # Top integration
├── tb/
│   └── tb_async_fifo.v  # Testbench (2 clock domains)
├── sim/
│   ├── run_icarus.sh    # Icarus Verilog script
│   └── run_modelsim.do  # ModelSim/Questa script
└── README.md
```

## 3. Sơ đồ khối

```
        wr_clk                              rd_clk
          |                                   |
     +----v----+                         +----v----+
     | wr_ctrl |                         | rd_ctrl |
     +----+----+                         +----+----+
          | wr_ptr_gray         rd_ptr_gray   |
          +-------> sync_2ff         sync_2ff <+
                       |                |
                       v (rd domain)    v (wr domain)
                  empty logic      full logic
                       |                |
                       +------+---------+
                              |
                          fifo_mem (dual-port RAM)
```

## 4. Cách chạy mô phỏng

### Option A: Icarus Verilog (free, đa nền tảng)

```bash
cd fifo_project
bash sim/run_icarus.sh
gtkwave async_fifo.vcd
```

### Option B: ModelSim / Questa

```bash
cd fifo_project/sim
vsim -do run_modelsim.do
```

### Option C: Vivado Simulator

Tạo project Vivado, add các file `.v` trong `rtl/` + `tb/`, set `tb_async_fifo` làm top simulation, chạy Run Simulation.

## 5. Kết quả testbench mong đợi

```
=== Reset deasserted ===
--- Test 1: Fill FIFO until FULL ---
[t] WR data=0xA0 (idx=0)
...
[t] WR BLOCKED (full)
PASS: FIFO is FULL as expected

--- Test 2: Drain FIFO until EMPTY ---
[t] RD data=0xA0 (idx=0) OK
...
PASS: FIFO is EMPTY as expected

--- Test 3: Concurrent random write/read ---
...
=== ALL TESTS PASSED ===
```

## 6. Kế hoạch thực hiện 3 tuần

### Tuần 1: Lý thuyết + thiết kế

- [ ] Đọc paper Cummings 2002
- [ ] Hiểu CDC, metastability, Gray code
- [ ] Vẽ block diagram + state diagram

### Tuần 2: Code RTL

- [ ] fifo_mem, bin2gray, sync_2ff
- [ ] wr_ctrl, rd_ctrl
- [ ] async_fifo top

### Tuần 3: Verification + báo cáo

- [ ] Chạy testbench, verify waveform
- [ ] Synthesis trên Vivado/Quartus
- [ ] Viết báo cáo + slide

## 7. Phân chia công việc

| Người | Task                                  |
| ----- | ------------------------------------- |
| **A** | wr_ctrl + bin2gray + sync_2ff         |
| **B** | rd_ctrl + fifo_mem + async_fifo top   |
| **C** | testbench + synthesis + báo cáo/slide |

## 8. Câu hỏi reviewer hay hỏi

1. Tại sao dùng Gray code thay vì binary cho pointer qua CDC?
2. Synchronizer 2-flop hoạt động thế nào? Tại sao 2 flop là đủ?
3. Tại sao pointer cần `ADDR_WIDTH+1` bit thay vì `ADDR_WIDTH`?
4. Phân biệt empty và full khi pointer trùng nhau như thế nào?
5. MTBF (Mean Time Between Failure) của synchronizer là gì?
6. Tại sao tính `full_next` từ `wr_ptr_gray_next` mà không phải `wr_ptr_gray`?
7. So sánh sync FIFO vs async FIFO: khi nào dùng cái nào?
8. FWFT (First-Word Fall-Through) FIFO khác gì standard FIFO?

## 9. Tham khảo

- Cummings, C.E. (2002). _Simulation and Synthesis Techniques for Asynchronous FIFO Design_. Sunburst Design.
- Xilinx UG974 - 7 Series FPGAs Memory Resources
- Altera AN545 - Design Guidelines for Implementing FIFOs

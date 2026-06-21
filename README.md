# Single-Cycle RISC-V RV32I in Verilog

A complete single-cycle RISC-V (RV32I) processor implemented in Verilog, targeting the Xilinx Spartan-7 (xc7s50) FPGA on the Digilent Arty S7-50 board.

## Overview

This project implements a 32-bit single-cycle RISC-V datapath that fetches, decodes, and executes one instruction per clock cycle. The design is fully synthesizable and can be programmed onto an Arty S7-50 board via Xilinx Vivado.

### Datapath Architecture

```
PC ──► Instruction Memory ──► Decode ──► Register File
                                  ├──► Immediate Generator
                                  ├──► Main Controller
                                  └──► ALU Control

[A-mux]  PC / RD1   ──►┐
                        ├──► ALU ──► Data Memory / WB-Mux ──► Register File Write
[B-mux]  RD2 / Imm  ──►┘

PC-next = Branch Target | JAL Target | JALR Target | PC+4
```

## Supported Instructions (RV32I Subset)

| Type   | Instructions                                               |
|--------|------------------------------------------------------------|
| R-type | ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU           |
| I-type | ADDI, ANDI, ORI, XORI, SLTI, SLTIU, SLLI, SRLI, SRAI      |
| Load   | LW                                                         |
| Store  | SW                                                         |
| Branch | BEQ                                                        |
| Jump   | JAL, JALR                                                  |

## Project Structure

```
├── xc7s50_riscv/                  # FPGA-ready project (recommended)
│   ├── src/                       # Design source files
│   │   ├── ALU.v                  # 32-bit ALU (10 operations)
│   │   ├── ALUControl.v           # ALU control decoder
│   │   ├── Adder.v                # PC+4 incrementer
│   │   ├── DataMemory.v           # 512-word synchronous data memory
│   │   ├── ImmediateGeneration.v  # Sign-extension for all RV32I formats
│   │   ├── InstructionMemory.v    # 512-word ROM with sample program
│   │   ├── MUX.v                  # 2-to-1 parameterized MUX
│   │   ├── MUX1.v                 # 3-to-1 MUX for write-back selection
│   │   ├── MainController.v       # Main control unit (opcode decoder)
│   │   ├── PCCounter.v            # PC register with synchronous reset
│   │   ├── Registerfile.v         # 32×32 register file (x0 hardwired to 0)
│   │   ├── add.v                  # Branch target adder
│   │   ├── shift.v                # 1-bit left shifter (branch offset)
│   │   ├── architecture.v         # Full datapath integration (top-level core)
│   │   └── top.v                  # FPGA wrapper (clock divider, LED I/O)
│   ├── tb/                        # Testbenches
│   │   ├── tb_ALU.v               # ALU unit test (all 10 ops)
│   │   ├── tb_ALUControl.v        # ALU control decode test
│   │   ├── tb_MainController.v    # Control signal truth table test
│   │   ├── tb_Registerfile.v      # Register file read/write test
│   │   ├── tb_ImmediateGeneration.v # Immediate format test (5 types)
│   │   ├── tb_DataMemory.v        # Data memory read/write test
│   │   ├── tb_PCCounter.v         # PC reset and load test
│   │   └── tb_architecture.v      # Full system integration test
│   ├── constraints/
│   │   └── xc7s50_riscv.xdc       # Vivado XDC pin constraints for Arty S7-50
│   └── README.md                  # Detailed sub-project documentation
│
├── *.v                            # Original source files (root-level copies)
└── README.md                      # This file
```

> **Note:** The `xc7s50_riscv/` directory contains the improved and fully FPGA-ready version with testbenches and constraints. The root-level `.v` files are the original sources.

## Module Descriptions

| Module | Description |
|--------|-------------|
| `architecture` | Top-level datapath — connects all submodules into a complete single-cycle CPU |
| `top` | FPGA I/O wrapper — clock divider, LED outputs, switch inputs for Arty S7-50 |
| `ALU` | 32-bit ALU supporting AND, OR, ADD, SUB, SLL, SLT, SLTU, XOR, SRL, SRA |
| `ALUControl` | Decodes ALUOp + funct3/funct7 into 4-bit ALU control signals |
| `MainController` | Decodes 7-bit opcode into datapath control signals |
| `Registerfile` | 32 registers × 32 bits, dual-read, single-write, x0 hardwired to zero |
| `InstructionMemory` | 512-word ROM pre-loaded with a sample RV32I program |
| `DataMemory` | 512-word synchronous read/write data memory |
| `ImmediateGeneration` | Generates sign-extended immediates for I, S, B, U, and J formats |
| `PCCounter` | Program counter register with synchronous reset |
| `MUX` / `MUX1` | Parameterized 2-to-1 and 3-to-1 multiplexers |
| `Adder` | Computes PC+4 |
| `add` | Computes branch target (PC + shifted immediate) |
| `shift` | 1-bit left shift for branch offset alignment |

## Target Hardware

| Field | Value |
|-------|-------|
| Part | xc7s50csga324-1 |
| Family | Xilinx Spartan-7 |
| Board | Digilent Arty S7-50 |
| Clock | 12 MHz (pin E3) |
| Speed Grade | -1 |
| Package | csga324 |

### FPGA Board I/O Mapping

| Signal | Pin | Function |
|--------|-----|----------|
| `clk` | E3 | 12 MHz clock input |
| `rst_n` | C2 | BTN0 — active-low reset |
| `sw[3:0]` | H14, H13, G13, G12 | Slide switches |
| `led[3:0]` | E1, F6, G6, G4 | PC[5:2] instruction index |
| `led_g` | E5 | Heartbeat (~1 Hz blink) |
| `led_b` | G5 | ALU Zero flag |

The 12 MHz clock is divided down to ~1 Hz internally so the LEDs advance at a human-visible pace.

## Getting Started

### Using Xilinx Vivado

1. **Create a new project** — select part `xc7s50csga324-1`, RTL Project
2. **Add design sources** — add all `.v` files from `xc7s50_riscv/src/`
3. **Set top module** — `top`
4. **Add constraints** — add `xc7s50_riscv/constraints/xc7s50_riscv.xdc`
5. **Synthesize → Implement → Generate Bitstream**
6. **Program** — open Hardware Manager, connect the Arty S7-50, and program with the `.bit` file

### Simulation with Icarus Verilog

```bash
# Full system-level simulation
iverilog -o sim_arch \
  xc7s50_riscv/src/ALU.v \
  xc7s50_riscv/src/ALUControl.v \
  xc7s50_riscv/src/Adder.v \
  xc7s50_riscv/src/DataMemory.v \
  xc7s50_riscv/src/ImmediateGeneration.v \
  xc7s50_riscv/src/InstructionMemory.v \
  xc7s50_riscv/src/MUX.v \
  xc7s50_riscv/src/MUX1.v \
  xc7s50_riscv/src/MainController.v \
  xc7s50_riscv/src/PCCounter.v \
  xc7s50_riscv/src/Registerfile.v \
  xc7s50_riscv/src/add.v \
  xc7s50_riscv/src/shift.v \
  xc7s50_riscv/src/architecture.v \
  xc7s50_riscv/tb/tb_architecture.v

vvp sim_arch
gtkwave tb_architecture.vcd &
```

```bash
# Individual module test (e.g., ALU)
iverilog -o sim_alu xc7s50_riscv/src/ALU.v xc7s50_riscv/tb/tb_ALU.v && vvp sim_alu
```

## Resource Utilization (Estimated)

| Resource | Used | Available on xc7s50 |
|----------|------|---------------------|
| LUTs | ~350 | 32,600 |
| Flip-Flops | ~70 | 65,200 |
| BRAM | 2 | 75 |
| DSP | 0 | 120 |
| I/O Pins | 13 | 210 |

## Sample Program

The instruction memory comes pre-loaded with a demo program exercising all supported instruction types:

| Address | Instruction | Description |
|---------|-------------|-------------|
| 0x00 | `add x3, x1, x2` | R-type add |
| 0x04 | `sub x5, x3, x4` | R-type subtract |
| 0x08 | `lw x7, 3(x1)` | Load word |
| 0x0C | `and x6, x1, x1` | R-type AND |
| 0x10 | `sll x5, x2, x1` | Shift left logical |
| 0x14 | `slt x5, x2, x1` | Set less than (signed) |
| 0x18 | `beq x2, x2, 4` | Branch if equal |
| 0x1C | `sltu x5, x2, x1` | Set less than (unsigned) |
| 0x20 | `xor x5, x2, x1` | XOR |
| 0x24 | `srl x5, x2, x1` | Shift right logical |
| 0x28 | `sra x5, x2, x1` | Shift right arithmetic |
| 0x2C | `jal x5, 8` | Jump and link |
| 0x30 | `addi x5, x2, 1` | Add immediate |
| 0x34 | `slti x5, x2, 3` | Set less than immediate |
| 0x38 | `andi x5, x2, 5` | AND immediate |
| 0x3C | `slli x5, x2, 2` | Shift left logical immediate |
| 0x40 | `jalr x5, x2, 2` | Jump and link register |

## License

This project is provided as-is for educational purposes.

# Single-Cycle RISC-V RV32I — xc7s50 (Arty S7-50) Implementation

## Project Structure

```
xc7s50_riscv/
├── src/                          # Design source files
│   ├── ALU.v                     # 32-bit ALU (10 operations)
│   ├── ALUControl.v              # ALU control decoder
│   ├── Adder.v                   # PC+4 incrementer
│   ├── DataMemory.v              # 512-word synchronous data memory
│   ├── ImmediateGeneration.v     # Sign-extension for all RV32I formats
│   ├── InstructionMemory.v       # 512-word ROM (pre-loaded program)
│   ├── MUX.v                     # 2-to-1 MUX (parameterized)
│   ├── MUX1.v                    # 3-to-1 MUX for write-back
│   ├── MainController.v          # Main control unit (all opcodes)
│   ├── PCCounter.v               # PC register with synchronous reset
│   ├── Registerfile.v            # 32x32 register file (x0 hardwired)
│   ├── add.v                     # Branch target adder
│   ├── shift.v                   # 1-bit left shift (branch offset)
│   ├── architecture.v            # Full datapath (top-level core)
│   └── top.v                     # FPGA wrapper (clock divider, LEDs)
│
├── tb/                           # Testbench files (simulation only)
│   ├── tb_ALU.v                  # ALU unit test (all 10 ops)
│   ├── tb_ALUControl.v           # ALU control decode test
│   ├── tb_MainController.v       # Control signal truth table test
│   ├── tb_Registerfile.v         # Register file R/W test
│   ├── tb_ImmediateGeneration.v  # Immediate format test (5 types)
│   ├── tb_DataMemory.v           # Data memory R/W test
│   ├── tb_PCCounter.v            # PC reset & load test
│   └── tb_architecture.v         # Full system integration test (30 cycles)
│
└── constraints/
    └── xc7s50_riscv.xdc          # Vivado XDC for Arty S7-50
```

---

## Target Device

| Field          | Value                        |
|----------------|------------------------------|
| Part           | xc7s50csga324-1              |
| Family         | Spartan-7                    |
| Board          | Digilent Arty S7-50          |
| Clock          | 12 MHz (pin E3)              |
| Speed Grade    | -1                           |
| Package        | csga324                      |

---

## Supported Instructions (RV32I subset)

| Type   | Instructions                                           |
|--------|--------------------------------------------------------|
| R-type | ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU     |
| I-type | ADDI, ANDI, ORI, XORI, SLTI, SLTIU, SLLI, SRLI, SRAI |
| Load   | LW                                                     |
| Store  | SW                                                     |
| Branch | BEQ                                                    |
| Jump   | JAL, JALR                                             |

---

## Key Fixes vs. Original Code

| Issue in original            | Fix applied                                    |
|------------------------------|------------------------------------------------|
| Mixed 32/64-bit wires        | All paths unified to 32-bit                    |
| `Asel` undeclared            | Added to `mainController` output + datapath    |
| `PCen` not used properly     | Replaced with synchronous `rst` in `PCCounter` |
| Byte vs. word addressing     | `mem[address[31:2]]` for word alignment        |
| `MemtoReg` was 1-bit         | Widened to 2-bit for JAL/JALR link register    |
| SLT used ad-hoc negation     | Fixed using `$signed()` comparison             |
| `andoutput` undeclared       | Explicitly declared as `BranchTaken`           |

---

## FPGA Board I/O (Arty S7-50)

| Signal       | Pin  | Function                                   |
|--------------|------|--------------------------------------------|
| `clk`        | E3   | 12 MHz clock input                         |
| `rst_n`      | C2   | BTN0 – active-low reset                    |
| `sw[0]`      | H14  | Slide switch 0                             |
| `sw[1]`      | H13  | Slide switch 1                             |
| `sw[2]`      | G13  | Slide switch 2                             |
| `sw[3]`      | G12  | Slide switch 3                             |
| `led[0]`     | E1   | LD0 – PC[2]  (instruction index bit 0)     |
| `led[1]`     | F6   | LD1 – PC[3]                                |
| `led[2]`     | G6   | LD2 – PC[4]                                |
| `led[3]`     | G4   | LD3 – PC[5]                                |
| `led_r`      | F5   | RGB0 Red   – off                           |
| `led_g`      | E5   | RGB0 Green – slow-clock heartbeat (~1 Hz)  |
| `led_b`      | G5   | RGB0 Blue  – ALU Zero flag                 |

> The 12 MHz clock is divided to ~1 Hz by `top.v` so the LEDs step visibly.

---

## How to Use in Vivado

### 1. Create a New Project
- Part: `xc7s50csga324-1`
- Project type: RTL Project

### 2. Add Design Sources
Add **all files** from `src/` as design sources.  
Set `top.v` as the **top module**.

### 3. Add Constraints
Add `constraints/xc7s50_riscv.xdc` as a constraint file.

### 4. Run Simulation (optional)
Add any testbench from `tb/` as a simulation source.  
For the system test, set `tb_architecture` as top and run for ≥ 500 ns.

### 5. Synthesize → Implement → Generate Bitstream
- Run Synthesis (should use ~200–400 LUTs out of 32,600 available)
- Run Implementation
- Generate Bitstream

### 6. Program the Board
- Open Hardware Manager → Auto Connect
- Program Device with the generated `.bit` file

---

## Simulation Quick-Start (Icarus Verilog)

```bash
# System-level test
iverilog -o sim_arch \
  src/ALU.v src/ALUControl.v src/Adder.v src/DataMemory.v \
  src/ImmediateGeneration.v src/InstructionMemory.v src/MUX.v \
  src/MUX1.v src/MainController.v src/PCCounter.v src/Registerfile.v \
  src/add.v src/shift.v src/architecture.v \
  tb/tb_architecture.v
vvp sim_arch
gtkwave tb_architecture.vcd &

# ALU unit test
iverilog -o sim_alu src/ALU.v tb/tb_ALU.v && vvp sim_alu
```

---

## Resource Estimate (xc7s50)

| Resource     | Estimated Use | Available on xc7s50 |
|--------------|---------------|---------------------|
| LUT          | ~350          | 32,600              |
| FF           | ~70           | 65,200              |
| BRAM         | 2             | 75                  |
| DSP          | 0             | 120                 |
| IO           | 13            | 210                 |

> BRAMs: Vivado may infer 2 BRAMs for instruction + data memories.  
> This design fits comfortably on the xc7s50.

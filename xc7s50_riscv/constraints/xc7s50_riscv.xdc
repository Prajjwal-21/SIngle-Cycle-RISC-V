## =============================================================================
## Constraints File : xc7s50_riscv.xdc
## Board            : Digilent Arty S7-50  (xc7s50csga324-1)
## Project          : Single-Cycle RISC-V RV32I Processor
##
## Pin Assignments (Arty S7-50 Master XDC reference):
##   Clock   : E3   (12 MHz on-board oscillator)
##   Reset   : C2   (BTN0 – active-low, mapped to rst_n in top.v)
##   LEDs    : E1, F6, G6, G4   (LD0–LD3, show PC[5:2])
##   RGB LED0: F5 (R), E5 (G), G5 (B)
##   Switches: H14, H13, G13, G12  (SW0–SW3)
##
## Timing:
##   Clock period: 83.333 ns  (12 MHz)
##   All I/O set to LVCMOS33
## =============================================================================

## ===========================================================================
## CLOCK
## ===========================================================================
set_property -dict { PACKAGE_PIN E3   IOSTANDARD LVCMOS33 } [get_ports { clk }]
create_clock -add -name sys_clk_pin -period 83.333 -waveform {0 41.667} [get_ports { clk }]

## ===========================================================================
## RESET (BTN0 – active low)
## ===========================================================================
set_property -dict { PACKAGE_PIN C2   IOSTANDARD LVCMOS33 } [get_ports { rst_n }]

## ===========================================================================
## SLIDE SWITCHES (SW0–SW3)
## ===========================================================================
set_property -dict { PACKAGE_PIN H14  IOSTANDARD LVCMOS33 } [get_ports { sw[0] }]
set_property -dict { PACKAGE_PIN H13  IOSTANDARD LVCMOS33 } [get_ports { sw[1] }]
set_property -dict { PACKAGE_PIN G13  IOSTANDARD LVCMOS33 } [get_ports { sw[2] }]
set_property -dict { PACKAGE_PIN G12  IOSTANDARD LVCMOS33 } [get_ports { sw[3] }]

## ===========================================================================
## GREEN LEDs  (LD0–LD3)  –  show PC[5:2]
## ===========================================================================
set_property -dict { PACKAGE_PIN E1   IOSTANDARD LVCMOS33 } [get_ports { led[0] }]
set_property -dict { PACKAGE_PIN F6   IOSTANDARD LVCMOS33 } [get_ports { led[1] }]
set_property -dict { PACKAGE_PIN G6   IOSTANDARD LVCMOS33 } [get_ports { led[2] }]
set_property -dict { PACKAGE_PIN G4   IOSTANDARD LVCMOS33 } [get_ports { led[3] }]

## ===========================================================================
## RGB LED 0  (LD8 on Arty S7-50)
##   led_r  -> F5   (Red)
##   led_g  -> E5   (Green)  <- heartbeat (slow_clk)
##   led_b  -> G5   (Blue)   <- ALU Zero flag
## ===========================================================================
set_property -dict { PACKAGE_PIN F5   IOSTANDARD LVCMOS33 } [get_ports { led_r }]
set_property -dict { PACKAGE_PIN E5   IOSTANDARD LVCMOS33 } [get_ports { led_g }]
set_property -dict { PACKAGE_PIN G5   IOSTANDARD LVCMOS33 } [get_ports { led_b }]

## ===========================================================================
## CONFIGURATION / MISC
## ===========================================================================
## Prevent over-constraining unused I/O banks
set_property CFGBVS VCCO          [current_design]
set_property CONFIG_VOLTAGE 3.3   [current_design]

## Bitstream settings for Spartan-7
set_property BITSTREAM.GENERAL.COMPRESS TRUE            [current_design]
set_property BITSTREAM.CONFIG.CONFIGRATE 33             [current_design]
set_property BITSTREAM.CONFIG.SPI_BUSWIDTH 4            [current_design]
set_property CONFIG_MODE SPIx4                          [current_design]

## ===========================================================================
## TIMING EXCEPTIONS
## ===========================================================================
## The processor is a combinational datapath clocked only at the PC register.
## All combinational paths (instruction fetch -> ALU -> WB) must complete
## within one clock cycle of 83.333 ns.
##
## False path on asynchronous reset de-assertion (if any glue logic):
## set_false_path -from [get_ports rst_n]

## Multi-cycle path is NOT needed here because this is a single-cycle design
## (one instruction per clock cycle).

## ===========================================================================
## PBLOCK / AREA CONSTRAINTS  (optional, for guided placement on xc7s50)
## ===========================================================================
## The xc7s50 has 32,600 logic cells.  No area constraints needed for this
## small design, but you can add them here if running alongside other IP.

## ===========================================================================
## DEBUG  (ILA / VIO hooks – uncomment to use Vivado Integrated Logic Analyzer)
## ===========================================================================
## connect_debug_port u_ila_0/probe0  [get_nets [list {CPU.PC[*]}]]
## connect_debug_port u_ila_0/probe1  [get_nets [list {CPU.RD[*]}]]
## connect_debug_port u_ila_0/probe2  [get_nets [list {CPU.ALUOut[*]}]]

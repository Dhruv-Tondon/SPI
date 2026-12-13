8-Bit SPI Master Controller (SystemVerilog)
A modular 8-bit SPI master controller written in SystemVerilog and verified with a self-checking testbench using Icarus Verilog (iverilog / vvp) and GTKWave.

Overview
The design separates clock division, control state sequencing, and data shifting into distinct modules with a top-level wrapper (master_main) and a self-checking testbench (tb_main). Multi-byte transfers are verified by driving serial MISO patterns in sync with active transfer status (BUSY) and checking REC_data and CS recovery at the end of each transaction.
8-Bit SPI Master Controller (SystemVerilog)
A modular 8-bit SPI master controller written in SystemVerilog and verified with a self-checking testbench using Icarus Verilog (iverilog / vvp) and GTKWave.

Overview
The design separates clock division, control state sequencing, and data shifting into distinct modules with a top-level wrapper (master_main) and a self-checking testbench (tb_main). Multi-byte transfers are verified by driving serial MISO patterns in sync with active transfer status (BUSY) and checking REC_data and CS recovery at the end of each transaction.

Repository Contents
clkgen.v — Generates sclk and tick timing signals from the system clock

master_fsm.v — Controls IDLE, START, SHIFT, and STOP states along with load, en, and active-low CS

shift_reg_master_spi.v — Shifts LOAD_data out on MOSI and shifts incoming MISO bits into REC_data

main.v — Top-level master_main module and tb_main self-checking testbench

.gitignore — Ignores simulation outputs such as sim.out and *.vcd

Running the Simulation
Compile and run the testbench:

PowerShell
iverilog -g2012 -o sim.out clkgen.v master_fsm.v shift_reg_master_spi.v main.v
vvp sim.out
Open the waveform dump in GTKWave:

PowerShell
gtkwave spi_master.vcd
Key Learnings
Sized literals in concatenations: Use explicit bit widths (1'b0, 1'b1) and explicit signal assignments to avoid width errors and elaboration issues in iverilog -g2012.

Synchronizing stimulus with BUSY: Gate MISO byte driving on BUSY == 1'b1 so serial shifts stay aligned with the active transfer rather than starting early during setup.

Independent checks and boundary inspection: Check REC_data against known target values and CS return-to-high, and inspect BUSY, CS, sclk, tick, MOSI, MISO, and REC_data together in GTKWave to catch edge or boundary mismatches.
Repository Contents
clkgen.v — Generates sclk and tick timing signals from the system clock

master_fsm.v — Controls IDLE, START, SHIFT, and STOP states along with load, en, and active-low CS

shift_reg_master_spi.v — Shifts LOAD_data out on MOSI and shifts incoming MISO bits into REC_data

main.v — Top-level master_main module and tb_main self-checking testbench

.gitignore — Ignores simulation outputs such as sim.out and *.vcd

Running the Simulation
Compile and run the testbench:

PowerShell
iverilog -g2012 -o sim.out clkgen.v master_fsm.v shift_reg_master_spi.v main.v
vvp sim.out
Open the waveform dump in GTKWave:

PowerShell
gtkwave spi_master.vcd
Key Learnings
Sized literals in concatenations: Use explicit bit widths (1'b0, 1'b1) and explicit signal assignments to avoid width errors and elaboration issues in iverilog -g2012.

Synchronizing stimulus with BUSY: Gate MISO byte driving on BUSY == 1'b1 so serial shifts stay aligned with the active transfer rather than starting early during setup.

Independent checks and boundary inspection: Check REC_data against known target values and CS return-to-high, and inspect BUSY, CS, sclk, tick, MOSI, MISO, and REC_data together in GTKWave to catch edge or boundary mismatches.
\# AMBA AHB-Lite SystemVerilog Verification Environment



\## Project Overview



This repository contains a complete SystemVerilog Object-Oriented Verification environment for an AMBA AHB-Lite Master/Slave interconnect. The testbench transitions from traditional directed Verilog testing to a dynamic, layered class-based architecture, utilizing constrained randomization and self-checking mechanisms to ensure 100% protocol compliance and data integrity.



\## Directory Structure



\- docs/: Project documentation, presentation slides, and waveform screenshots.



\- rtl/: Verilog source code for the Design Under Test (AHB Master with FIFO and AHB Slave memory).



\- sim/: Simulation artifacts, including VCD/FSDB waveform dumps.



\- verif/: SystemVerilog testbench classes (ahb\_if.sv, ahb\_transaction.sv, generator, driver, monitor, scoreboard, environment, and top module) and execution scripts.



\## Verification Architecture



The testbench utilizes a standard layered methodology:



1\. \*\*Transaction Level:\*\* ahb\_transaction.sv defines the data object with rand variables and constraints for word-aligned addresses.



2\. \*\*Stimulus Generation:\*\* ahb\_generator.sv creates randomized test vectors and passes them via IPC (Mailboxes).



3\. \*\*Hardware Execution:\*\* ahb\_driver.sv translates software packets into physical pin toggles on the virtual interface, strictly adhering to the negedge HCLK to prevent race conditions.



4\. \*\*Observation \& Validation:\*\* ahb\_monitor.sv samples bus activity and forwards it to ahb\_scoreboard.sv, which validates the hardware output against an internal perfect software reference model.



\---



\# How to Run the Simulation



\## Option 1: Local Execution (Riviera-PRO / ModelSim / Xcelium)



A TCL execution script (run.do) is provided in the verif/ directory to automate compilation and simulation.



1\. Navigate to the project root directory in your terminal.



2\. Execute the run script using your simulator's batch command. For example, using vsim:



```bash

vsim -c -do verif/run.do

```



\## Option 2: EDA Playground



1\. Upload all .v files from the rtl/ directory into the Design window.



2\. Upload all .sv files from the verif/ directory into the Testbench window.



3\. Select your preferred simulator (e.g., Aldec Riviera Pro or Cadence Xcelium).



4\. Ensure the -sysv compiler flag is enabled in the simulator options.



5\. Click Run.



\---



\# User Manual: Verifying the AHB Protocol



To manually verify that the AHB-Lite protocol is operating correctly, review the generated ahb\_system\_waveforms.vcd file in your waveform viewer and validate the following mechanisms:



\## 1. The 1-Cycle Pipeline Delay



\- \*\*Address Phase:\*\* Locate the rising edge of HCLK where HTRANS transitions to NONSEQ (10) or SEQ (11). Check the value of HADDR.



\- \*\*Data Phase:\*\* Step forward exactly one clock cycle. Verify that HWDATA (for writes) or HRDATA (for reads) corresponding to the previous address is now active on the bus. The testbench monitor logic is specifically architected to handle this offset.



\## 2. Burst Transaction Boundaries



\- During a burst transfer, observe the HADDR signal.



\- For a 32-bit transfer, verify that HADDR increments strictly by 4 bytes (e.g., 0x00, 0x04, 0x08, 0x0C).



\- The transaction class constraints prevent unaligned address generation. Any deviation in the waveform indicates a failure in the RTL address generation logic.



\## 3. Scoreboard Output Logs



\- Real-time verification does not require manual tracing of every data payload. Review the simulation console output.



\- The environment will print `\[SCOREBOARD] READ PASS` for every successful memory verification.



\- Any protocol violation or data corruption will instantly trigger a `$error` log, indicating a mismatch between the hardware output and the perfect software ledger.

![AHB-Lite Burst Waveform](docs/ahb_waveform.png)


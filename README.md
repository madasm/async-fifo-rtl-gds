# Parameterized Async FIFO RTL-to-GDSII (SkyWater 130nm)

## Overview
Parameterized asynchronous FIFO implemented from RTL to GDSII on SkyWater 130nm using OpenLane (Yosys + OpenROAD).

## Design Features
- Gray-code read/write pointers crossing clock domains through 2-FF synchronizers
- Per-domain reset synchronizers (async assert, sync de-assert)
- SECDED ECC on the data path (single-error correct, double-error detect)
- Parameterized data width and depth
- Clock-gating experiment on the 104-flop memory array

## Verification
- Self-checking Verilog testbench
- Tests overflow, underflow, and concurrent reads/writes on asynchronous clocks (100 MHz write / 71.4 MHz read)
- Error injection verifies ECC single-bit correction and double-bit detection

## Physical Design Results
- Post-route signoff: 0 setup and 0 hold violations across Typical, Fast, and Slow corners at 100 MHz / 71.4 MHz
- Area: 13,116 um^2
- Standard cells: 1,055

## Clock-Gating Experiment (104-flop memory array)
| Metric | Change |
|---|---|
| Sequential power | -18.6% |
| Clock network power | -27.4% |
| Combinational power | +35.2% |
| Total power | +10.3% |

Power was estimated with default toggle activity at Typical conditions.

The hold-fix buffering overhead added more than the gating saved. At 104 flops, the gating overhead outweighs the savings.

## Takeaway and Next Steps
- At 104 flops, the break-even point is above this design size.
- Next: sweep FIFO depth to find the crossover point.
- Next: test latch-based ICG cells to reduce hold-fix cost.

## Repository Structure
- `designs/async_fifo/src/`: Async FIFO RTL, synchronizers, reset sync, clock gate, SECDED ECC, and testbenches
- `designs/async_fifo_baseline/src/`: Baseline design source files
- `designs/hello_fifo/src/`: Basic OpenLane smoke-test design
- `designs/*/config.tcl`: OpenLane configuration files
- `designs/*/*.sdc`: Timing constraints
- `chip.png`: Physical design image

## Notes
- OpenLane `runs/` folders and Python `venv/` are excluded by `.gitignore`.
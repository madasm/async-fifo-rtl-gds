# Async FIFO RTL-to-GDS Project

## Goal
Design and implement an asynchronous FIFO with OpenLane.

## Designs
- `designs/hello_fifo`: Basic OpenLane test design.
- `designs/async_fifo`: Async FIFO with clock gating, ECC SECDED, reset sync, and 2FF sync.
- `designs/async_fifo_baseline`: Baseline async FIFO without extra features.

## Source Files
- `async_fifo.v`: Main async FIFO RTL.
- `sync_2ff.v`: Two-flop clock domain synchronizer.
- `reset_sync.v`: Reset synchronizer.
- `clk_gate.v`: Clock gating module.
- `ecc_secded.v`: Single error correction, double error detection module.
- `tb_*.v`: Verilog testbenches.

## Tools
- Verilog simulation
- OpenLane / OpenROAD (Docker on Mac)

## Ignored Files
- `venv/`: Python virtual environment.
- `designs/*/runs/`: OpenLane run outputs.
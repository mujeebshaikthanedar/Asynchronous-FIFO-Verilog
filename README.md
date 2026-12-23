# Asynchronous FIFO Design and Verification Using Verilog

## Project Overview

I designed an Asynchronous FIFO (First-In First-Out) memory using Verilog HDL. It allows data to be transferred between two independent clock domains.

The FIFO uses separate write and read clocks, making it useful in digital systems where different modules operate at different clock frequencies.

The design uses binary and Gray code pointers to manage memory access and synchronize data between clock domains.

## Features

- Independent write and read clocks.
- 8-bit data width.
- FIFO depth of 8 entries.
- Binary read and write pointers.
- Gray code pointer conversion.
- Two-stage synchronizers for clock-domain crossing.
- Full and empty status detection.
- Protection against overflow and underflow.
- Asynchronous reset.
- Verilog testbench for functional verification.

## Technologies Used

- Verilog HDL
- Icarus Verilog
- GTKWave
- Digital Logic Design
- Clock Domain Crossing (CDC)

## Design Specifications

| Parameter | Value |
|---|---|
| Data Width | 8 bits |
| FIFO Depth | 8 entries |
| Write Clock Period | 10 ns |
| Read Clock Period | 14 ns |
| Write Clock Frequency | 100 MHz |
| Read Clock Frequency | Approximately 71.43 MHz |
| Design Language | Verilog HDL |

## Working Principle

1. Data is written into the FIFO using the write clock.
2. Data is read from the FIFO using an independent read clock.
3. Binary pointers track the read and write memory locations.
4. Binary pointers are converted into Gray code for clock-domain synchronization.
5. Two-stage synchronizers transfer Gray code pointers between clock domains.
6. The controller generates FULL and EMPTY status signals.
7. Write operations are blocked when the FIFO is full.
8. Read operations are blocked when the FIFO is empty.

## Verification

The design is tested using a Verilog testbench with Icarus Verilog.

The testbench checks:

- FIFO empty condition after reset.
- Writing data into the FIFO.
- FIFO full condition.
- Correct data read sequence.
- FIFO empty condition after reading.
- Protection against reading from an empty FIFO.
- Protection against writing to a full FIFO.

GTKWave can be used to inspect the read and write operations, pointer changes and status signals.

## Project Structure

```text
ASYNC_FIFO_PROJECT/
│
├── async_fifo.v
├── async_fifo_tb.v
├── README.md
└── async_fifo.vcd
```

## Future Improvements

- Support for configurable FIFO depth and data width.
- Randomized testbench verification.
- Formal verification.
- FPGA implementation.
- Improved clock-domain crossing analysis.
- Timing constraints and synchronizer placement for hardware implementation.

## Conclusion

This project helped me understand asynchronous FIFO architecture, Gray code counters, memory management and clock-domain crossing techniques using Verilog HDL.
## AUTHOR 
SHAIK THANEDAR MUJEEB 
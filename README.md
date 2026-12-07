# IITB-RISC: 2-Way Superscalar Out-of-Order Processor

A 16-bit superscalar processor written in VHDL with register renaming, dynamic scheduling, speculative execution and in-order commit. Built for **EE-739: Processor Design**, IIT Bombay, under **Prof. Virendra Singh**.

## Features

- Fetches two instructions per cycle and commits up to two
- Register and flag renaming
- 16-entry Reservation Station and 16-entry Reorder Buffer (ROB)
- Three ALUs with 2-wide issue
- 8-entry FIFO store buffer
- 16-entry Branch Target Buffer with 2-bit counters

**ISA deviation:** the specification maps the PC to R0. In this design R0 is a normal general-purpose register and the PC is a separate internal register.

## Pipeline

| Stage | Function |
|---|---|
| Fetch | Fetch two instructions; select sequential or predicted PC |
| Decode | Decode both slots and check dependencies between them |
| Dispatch | Rename, read operands, allocate RS and ROB entries |
| Execute | Issue ready instructions and broadcast results |
| Commit | Update architectural state in program order |
| Retire | Write committed stores to data memory |

## Instruction Set

16-bit instructions in R, I and J formats.

| Group | Instructions |
|---|---|
| Add | ADA, ADC, ADZ, AWC, ACA, ACC, ACZ, ACW, ADI |
| NAND | NDU, NDC, NDZ, NCU, NCC, NCZ |
| Load/Store | LLI, LW, SW, LM, LMF, SM, SMF |
| Branch/Jump | BEQ, BLT, BLE, JAL, JLR, JRI |

## Front End

- **PC:** advances by 4 per fetch packet, holds on a stall and redirects on a flush.
- **Instruction memory:** byte-addressed ROM returning the instructions at PC and PC+2.
- **Controller:** one decode path per slot.
  - A combinational decoder generates control signals.
  - A sequential extension expands `LM/LMF/SM/SMF` over multiple cycles, disabling the other slot meanwhile.

## Renaming and Dispatch

| Structure | Size | Role |
|---|---|---|
| Architectural Register File (ARF) | 8 | Committed values, busy bit and rename tag |
| Rename Register File (RRF) | 16 | Speculative results |
| Flag Register | 1 | Committed C and Z flags |
| Renamed Flag Register | 16 | In-flight flag results |

- A source operand comes from the ARF if free, otherwise from the RRF if its value is ready, otherwise its tag is recorded.
- If the second instruction depends on the first, it receives the first one's new tag (intra-packet RAW).
- Dispatch stalls when the RRF or Reservation Station is full.

## Issue and Execute

| Unit | Handles |
|---|---|
| ALU1 | Arithmetic, logic, branches, jumps |
| ALU2 | Arithmetic and logic |
| ALU3 | Load/store address generation |

- Reservation Station entries snoop the **Common Data Bus** and **Common Flag Bus** and wake up on a tag match.
- The scheduler issues up to two ready instructions per cycle.
- Two instructions needing the same exclusive unit (two branches or two memory operations) issue in successive cycles.

## Commit and Memory

- The ROB allocates at the tail and commits from the head, up to two per cycle.
- Register results update the ARF. Stores move to the store buffer.
- The store buffer is a circular FIFO. It accepts up to two entries and writes one to memory per cycle.
- Data memory is 32 × 8 bits. Words use two consecutive bytes, and reads have one cycle of latency.

## Branch Prediction and Recovery

- BTB indexed by `PC[4:1]`: target address, valid bit and 2-bit counter
- Counters reset to *Weakly Not Taken*
- Predicts taken when the entry is valid and the counter MSB is 1
- Instructions after a predicted-taken branch are marked speculative and cannot commit until it resolves
- The prediction is delayed three stages and compared with the actual outcome
- On a misprediction, younger speculative ROB entries are flushed, the tail is restored and fetch is redirected

## Simulation

1. Create a Vivado project and add the VHDL sources and testbench.
2. Load your program into the instruction memory.
3. Run Behavioral Simulation and observe the ARF, RRF, Reservation Station, ALUs, buses and ROB.

### Out-of-order example

```
I1: R1 = R2 + R3
I2: R4 = R1 + R5   # depends on I1
I3: R1 = R6 + R7   # independent
```

I1 and I3 issue first. I2 waits for I1's result and issues later. Commit remains in program order, and renaming keeps the two writes to R1 separate.


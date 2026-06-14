# Direct Mapped Cache with Victim Cache (Verilog)

## Overview

This project implements a **Direct Mapped Cache augmented with a 4-entry Fully Associative Victim Cache** in Verilog. The design is intended as a simulation-focused exploration of cache hierarchy behavior, conflict miss reduction, replacement policies, and write-back mechanisms.

The victim cache significantly reduces conflict misses that commonly occur in direct mapped caches by temporarily storing recently evicted cache blocks and enabling efficient swap operations.

The complete system includes:

- Direct mapped cache
- Fully associative victim cache
- LRU replacement policy using age counters
- Write-back policy
- Main memory model with configurable latency
- FSM-based cache controller
- Comprehensive verification testbenches

---

# Features

- 256-line Direct Mapped Cache
- 4-entry Fully Associative Victim Cache
- 128-bit cache blocks (4 × 32-bit words)
- Write-Back + Write-Allocate policy
- Exact LRU replacement tracking using age counters
- Victim-cache swap mechanism
- Dirty-bit handling and memory writeback
- Multi-cycle memory latency simulation
- Self-contained Verilog simulation environment
- Comprehensive directed and randomized testbenches

---

# Cache Organization

## Direct Mapped Cache

| Property | Value |
|---|---|
| Number of lines | 256 |
| Block size | 128 bits |
| Words per block | 4 |
| Index bits | `addr[9:2]` |
| Offset bits | `addr[1:0]` |

---

## Victim Cache

| Property | Value |
|---|---|
| Entries | 4 |
| Associativity | Fully Associative |
| Replacement Policy | LRU |
| Block Size | 128 bits |

---

## Main Memory

| Property | Value |
|---|---|
| Entries | 1024 |
| Width | 128 bits |
| Access Latency | 5 cycles |

Main memory indexing uses:

```text
addr[11:2]
```

---

# Address Mapping

| Address Bits | Purpose |
|---|---|
| `addr[1:0]` | Word offset inside cache block |
| `addr[9:2]` | Direct cache index |
| Higher bits | Tag |

---

# Replacement Policy

The victim cache uses an **exact LRU replacement scheme** implemented using age counters.

- `0` → Least Recently Used
- `3` → Most Recently Used

Upon every access:
- accessed block becomes MRU
- older entries are aged accordingly

---

# FSM Architecture

The cache controller is implemented as a Finite State Machine (FSM).

## FSM States

| State | Description |
|---|---|
| **S0 : IDLE** | Idle state waiting for a valid memory request |
| **S1 : CHK_DIRECT** | Checks direct mapped cache for hit/miss |
| **S2 : HIT_DIRECT** | Direct cache hit; performs read/write |
| **S3 : MISS_DIRECT** | Direct cache miss; checks victim cache |
| **S4 : HIT_VIC** | Victim cache hit; updates LRU/MRU and starts swap |
| **S5 : SWAP0** | Transfers evicted direct-cache block to victim cache |
| **S6 : SWAP1** | Restores requested victim block to direct cache |
| **S7 : MISS_VIC** | Miss in victim cache; performs dirty writeback if needed |
| **S8 : WR_VIC** | Writes evicted direct-cache block into victim cache |
| **S9 : REPLACE** | Requests required block from main memory |
| **S10 : REPLACE_BUF** | Installs fetched block into cache and completes access |

---

# Swap Mechanism

On a victim cache hit:

1. Requested victim block is copied into temporary storage
2. Evicted direct-cache block is transferred into victim cache
3. Requested block is restored back into direct cache
4. Access completes normally

This enables efficient victim-cache recovery without additional memory accesses.

---

# Main Memory Model

The main memory model simulates realistic latency behavior.

- Memory operations are initiated through a request signal
- Read/write completion occurs after 5 clock cycles
- Ready signal is asserted upon completion

---

# Verification

Two separate testbenches are included to validate functionality.

The testbenches cover:

- Direct cache hits
- Victim cache hits
- Simultaneous misses
- LRU/MRU management
- Swap operations
- Dirty writeback behavior
- Conflict miss handling
- Randomized memory accesses
- Sequential accesses
- Offset handling inside cache blocks

---

# Simulation

The project is designed for simulation using:

- Verilog
- Xilinx Vivado Simulator

---

# Repository Structure

```text
├──Direct_Mapped_Victim_Cache.srcs/
  ├── sim_1/new              # testbench files, containing 2 tb
  ├── sources_1/new          # RTL source files
├── README.md
├── .xpr 

```

---






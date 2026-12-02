# Asynchronous FIFO: RTL to GDSII on Nangate45 (45 nm) and ASAP7 (7 nm)

A dual-clock asynchronous FIFO written in Verilog, verified in simulation, and taken through the full OpenROAD-flow-scripts (ORFS) flow on two open academic technology kits. A clock sweep on each node finds how fast the design closes timing.

Note: Nangate45 and ASAP7 are open, predictive/academic kits, not real foundry processes. The results show the trend between nodes, not what real silicon would reach.

## Design
- 16 entries x 8 bits (parameters `DW = 8`, `AW = 4`)
- Separate write clock (`wclk`) and read clock (`rclk`)
- Binary pointers address the memory; Gray-code pointers cross clock domains
- Each Gray pointer goes through a 2-flop synchronizer
- `rempty` is generated in the read domain, `wfull` in the write domain (pointers equal with the top two bits inverted)

## Verification
`tb/tb_async_fifo.v` runs two asynchronous clocks (100 MHz and about 71 MHz) with random traffic: a fast writer to hit full, a fast reader to hit empty, then mixed traffic. It checks every word read against the word written, in order. Result: all tests pass (1690 words checked in order).

    cd rtl && iverilog -o tb ../rtl/async_fifo.v ../tb/tb_async_fifo.v && vvp tb

## Timing constraints
`orfs/*/constraint.sdc` define two clocks, declare them asynchronous (`set_clock_groups -asynchronous`), set I/O delays to 20% of each clock period, and false-path the resets. The read clock period is 1.25x the write clock period. ASAP7 times are in picoseconds.

## Results
Worst setup slack from the ORFS final report (`6_finish.rpt`). Setup and hold violation counts are 0 in every passing run.

### Nangate45 (ns)
| Write / read clock | Worst setup slack | Result |
|---|---|---|
| 2.0 / 2.5 | +1.27 | Pass |
| 1.0 / 1.25 | +0.25 | Pass |
| 0.8 / 1.0 | +0.01 | Pass (limit) |
| 0.6 / 0.75 | -0.22 (15 setup violations) | Fail |

### ASAP7 (ps)
| Write / read clock | Worst setup slack | Result |
|---|---|---|
| 500 / 625 | +178.63 | Pass |
| 400 / 500 | +91.07 | Pass |
| 300 / 375 | +32.35 | Pass |
| 250 / 312 | +10.39 | Pass (limit) |
| 200 / 250 | -23.60 (9 setup violations) | Fail |

### Node comparison (same RTL, relaxed-clock run)
| | Nangate45 | ASAP7 |
|---|---|---|
| Fastest passing write clock | 0.8 ns (1.25 GHz) | 250 ps (4 GHz) |
| Design area after flow | 1458 um2 (42% util) | 121 um2 (44% util) |
| Area after synthesis | 1419 um2 | 111 um2 |

About 3.2x faster and about 12x smaller from 45 nm to 7 nm for the same RTL.

## Layout images
Nangate45 placement: ![](images/nangate45_final_placement.webp)
Nangate45 routing: ![](images/nangate45_final_routing.webp)
ASAP7 placement: ![](images/asap7_final_placement.webp)
ASAP7 routing: ![](images/asap7_final_routing.webp)

## Limits and next steps
- Because the clocks are declared asynchronous, the Gray-pointer paths between the two domains are not timed. Next step: add `set_max_delay -datapath_only` on those paths.
- The slack numbers come from the ORFS final report, not a separate signoff run with extracted parasitics.
- Only setup slack and violation counts were collected; a hold slack report is a next step.
- Extra runs: power analysis and a larger FIFO depth.

## Files
- `rtl/async_fifo.v`, `tb/tb_async_fifo.v`
- `orfs/nangate45/`, `orfs/asap7/`: ORFS config and SDC
- `results/`: final reports and GDS files
- `images/`: layout pictures from ORFS

## Tools
Icarus Verilog, OpenROAD-flow-scripts (Docker), Nangate45 and ASAP7 platforms.

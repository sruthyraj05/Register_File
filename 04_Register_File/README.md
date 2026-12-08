# 32x32 Multi-Port Register File — ASIC

## 1. Objective

This block implements a processor register file with 32 registers × 32 bits, three asynchronous read ports, and two synchronous write ports. Register `x0` is architecturally hardwired to zero. It is suitable as an RTL/UVM-RAL exercise and as a small ASIC-flow block.

## 2. Architecture

| Item | Definition |
|---|---|
| Storage | `mem[0:31]`, 32-bit entries |
| Read ports | 3 combinational address/data paths |
| Write ports | 2 writes on rising edge of `clk_i` |
| Write collision | Port 0 wins over port 1 when addresses match |
| Read-during-write | Same-cycle write-through; port 0 bypass checked first |
| x0 behavior | Writes ignored; every read returns zero |
| Reset | Active-low asynchronous reset, clears all storage |

The RTL intentionally expresses the bypass network explicitly. In a larger implementation this may infer flops/register banks; a compiled multi-port memory or banked/muxed SRAM macro can be substituted behind the same interface.

## 3. Interface

`clk_i`, `rst_ni`, `we0_i/waddr0_i/wdata0_i`, `we1_i/waddr1_i/wdata1_i`, three read addresses, and three read data outputs. Address width is 5 and data width is 32 by default; the RTL is parameterized.

## 4. Verification plan

The smoke test covers reset, independent dual writes, three reads, x0, write-through bypass, and port-0 collision priority. A UVM environment should add:

1. Register model: 32 RW registers except x0 as RO/constant-zero.
2. Predictor: apply port-1 write first, then port-0 write on a collision.
3. Scoreboard: maintain a 32-entry reference model and compare all three reads every cycle.
4. Assertions: x0 invariant, no write effect on x0, and collision priority.
5. Coverage: all addresses, all ports, read/write same address, both collision orders, reset during idle/write.

## 5. ASIC flow

Run from `04_Register_File/`:

```text
dc_shell -f tcl/synth.tcl | tee reports/synth.log
icc2_shell -f tcl/pnr.tcl   | tee reports/pnr.log
```

Before running, set `target_library` in `tcl/synth.tcl` and the PDK-specific `TECH_FILE`, `REF_LIBS`, `NETLIST`, and `SDC` variables for ICC2. The supplied SDC uses a 1.0 ns clock, 0.2 ns I/O delays, and an 0.8 ns asynchronous read-path limit as a starting point; replace these with top-level integration numbers.

## 6. Interview discussion

Write-through avoids a one-cycle stale read when a consumer reads an address being written in the same cycle. It preserves the architectural “latest value” view without adding a read latency bubble. A 3R2W implementation costs substantially more area and routing than a single-port SRAM because it needs additional word-line/bit-line access structures, muxing, bypass logic, and write collision control. In practice, designers compare flops, replicated/banked SRAM, and a custom multi-port memory macro based on frequency, area, power, and compiler availability.

## 7. Known integration decisions

The reset clears all 1024 storage bits for deterministic simulation. For a high-density ASIC, remove or alter reset behavior if the selected memory macro does not support reset, and use software initialization or a validity scheme instead. The PNR script is intentionally a technology template, not a drop-in signoff script.

# Architecture Notes

## Read timing

Read addresses are sampled by combinational logic only; `rdata*` can change within the same cycle. The bypass mux is logically `x0 -> port0 write -> port1 write -> array`, giving deterministic priority.

## Write timing

At `posedge clk_i`, port 1 is applied first and port 0 second. Nonblocking assignments plus this ordering implement port-0 priority for equal non-zero addresses. x0 writes are discarded.

## Scaling

For larger register files, the direct RTL can become expensive. Candidate implementations are flop array + mux, register-file compiler macro, banked SRAM with conflict handling, or replicated arrays for read bandwidth. The interface and architectural semantics should remain unchanged.

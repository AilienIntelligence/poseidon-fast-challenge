# Challenge

Make Poseidon2 faster on one FPGA. A run counts only if every output matches the reference.

## The hash

Goldilocks field, `p = 2^64 - 2^32 + 1`. Poseidon2 permutation, state width 12, S-box `x^7`, external and internal linear layers and round constants as in `qp-poseidon` (constant seed `0x3141592653589793`, the p3-goldilocks 0.3 set).

The hash is the sponge around that permutation: rate 8, capacity 4, padding a `1` followed by zeros out to the rate, digest the first 4 state elements. `reference` implements both, and its tests pin the zero-state permutation and two digests to `qp-poseidon`.

The core you submit is the permutation. The sponge stays in the trusted harness, so a wrong permutation fails the hash and a right one cannot be "almost" the hash.

## The core

Replace `submission/poseidon2_core.sv`. Keep the module name and the ports:

```systemverilog
module poseidon2_core (
  input  logic        clk,
  input  logic        rst_n,
  input  logic        in_valid,
  output logic        in_ready,
  input  logic [63:0] in_data,
  output logic        out_valid,
  input  logic        out_ready,
  output logic [63:0] out_data
);
```

Limb 0 is the first beat. Every beat is a canonical field element, `0 <= x < p`. `in_ready` may drop while the permutation runs. `out_valid` stays high, and `out_data` stays put, until `out_ready` takes that beat. Reset is synchronous and active low.

`submission/poseidon2_const.svh` is generated from the Rust reference. Do not edit it. `harness constants --check` fails the build if it drifts.

The reference core in that file does one multiply per cycle. It is there to be beaten.

## Sim

`scripts/sim.sh` regenerates eight vectors (the zero state, the padded empty-hash state, and six from a fixed seed), compiles the submission with Icarus Verilog, and compares every beat. The testbench is `sim/tb_poseidon2.sv`. It is not part of the submission. It also drops `out_ready` for a cycle, so a core that forgets a beat fails.

This job runs on GitHub-hosted `ubuntu-latest` for every push and pull request.

## Place, route, and the board

The second job runs on a self-hosted runner launched from the FPGA Developer AMI, which is free of Vivado license charges. The instance is not free. Use an F2 instance so place-and-route and the on-chip check happen on the same machine. Set the repository variable `F2_RUNNER` to that runner's label. Until the variable is set, the job is skipped. It does not run on pull requests.

`scripts/board/build.tcl` synthesizes, places, and routes the core out of context for the VU47P, writes utilization and timing reports, then exits on purpose. Wrapping the core in an F2 shell (Small Shell or XDMA Shell), creating an Amazon FPGA Image, and loading it is the hardware expert's part. The contract for the host program is already fixed, and tested:

`POSEIDON_BOARD_CMD` is a command that reads one permutation per line and writes one line back. A line is 12 lowercase hex limbs, 16 digits each, separated by single spaces. `harness board` sends the same vectors the simulator uses, compares every answer to the reference, and prints permutations per second. A wrong line fails the job. `harness serve` is a software stand-in for that command, used by the tests. It is not an acceptable board result.

When that path is live, the ranking number is verified permutations per second on one VU47P of an F2 instance. Area and the achieved clock are published next to it. A faster wrong answer is not a result.

## What you may not change

The port list, the field, the round constants, the sponge, and the checker. Adding files under `submission/` is fine. Pointing the core at a different hash is not.

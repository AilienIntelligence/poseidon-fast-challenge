# Agents

The sim stage is real. The on-chip stage is a contract with the shell, the AFI, and the host driver left open for someone who knows the F2 flow.

## Layout

- `reference/`: Goldilocks Poseidon2 permutation and sponge. Must keep matching `qp-poseidon`.
- `harness/`: writes `submission/poseidon2_const.svh` and the sim vectors, and speaks the board protocol (`serve`, `board`).
- `submission/poseidon2_core.sv`: the only file a contestant is expected to replace. Fixed module name and ports. See `CHALLENGE.md`.
- `sim/tb_poseidon2.sv`: trusted testbench. Not a submission file.
- `scripts/sim.sh`: the cheap check. Icarus Verilog.
- `scripts/board/`: the F2 stage. `build.tcl` place-and-routes the core out of context and then exits 2. `run.sh` refuses to start without `vivado` on `PATH`. `board_check.sh` runs `harness board`.

## The F2 runner

Docs: <https://awsdocs-fpga-f2.readthedocs-hosted.com/latest/User-Guide-AWS-EC2-FPGA-Development-Kit.html>. HDK repo: <https://github.com/aws/aws-fpga>, branches prefixed `f2`.

The FPGA Developer AMI includes Vivado at no software charge. As of 2026-12-01 the Ubuntu 24.04 image in `us-east-1` is `ami-017bd23ff95264395` (AMI 1.19.2, Vivado 2025.2). AMI ids move. The table in that doc is the source of truth.

Launch an x86 F2 instance from that AMI (Graviton cannot run the tools). Register it as a GitHub Actions self-hosted runner, and set the repository variable `F2_RUNNER` to its label. The board job runs on `main` and on `workflow_dispatch` only after that variable is set, with concurrency group `f2-board` so two builds do not share the card. The tools want at least 4 vCPU and 32 GiB. A full shell build of the VU47P wants more.

`scripts/board/build.tcl` uses part `xcvu47p-fsvh2892-2-e` and a 5 ns clock as a placeholder. Confirm both against the shell in the HDK before publishing a frequency. The script's last lines are the handoff: wrap `poseidon2_core` in a custom logic design for the Small Shell (more fabric) or the XDMA Shell (DMA engine included), create the AFI, and write its id to `board/afi_id.txt`. Then `run.sh` calls `board_check.sh`.

## The host driver

`POSEIDON_BOARD_CMD` is the program that has already loaded the AFI. Protocol, one permutation per line, both directions:

```
0000000000000001 0000000000000000 ... twelve limbs
```

Lowercase hex, 16 digits, single spaces, no other text. `harness board` checks the answers against `reference` and prints permutations per second. Do not weaken that check, do not special-case the eight vectors, and do not point `POSEIDON_BOARD_CMD` at `harness serve`. That binary exists so the protocol has a test double.

## Working on this repo

These repositories use SHA-256. `actions/checkout` before v6.0.3 initializes a SHA-1 clone and the fetch fails. Stay on v7.

`cargo test --workspace` and `./scripts/sim.sh` are the local gate. `poseidon2_const.svh` is generated. Change the constants in `reference` and run `cargo run -p poseidon-harness -- constants --write submission/poseidon2_const.svh`. The sim job checks the file back against the generator.

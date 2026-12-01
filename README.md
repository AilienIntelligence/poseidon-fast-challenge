# poseidon-fast-challenge

An open contest to make the Quantus Poseidon2 hash faster on an FPGA, without getting the hash wrong.

The function is Poseidon2 over the Goldilocks field, width 12, the same one `qp-poseidon` implements. A submission is a SystemVerilog core with a fixed port list. Two checks gate it:

1. **Sim.** On every push and pull request, Icarus Verilog runs the core against vectors from the Rust reference. This is the cheap check.
2. **Place, route, and board.** On `main`, and when someone starts the workflow by hand, a self-hosted runner on the free [FPGA Developer AMI](https://aws.amazon.com/ec2/instance-types/f2/) place-and-routes the core and checks the same hash on an EC2 F2 FPGA. This stage stays off until the `F2_RUNNER` repository variable names that runner. The shell integration and the host driver are stubbed for a hardware expert. See `AGENTS.md`.

```sh
cargo test --workspace
./scripts/sim.sh
```

Rules and the core interface are in [CHALLENGE.md](CHALLENGE.md).

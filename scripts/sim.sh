#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
cargo run -q -p poseidon-harness -- constants --check submission/poseidon2_const.svh
cargo run -q -p poseidon-harness -- vectors sim/vectors.svh
iverilog -g2012 -I submission -I sim -o sim/tb.vvp sim/tb_poseidon2.sv submission/poseidon2_core.sv
vvp sim/tb.vvp

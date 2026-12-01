#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
if [ -z "${POSEIDON_BOARD_CMD:-}" ]; then
  echo "POSEIDON_BOARD_CMD is unset."
  echo "Point it at the host program that has loaded the AFI and speaks the permutation protocol"
  echo "(12 lowercase hex limbs in, 12 lowercase hex limbs out, one permutation per line)."
  exit 1
fi
cargo run -q -p poseidon-harness -- board

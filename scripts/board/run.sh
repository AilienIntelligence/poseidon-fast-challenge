#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
if ! command -v vivado >/dev/null 2>&1; then
  echo "vivado is not on PATH."
  echo "This stage runs on a self-hosted runner launched from the FPGA Developer AMI"
  echo "(free of Vivado license charges; the instance is not). See AGENTS.md."
  exit 1
fi
mkdir -p board
vivado -mode batch -notrace -source scripts/board/build.tcl
exec scripts/board/board_check.sh

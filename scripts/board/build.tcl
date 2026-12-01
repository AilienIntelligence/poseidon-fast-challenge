# Out-of-context place and route of the submission core, then a hard stop.
# The hardware expert replaces the exit at the bottom with the F2 HDK flow:
# wrap poseidon2_core in a custom logic design for the Small Shell or the
# XDMA Shell, create an AFI, and write its id to board/afi_id.txt.
# Confirm the part against the shell in the aws-fpga f2 branch before relying
# on timing numbers. https://github.com/aws/aws-fpga

set part "xcvu47p-fsvh2892-2-e"
create_project -in_memory -part $part
set_property include_dirs [list submission] [current_fileset]
read_verilog -sv submission/poseidon2_core.sv
synth_design -top poseidon2_core -mode out_of_context
create_clock -period 5.000 -name clk [get_ports clk]
opt_design
place_design
route_design
report_utilization -file board-util.rpt
report_timing_summary -file board-timing.rpt
puts "ERROR: core is placed, but AFI creation is not wired yet. See AGENTS.md."
exit 2

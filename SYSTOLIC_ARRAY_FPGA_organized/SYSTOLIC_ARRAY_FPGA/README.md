# SYSTOLIC_ARRAY_FPGA — 2×2 Systolic Array (pre-MIMO)

## Scope
This archive contains the files that were present in the uploaded ZIP, reorganized into the requested directory layout. The RTL source contents have **not been edited**. This is the standalone 2×2 systolic-array implementation; MIMO precoding is not included.

## Directory contents
- `rtl/`: the supplied `standalone_pl_top.v` wrapper.
- `tb/`: the supplied unit and integration testbenches, including `standalone_pl_tb.v`.
- `constraints/`: all three supplied XDC files. `zedboard.xdc` is retained as supplied.
- `simulation/waveforms/`: supplied waveform screenshots and `.wcfg` configuration.
- `simulation/waveform_database/`: empty; no `.wdb` file was present in the uploaded archive.
- `simulation/simulation_results/`: empty; no separate simulation log/result files were present.
- `reports/`: supplied synthesis reports and `vivado_messages.txt`.
- `checkpoints/`: supplied `top.dcp` checkpoint. A `.dcp` is not a programming bitstream.
- `bitstream/`: empty; no `.bit` or `.ltx` file was present in the uploaded archive.
- `project_2.xpr`: original Vivado project file, copied without modification.

## Important completeness note
The uploaded archive did **not** contain the following RTL source files referenced by `project_2.xpr`:

`accumulator.v`, `carry_save_adder.v`, `control_unit.v`, `csa_reduce.v`, `fulladder.v`, `fulladder32.v`, `fulladder33.v`, `fulladder4.v`, `input_buffer.v`, `partial_product.v`, `pe.v`, `pe_dff.v`, `pe_register.v`, `signed_multiplier.v`, `systolic_array.v`, and `top.v`.

They have intentionally **not** been recreated or replaced, because the request was to preserve the uploaded code without changing it. Consequently, this archive is an organized copy of the supplied material, but it is not yet a self-contained, independently rebuildable Vivado project. The original `.xpr` also retains its original file paths and has not been edited.

## Bitstream and timing status
- No `.bit` programming file or `.ltx` probes file was present in the supplied ZIP, so the `bitstream/` directory is intentionally empty.
- The supplied Vivado messages show `route_design` completed, but the reported final routed setup timing is WNS = -3.205 ns and TNS = -96.556 ns. This indicates the 10 ns clock timing target was not met in that run.
- The supplied archive contains synthesis utilization reports. It does not contain separate final implementation utilization, timing-summary, or DRC report files; these have not been fabricated.

## Before mentor handoff
Add the missing original RTL files from the source project, then reopen the project from this folder and correct/relink its source paths in Vivado. Re-run implementation and timing analysis. Only place actual generated `.bit` and `.ltx` files in `bitstream/` after verifying they exist.

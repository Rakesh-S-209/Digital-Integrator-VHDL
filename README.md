# Digital Integrator (VHDL)

A small, synthesizable synchronous digital integrator implemented in VHDL, with a self-checking testbench and a GHDL-based simulation workflow.

## Design overview

The integrator accumulates an unsigned 8-bit input value into a 16-bit register on each rising clock edge when `enable = '1'`.

\[
accumulator[n] = accumulator[n-1] + input[n]
\]

- **Clock:** rising-edge triggered
- **Reset:** synchronous, active high
- **Input:** `data_in` — 8-bit unsigned
- **Accumulator:** `accumulator_out` — 16-bit unsigned
- **Enable:** pauses accumulation when low
- **Overflow:** wraps modulo \(2^{16}\), as expected for a 16-bit unsigned register

This is a recreated academic-style implementation based on the digital-integrator concept discussed for the project. It is not represented as a recovered copy of any earlier source code.

## Repository structure

```text
Digital-Integrator-VHDL/
├── rtl/
│   └── digital_integrator.vhd
├── tb/
│   └── tb_digital_integrator.vhd
├── scripts/
│   └── run_sim.sh
├── Makefile
├── .gitignore
└── README.md
```

## Requirements

- GHDL (VHDL-2008 support)
- GNU Make (optional; alternatively run the commands below directly)

## Run simulation

### Linux / WSL

```bash
make test
```

Or run directly:

```bash
ghdl -a --std=08 rtl/digital_integrator.vhd
ghdl -a --std=08 tb/tb_digital_integrator.vhd
ghdl -e --std=08 tb_digital_integrator
ghdl -r --std=08 tb_digital_integrator --assert-level=error
```

### Windows PowerShell

Run the same GHDL commands individually from the repository root, or use an installed GNU Make environment.

A successful run ends with:

```text
All digital integrator test cases passed.
```

## Test coverage

The self-checking testbench verifies:

1. Synchronous reset clears the accumulator.
2. Accumulation over multiple clock cycles.
3. `enable = '0'` holds the previous accumulator value.
4. Re-enabling resumes accumulation.
5. 16-bit unsigned overflow wraps around.

## Example

If the input sequence on enabled clock edges is `10, 20, 5`, the accumulator output sequence is:

| Enabled edge | Input | Accumulator |
|---:|---:|---:|
| 1 | 10 | 10 |
| 2 | 20 | 30 |
| 3 | 5 | 35 |

## Design notes

- The RTL uses `ieee.numeric_std` and unsigned arithmetic.
- Reset is synchronous: the accumulator clears on a rising clock edge where `reset = '1'`.
- The design is parameterized by input and accumulator widths using VHDL generics.
- The default configuration matches an 8-bit input and 16-bit accumulator.

## Future extensions

- Add a programmable gain/decay factor.
- Add saturation arithmetic instead of wraparound.
- Add a valid/ready streaming interface.
- Add FPGA constraints and board-level pin assignments for a chosen target board.

## License

MIT. See [LICENSE](LICENSE).

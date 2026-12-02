# 4-bit Adder/Subtractor in Verilog

A 4-bit adder/subtractor using two's complement arithmetic, with a carry-out flag and a signed overflow flag. A single control input selects addition or subtraction.

## How it works

- `sub = 0`: `result = A + B`
- `sub = 1`: `result = A - B = A + (~B) + 1`
- Each bit of `B` is XORed with `sub`, which inverts `B` when subtracting. `sub` is also used as the carry-in, which supplies the extra `+1` of two's complement.
- Four full adders are chained as a ripple carry adder.
- `overflow` = carry into the top bit XOR carry out of the top bit. It signals that the signed result does not fit in 4 bits (range -8 to +7).
- `cout` is the carry out of the top bit. During subtraction, `cout = 1` means there was no borrow (`A >= B` as unsigned numbers).

## Ports

| Port | Direction | Width | Description |
|------|-----------|-------|-------------|
| `A` | input | 4 | First operand |
| `B` | input | 4 | Second operand |
| `sub` | input | 1 | 0 = add, 1 = subtract |
| `result` | output | 4 | Sum or difference (wraps around in 4 bits) |
| `cout` | output | 1 | Carry out (no borrow when subtracting) |
| `overflow` | output | 1 | Signed overflow flag |

## Files

| File | Description |
|------|-------------|
| `src/Adder_subtractor_4bit.v` | `full_adder` and `adder_subtractor_4bit` modules |
| `tb/Adder_subtractor_4bit_tb.v` | Self-checking exhaustive testbench |
| `docs/` | Waveform, schematic and console screenshots |

## Verification

The testbench checks all 512 input combinations (16 values of `A` x 16 values of `B` x 2 values of `sub`). A reference model computes the expected result, carry out and overflow with ordinary signed arithmetic, then compares them with the outputs of the design. Any mismatch prints a FAIL line, and the run ends with a PASS or FAIL summary. A few readable examples are also printed:

| Operation | Result (signed) | Overflow |
|-----------|-----------------|----------|
| 5 + 3 | -8 (8 does not fit in 4 bits) | 1 |
| 2 + 3 | 5 | 0 |
| 7 - (-1) | -8 (8 does not fit) | 1 |
| 3 - 5 | -2 | 0 |
| -8 - 1 | 7 (-9 does not fit) | 1 |

## How to simulate in Vivado

1. Create an RTL project and add `src/Adder_subtractor_4bit.v` as a design source.
2. Add `tb/Adder_subtractor_4bit_tb.v` as a simulation source and set `adder_subtractor_4bit_tb` as the top module.
3. Click **Run Simulation → Run Behavioral Simulation**.
4. Vivado's default run time is 1 us, but the 512 tests take about 2.6 us, so type `run all` in the Tcl Console. The console then ends with `PASS: all 512 tests passed.`

## Results

### Simulation waveform
https://github.com/santeshwar11/4-bit-adder-subtractor-verilog/blob/main/Screenshot%202026-11-21%20153520.png


### Elaborated schematic
The schematic shows the four chained full adders, the XOR gates that invert `B` when `sub = 1`, and the XOR gate that produces `overflow`.
https://github.com/santeshwar11/4-bit-adder-subtractor-verilog/blob/main/Screenshot%202026-11-21%20153615.png



## Tools

- AMD Vivado 2026.1 (behavioral simulation and schematic)

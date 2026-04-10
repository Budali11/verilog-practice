# verilog-practice FFT core

## What the project is
This repository contains an in-progress **512-point complex FFT** written in Verilog.

Main RTL blocks:
- `comp_multi.v` - fixed-point complex multiplier
- `btf.v` - radix-2 butterfly built around `comp_multi`
- `fft.v` - 512-point FFT network made from 9 stages of butterflies

There are also early placeholder files (`chirp_modulator.v`, `plora.v`, `fft.c`) that are not part of the working FFT path yet.

## Block diagram
```text
streaming complex input
        |
        v
+-------------------+
| 512-sample FIFO / |
| shift-register    |
+-------------------+
        |
        | bit-reversed readout
        v
+-------------------+
| FFT stage 0       | 256 radix-2 butterflies
+-------------------+
        |
        v
+-------------------+
| FFT stage 1       | 256 radix-2 butterflies
+-------------------+
        |
       ...
        |
        v
+-------------------+
| FFT stage 8       | 256 radix-2 butterflies
+-------------------+
        |
        v
flattened complex output bus
```

A butterfly computes:
- `Yp = Xp + Xq * W`
- `Yq = Xp - Xq * W`

## Fixed-point format
Current RTL uses **24-bit signed fixed-point values in Q8.16 format**:
- total width: 24 bits
- integer/sign portion: 8 bits
- fractional portion: 16 bits

Examples:
- `1.0` -> `0x010000`
- `-1.0` -> `0xFF0000`
- `0.5` -> `0x008000`

Twiddle files `mem_W_real.txt` and `mem_W_imag.txt` are stored in the same 24-bit two's-complement format.

> Note: the legacy `note` file still mentions 14-bit samples. The RTL and twiddle files clearly use **24-bit Q8.16**, so treat the RTL as the current source of truth.

## Simulation instructions
Example flow with Icarus Verilog:

### 1) Complex multiplier
```bash
mkdir -p build
iverilog -g2012 -o build/tb_comp_multi tb_comp_multi.v comp_multi.v
vvp build/tb_comp_multi
```

### 2) Butterfly
```bash
mkdir -p build
iverilog -g2012 -o build/tb_btf tb_btf.v btf.v comp_multi.v
vvp build/tb_btf
```

### 3) 512-point FFT top
```bash
mkdir -p build
iverilog -g2012 -o build/tb_fft tb_fft.v fft.v btf.v comp_multi.v
vvp build/tb_fft
```

Waveforms:
```bash
gtkwave tb_fft.vcd signal_list.gtkw
```

Notes:
- `tb_fft.v` loads twiddles from `mem_W_real.txt` and `mem_W_imag.txt`.
- This repo does not currently include a Makefile or automated regression script.
- In this workspace, no Verilog simulator was installed, so the commands above are documented but were not executed here.

## Current limitations
- Verification is still **smoke-test level**; the testbenches drive random data but do not compare against a golden FFT model.
- No automated pass/fail metric is implemented yet for `tb_comp_multi.v`, `tb_btf.v`, or `tb_fft.v`.
- `fft.c` is empty, so there is no checked-in software FFT reference model yet.
- `chirp_modulator.v` and `plora.v` are placeholders.
- The FFT top currently uses a **512-entry shift-register buffer**, not a framed streaming interface with `ready/last` style control.
- Metadata such as sample index, frame boundary, and overflow/saturation flags are not exposed.
- The codebase mixes `[0:23]` and `[23:0]` declarations across files, which should be standardized before deeper verification.

## Example results
These are small analytical examples based on the current fixed-point convention.

### Example twiddles
First entries from the checked-in twiddle ROM files:
- `W[0]  = 0x010000 + j0x000000` -> `1.000000 + j0.000000`
- `W[1]  = 0x00FFFB + j0xFFFCDC` -> `0.999924 - j0.012268`
- `W[2]  = 0x00FFEC + j0xFFF9B8` -> `0.999695 - j0.024536`

### Example butterfly math
If:
- `Xp = 1 + j0`
- `Xq = 0 + j1`
- `W  = 0 - j1`

Then:
- `Xq * W = 1 + j0`
- `Yp = 2 + j0`
- `Yq = 0 + j0`

In Q8.16 hex:
- `Xp = (0x010000, 0x000000)`
- `Xq = (0x000000, 0x010000)`
- `W  = (0x000000, 0xFF0000)`
- `Yp = (0x020000, 0x000000)`
- `Yq = (0x000000, 0x000000)`

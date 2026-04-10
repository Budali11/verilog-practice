# Architecture

## FFT flow
`fft.v` implements a **radix-2 decimation-in-time (DIT) 512-point FFT**.

High-level flow:
1. Incoming complex samples are shifted into `x_fifo_real` / `x_fifo_imag`.
2. Once data is considered valid, stage 0 reads the buffered samples in **bit-reversed order**.
3. The design runs through `log2(512) = 9` butterfly stages.
4. Final stage outputs are flattened onto `y_real` and `y_imag`.

Each stage is built from `btf` instances, and each `btf` instantiates one `comp_multi` for the twiddle multiply.

## Stage structure
For `N = 512`:
- number of stages = `9`
- butterflies per stage = `N / 2 = 256`

For stage `i`:
- groups = `N >> (1 + i)`
- butterflies per group = `1 << i`
- twiddle stride = `N >> (1 + i)`

### Per-stage view
| Stage `i` | Groups | Butterflies/group | Twiddle indices used |
|---|---:|---:|---|
| 0 | 256 | 1 | `W[0]` |
| 1 | 128 | 2 | `W[0]`, `W[128]` |
| 2 | 64  | 4 | `W[0]`, `W[64]`, `W[128]`, `W[192]` |
| 3 | 32  | 8 | `W[k*32]` |
| 4 | 16  | 16 | `W[k*16]` |
| 5 | 8   | 32 | `W[k*8]` |
| 6 | 4   | 64 | `W[k*4]` |
| 7 | 2   | 128 | `W[k*2]` |
| 8 | 1   | 256 | `W[k]` |

This matches the RTL expression:
```verilog
W_real[k*(N>>(1+i))]
W_imag[k*(N>>(1+i))]
```

## Butterfly structure
`btf.v` computes:
```text
T  = Xq * W
Yp = Xp + T
Yq = Xp - T
```

Implementation notes:
- `comp_multi.v` performs the complex multiply.
- `btf.v` delays `Xp` so it can be aligned with the multiplier result.
- `out_valid` is asserted when the multiply result is considered valid.

## Bit-reversal
Stage 0 input uses:
```verilog
x_in_real[i][0] = x_fifo_real[rvs(i)]
x_in_imag[i][0] = x_fifo_imag[rvs(i)]
```

`rvs()` reverses the `logN` address bits. For a 9-bit address:
- index `3  = 000000011b` becomes `384 = 110000000b`
- index `5  = 000000101b` becomes `320 = 101000000b`

This is the standard DIT FFT arrangement: **bit-reversed input ordering, natural output ordering**.

## Valid propagation
The stage-valid chain is:
- `x_in_valid[0] = fifo_valid`
- `x_in_valid[i] = &y_out_valid[i-1]` for later stages
- `output_valid = &y_out_valid[logN-1]`

So a stage only advances when all butterfly valid bits in the previous stage are high.

## Data packaging
Twiddles enter `fft.v` as flattened buses:
- `W_real_flat[(N/2)*24-1:0]`
- `W_imag_flat[(N/2)*24-1:0]`

The top expands them into array form and later flattens final outputs back into:
- `y_real[N*24-1:0]`
- `y_imag[N*24-1:0]`

## Current architectural caveats
- The input buffer is currently a shift-register array, not a true circular FIFO.
- The design assumes a full 512-sample block is present before meaningful FFT output is used, but explicit frame tracking is not yet implemented.
- No scaling schedule is applied between stages, so overflow behavior needs to be characterized during verification.
- The repo does not yet contain a documented throughput/latency budget for the full FFT path.

# Verification

## Current verification status
Verification exists, but it is currently **stimulus-only / smoke-test level** rather than full self-checking regression.

## What is tested
### `tb_comp_multi.v`
- Instantiates `comp_multi`
- Drives random input values every clock
- Dumps waveforms to `tb_comp_multi.vcd`
- Does **not** check the RTL result against an expected complex product

### `tb_btf.v`
- Instantiates `btf`
- Drives random `Xp`, `Xq`, and `W`
- Dumps waveforms to `tb_btf.vcd`
- Does **not** check butterfly outputs against expected `Xp +/- Xq*W`

### `tb_fft.v`
- Instantiates `fft #(512)`
- Loads twiddles from `mem_W_real.txt` and `mem_W_imag.txt`
- Drives random complex input samples
- Dumps waveforms to `tb_fft.vcd`
- Does **not** compare FFT outputs against a software/reference FFT

## What golden model is used
At the moment, the repo has only **partial reference support**:
- `generate_W.py` acts as the generator for twiddle coefficients in Q8.16 format.
- `fft.c` exists but is empty, so there is **no checked-in software FFT golden model** yet.
- Therefore, the current testbenches rely on waveform inspection rather than automated numerical comparison.

## Error metric / pass criteria
### Current state
There is currently **no implemented pass/fail metric** in the repo for FFT correctness.

Specifically, the repository does not yet define:
- maximum absolute error
- mean-squared error
- signal-to-quantization-noise ratio target
- per-stage tolerance budget
- overflow/saturation acceptance criteria

### Recommended pass criteria for next step
When a golden model is added, a practical first pass would be:
1. Convert RTL outputs from Q8.16 to floating point.
2. Compare them against a software FFT using the same twiddle/sign convention.
3. Check at least:
   - exact match for simple deterministic vectors (impulse, DC, single tone)
   - max absolute error per real/imag component
   - optional RMS error across all 512 bins
4. Fail the test if any bin exceeds the allowed tolerance.

A reasonable initial target for unit tests would be:
- `comp_multi`: exact integer match in Q8.16 arithmetic
- `btf`: exact integer match when no overflow occurs
- `fft`: bounded fixed-point error versus software model, with the tolerance documented explicitly in the testbench

## Suggested deterministic test vectors
The following vectors would improve confidence quickly:
- impulse: `x[0]=1`, all others `0`
- DC input: constant real value, imag = 0
- single-bin complex tone
- alternating sign sequence
- max/min near-overflow values
- purely real input and purely imaginary input

## Gaps to close
- Add a software FFT golden model (`fft.c` or Python)
- Make all testbenches self-checking
- Add deterministic vectors before random tests
- Record expected latency from input block acceptance to `output_valid`
- Add regression commands (Makefile or script)

# PMI-Inspired FPGA Spectral Demodulator

A simulation-verified VHDL demonstrator for streaming data reduction in a
polarimetric imaging instrument. The design was inspired by the data-flow
requirements of the Photospheric Magnetic Field Imager (PMI) for ESA's Vigil
mission.

> This is an independent educational demonstrator. It does not reproduce PMI
> flight hardware, proprietary firmware, or flight algorithms.

## What it does

The RTL accepts four consecutive unsigned ADC samples for each of six spectral
positions. It produces simplified Stokes-like data products:

```text
I = (s0 + s1 + s2 + s3) / 4
Q = (s0 + s1 - s2 - s3) / 4
U = (s0 - s1 + s2 - s3) / 4
V = (s0 - s1 - s2 + s3) / 4
```

One complete spectral frame therefore contains 24 accepted samples.

The simplified equations demonstrate the digital data path and signed
fixed-point arithmetic. A real instrument would use a calibrated demodulation
matrix. The four outputs are therefore demonstrator values, not calibrated
flight data products.

## Interface

| Signal | Purpose |
| --- | --- |
| `sample_in` | Configurable-width ADC sample |
| `sample_valid` | Qualifies an incoming sample |
| `stokes_i/q/u/v` | Simplified Stokes output products |
| `spectral_idx` | Spectral position from 0 to 5 |
| `result_valid` | One-clock pulse after each four-sample cycle |
| `frame_valid` | One-clock pulse after spectral position 5 |

## Architecture

```mermaid
flowchart LR
    A["ADC sample stream"] --> B["4-state sequencer"]
    B --> C["Fixed-point demodulation"]
    C --> D["Spectral index 0-5"]
    D --> E["Result and frame strobes"]
```

## Verification

The self-checking testbench:

- supplies 24 samples covering six spectral positions;
- checks every calculated `I`, `Q`, `U`, and `V` value;
- checks all spectral indices;
- verifies that `result_valid` occurs once per position;
- verifies that `frame_valid` occurs only at the end of the frame.

Expected ModelSim transcript:

```text
PASS: six-position spectral frame verified
```

## Run in ModelSim

Open ModelSim, change to the repository's `sim` directory, and run:

```tcl
do run.do
```

The script creates the work library, compiles the RTL and testbench, starts the
simulation, adds the relevant signals, and runs the test.

## Repository structure

```text
.
|-- src/
|   `-- spectral_stokes_demod.vhd
|-- sim/
|   |-- tb_spectral_stokes_demod.vhd
|   `-- run.do
|-- LICENSE
`-- README.md
```

## Current scope

Completed:

- synthesizable streaming RTL;
- four-state modulation sequencing;
- six-position spectral framing;
- signed fixed-point arithmetic;
- self-checking ModelSim verification.

Future work:

- configurable calibration/demodulation coefficients;
- ADC and instrument-control interfaces;
- synthesis, timing analysis, and on-board validation.

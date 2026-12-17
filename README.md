# pwm-verilog

PWM generator written in Verilog: a free-running counter plus a comparator, with parameterizable width (8 bits by default).

## How it works

- Every rising clock edge the counter increments (0 to `2^WIDTH - 1`, then wraps).
- `duty` is copied into `duty_reg` on the last count of each period, so a new value always takes effect at the start of the next period, without extra pulses.
- `pwm_out` is high while `counter < duty_reg`.
- Duty cycle = `duty / 2^WIDTH`. PWM frequency = `f_clk / 2^WIDTH` (390.6 kHz with a 100 MHz clock and `WIDTH = 8`).

## Parameters

| Parameter | Default | Description |
|---|---|---|
| `WIDTH` | 8 | Counter and `duty` width in bits |

```verilog
pwm #(.WIDTH(10)) my_pwm (.clk(clk), .reset(reset), .duty(duty), .pwm_out(pwm_out));
```

## Ports

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | Clock |
| `reset` | in | 1 | Synchronous reset (active high) |
| `duty` | in | `WIDTH` | Duty cycle (0 to `2^WIDTH - 1`) |
| `pwm_out` | out | 1 | PWM output |

## Run the simulation

Requires Icarus Verilog (and GTKWave to view the waveforms).

```
make sim            # compile and run the self-checking testbench
gtkwave dump.vcd    # view the waveforms
make clean          # remove generated files
```

The testbench measures the high time over one full period for several duty values, including 0 and the maximum, and checks that a mid-period `duty` change only takes effect in the next period. It prints PASS/FAIL for each one and exits with an error if any test fails.

Or paste both files into [EDA Playground](https://www.edaplayground.com) with Icarus Verilog.

## Synthesis

`make synth` synthesizes the design for Gowin FPGAs with Yosys. Results with `WIDTH = 8` (Yosys 0.52):

| Resource | Count |
|---|---|
| Flip-flops (9 DFFR + 8 DFFE) | 17 |
| ALU | 16 |
| LUTs (3 LUT1 + 1 LUT2 + 2 LUT4) | 6 |
| MUX2_LUT5 | 1 |

## Known limitations

- Maximum duty is `(2^WIDTH - 1) / 2^WIDTH` (99.6% with 8 bits), not 100%.
- `duty` must be synchronous to `clk`; synchronize it first if it comes from switches or another clock domain.

## Roadmap

- [x] Self-checking testbench (PASS/FAIL)
- [x] Parameterizable width (`WIDTH`)
- [ ] Prescaler for configurable PWM frequency (e.g. 20 kHz)
- [x] Makefile
- [x] GitHub Actions CI
- [x] Latch `duty` at the start of each period
- [x] Synthesis results with Yosys (FFs / LUTs)

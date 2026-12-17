# pwm-verilog

PWM generator written in Verilog: an 8-bit free-running counter plus a comparator.

## How it works

- Every rising clock edge the counter increments (0 to 255, then wraps).
- `pwm_out` is high while `counter < duty`.
- Duty cycle = `duty / 256`. PWM frequency = `f_clk / 256` (390.6 kHz with a 100 MHz clock).

## Ports

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | Clock |
| `reset` | in | 1 | Synchronous reset (active high) |
| `duty` | in | 8 | Duty cycle (0 to 255) |
| `pwm_out` | out | 1 | PWM output |

## Run the simulation

```
iverilog -g2012 -o sim rtl/pwm.sv tb/tb_pwm.sv
vvp sim
gtkwave dump.vcd
```

Or paste both files into [EDA Playground](https://www.edaplayground.com) with Icarus Verilog.

## Known limitations

- Maximum duty is 255/256 (99.6%), not 100%.

## Roadmap

- [ ] Self-checking testbench (PASS/FAIL)
- [ ] Parameterizable width (`WIDTH`)
- [ ] Prescaler for configurable PWM frequency (e.g. 20 kHz)
- [ ] Makefile + GitHub Actions CI
- [ ] Synthesis results with Yosys (FFs / LUTs)

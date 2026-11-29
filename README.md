# Variable Duty-Cycle PWM Generator (Verilog)

A PWM generator whose duty cycle is adjusted in 10% steps using two debounced push buttons.

- 100 MHz clock in, 10 MHz PWM out (10 clocks per period)
- Duty cycle 0-100%, starts at 50%
- Buttons are sampled slowly and edge-detected, so one press gives one step
- Self-checking testbench, simulated with Icarus Verilog and viewed in GTKWave

## Layout

```
src/pwm_generator.v      PWM_Generator_Verilog + DFF_PWM
tb/tb_pwm_generator.v    self-checking testbench, dumps pwm.vcd
Makefile                 sim / wave / clean
.github/workflows/       CI: runs the simulation on every push
```

## Ports

| Port            | Dir | Description                    |
|-----------------|-----|--------------------------------|
| `clk`           | in  | 100 MHz clock                  |
| `increase_duty` | in  | button: +10% duty              |
| `decrease_duty` | in  | button: -10% duty              |
| `PWM_OUT`       | out | PWM output                     |

Parameter `DEBOUNCE_COUNT` (default `25000000`, about 4 Hz sampling at 100 MHz). The testbench overrides it to `1`.

## How it works

- `counter_PWM` counts 0-9; `PWM_OUT = counter_PWM < DUTY_CYCLE`.
- `counter_debounce` makes a slow enable pulse. Two enable-gated flip-flops per button hold the current and previous sample; a rising edge produces a single-clock increment/decrement pulse.
- `DUTY_CYCLE` is clamped to 0-10.

## Simulate

Requires [Icarus Verilog](https://steveicarus.github.io/iverilog/) and optionally GTKWave.

```
make sim     # compile, run, print PASS/FAIL
make wave    # also open pwm.vcd in GTKWave
make clean
```

Expected: `DUTY_CYCLE` goes 5 -> 6 -> 7 -> 8 -> 7 -> 6 -> 5 and the run ends with `ALL TESTS PASSED`.

## Running on an FPGA

Instantiate `PWM_Generator_Verilog` with the default `DEBOUNCE_COUNT`, assign `clk`, the two buttons and `PWM_OUT` in your constraints file.

## Credits

Based on the PWM generator project from [fpga4student.com](https://www.fpga4student.com). Refactored with a parameterised debounce count, a self-checking testbench, a Makefile and CI.

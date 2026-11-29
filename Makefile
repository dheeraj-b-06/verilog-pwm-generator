SRC = src/pwm_generator.v
TB  = tb/tb_pwm_generator.v

.PHONY: sim wave clean

sim:
	iverilog -o pwm.vvp $(SRC) $(TB)
	vvp pwm.vvp | tee sim.log
	@! grep -q FAIL sim.log

wave: sim
	gtkwave pwm.vcd

clean:
	rm -f pwm.vvp pwm.vcd sim.log

# Makefile for pwm-verilog

SRC = rtl/pwm.sv
TB  = tb/tb_pwm.sv
TOP = pwm

.PHONY: sim synth clean

# Compile and run the self-checking testbench
sim:
	iverilog -g2012 -Wall -o sim $(SRC) $(TB)
	vvp sim

# Synthesize for Gowin and show resources
synth:
	yosys -p "synth_gowin -top $(TOP); stat" $(SRC)

# Remove generated files
clean:
	rm -f sim dump.vcd

GHDL ?= ghdl
STD  ?= 08

RTL := rtl/digital_integrator.vhd
TB  := tb/tb_digital_integrator.vhd

.PHONY: all analyze elaborate test clean

all: test

analyze:
	$(GHDL) -a --std=$(STD) $(RTL)
	$(GHDL) -a --std=$(STD) $(TB)

elaborate: analyze
	$(GHDL) -e --std=$(STD) tb_digital_integrator

test: elaborate
	$(GHDL) -r --std=$(STD) tb_digital_integrator --assert-level=error

clean:
	rm -f work-obj*.cf tb_digital_integrator *.o *.ghw

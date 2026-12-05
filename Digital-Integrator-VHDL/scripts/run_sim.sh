#!/usr/bin/env sh
set -eu
ghdl -a --std=08 rtl/digital_integrator.vhd
ghdl -a --std=08 tb/tb_digital_integrator.vhd
ghdl -e --std=08 tb_digital_integrator
ghdl -r --std=08 tb_digital_integrator --assert-level=error

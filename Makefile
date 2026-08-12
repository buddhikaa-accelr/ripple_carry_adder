VLOG = vlog
VSIM = vsim
WORK = sim/work
TOP  = tb_rca_4bit_registered
COMB_TOP = tb_rca_4bit_comb
RTL_REG = rtl/full_adder.sv rtl/rca_4bit_registered.sv
RTL_COMB = rtl/full_adder.sv rtl/rca_4bit_comb.sv
TB   = tb/tb_rca_4bit_registered.sv
COMB_TB = tb/tb_rca_4bit_comb.sv

all: sim/dump.vcd sim/dump_comb.vcd

$(WORK)/.init:
	mkdir -p sim
	vlib $(WORK)
	vmap work $(WORK)
	touch $(WORK)/.init

compile: $(WORK)/.init
	$(VLOG) -sv $(RTL_REG) $(TB)

sim: compile
	$(VSIM) -c work.$(TOP) -do "run -all; quit"

wave: compile
	$(VSIM) work.$(TOP) -do "do sim/wave.do; run -all"

compile_comb: $(WORK)/.init
	$(VLOG) -sv $(RTL_COMB) $(COMB_TB)

wave_comb: compile_comb
	$(VSIM) work.$(COMB_TOP) -do "do sim/wave_comb.do; run -all"

sim/dump.vcd: compile
	$(VSIM) -c -voptargs=+acc work.$(TOP) -do "run -all; quit"

sim/dump_comb.vcd: compile_comb
	$(VSIM) -c -voptargs=+acc work.$(COMB_TOP) -do "run -all; quit"

clean:
	rm -rf sim/work sim/*.wlf sim/*.jou sim/dump.vcd sim/dump_comb.vcd

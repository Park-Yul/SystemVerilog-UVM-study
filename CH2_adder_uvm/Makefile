VCS_OPTS = -full64 -sverilog
VCS_OPTS += -ntb_opts uvm-1.2
VCS_OPTS += -timescale=1ns/1ps
VCS_OPTS += -debug_access+all -kdb -lca
VCS_OUTPUT = -o simv
VCS_RTL_SRC = ./rtl/adder_uvm.sv
VCS_TB_SRC = ./tb/tb_adder_uvm.sv

SIMV_OPTS = +UVM_TESTNAME=adder_test
SIMV_OPTS += +UVM_VERBOSITY=UVM_MEDIUM
SUMV_OPTS += +ntb_random_seed=1234
compile:
	vcs $(VCS_OPTS) $(VCS_OUTPUT) $(VCS_RTL_SRC) $(VCS_TB_SRC)

sim: compile
	./simv $(SIMV_OPTS)

clean:
	rm -rf simv* csrc *.log *.key *.h

.PHONY: compile simv clean

`include "uvm_macros.svh"
import uvm_pkg::*;

class hello_test extends uvm_test;
    `uvm_component_utils(hello_test)

    // construct
    function new(string name = "hello_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info("BUILD", "Configuring Testbench", UVM_MEDIUM);
    endfunction

    // connect_phase
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        `uvm_info("CONNECT", "Configuring Testbench", UVM_MEDIUM);
    endfunction

    // run_phase
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        `uvm_info("RUN", "===============================", UVM_LOW);
        `uvm_info("HELLO", "First UVM program. Hello UVM!", UVM_LOW);
        `uvm_info("RUN", "===============================", UVM_LOW);
        phase.drop_objection(this);
    endtask

    // report_phase
    function void report_phase(uvm_phase phase);
        `uvm_info("REPORT", "Test Success", UVM_MEDIUM);
    endfunction
endclass

module test_uvm ();
    initial begin
        run_test("hello_test");
    end
endmodule

`include "uvm_macros.svh"
import uvm_pkg::*;

// interface
interface OOO_if (
    input logic i_clk
);
    // interfaces

    // clocking

    // assertion

endinterface


// OOO_item(object)
class OOO_item extends uvm_sequence_item;
    // transactions

    // constraints

    // uvm factory registy(component)
    `uvm_object_utils_begin(OOO_item)
    // `uvm_filed_int(item_name, UVM_ALL_ON)
    `uvm_object_utils_end

    // new
    function new(string name = "OOO_item");
        super.new(name);
    endfunction

    // convert2string
    virtual function string convert2string();
        return $sformatf("===");
    endfunction

endclass

// OOO_seq(object)
class OOO_seq extends uvm_sequence #(OOO_item);
    // uvm factory registy(component)
    `uvm_object_utils(OOO_seq)

    // new
    function new(string name = "OOO_seq");
        super.new(name);
    endfunction

    // body
    virtual task body();
        OOO_item u_item;
        u_item = OOO_item::type_id::create("ITEM");
        start_item(u_item);
        // my code
        finish_item(u_item);
    endtask

    // user function & task
endclass

// OOO_drv(component L4)
class OOO_drv extends uvm_driver #(OOO_item);
    // uvm factory registy(component)
    `uvm_component_utils(OOO_drv)

    // interface declaration
    virtual OOO_if u_if;

    // new
    function new(string name = "OOO_drv", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual OOO_if)::get(this, "", "u_if", u_if)) begin
            `uvm_fatal("DRV", "virtual interface config db get fail!")
        end
    endfunction

    // connect_phase(Typically no use)
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // run_phase
    virtual task run_phase(uvm_phase phase);
        forever begin
            seq_item_port.get_next_item(req);
            // my code
            seq_item_port.item_done();
        end
    endtask

    // report_phase(Typically no use)
    virtual function void report_phase(uvm_phase phase);
    endfunction
endclass

// OOO_mon(component L4)
class OOO_mon extends uvm_monitor;
    // uvm factory registy(component)
    `uvm_component_utils(OOO_mon)

    // handle declaration
    uvm_analysis_port #(OOO_item) u_ap;

    // interface declaration
    virtual OOO_if u_if;

    // new
    function new(string name = "OOO_mon", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        u_ap = new("AP", this);
        if (!uvm_config_db#(virtual OOO_if)::get(this, "", "u_if", u_if)) begin
            `uvm_fatal("MON", "virtual interface config db get fail!")
        end
    endfunction

    // connect_phase(Typically no use)
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // run_phase
    virtual task run_phase(uvm_phase phase);
        forever begin
            // my code
        end
    endtask

    // report_phase(Typically no use)
    virtual function void report_phase(uvm_phase phase);
    endfunction
endclass

// OOO_agt(component L3)
class OOO_agt extends uvm_agent;
    // uvm factory registy(component)
    `uvm_component_utils(OOO_agt)

    // handle declaration
    uvm_sequencer #(OOO_item) u_sqr;
    OOO_drv u_drv;
    OOO_mon u_mon;

    // new
    function new(string name = "OOO_agt", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        u_sqr = uvm_sequencer#(OOO_item)::type_id::create("SQR", this);
        u_drv = OOO_drv::type_id::create("DRV", this);
        u_mon = OOO_mon::type_id::create("MON", this);
    endfunction

    // connect_phase
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        u_drv.seq_item_port.connect(u_sqr.seq_item_export);
    endfunction

    // run_phase(Typically no use)
    virtual task run_phase(uvm_phase phase);
    endtask

    // report_phase(Typically no use)
    virtual function void report_phase(uvm_phase phase);
    endfunction
endclass

// OOO_scb(component L3)
class OOO_scb extends uvm_scoreboard;
    // uvm factory registy(component)
    `uvm_component_utils(OOO_scb)

    // handle declaration
    uvm_analysis_imp #(OOO_item, OOO_scb) u_imp;

    // new
    function new(string name = "OOO_scb", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        u_imp = new("IMP", this);
    endfunction

    // connect_phase(Typically no use)
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // run_phase(Typically no use)
    virtual task run_phase(uvm_phase phase);
    endtask

    // write
    virtual function void write(OOO_item u_item);
        // my code
    endfunction

    // report_phase
    virtual function void report_phase(uvm_phase phase);
    endfunction
endclass

// OOO_subs(component L3)
class OOO_subs extends uvm_subscriber #(OOO_item);
    // uvm factory registy(component)
    `uvm_component_utils(OOO_subs)

    // handle declaration
    OOO_item tr;

    // covergroup
    covergroup u_cg;
    endgroup

    // new
    function new(string name = "OOO_subs", uvm_component parent = null);
        super.new(name, parent);
        u_cg = new();
    endfunction

    // write
    virtual function void write(OOO_item t);
        tr = t;
        u_cg.sample();
    endfunction

    // build_phase(Typically no use)
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
    endfunction

    // connect_phase(Typically no use)
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // run_phase(Typically no use)
    virtual task run_phase(uvm_phase phase);
    endtask

    // report_phase
    virtual function void report_phase(uvm_phase phase);
        `uvm_info("COV", "===========", UVM_LOW)
    endfunction
endclass

// OOO_env(component L2)
class OOO_env extends uvm_env;
    // uvm factory registy(component)
    `uvm_component_utils(OOO_env)

    // handle declaration
    OOO_agt  u_agt;
    OOO_scb  u_scb;
    OOO_subs u_subs;

    // new
    function new(string name = "OOO_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        u_agt  = OOO_agt::type_id::create("AGT", this);
        u_scb  = OOO_scb::type_id::create("SCB", this);
        u_subs = OOO_subs::type_id::create("SUBS", this);
    endfunction

    // connect_phase
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        u_agt.u_mon.u_ap.connect(u_scb.u_imp);
        u_agt.u_mon.u_ap.connect(u_subs.analysis_export);
    endfunction

    // run_phase(typically no use)
    virtual task run_phase(uvm_phase phase);
    endtask

    // report_phase(typically no use)
    virtual function void report_phase(uvm_phase phase);
    endfunction
endclass

// OOO_test(component L1)
class OOO_test extends uvm_test;
    // uvm factory registy(component)
    `uvm_component_utils(OOO_test)

    // handle declaration
    OOO_env u_env;

    // new
    function new(string name = "OOO_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        u_env = OOO_env::type_id::create("ENV", this);
    endfunction

    // connect_phase(typically no use)
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // run_phase
    virtual task run_phase(uvm_phase phase);
        OOO_seq u_seq;
        phase.raise_objection(this);
        u_seq = OOO_seq::type_id::create("SEQ");
        u_seq.start(u_env.u_agt.u_sqr);
        #10;
        phase.drop_objection(this);
    endtask

    // report_phase
    virtual function void report_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction
endclass

// tb_OOO_uvm
module tb_OOO_uvm;
    // logic
    logic i_clk;

    // clock generation
    initial begin
        i_clk = 1'b0;
        forever #5 i_clk = ~i_clk;
    end

    // OOO_if instantiation
    OOO_if u_if (.i_clk(i_clk));

    // OOO_uvm instantiation

    // run_test
    initial begin
        uvm_config_db#(virtual OOO_if)::set(null, "*", "u_if", u_if);
        run_test("OOO_test");
    end

    // verdi
`ifdef VERDI
    initial begin
        $fsdbDumpfile("wave.fsdb");
        $fsdbDumpvars(0);
    end
`endif
endmodule

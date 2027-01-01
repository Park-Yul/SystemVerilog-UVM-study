`include "uvm_macros.svh"
import uvm_pkg::*;

// `define VERDI

// interface
interface OOO_if (
    input logic i_clk
);
    // interfaces

    // clocking(drv, mon)

    // assertion

endinterface


// OOO_item(object)
class OOO_item extends uvm_sequence_item;
    // transactions

    // constraints

    // uvm factory registry(object)
    `uvm_object_utils_begin(OOO_item)
    // `uvm_field_int(item_name, UVM_ALL_ON)
    `uvm_object_utils_end

    // new
    function new(string name = "OOO_item");
        super.new(name);
    endfunction

    // convert2string
    virtual function string convert2string();
        return $sformatf("==="); // my code
    endfunction

endclass

// OOO_base_seq(object)
class OOO_base_seq extends uvm_sequence #(OOO_item);
    // uvm factory registry(object)
    `uvm_object_utils(OOO_base_seq)

    // handle declaration
    OOO_item u_item;

    // new
    function new(string name = "OOO_base_seq");
        super.new(name);
    endfunction

    // do_write
    virtual task do_write();
        u_item = OOO_item::type_id::create("ITEM");
        start_item(u_item);
        // my code
        finish_item(u_item);
    endtask

    // do_read
    virtual task do_read();
        u_item = OOO_item::type_id::create("ITEM");
        start_item(u_item);
        // my code
        finish_item(u_item);
    endtask

endclass

// OOO_my_first_seq(object)
class OOO_my_first_seq extends OOO_base_seq;
    // uvm factory registry(object)
    `uvm_object_utils(OOO_my_first_seq)

    // repeat number
    int repeat_num = 10;

    // new
    function new(string name = "OOO_my_first_seq");
        super.new(name);
    endfunction

    // body
    virtual task body();
        `uvm_info("SEQ", "===", UVM_LOW) // my code
        repeat(repeat_num) begin
            do_write();
            do_read();
            // my code
        end
    endtask

endclass

// OOO_my_second_seq(object)
class OOO_my_second_seq extends OOO_base_seq;
    // uvm factory registry(object)
    `uvm_object_utils(OOO_my_second_seq)

    // repeat number
    int repeat_num = 10;

    // new
    function new(string name = "OOO_my_second_seq");
        super.new(name);
    endfunction

    // body
    virtual task body();
        `uvm_info("SEQ", "===", UVM_LOW)
        repeat(repeat_num) begin
            req = OOO_item::type_id::create("REQ");
            start_item(req);
            // my code
            finish_item(req);
        end
    endtask

endclass


// OOO_drv(component L4)
class OOO_drv extends uvm_driver #(OOO_item);
    // uvm factory registry(component)
    `uvm_component_utils(OOO_drv)

    // interface declaration
    virtual OOO_if u_if;

    // new
    function new(string name = "OOO_drv", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // 1. build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        // interface build
        if (!uvm_config_db#(virtual OOO_if)::get(this, "", "u_if", u_if)) begin
            `uvm_fatal("DRV", "virtual interface config db get fail!")
        end
    endfunction

    // 2. connect_phase(Typically no use)
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // 3. run_phase
    virtual task run_phase(uvm_phase phase);
        drive_reset();
        forever begin
            seq_item_port.get_next_item(req);
            drive(req);
            // my code
            seq_item_port.item_done();
        end
    endtask

    // drive_reset
    virtual task drive_reset();
        // my code
    endtask

    // drive
    virtual task drive(OOO_item tr);
        // my code
    endtask

    // 4. report_phase(Typically no use)
    virtual function void report_phase(uvm_phase phase);
    endfunction

endclass

// OOO_mon(component L4)
class OOO_mon extends uvm_monitor;
    // uvm factory registry(component)
    `uvm_component_utils(OOO_mon)

    // interface declaration
    virtual OOO_if u_if;

    // handle declaration
    uvm_analysis_port #(OOO_item) u_ap; // port : caller

    // new
    function new(string name = "OOO_mon", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // 1. build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        // interface, ap build
        if (!uvm_config_db#(virtual OOO_if)::get(this, "", "u_if", u_if)) begin
            `uvm_fatal("MON", "virtual interface config db get fail!")
        end
        u_ap = new("AP", this);
    endfunction

    // 2. connect_phase(Typically no use)
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // 3. run_phase
    virtual task run_phase(uvm_phase phase);
        OOO_item u_item;
        forever begin
            // my code
        end
    endtask

    // 4. report_phase(Typically no use)
    virtual function void report_phase(uvm_phase phase);
    endfunction

endclass

// OOO_agt(component L3)
class OOO_agt extends uvm_agent;
    // uvm factory registry(component)
    `uvm_component_utils(OOO_agt)

    // handle declaration
    uvm_sequencer #(OOO_item) u_sqr;
    OOO_drv u_drv;
    OOO_mon u_mon;

    // new
    function new(string name = "OOO_agt", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // 1. build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        // sqr, drv, mon build
        u_sqr = uvm_sequencer#(OOO_item)::type_id::create("SQR", this);
        u_drv = OOO_drv::type_id::create("DRV", this);
        u_mon = OOO_mon::type_id::create("MON", this);
    endfunction

    // 2. connect_phase
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        // drv & sqr connection
        u_drv.seq_item_port.connect(u_sqr.seq_item_export); // port : caller, export : callee
    endfunction

    // 3. run_phase(Typically no use)
    virtual task run_phase(uvm_phase phase);
    endtask

    // 4. report_phase(Typically no use)
    virtual function void report_phase(uvm_phase phase);
    endfunction

endclass

// OOO_scb(component L3)
class OOO_scb extends uvm_scoreboard;
    // uvm factory registry(component)
    `uvm_component_utils(OOO_scb)

    // handle declaration
    uvm_analysis_imp #(OOO_item, OOO_scb) u_imp;

    // new
    function new(string name = "OOO_scb", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // 1. build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        // imp build
        u_imp = new("IMP", this);
    endfunction

    // 2. connect_phase(Typically no use)
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // 3. run_phase(Typically no use)
    virtual task run_phase(uvm_phase phase);
    endtask

    // write
    virtual function void write(OOO_item tr);
        `uvm_info("SCB","===", UVM_LOW)
        // my code
    endfunction

    // 4. report_phase
    virtual function void report_phase(uvm_phase phase);
        // my code
    endfunction
endclass

// OOO_subs(component L3)
class OOO_subs extends uvm_subscriber #(OOO_item);
    // uvm factory registry(component)
    `uvm_component_utils(OOO_subs)

    // handle declaration
    OOO_item u_item;

    // covergroup
    covergroup u_cg;
        // cover group
        // cross coverage
    endgroup

    // new
    function new(string name = "OOO_subs", uvm_component parent = null);
        super.new(name, parent);
        // cg build
        u_cg = new();
    endfunction

    // write
    virtual function void write(OOO_item t);
        // coverage hit
        u_item = t;
        u_cg.sample();
    endfunction

    // 1. build_phase(Typically no use)
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
    endfunction

    // 2. connect_phase(Typically no use)
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // 3. run_phase(Typically no use)
    virtual task run_phase(uvm_phase phase);
    endtask

    // 4. report_phase
    virtual function void report_phase(uvm_phase phase);
        `uvm_info("COV", "===", UVM_LOW)
    endfunction

endclass

// OOO_env(component L2)
class OOO_env extends uvm_env;
    // uvm factory registry(component)
    `uvm_component_utils(OOO_env)

    // handle declaration
    OOO_agt  u_agt;
    OOO_scb  u_scb;
    OOO_subs u_subs;

    // new
    function new(string name = "OOO_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // 1. build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        // agt, scb, subs build
        u_agt  = OOO_agt::type_id::create("AGT", this);
        u_scb  = OOO_scb::type_id::create("SCB", this);
        u_subs = OOO_subs::type_id::create("SUBS", this);
    endfunction

    // 2. connect_phase
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        // mon & scb, mon & subs connection
        u_agt.u_mon.u_ap.connect(u_scb.u_imp);
        u_agt.u_mon.u_ap.connect(u_subs.analysis_export); // port : caller, export : callee
    endfunction

    // 3. run_phase(typically no use)
    virtual task run_phase(uvm_phase phase);
    endtask

    // 4. report_phase(typically no use)
    virtual function void report_phase(uvm_phase phase);
    endfunction

endclass

// OOO_base_test(component L1)
class OOO_base_test extends uvm_test;
    // uvm factory registry(component)
    `uvm_component_utils(OOO_base_test)

    // handle declaration
    OOO_env u_env;

    // new
    function new(string name = "OOO_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // 1. build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        // env build
        u_env = OOO_env::type_id::create("ENV", this);
    endfunction

    // 2. connect_phase(typically no use)
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // 3. run_phase
    virtual task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_scenario();
        #10;
        phase.drop_objection(this);
    endtask

    // run_scenario
    virtual task run_scenario();
    endtask

    // 4. report_phase
    virtual function void report_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction
endclass

// OOO_my_first_test (component L1)
class OOO_my_first_test extends OOO_base_test;
    // uvm factory registry(component)
    `uvm_component_utils(OOO_my_first_test)

    // new
    function new(string name = "OOO_my_first_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // run_scenario(overriding)
    virtual task run_scenario();
        OOO_my_first_seq u_seq;
        u_seq = OOO_my_first_seq::type_id::create("SEQ");
        u_seq.start(u_env.u_agt.u_sqr); // seq & sqr connection, call task body
    endtask
endclass

// OOO_my_second_test (component L1)
class OOO_my_second_test extends OOO_base_test;
    // uvm factory registry(component)
    `uvm_component_utils(OOO_my_second_test)

    // new
    function new(string name = "OOO_my_second_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // run_scenario(overriding)
    virtual task run_scenario();
        OOO_my_second_seq u_seq;
        u_seq = OOO_my_second_seq::type_id::create("SEQ");
        u_seq.start(u_env.u_agt.u_sqr); // seq & sqr connection, call task body
    endtask
endclass

// OOO_all_test (component L1)
class OOO_all_test extends OOO_base_test;
    // uvm factory registry(component)
    `uvm_component_utils(OOO_all_test)

    // new
    function new(string name = "OOO_all_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // run_scenario(overriding)
    virtual task run_scenario();
        OOO_my_first_seq u_seq_1;
        OOO_my_second_seq u_seq_2;
        u_seq_1 = OOO_my_first_seq::type_id::create("SEQ1");
        u_seq_2 = OOO_my_second_seq::type_id::create("SEQ2");
        u_seq_1.start(u_env.u_agt.u_sqr); // seq & sqr connection, call task body
        u_seq_2.start(u_env.u_agt.u_sqr); // seq & sqr connection, call task body
    endtask
endclass

// tb_OOO_uvm
module tb_OOO_uvm;
    // logic
    logic i_clk;

    // OOO_if instantiation
    OOO_if u_if (.i_clk(i_clk));

    // OOO_uvm instantiation(DUT)

    // clock generation
    initial begin
        i_clk = 1'b0;
        forever #5 i_clk = ~i_clk;
    end

    // test start
    initial begin
        // interface registry to database
        uvm_config_db#(virtual OOO_if)::set(null, "*", "u_if", u_if);
        run_test("OOO_all_test"); // default test name, if not designated at Makefile
        // Makefile simv option +UVM_TESTNAME=<test class name>
    end

    // verdi
`ifdef VERDI
    initial begin
        $fsdbDumpfile("wave.fsdb");
        $fsdbDumpvars(0);
    end
`endif

    // verdi guide
    // 1. waveform : verdi -dbdir simv.daidir -ssf wave.fsdb
    // 2. coverage : verdi -cov -covdir sim.vdb

endmodule

`include "uvm_macros.svh"
import uvm_pkg::*;

// interface
interface ram_if (
    input logic i_clk
);
    logic       i_we;
    logic [3:0] i_addr;
    logic [7:0] i_wdata;
    logic [7:0] o_rdata;
endinterface

// ram_item
class ram_item extends uvm_sequence_item;
    // uvm factory registry(object)
    `uvm_object_utils(ram_item)

    // transactions
    rand bit i_we;
    rand bit [3:0] i_addr;
    rand bit [7:0] i_wdata;
    bit [7:0] o_rdata;

    // construnctor
    function new(string name = "ram_item");
        super.new(name);
    endfunction

    // convert2string
    virtual function void convert2string();
        if(i_we) begin
            return $sformatf("WRITE i_addr = %02d, i_wdata = %03d", i_addr, i_wdata);
        end else begin
            return &sformatf("READ addr i_addr = %02d, o_rdata = %03d", i_addr, o_rdata);
        end
    endfunction
endclass

// ram_sequence(object)
class ram_sequence extends uvm_sequence#(ram_item);
    // uvm factory registry(object)
    `uvm_object_utils(ram_sequence)

    // construnctor
    function new(string name = "ram_sequence");
        super.new(name);
    endfunction

    // task
    virtual task body();

    endtask
endclass

// ram_driver(component L4)
class ram_driver extends uvm_driver#(ram_item);
    // uvm factory registry(component)
    `uvm_component_utils(ram_driver)

    // virtual interface declaration
    virtual ram_if r_if;

    // constructor
    function new(string name = "ram_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual ram_if)::get(this, "", "r_if", r_if));
        `uvm_fatal("DRV", "virtual interface config db ger fail!")
    endfunction

    // connect_phase;
    virtual function void connect_phase(uvm_phaer phase);
        super.connect_phase(phase);
    endfunction

    // run_phase
    virtual task run_phase(uvm_phase phase);
    endtask

    // report_phase
    virtual function void report_phase(uvm_phase phase);
    endfunction
endclass

// ram_monitor(component L4)
class ram_monitor extends uvm_monitor;
    // uvm factory registry(component)
    `uvm_component_utils(ram_monitor)

    // virtual interface declaration
    virtual ram_if r_if;

    // handle declaration
    uvm_analysis_port #(ram_item) r_ap;

    // constructor
    function new(string name = "ram_monitor", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        r_ap = new("AP", this);
        if(!uvm_config_db#(virtual ram_if)::get(this, "", "r_if", r_if));
        `uvm_fatal("MON", "virtual interface config db ger fail!")
    endfunction

    // connect_phase
    virtual function void connect_phase(uvm_phaer phase);
        super.connect_phase(phase);
    endfunction

    // run_phase
    virtual task run_phase(uvm_phase phase);
        // my code
    endtask

    // report_phase(no use)
    virtual function void report_phase(uvm_phase phase);
    endfunction
endclass

// ram_agent(component L3)
class ram_agent extends uvm_agent;
    // uvm factory registry(component)
    `uvm_component_utils(ram_agent)

    // handle declaration
    uvm_sequencer#(ram_item) r_sqr;
    ram_driver r_drv;
    ram_monitor r_mon;

    // constructor
    function new(string name = "ram_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        r_sqr = uvm_sequencer#(ram_item)::type_id::create("SQR", this);
        r_drv = ram_driver::type_id::create("DRV", this);
        r_mon = ram_monitor:: type_id::create("MON" this);
    endfunction

    // connect_phase;
    virtual function void connect_phase(uvm_phaer phase);
        super.connect_phase(phase);
        r_drv.seq_item_port.connect(r_sqr.seq_item_export);
    endfunction

    // run_phase(no use)
    virtual task run_phase(uvm_phase phase);
    endtask

    // report_phase(no use)
    virtual function void report_phase(uvm_phase phase);
    endfunction
endclass


// ram_scoreboard(component L3)
class ram_scoreboard extends uvm_scoreboard;
    // uvm factory registry(component)
    `uvm_component_utils(ram_scoreboard)

    // handle declaration
    uvm_analysis_imp #(ram_item, ram_scoreboard) r_imp;

    // constructor
    function new(string name = "ram_scoreboard", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        r_imp = new("IMP", this);
    endfunction

    // connect_phase(no use)
    virtual function void connect_phase(uvm_phaer phase);
        super.connect_phase(phase);
    endfunction

    // run_phase(no use)
    virtual task run_phase(uvm_phase phase);
    endtask

    // report_phase(no use)
    virtual function void report_phase(uvm_phase phase);
        // my code
    endfunction

    // write
    virtual function void write(ram_item item);
        // my code
    endfunction
endclass


// ram_subscriber(component L3)
class ram_subscriber extends uvm_subscriber#(ram_item);
    // uvm factory registry(component)
    `uvm_component_utils(ram_scoreboard)

    // constructor
    function new(string name = "ram_subscriber", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
    endfunction

    // connect_phase;

    virtual function void connect_phase(uvm_phaer phase);
        super.connect_phase(phase);
    endfunction

    // run_phase
    virtual task run_phase(uvm_phase phase);
    endtask

    // report_phase
    virtual function void report_phase(uvm_phase phase);
    endfunction

    // write
    virtual function void write(ram_item item);
    endfunction
endclass

// ram_environment(component L2)
class ram_environment extends uvm_env;
    // uvm factory registry(component)
    `uvm_component_utils(ram_environment)

    // handle declaration
    ram_agent r_agt;
    ram_scoreboard r_scb;
    ram_subscriber r_subs;

    // constructor
    function new(string name = "ram_environment", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        r_agt = ram_agent::type_id::create("AGT", this);
        r_scb = ram_scoreboard::type_id::create("SCB", this);
        r_subs = ram_subscriber::type_id::create("SUBS", this);
    endfunction

    // connect_phase;
    virtual function void connect_phase(uvm_phaer phase);
        super.connect_phase(phase);
        r_agt.r_mon.r_ap.connect(r_scb.r_imp);
        r_agt.r_mon.r_ap.connect(r_subs.analysis_export);
    endfunction

    // run_phase(no use)
    virtual task run_phase(uvm_phase phase);
    endtask

    // report_phase(no use)
    virtual function void report_phase(uvm_phase phase);
    endfunction
endclass

// ram_test(component L1)
class ram_test extends uvm_test;
    // uvm factory registry(component)
    `uvm_component_utils(ram_test)

    // constructor
    function new(string name = "ram_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        r_env = ram_environment::type_id::create("ENV", this);
    endfunction

    // connect_phase(no use)
    virtual function void connect_phase(uvm_phaer phase);
        super.connect_phase(phase);
    endfunction

    // run_phase
    virtual task run_phase(uvm_phase phase);
    ram_sequence r_seq;
    phase.raise_objection(this);
    r_seq = ram_sequence::type_id::create("SEQ");
    r_seq.start(r_env.r_agt.r_sqr);
    #10
    phase.drop_objection(this);
    endtask

    // report_phase
    virtual function void report_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction
endclass

// tb_ram_uvm
module tb_ram_uvm;
    // logic
    logic i_clk;

    // ram_if instantiation
    ram_if r_if (.i_clk(i_clk));

    // ram_uvm instantiation
    ram_uvm DUT (
        .i_clk  (r_if.i_clk),
        .i_we   (r_if.i_we),
        .i_addr (r_if.i_addr),
        .i_wdata(r_if.i_wdata),
        .o_rdata(r_if.o_rdata)
    );

    // test start
    initial begin
        uvm_config_db#(virtual ram_if)::set(null, "*", "r_if", r_if);
        run_test("ram_test");
    end
endmodule

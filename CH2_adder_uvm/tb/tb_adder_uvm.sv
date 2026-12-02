`timescale 1ns / 1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

// interface
interface adder_if (
    input logic i_clk
);
    logic       i_rst_n;
    logic [7:0] i_a;
    logic [7:0] i_b;
    logic [7:0] o_result;
endinterface

// adder_item(object)
class adder_item extends uvm_sequence_item;
    // interface item
    rand logic [7:0] i_a;
    rand logic [7:0] i_b;
    logic      [7:0] o_result;

    // uvm factory registry(object)
    `uvm_object_utils(adder_item)

    // constructor
    function new(string name = "adder_item");
        super.new(name);
    endfunction

    // convert2string
    virtual function string convert2string();
        return $sformatf("i_a=%0d, i_b=%0d, result=%0d", i_a, i_b, o_result);
    endfunction
endclass

// adder_sequence(object)
class adder_sequence extends uvm_sequence #(adder_item);
    // uvm factory registry(object)
    `uvm_object_utils(adder_sequence)

    // variable declaration
    int num_items = 10;

    // constructor
    function new(string name = "adder_sequence");
        super.new(name);
    endfunction

    // body(triggered by 'start')
    virtual task body();
        adder_item a_item;
        repeat (num_items) begin
            a_item = adder_item::type_id::create("ITEM");
            start_item(a_item);
            if (!(a_item.randomize())) `uvm_error("SEQ", "randomize fail")
            finish_item(a_item);
        end
    endtask
endclass

// adder_driver(component L4)
class adder_driver extends uvm_driver #(adder_item);
    // uvm factory registry(component)
    `uvm_component_utils(adder_driver)

    // interface declaration
    virtual adder_if a_if;

    // constructor
    function new(string name = "adder_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual adder_if)::get(this, "", "a_if", a_if))
            `uvm_fatal("DRV", "virtal interface config db get error")
    endfunction

    // connect_phase
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // run_phase
    virtual task run_phase(uvm_phase phase);
        a_if.i_rst_n <= 1'b0;
        a_if.i_a <= 0;
        a_if.i_b <= 0;
        repeat (2) @(posedge a_if.i_clk);
        a_if.i_rst_n <= 1'b1;

        forever begin
            seq_item_port.get_next_item(req);
            @(negedge a_if.i_clk);
            a_if.i_a <= req.i_a;
            a_if.i_b <= req.i_b;
            seq_item_port.item_done();
        end
    endtask

    // report_phase
    virtual function void report_phase(uvm_phase phase);
    endfunction
endclass

// adder_monitor(component L4)
class adder_monitor extends uvm_monitor;
    // uvm factory registry(component)
    `uvm_component_utils(adder_monitor)

    // interface declaration
    virtual adder_if a_if;

    // handle declaration
    uvm_analysis_port #(adder_item) a_ap;

    // constructor
    function new(string name = "adder_monitor", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        a_ap = new("AP", this);
        if (!uvm_config_db#(virtual adder_if)::get(this, "", "a_if", a_if))
            `uvm_fatal("MON", "virtal interface config db get error")
    endfunction

    // connect_phase
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // run_phase
    virtual task run_phase(uvm_phase phase);
        adder_item a_item;
        wait (a_if.i_rst_n == 1'b1);
        forever begin
            @(posedge a_if.i_clk);
            a_item = adder_item::type_id::create("ITEM");
            a_item.i_a = a_if.i_a;
            a_item.i_b = a_if.i_b;
            @(negedge a_if.i_clk);
            a_item.o_result = a_if.o_result;
            a_ap.write(a_item);
        end
    endtask

    // report_phase
    virtual function void report_phase(uvm_phase phase);
    endfunction
endclass

// adder_agent(component L3)
class adder_agent extends uvm_agent;
    // uvm factory registry(component)
    `uvm_component_utils(adder_agent)

    // handle declaration
    uvm_sequencer #(adder_item) a_sqr;
    adder_driver    a_drv;
    adder_monitor   a_mon;

    // constructor
    function new(string name = "adder_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        a_sqr = uvm_sequencer#(adder_item)::type_id::create("SQR", this);
        a_drv = adder_driver::type_id::create("DRV", this);
        a_mon = adder_monitor::type_id::create("MON", this);
    endfunction

    // connect_phase
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        a_drv.seq_item_port.connect(
            a_sqr.seq_item_export);  // port : caller, export : Callee
    endfunction

    // run_phase
    virtual task run_phase(uvm_phase phase);
    endtask

    // report_phase
    virtual function void report_phase(uvm_phase phase);
    endfunction
endclass

// adder_scoreboard(component L3)
class adder_scoreboard extends uvm_scoreboard;
    // uvm factory registry
    `uvm_component_utils(adder_scoreboard)

    // handle declaration
    uvm_analysis_imp #(adder_item, adder_scoreboard) a_imp;

    // variable declaration
    int pass_cnt, fail_cnt;

    // constructor
    function new(string name = "adder_scoreboard", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        a_imp = new("IMP", this);
        pass_cnt = 0;
        fail_cnt = 0;
        super.build_phase(phase);
    endfunction

    // connect_phase
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // run_phase
    virtual task run_phase(uvm_phase phase);
    endtask

    // report_phase
    virtual function void report_phase(uvm_phase phase);
        `uvm_info("SCB", "==================================", UVM_LOW)
        `uvm_info("SCB", "=========Scoreboard Report========", UVM_LOW)
        `uvm_info("SCB", $sformatf("PASS = %0d", pass_cnt), UVM_LOW)
        `uvm_info("SCB", $sformatf("FAIL = %0d", fail_cnt), UVM_LOW)
        `uvm_info("SCB", $sformatf("TOTAL = %0d", pass_cnt + fail_cnt), UVM_LOW)
        `uvm_info("SCB", "=========Scoreboard Report========", UVM_LOW)
        `uvm_info("SCB", "==================================", UVM_LOW)
    endfunction

    // write
    virtual function void write(adder_item item);
        logic [7:0] expected;
        expected = item.i_a + item.i_b;
        if (item.o_result == expected) begin
            pass_cnt++;
            `uvm_info("SCB", $sformatf("PASS : %s", item.convert2string()),
                      UVM_LOW);
        end else begin
            fail_cnt++;
            `uvm_error(
                "SCB", $sformatf(
                "FAIL : %s (expected = %0d)", item.convert2string(), expected))
        end
    endfunction
endclass

// adder_subscriber(component L3)
class adder_subscriber extends uvm_subscriber #(adder_item);
    // uvm factory registry
    `uvm_component_utils(adder_subscriber)

    // constructor
    function new(string name = "adder_subscriber", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
    endfunction

    // connect_phase
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // run_phase
    virtual task run_phase(uvm_phase phase);
    endtask

    // report_phase
    virtual function void report_phase(uvm_phase phase);
    endfunction

    // write
    virtual function void write(adder_item item);
        `uvm_info("SUBS", $sformatf(
                  " adder_subscriber: %s", item.convert2string()), UVM_LOW);
    endfunction
endclass

// adder_env(component L2)
class adder_environment extends uvm_env;
    // uvm factory registry(component)
    `uvm_component_utils(adder_environment)

    // handle declaration
    adder_agent a_agt;
    adder_scoreboard a_scb;
    adder_subscriber a_subs;

    // constructor
    function new(string name = "adder_enviorment", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        a_agt  = adder_agent::type_id::create("AGT", this);
        a_scb  = adder_scoreboard::type_id::create("SCB", this);
        a_subs = adder_subscriber::type_id::create("SUBS", this);
    endfunction

    // connect_phase
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        a_agt.a_mon.a_ap.connect(a_scb.a_imp);
        a_agt.a_mon.a_ap.connect(
            a_subs.analysis_export);   // a_ap : caller , a_imp & analysis_export: callee
    endfunction

    // run_phase
    virtual task run_phase(uvm_phase phase);
    endtask

    // report_phase
    virtual function void report_phase(uvm_phase phase);
    endfunction
endclass

// adder_test(component L1)
class adder_test extends uvm_test;
    // uvm factory registry(component)
    `uvm_component_utils(adder_test)

    // handle declaration
    adder_environment a_env;

    // constructor
    function new(string name = "adder_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        a_env = adder_environment::type_id::create("ENV", this);
    endfunction

    // connect_phase
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // run_phase
    virtual task run_phase(uvm_phase phase);
        adder_sequence a_seq;
        phase.raise_objection(this);
        a_seq = adder_sequence::type_id::create("SEQ");
        a_seq.start(
            a_env.a_agt.a_sqr); // role of start : seq sqr connection & call task 'body'
        #10;
        phase.drop_objection(this);
    endtask

    // report_phase
    virtual function void report_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction
endclass

// tb_adder_uvm
module tb_adder_uvm;

    // clock, reset
    logic i_clk;

    // adder_if instantiation
    adder_if a_if (.i_clk(i_clk));

    // adder_uvm instantiation
    adder_uvm DUT (
        // clock, reset
        .i_clk   (a_if.i_clk),
        .i_rst_n (a_if.i_rst_n),
        // input output signals
        .i_a     (a_if.i_a),
        .i_b     (a_if.i_b),
        .o_result(a_if.o_result)
    );

    // clock generation
    initial i_clk = 1'b0;
    always #5 i_clk = ~i_clk;

    // run_test
    initial begin
        uvm_config_db#(virtual adder_if)::set(
            null, "*", "a_if", a_if);  // interface registry to DB
        run_test("adder_test");
    end
endmodule

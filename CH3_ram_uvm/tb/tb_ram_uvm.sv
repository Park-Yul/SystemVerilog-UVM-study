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
    // valid signal
    logic       valid;

    clocking drv_cb @(posedge i_clk);
        default output #1;
        output i_we;
        output i_addr;
        output i_wdata;
        output valid;
    endclocking

    clocking mon_cb @(posedge i_clk);
        default input #1step;
        input i_we;
        input i_addr;
        input i_wdata;
        input o_rdata;
        input valid;
    endclocking
endinterface

// ram_item(object)
class ram_item extends uvm_sequence_item;
    // transactions
    rand bit i_we;
    rand bit [3:0] i_addr;
    rand bit [7:0] i_wdata;
    bit [7:0] o_rdata;

    // uvm factory registry(object)
    `uvm_object_utils(ram_item)

    // construnctor
    function new(string name = "ram_item");
        super.new(name);
    endfunction

    // convert2string
    virtual function string convert2string();
        if (i_we) begin
            return $sformatf("WRITE i_addr = %02d, i_wdata = %03d", i_addr,
                             i_wdata);
        end else begin
            return $sformatf("READ addr i_addr = %02d, o_rdata = %03d", i_addr,
                             o_rdata);
        end
    endfunction
endclass

// ram_base_seq(object)
class ram_base_seq extends uvm_sequence #(ram_item);
    // uvm factory registy(object)
    `uvm_object_utils(ram_base_seq)

    // constructor
    function new(string name = "ram_base_seq");
        super.new(name);
    endfunction

    // do_write
    virtual task do_write(bit [3:0] addr, bit [7:0] data);
        ram_item r_item;
        r_item = ram_item::type_id::create("ITEM");
        start_item(r_item);
        r_item.i_we = 1'b1;
        r_item.i_addr = addr;
        r_item.i_wdata = data;
        finish_item(r_item);
    endtask

    // do_read
    virtual task do_read(bit [3:0] addr);
        ram_item r_item;
        r_item = ram_item::type_id::create("ITEM");
        start_item(r_item);
        r_item.i_we   = 1'b0;
        r_item.i_addr = addr;
        finish_item(r_item);
    endtask
endclass

// ram_sequence(object)
class ram_seq extends uvm_sequence #(ram_item);
    // uvm factory registry(object)
    `uvm_object_utils(ram_seq)

    // construnctor
    function new(string name = "ram_seq");
        super.new(name);
    endfunction

    // body
    virtual task body();
        ram_item r_item;
        `uvm_info("SEQ", "=== scenario 1 : All Write, All Read ====", UVM_LOW);
        // write
        for (int i = 0; i < 16; i++) begin
            r_item = ram_item::type_id::create("ITEM");
            start_item(r_item);  // 1st) I'm ready to send transaction
            if (!r_item.randomize() with {
                    i_we == 1'b1;
                    i_addr == i;
                })
                `uvm_error("SEQ", "randomize fail");
            finish_item(r_item);  // 3rd) Transaction trasmit done
        end

        // read
        for (int i = 0; i < 16; i++) begin
            r_item = ram_item::type_id::create("ITEM");
            start_item(r_item);
            if (!r_item.randomize() with {
                    i_we == 1'b0;
                    i_addr == i;
                })
                `uvm_error("SEQ", "randomize fail");
            finish_item(r_item);
        end
    endtask
endclass

// ram_write_read_pair_seq(obeject)
class ram_write_read_pair_seq extends ram_base_seq;
    // uvm factory registry(object)
    `uvm_object_utils(ram_write_read_pair_seq)

    // constructor
    function new(string name = "ram_write_read_pair_seq");
        super.new(name);
    endfunction

    // body
    virtual task body();
        `uvm_info("SEQ", "=== scenario 2 : Write -> Read (back to back) ====",
                  UVM_LOW);
        for (int i = 0; i < 16; i++) begin
            do_write(i, $urandom);
            do_read(i);
        end
    endtask
endclass

// ram_overwrite_seq(object)
class ram_overwrite_seq extends ram_base_seq;
    // uvm factory registry(object)
    `uvm_object_utils(ram_overwrite_seq)

    // constructor
    function new(string name = "ram_overwrite_seq");
        super.new(name);
    endfunction

    // body
    virtual task body();
        bit [3:0] addr;
        `uvm_info("SEQ", "=== scenario 3 : Over Write ====", UVM_LOW);
        repeat (4) begin
            addr = $urandom;
            do_write(addr, $urandom);
            do_write(addr, $urandom);
            do_read(addr);
        end
    endtask
endclass

// ram_random_seq(object)
class ram_random_seq extends ram_base_seq;
    // uvm factory registry(object)
    `uvm_object_utils(ram_random_seq)

    // constructor
    function new(string name = "ram_random_seq");
        super.new(name);
    endfunction

    // body
    virtual task body();
        ram_item r_item;
        `uvm_info("SEQ", "=== scenario 4 : random write / read ====", UVM_LOW)
        repeat (30) begin
            r_item = ram_item::type_id::create("ITEM");
            start_item(r_item);
            if (!r_item.randomize) `uvm_error("SEQ", "randomize fail");
            finish_item(r_item);
        end
    endtask
endclass

// ram_driver(component L4)
class ram_driver extends uvm_driver #(ram_item);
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
        if (!uvm_config_db#(virtual ram_if)::get(this, "", "r_if", r_if)) begin
            `uvm_fatal("DRV", "virtual interface config db get fail!")
        end
    endfunction

    // connect_phase(no use)
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // run_phase
    virtual task run_phase(uvm_phase phase);
        ram_item r_item;
        r_if.valid <= 1'b0;
        r_if.i_we <= 1'b0;
        r_if.i_addr <= 0;
        r_if.i_wdata <= 0;
        forever begin
            // seq_item_port.get_next_item(req);
            @(r_if.drv_cb)
            seq_item_port.try_next_item(
                r_item);  // 2nd) I want to get transaction(get_next_item : blocking / try_next_item : non blocking)
            // @(negedge r_if.i_clk);
            if (r_item != null) begin
                r_if.drv_cb.valid   <= 1'b1; // valid flag
                r_if.drv_cb.i_we    <= r_item.i_we;
                r_if.drv_cb.i_addr  <= r_item.i_addr;
                r_if.drv_cb.i_wdata <= r_item.i_wdata;
                seq_item_port.item_done();  // 4th) Drive done
            end else begin
                r_if.drv_cb.valid <= 1'b0;
                r_if.drv_cb.i_we  <= 1'b0;
            end
        end
    endtask

    // report_phase(no use)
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
        if (!uvm_config_db#(virtual ram_if)::get(this, "", "r_if", r_if)) begin
            `uvm_fatal("MON", "virtual interface config db get fail!")
        end
    endfunction

    // connect_phase(no use)
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // run_phase
    virtual task run_phase(uvm_phase phase);
        ram_item r_item;
        ram_item r_pending_item;
        forever begin
            @(r_if.mon_cb);
            if (r_pending_item != null) begin
                r_pending_item.o_rdata = r_if.mon_cb.o_rdata;
                r_ap.write(r_pending_item);
                r_pending_item = null;
            end
            if (r_if.mon_cb.valid === 1'b1) begin
                r_item         = ram_item::type_id::create("ITEM");
                r_item.i_we    = r_if.mon_cb.i_we;
                r_item.i_addr  = r_if.mon_cb.i_addr;
                r_item.i_wdata = r_if.mon_cb.i_wdata;
                if (r_item.i_we) r_ap.write(r_item);  // if 'write data' mode
                else r_pending_item = r_item;  // if 'read data' mode
            end

        end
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
    uvm_sequencer #(ram_item) r_sqr;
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
        r_mon = ram_monitor::type_id::create("MON", this);
    endfunction

    // connect_phase;
    virtual function void connect_phase(uvm_phase phase);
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

    // variable declaration
    bit [7:0] ref_mem[int];  // reference model
    int pass_cnt, fail_cnt;

    // constructor
    function new(string name = "ram_scoreboard", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        r_imp = new("IMP", this);
        // my code
    endfunction

    // connect_phase(no use)
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // run_phase(no use)
    virtual task run_phase(uvm_phase phase);
    endtask

    // write
    virtual function void write(ram_item item);
        if (item.i_we) begin
            ref_mem[item.i_addr] = item.i_wdata;
            `uvm_info("SCB", $sformatf("WRITE : %s", item.convert2string()),
                      UVM_LOW)
        end else if (!ref_mem.exists(item.i_addr)) begin
            `uvm_info("SCB", "ref_mem no used", UVM_LOW)
        end else if (item.o_rdata === ref_mem[item.i_addr]) begin
            pass_cnt++;
            `uvm_info("SCB", $sformatf("PASS : %s", item.convert2string()),
                      UVM_LOW)
        end else begin
            fail_cnt++;
            `uvm_info("SCB", $sformatf(
                      "FAIL : %s (expected = %0d)",
                      item.convert2string(),
                      ref_mem[item.i_addr]
                      ), UVM_LOW)
        end
    endfunction

    // report_phase
    virtual function void report_phase(uvm_phase phase);
        `uvm_info("SCB",
                  "=================== Scoreboard report ===================",
                  UVM_LOW)
        `uvm_info("SCB", $sformatf("    PASS    = %0d", pass_cnt), UVM_LOW)
        `uvm_info("SCB", $sformatf("    FAIL    = %0d", fail_cnt), UVM_LOW)
        `uvm_info("SCB", $sformatf("    TOTAL   = %0d", pass_cnt + fail_cnt),
                  UVM_LOW)
        `uvm_info("SCB",
                  "=================== Scoreboard report ===================",
                  UVM_LOW)
    endfunction
endclass


// ram_subscriber(component L3)
class ram_subscriber extends uvm_subscriber #(ram_item);
    // uvm factory registry(component)
    `uvm_component_utils(ram_subscriber)

    // handle declaration
    ram_item tr;

    // covergroup
    covergroup r_cg;
        cp_we: coverpoint tr.i_we {bins read = {0}; bins write = {1};}

        cp_addr: coverpoint tr.i_addr {bins addr[] = {[0 : 15]};}

        cp_wdata: coverpoint tr.i_wdata {
            bins zero = {8'h00};
            bins max = {8'hFF};
            bins pat_55 = {8'h55};
            bins pat_aa = {8'hAA};
            bins mid_low = {[8'h01 : 8'hF0]};
            bins mid_high = {[8'hF1 : 8'hFE]};
        }

        cx_we_addr: cross cp_we, cp_addr;
    endgroup

    // write
    virtual function void write(ram_item item);
        tr = item;
        r_cg.sample();
    endfunction

    // constructor
    function new(string name = "ram_subscriber", uvm_component parent = null);
        super.new(name, parent);
        r_cg = new();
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
        `uvm_info("COV", "===============================", UVM_LOW);
        `uvm_info(
            "COV", $sformatf(
            "= cp_we       : %7.2f         =", r_cg.cp_we.get_inst_coverage()),
            UVM_LOW);
        `uvm_info(
            "COV", $sformatf(
            "= cp_addr     : %7.2f         =", r_cg.cp_addr.get_inst_coverage()
            ), UVM_LOW);
        `uvm_info(
            "COV", $sformatf(
            "= cp_wdata    : %7.2f         =", r_cg.cp_wdata.get_inst_coverage()
            ), UVM_LOW);
        `uvm_info("COV", $sformatf(
                  "= cp_we_addr    : %7.2f         =",
                  r_cg.cx_we_addr.get_inst_coverage()
                  ), UVM_LOW);
        `uvm_info("COV", "===============================", UVM_LOW);
        `uvm_info("COV", $sformatf(
                  "= total       : %7.2f         =", r_cg.get_inst_coverage()),
                  UVM_LOW);
        `uvm_info("COV", "===============================", UVM_LOW);
    endfunction
endclass

// ram_environment(component L2)
class ram_env extends uvm_env;
    // uvm factory registry(component)
    `uvm_component_utils(ram_env)

    // handle declaration
    ram_agent r_agt;
    ram_scoreboard r_scb;
    ram_subscriber r_subs;

    // constructor
    function new(string name = "ram_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        r_agt  = ram_agent::type_id::create("AGT", this);
        r_scb  = ram_scoreboard::type_id::create("SCB", this);
        r_subs = ram_subscriber::type_id::create("SUBS", this);
    endfunction

    // connect_phase;
    virtual function void connect_phase(uvm_phase phase);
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

// ram_base_test(component L1)
class ram_base_test extends uvm_test;
    // uvm factory registry(component)
    `uvm_component_utils(ram_base_test)

    // handle declaration
    ram_env r_env;

    // constructor
    function new(string name = "ram_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        r_env = ram_env::type_id::create("ENV", this);
    endfunction

    // run_scenario()
    virtual task run_scenario();
    endtask

    // run_phase
    virtual task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_scenario();
        phase.drop_objection(this);
    endtask
endclass

// ram_test(component L1)
class ram_test extends ram_base_test;
    // uvm factory registry(component)
    `uvm_component_utils(ram_test)

    // constructor
    function new(string name = "ram_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // run_scenario
    virtual task run_scenario();
        ram_seq r_seq;
        r_seq = ram_seq::type_id::create("SEQ");
        r_seq.start(r_env.r_agt.r_sqr);
    endtask
endclass


// ram_write_read_pair_test(component L1)
class ram_write_read_pair_test extends ram_base_test;
    // uvm factory registrya(component)
    `uvm_component_utils(ram_write_read_pair_test)

    // constructor
    function new(string name = "ram_write_read_pair_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // run_scenario
    virtual task run_scenario();
        ram_write_read_pair_seq r_seq;
        r_seq = ram_write_read_pair_seq::type_id::create("SEQ");
        r_seq.start(r_env.r_agt.r_sqr);
    endtask
endclass

// ram_overwrite_test(component L1)
class ram_overwrite_test extends ram_base_test;
    // uvm factory registrya(component)
    `uvm_component_utils(ram_overwrite_test)

    // constructor
    function new(string name = "ram_overwrite_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // run_scenario
    virtual task run_scenario();
        ram_overwrite_seq r_seq;
        r_seq = ram_overwrite_seq::type_id::create("SEQ");
        r_seq.start(r_env.r_agt.r_sqr);
    endtask
endclass


// ram_random_test(component L1)
class ram_random_test extends ram_base_test;
    // uvm factory registrya(component)
    `uvm_component_utils(ram_random_test)

    // constructor
    function new(string name = "ram_random_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // run_scenario
    virtual task run_scenario();
        ram_random_seq r_seq;
        r_seq = ram_random_seq::type_id::create("SEQ");
        r_seq.start(r_env.r_agt.r_sqr);
    endtask
endclass

//ram_all_test(component L1)
class ram_all_test extends ram_base_test;
    // uvm factory registry(component)
    `uvm_component_utils(ram_all_test)

    // constructor
    function new(string name = "ram_all_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // run_scenario
    virtual task run_scenario();
        ram_seq r_seq1;
        ram_write_read_pair_seq r_seq2;
        ram_overwrite_seq r_seq3;
        ram_random_seq r_seq4;

        r_seq1 = ram_seq::type_id::create("SEQ1");
        r_seq2 = ram_write_read_pair_seq::type_id::create("SEQ2");
        r_seq3 = ram_overwrite_seq::type_id::create("SEQ3");
        r_seq4 = ram_random_seq::type_id::create("SEQ4");

        r_seq1.start(r_env.r_agt.r_sqr);
        r_seq2.start(r_env.r_agt.r_sqr);
        r_seq3.start(r_env.r_agt.r_sqr);
        r_seq4.start(r_env.r_agt.r_sqr);
    endtask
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

    // clock generation
    initial begin
        i_clk = 1'b0;
        forever #5 i_clk = ~i_clk;
    end

    // test start
    initial begin
        uvm_config_db#(virtual ram_if)::set(null, "*", "r_if", r_if);
        run_test(
            "ram_all_test");   // default test name, if not designated at Makefile
    end
endmodule

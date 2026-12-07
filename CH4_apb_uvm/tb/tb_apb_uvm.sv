
`include "uvm_macros.svh"
import uvm_pkg::*;

`define VERDI

// interface
interface apb_if (
    input logic PCKL,
    input logic PRESETn
);
    // interfaces
    logic        PSEL;
    logic        PWRITE;
    logic        PENABLE;
    logic [ 7:0] PADDR;
    logic [31:0] PWDATA;
    logic [31:0] PRDATA;
    logic        PREADY;
    logic        PSLVERR;

    // clocking
    clocking drv_cb @(posedge PCLK);
        default input #1step output #1;
        output PSEL;
        output PWRITE;
        output PENABLE;
        output PADDR;
        output PWDATA;
        input       PRDATA;
        input PREADY;
        input PSLVERR;
    endclocking


    clocking mon_cb @(posedge PCLK);
        default input #1step output #1;
        input PSEL;
        input PWRITE;
        input PENABLE;
        input PADDR;
        input PWDATA;
        input PRDATA;
        input PREADY;
        input PSLVERR;
    endclocking
    // assertion

endinterface


// apb_item(object)
class apb_item extends uvm_sequence_item;
    // transactions
    rand bit        pwrite;
    rand bit [ 7:0] paddr;
    rand bit [31:0] pdata;
    bit             pslverr;

    // constraints
    constraint c_addr {paddr inside {8'h00, 8'h04, 8'h08, 8'h0C};}
    constraint c_data {pdata dist {32'h0:= 1, 32'hFFFF_FFFF := 1, [32'h1:32'hFFFF_FFFE] :/8};}

    // uvm factory registy(component)
    `uvm_object_utils_begin(apb_item)
        `uvm_filed_int(pwrite, UVM_ALL_ON)
        `uvm_filed_int(paddr, UVM_ALL_ON)
        `uvm_filed_int(pdata, UVM_ALL_ON)
        `uvm_filed_int(pslverr, UVM_ALL_ON)
    `uvm_object_utils_end

    // new
    function new(string name = "apb_item");
        super.new(name);
    endfunction

    // convert2string
    virtual function string convert2string();
        return $sformatf(
            "%s REG%0d(paddr=0x%02h) data=0x%08h pslverr=%0b",
            pwrite ? "WR" : "RD",
            paddr[3:2],
            paddr,
            pdata,
            pslverr
        );
    endfunction

endclass

// apb_base_seq(object)
class apb_base_seq extends uvm_sequence #(apb_item);
    // uvm factory registy(component)
    `uvm_object_utils(apb_base_seq)

    // hanele declaration
    apb_item tr;

    // new
    function new(string name = "apb_base_seq");
        super.new(name);
    endfunction

    // do_write
    task do_write(bit [7:0] a);
        tr = apb_item::type_id::create("TR");
        strat_item(tr);
        if(!tr.randomize() with{pwrite == 1; paddr == a})
            `uvm_error("SEQ", "randomize fail")
        finish_item(tr);
    endtask

    // do_read
    task do_read(bit [7:0] a);
        tr = apb_item::type_id::create("TR");
        strat_item(tr);
        if(!tr.randomize() with{pwrite == 0; paddr == a})
            `uvm_error("SEQ", "randomize fail")
        finish_item(tr);
    endtask
endclass

// apb_wr_rd_seq(object)
class apb_wr_rd_seq extends apb_base_seq;
    // uvm factory registy(component)
    `uvm_object_utils(apb_wr_rd_seq)

    // new
    function new(string name = "apb_wr_rd_seq");
        super.new(name);
    endfunction

    // body
    virtual task body();
        repeat(10) begin
             for(int i=0; i<4 l i++) begin
                do_write(i * 4);
                do_read(i * 4);
             end   
        end
    endtask
endclass

// apb_rand_seq(object)
class apb_rand_seq extends apb_base_seq;
    // uvm factory registy(component)
    `uvm_object_utils(apb_wr_rd_seq)

    // new
    function new(string name = "apb_rand_seq");
        super.new(name);
    endfunction

    // body
    virtual task body();
        apb_item tr;
        repeat(10) begin
            tr = apb_item::type_id::create("TR");
            start_item(tr);
                `uvm_error("SEQ", "randomize fail");
            finish(tr);
        end
    endtask
endclass




// apb_wr_rd_seq(object)
class apb_wr_rd_seq extends apb_base_seq;
    // uvm factory registy(component)
    `uvm_object_utils(apb_wr_rd_seq)

    // new
    function new(string name = "apb_wr_rd_seq");
        super.new(name);
    endfunction

    // body
    virtual task body();
        repeat(10) begin
             for(int i=0; i<4 l i++) begin
                do_write(i * 4);
                do_read(i * 4);
             end   
        end
    endtask
endclass
class apb_wr_rd-_seq extends apb_base_weq;

endclass

// apb_drv(component L4)
class apb_drv extends uvm_driver #(apb_item);
    // uvm factory registy(component)
    `uvm_component_utils(apb_drv)

    // interface declaration
    virtual apb_if u_if;

    // new
    function new(string name = "apb_drv", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual apb_if)::get(this, "", "u_if", u_if)) begin
            `uvm_fatal("DRV", "virtual interface config db get fail!")
        end
    endfunction

    // connect_phase(Typically no use)
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // run_phase
    virtual task run_phase(uvm_phase phase);
        drive_reset();
        forever begin
            seq_item_port.get_next_item(req);
            drive(req);
            seq_item_port.item_done();
        end
    endtask

    // drive_reset;
    task drive_reset();
        u_if.drv_cb.PSEL    <= 0;
        u_if.drv_cb.PENABLE <= 0;
        u_if.drv_cb.PWRITE  <= 0;
        u_if.drv_cb.PADDR   <= 0;
        u_if.drv_cb.PWDATA  <= 0;
        wait (u_if.PRESETn === 1'b1);
    endtask

    // drive
    task drive(apb_item tr);
        // setup phase
        @(u_if.drv_cb);
        u_if.drv_cb.PSEL    <= 1;
        u_if.drv_cb.PENABLE <= 0;
        u_if.drv_cb.PWRITE  <= tr.write;
        u_if.drv_cb.PADDR   <= tr.addr;
        if (tr.write) u_if.drv_cb.PWDATA <= tr.data;
        // acess phase
        u_if.drv_cb.PENABLE <= 1;
        do @(u_if.drv_cb); while (!u_if.drv_cb.PREADY);
        // idle_phase
        u_if.drv_cb.PSEL    <= 0;
        u_if.drv_cb.PENABLE <= 0;
    endtask

    // report_phase(Typically no use)
    virtual function void report_phase(uvm_phase phase);
    endfunction
endclass

// apb_mon(component L4)
class apb_mon extends uvm_monitor;
    // uvm factory registy(component)
    `uvm_component_utils(apb_mon)

    // handle declaration
    uvm_analysis_port #(apb_item) u_ap;

    // interface declaration
    virtual apb_if u_if;

    // new
    function new(string name = "apb_mon", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        u_ap = new("AP", this);
        if (!uvm_config_db#(virtual apb_if)::get(this, "", "u_if", u_if)) begin
            `uvm_fatal("MON", "virtual interface config db get fail!")
        end
    endfunction

    // connect_phase(Typically no use)
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // run_phase
    virtual task run_phase(uvm_phase phase);
        apb_item tr;
        @(u_if.mon_cb);
        if (u_if.PRESETn && u_if.mon_cb.PENABLE && u_if.mon_cb.PREADY) begin
            tr = apb_item::type_id::create("TR");
            tr.pwrite = u_if.mon_cb.PWRITE;
            tr.paddr = u_if.mon_cb.PADDR;
            tr.pdata = u_if.mon_cb.PWRITE ?u_if.mon_cb.PWDATA : u_if.mon_cb.PRDATA;
            tr.pslverr = u_if.mon_cb.PSLVERR;
            `uvm_info("MON", tr.convert2string(), UVM_MEDIUM)
            u_ap.write(tr);
        end
    endtask

    // report_phase(Typically no use)
    virtual function void report_phase(uvm_phase phase);
    endfunction
endclass

// apb_agt(component L3)
class apb_agt extends uvm_agent;
    // uvm factory registy(component)
    `uvm_component_utils(apb_agt)

    // handle declaration
    uvm_sequencer #(apb_item) u_sqr;
    apb_drv u_drv;
    apb_mon u_mon;

    // new
    function new(string name = "apb_agt", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        u_sqr = uvm_sequencer#(apb_item)::type_id::create("SQR", this);
        u_drv = apb_drv::type_id::create("DRV", this);
        u_mon = apb_mon::type_id::create("MON", this);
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

// apb_scb(component L3)
class apb_scb extends uvm_scoreboard;
    // uvm factory registy(component)
    `uvm_component_utils(apb_scb)

    // handle declaration
    uvm_analysis_imp #(apb_item, apb_scb) u_imp;

    // variable declaration
    bit [31:0] ref_reg[4];
    int pass_cnt, rail_cnt, wr_cnt;

    // new
    function new(string name = "apb_scb", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        u_imp = new("IMP", this);
        pass_cnt = 0;
        fail_cnt = 0;
        wr_cnt = 0;
        foreach (ref_reg[i]) ref_reg[i] = 0;
    endfunction

    // connect_phase(Typically no use)
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // run_phase(Typically no use)
    virtual task run_phase(uvm_phase phase);
    endtask

    // write
    virtual function void write(apb_item tr);
        int idx = tr.paddr[3:2];

        if (tr.pwrite) begin
            ref_reg[idx] = tr.pdata;
        end else begin
            if (tr.pdata === ref_reg[idx]) begin
                pass_cnt++;
                `uvm_info("SCB", $sformatf("PASS REG%0d, data= 0x%08h", idx,
                                           tr.pdata), UVM_HIGH)
            end else begin
                fail_cnt++;
                `uvm_info("SCB", $sformatf(
                          "FAIL REG%0d, exp=0x%08h, data= 0x%08h",
                          idx,
                          ref_reg[idx],
                          tr.pdata
                          ), UVM_HIGH)
            end
        end
    endfunction

    // report_phase
    virtual function void report_phase(uvm_phase phase);
        `uvm_info("SCB", "=============== Scoreboard Report =================",
                  UVM_LOW)
        `uvm_info("SCB", $sformatf("=== WRITE        : %0d      ===", wr_cnt),
                  UVM_LOW)
        `uvm_info("SCB", $sformatf("=== PASS         : %0d      ===", pass_cnt),
                  UVM_LOW)
        `uvm_info("SCB", $sformatf("=== FAIL        : %0d      ===", fail_cnt),
                  UVM_LOW)
        if (fail_cnt == 0) `uvm_info("SCB", "=== TEST PASS !! ===". UVM_LOW)
        else `uvm_info("SCB", "=== TEST FAIL !! ===". UVM_LOW)
        `uvm_info("SCB", "=============== Scoreboard Report =================", UVM_LOW)
    endfunction
endclass

// apb_subs(component L3)
class apb_subs extends uvm_subscriber #(apb_item);
    // uvm factory registy(component)
    `uvm_component_utils(apb_subs)

    // handle declaration
    apb_item tr;

    // covergroup
    covergroup u_cg;
        cg_reg: coverpoint tr.paddr{
            bins REG0 = {8'h00};   
            bins REG1 = {8'h04};   
            bins REG2 = {8'h08};   
            bins REG3 = {8'h0C};   
        }

        cg_rw: coverpoint tr.pwrite{
            bins RD = {0};
           bins WR = {1}  ;
        }

        cg_data: coverpoint tr.pdata{
            bins ZERO = {32'h0};
            bins MAZX = {32'hFFFF_FFFF};
            bins PAT_AA = {32'AAAA_AAAA};
            bins PAT_55 = {32'h5555_5555};
            bins MID1 = {[32'h0 : 32'h0FFF_FFFF]};
            bins MID2 = {[32'h1000_0000 : 32'h1FFF_FFFF]};
            bins MID3 = {[32'h2000_0000 : 32'h2FFF_FFFF]};
            bins MID4 = {[32'h3000_0000 : 32'h3FFF_FFFF]};
            bins MID5 = {[32'h4000_0000 : 32'h4FFF_FFFF]};
            bins HIGH = {[32'h5000_0000 : 32'h5FFF_FFFF]};
        }
        cg_reg_rw : cross cp_reg, cp_rw;
        cg_reg_data : cross cp_reg, cp_data;
    //
    endgroup

    // new
    function new(string name = "apb_subs", uvm_component parent = null);
        super.new(name, parent);
        u_cg = new();
    endfunction

    // write
    virtual function void write(apb_item t);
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

// apb_env(component L2)
class apb_env extends uvm_env;
    // uvm factory registy(component)
    `uvm_component_utils(apb_env)

    // handle declaration
    apb_agt  u_agt;
    apb_scb  u_scb;
    apb_subs u_subs;

    // new
    function new(string name = "apb_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        u_agt  = apb_agt::type_id::create("AGT", this);
        u_scb  = apb_scb::type_id::create("SCB", this);
        u_subs = apb_subs::type_id::create("SUBS", this);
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

// apb_test(component L1)
class apb_test extends uvm_test;
    // uvm factory registy(component)
    `uvm_component_utils(apb_test)

    // handle declaration
    apb_env u_env;

    // new
    function new(string name = "apb_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        u_env = apb_env::type_id::create("ENV", this);
    endfunction

    // connect_phase(typically no use)
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction

    // run_phase
    virtual task run_phase(uvm_phase phase);
        apb_seq u_seq;
        phase.raise_objection(this);
        u_seq = apb_seq::type_id::create("SEQ");
        // u_seq.start(u_env.u_agt.u_sqr);
        #10;
        phase.drop_objection(this);
    endtask

    // report_phase
    virtual function void report_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction
endclass

// tb_apb_uvm
module tb_apb_uvm;
    // logic
    logic i_clk;
    logic i_rst_n;

    // clock generation
    initial begin
        i_clk = 1'b0;
        forever #5 i_clk = ~i_clk;
    end

    // reset
    initial begin
        i_rst_n = 1'b0;
        repeat (3) @(posedge i_clk);
        i_rst_n = 1'b1;
    end

    // apb_if instantiation
    apb_if u_if (.i_clk(i_clk));
    // apb_uvm instantiation

    apb_uvm U_APB_UVM (
        .PCLK   (u_if.PCLK),
        .PRESETn(u_if.PRESETn),
        .PSEL   (u_if.PSEL),
        .PWRITE (u_if.PWRITE),
        .PENABLE(u_if.PENABLE),
        .PADDR  (u_if.PADDR),
        .PWDATA (u_if.PWDATA),
        .PRDATA (u_if.PRDATA),
        .PREADY (u_if.PREADY),
        .PSLVERR(u_if.PSLVERR)
    );

    // run_test
    initial begin
        uvm_config_db#(virtual apb_if)::set(null, "*", "u_if", u_if);
        run_test("apb_test");
    end

    // verdi
`ifdef VERDI
    initial begin
        $fsdbDumpfile("wave.fsdb");
        $fsdbDumpvars(0);
    end
`endif
endmodule

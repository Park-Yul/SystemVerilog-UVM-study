module ram_uvm (
    input  logic       i_clk,
    input  logic       i_we,
    input  logic [3:0] i_addr,
    input  logic [7:0] i_wdata,
    output logic [7:0] o_rdata
);
    logic [7:0] r_mem[15:0];

    // SL
    always_ff @(posedge i_clk) begin
        if (i_we) begin
            r_mem[i_addr] <= i_wdata;
        end else begin
            o_rdata <= r_mem[i_addr];
        end
    end
endmodule

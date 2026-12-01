`timescale 1ns / 1ps

module adder_uvm (
    // clock, reset
    input  logic       i_clk,
    input  logic       i_rst_n,
    // input, output signals
    input  logic [7:0] i_a,
    input  logic [7:0] i_b,
    output logic [7:0] o_result
);

    // SL
    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            o_result <= 0;
        end else begin
            o_result <= i_a + i_b;
        end
    end
endmodule

module apb_uvm (
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic        PSEL,
    input  logic        PWRITE,
    input  logic        PENABLE,
    input  logic [ 7:0] PADDR,
    input  logic [31:0] PWDATA,
    output logic [31:0] PRDATA,
    output logic        PREADY,
    output logic        PSLVERR
);

    // register
    logic [7:0] r_reg0, r_reg1, r_reg2, r_reg3;

    // CL(assign)
    assign PSLVERR = 1'b0;
    assign PREADY  = 1'b1;

    // SL(write)
    always_ff @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            r_reg0 <= 0;
            r_reg1 <= 0;
            r_reg2 <= 0;
            r_reg3 <= 0;
        end else begin
            if (PWRITE && PSEL && PENABLE) begin
                case (PADDR[3:2])
                    2'd0: r_reg0 <= PWDATA;
                    2'h1: r_reg1 <= PWDATA;
                    2'h2: r_reg2 <= PWDATA;
                    2'h3: r_reg3 <= PWDATA;
                endcase
            end
        end
    end

    // SL(read)
    always_comb begin
        PRDATA = 0;
        if (!PWRITE && PSEL && PENABLE) begin
            case (PADDR[3:2])
                2'd0: PRDATA = r_reg0;
                2'h1: PRDATA = r_reg1;
                2'h2: PRDATA = r_reg2;
                2'h3: PRDATA = r_reg3;
            endcase
        end
    end
endmodule

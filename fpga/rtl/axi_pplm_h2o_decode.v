`timescale 1ns / 1ps
module axi_pplm_h2o_decode (
    input  wire        s_axi_aclk,
    input  wire        s_axi_aresetn,
    input  wire [7:0]  axi_awaddr,
    input  wire        slv_reg_wren,
    input  wire [31:0] s_axi_wdata,
    input  wire [3:0]  s_axi_wstrb,
    input  wire        hw_interlock_fault,
    output wire [15:0] h2o_m_dot_mg_s,
    output wire [7:0]  propellant_mode_id,
    output wire [15:0] pplm_fault_mask,
    output wire [15:0] phase_offset_cycles,
    output wire        pplm_hw_crowbar_trip,
    output wire        bank_a_gate_en,
    output wire        bank_b_gate_en
);
    reg [31:0] slv_reg_2c;
    reg [31:0] slv_reg_30;

    assign h2o_m_dot_mg_s       = slv_reg_2c[31:16];
    assign propellant_mode_id   = slv_reg_2c[15:8];
    assign pplm_fault_mask      = slv_reg_30[31:16];
    assign phase_offset_cycles  = slv_reg_30[15:0];
    assign pplm_hw_crowbar_trip = slv_reg_2c[0] | (|slv_reg_30[31:16]);
    assign bank_a_gate_en       = (~pplm_hw_crowbar_trip) & (~hw_interlock_fault);
    assign bank_b_gate_en       = (~pplm_hw_crowbar_trip) & (~hw_interlock_fault);

    always @(posedge s_axi_aclk) begin
        if (!s_axi_aresetn) begin
            slv_reg_2c <= 32'h0000_0100;
            slv_reg_30 <= 32'h0000_00E5;
        end else if (slv_reg_wren) begin
            case (axi_awaddr[7:2])
                6'h0B: begin
                    if (s_axi_wstrb[0]) slv_reg_2c[7:0]   <= s_axi_wdata[7:0];
                    if (s_axi_wstrb[1]) slv_reg_2c[15:8]  <= s_axi_wdata[15:8];
                    if (s_axi_wstrb[2]) slv_reg_2c[23:16] <= s_axi_wdata[23:16];
                    if (s_axi_wstrb[3]) slv_reg_2c[31:24] <= s_axi_wdata[31:24];
                end
                6'h0C: begin
                    if (s_axi_wstrb[0]) slv_reg_30[7:0]   <= s_axi_wdata[7:0];
                    if (s_axi_wstrb[1]) slv_reg_30[15:8]  <= s_axi_wdata[15:8];
                    if (s_axi_wstrb[2]) slv_reg_30[23:16] <= s_axi_wdata[23:16];
                    if (s_axi_wstrb[3]) slv_reg_30[31:24] <= s_axi_wdata[31:24];
                end
                default: ;
            endcase
        end
    end
endmodule
